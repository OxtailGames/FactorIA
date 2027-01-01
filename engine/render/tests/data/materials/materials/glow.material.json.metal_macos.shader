{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "metal_macos",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float4 glow;\n};\n\nconstant spvUnsafeArray<float, 63> _7484 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float2 _11152;\n    if (_1277.fa_retro_b.z > 0.5)\n    {\n        _11152 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11152 = uv;\n    }\n    return _11152;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    bool _2351 = _1277.fa_cl_info.x < 0.0;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = _1277.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = _1277.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = _1277.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = _1277.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return float4(0.0);\n    }\n    float4 _2389 = float4(world_pos, 1.0);\n    float _2395 = dot(_1277.fa_cl_vpw, _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2417 = float2(dot(_1277.fa_cl_vpx, _2389), dot(_1277.fa_cl_vpy, _2389)) / float2(_2395);\n    int _2421 = int(_1277.fa_cl_grid.x);\n    int _2425 = int(_1277.fa_cl_grid.y);\n    int param = (int(_1277.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1277.fa_cl_fwd.xyz, world_pos) + _1277.fa_cl_fwd.w, _1277.fa_cl_grid.w) / _1277.fa_cl_grid.w) * _1277.fa_cl_grid.z)), 0, int(_1277.fa_cl_info.y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5) + 0.5) * _1277.fa_cl_grid.y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5) + 0.5) * _1277.fa_cl_grid.x)), 0, _2421 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2501 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    return int2(int(_2501.x), int(_2501.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9466 = dot(_1277.fa_ct_fwd.xyz, world_pos) + _1277.fa_ct_fwd.w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = _1277.fa_ct_b.y > 0.5;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = _1277.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = fast::min(1.5 * _9469, 0.100000001490116119384765625 * _9466);\n    }\n    fa_cl_ndir = int(_1277.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9494 = fa_cluster_lookup(param, fa_shadow_smp, _1277, fa_light_tex);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10731;\n    if (info.x < 0.0)\n    {\n        _10731 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10731 = info.x;\n    }\n    int _10742 = int(_10731);\n    int param = _10742 + (level0 >> 1);\n    float4 _10749 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10754;\n    if ((level0 & 1) == 0)\n    {\n        _10754 = _10749.xy;\n    }\n    else\n    {\n        _10754 = _10749.zw;\n    }\n    float2 _10772 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10775 = fract(uv);\n    float2 _10789 = fast::min(floor((_10775 * _10772) * float2(0.0078125)), ceil(_10772 * float2(0.0078125)) - float2(1.0));\n    int _10805 = (int(_10754.x) + (int(_10789.y) * int(_10754.y))) + int(_10789.x);\n    int param_1 = (_10742 + 8) + (_10805 >> 2);\n    float4 _10813 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10816 = _10805 & 3;\n    float _10820;\n    if (_10816 == 0)\n    {\n        _10820 = _10813.x;\n    }\n    else\n    {\n        float _10828;\n        if (_10816 == 1)\n        {\n            _10828 = _10813.y;\n        }\n        else\n        {\n            float _10836;\n            if (_10816 == 2)\n            {\n                _10836 = _10813.z;\n            }\n            else\n            {\n                _10836 = _10813.w;\n            }\n            _10828 = _10836;\n        }\n        _10820 = _10828;\n    }\n    float _10850 = fast::max(_10820 - 1.0, 0.0);\n    float _10854 = floor(_10850 * 0.000244140625);\n    float _10859 = _10850 - (_10854 * 4096.0);\n    float _10863 = floor(_10859 * 0.015625);\n    float2 _10879 = fast::max(floor(info.yz * exp2(-_10854)), float2(1.0));\n    return float4((((float2(_10859 - (_10863 * 64.0), _10863) * 136.0) + float2(4.0)) + fast::clamp((_10775 * _10879) - (fast::min(floor(_10789 * exp2(float(level0) - _10854)), ceil(_10879 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10879 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _10932 = dx * info.yz;\n    float2 _10937 = dy * info.yz;\n    float _10941 = dot(_10932, _10932);\n    float _10945 = dot(_10937, _10937);\n    float _10966 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10975 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10941, _10945), fast::max(_10941, _10945) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10966);\n    float _10978 = floor(_10975);\n    weight = _10975 - _10978;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10978);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10978 + 1.0, _10966));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _11005 = dx * tap.zw;\n    float2 _11010 = dy * tap.zw;\n    float _11018 = fast::max(length(_11005), length(_11010)) * side;\n    float _11022;\n    if (_11018 > 4.0)\n    {\n        _11022 = 4.0 / _11018;\n    }\n    else\n    {\n        _11022 = 1.0;\n    }\n    return float4(_11005 * _11022, _11010 * _11022);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _11064 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _11070 = fast::min(_11064, float2(128.0) - _11064);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_11070.x, _11070.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _11136 = fa_linear_to_srgb(param);\n        c = _11136;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _11144 = fa_srgb_to_linear(param_1);\n            c = _11144;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _1089;\n    if (bool(i.front_facing))\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    float3 _1112 = fast::normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    float3 _1135 = fast::normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    float3 _1138;\n    if (bool(i.front_facing))\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _11281 = dfdx(i.uv);\n    float2 _11285 = dfdy(i.uv);\n    float4 base_t;\n    if (_1277.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1277.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11281;\n        float2 param_3 = _11285;\n        float param_4 = _1277.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _11281;\n        float2 param_9 = _11285;\n        float4 param_10 = param_5;\n        float param_11 = _1277.fa_vt[0].w;\n        float4 _11325 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11281;\n        float2 param_13 = _11285;\n        float4 param_14 = param_6;\n        float param_15 = _1277.fa_vt[0].w;\n        float4 _11336 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_11325.xy, _11325.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_11336.xy, _11336.zw)), float4(param_7));\n        if (_1277.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1277.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_19 = _1277.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11395 = fa_tex_fix(param_21, param_22);\n    float4 _17505 = base_t;\n    _17505.x = _11395.x;\n    _17505.y = _11395.y;\n    _17505.z = _11395.z;\n    base_t = _17505;\n    float4 _11409 = (_17505 * _1277.fa_base_color) * i.vertex_color;\n    float3 _17136 = i.world_normal;\n    float2 _17159 = float2(0.0);\n    if (_1277.fa_maps.z > 0.5)\n    {\n        float2 _11429 = dfdx(i.uv);\n        float2 _11433 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1277.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1277.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11429;\n            float2 param_26 = _11433;\n            float param_27 = _1277.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _11429;\n            float2 param_32 = _11433;\n            float4 param_33 = param_28;\n            float param_34 = _1277.fa_vt[1].w;\n            float4 _11472 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11429;\n            float2 param_36 = _11433;\n            float4 param_37 = param_29;\n            float param_38 = _1277.fa_vt[1].w;\n            float4 _11483 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11472.xy, _11472.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11483.xy, _11483.zw)), float4(param_30));\n            if (_1277.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1277.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n        }\n        float param_42 = _1277.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11542 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11542 * 2.0) - float3(1.0);\n        bool _11549 = _1277.fa_layers_f.w > 0.5;\n        bool _11556;\n        if (_11549)\n        {\n            _11556 = _1277.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11556 = _11549;\n        }\n        if (_11556)\n        {\n            _17159 = m.xy;\n        }\n        else\n        {\n            float3 _11565 = m;\n            float2 _11567 = _11565.xy * _1277.fa_maps.x;\n            float3 _17514 = _11565;\n            _17514.x = _11567.x;\n            _17514.y = _11567.y;\n            m = _17514;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17514;\n            _17136 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11581 = dfdx(i.uv);\n    float2 _11585 = dfdy(i.uv);\n    float4 mrt;\n    if (_1277.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1277.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11581;\n        float2 param_51 = _11585;\n        float param_52 = _1277.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _11581;\n        float2 param_57 = _11585;\n        float4 param_58 = param_53;\n        float param_59 = _1277.fa_vt[2].w;\n        float4 _11624 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11581;\n        float2 param_61 = _11585;\n        float4 param_62 = param_54;\n        float param_63 = _1277.fa_vt[2].w;\n        float4 _11635 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11624.xy, _11624.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11635.xy, _11635.zw)), float4(param_55));\n        if (_1277.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1277.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_67 = _1277.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11693 = fa_tex_fix(param_69, param_70);\n    float4 _17518 = mrt;\n    _17518.x = _11693.x;\n    _17518.y = _11693.y;\n    _17518.z = _11693.z;\n    mrt = _17518;\n    float2 _11717 = dfdx(i.uv);\n    float2 _11721 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1277.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1277.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11717;\n        float2 param_74 = _11721;\n        float param_75 = _1277.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _11717;\n        float2 param_80 = _11721;\n        float4 param_81 = param_76;\n        float param_82 = _1277.fa_vt[3].w;\n        float4 _11760 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11717;\n        float2 param_84 = _11721;\n        float4 param_85 = param_77;\n        float param_86 = _1277.fa_vt[3].w;\n        float4 _11771 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11760.xy, _11760.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11771.xy, _11771.zw)), float4(param_78));\n        if (_1277.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1277.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_90 = _1277.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11830 = fa_tex_fix(param_92, param_93);\n    float2 _11842 = dfdx(i.uv);\n    float2 _11846 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1277.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1277.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11842;\n        float2 param_97 = _11846;\n        float param_98 = _1277.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _11842;\n        float2 param_103 = _11846;\n        float4 param_104 = param_99;\n        float param_105 = _1277.fa_vt[4].w;\n        float4 _11885 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11842;\n        float2 param_107 = _11846;\n        float4 param_108 = param_100;\n        float param_109 = _1277.fa_vt[4].w;\n        float4 _11896 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11885.xy, _11885.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11896.xy, _11896.zw)), float4(param_101));\n        if (_1277.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1277.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1277.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11966 = fa_tex_fix(param_115, param_116);\n    float _17141 = _1277.fa_layers_a.x;\n    float _17142 = _1277.fa_layers_a.y;\n    float _17145 = _1277.fa_layers_a.z;\n    float _17144 = _1277.fa_layers_b.w;\n    float _17147 = _1277.fa_layers_c.x;\n    if (_1277.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1277.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _17141 *= _11830.y;\n            _17142 *= _11830.z;\n            _17144 *= occ_t.w;\n        }\n        if (_1277.fa_layers_c.z > 1.5)\n        {\n            _17145 *= mrt.x;\n            _17147 *= mrt.w;\n        }\n    }\n    return Surface{ _11409.xyz, _11409.w, _17136, fast::clamp(_1277.fa_pbr.x * _11693.z, 0.0, 1.0), fast::clamp(_1277.fa_pbr.y * _11693.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1277.fa_maps.y * (_11830.x - 1.0)), _1277.fa_emissive.xyz + (_1277.fa_model_emissive.xyz * _11966), _17141, _17142, _1277.fa_layers_b.xyz, _17144, _17145, _1277.fa_layers_a.w, _17147, _1277.fa_layers_c.y, _1277.fa_layers_d.xyz, _1277.fa_tr_a.x, _1277.fa_tr_a.y, _1277.fa_tr_b.xyz, _1277.fa_tr_a.z, _1277.fa_layers_e.x, _1277.fa_layers_e.y, _1277.fa_layers_e.z, _1277.fa_layers_f.xyz, _1277.fa_layers_e.w, _17159 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, constant fa_material& _10704)\n{\n    s.emission += (_10704.glow.xyz * _10704.glow.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14859 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _14864;\n    if ((level0 & 1) == 0)\n    {\n        _14864 = _14859.xy;\n    }\n    else\n    {\n        _14864 = _14859.zw;\n    }\n    float2 _14882 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14896 = fast::min(floor((uv * _14882) * float2(0.0078125)), ceil(_14882 * float2(0.0078125)) - float2(1.0));\n    int _14912 = (int(_14864.x) + (int(_14896.y) * int(_14864.y))) + int(_14896.x);\n    int param_1 = (base_levels + 8) + (_14912 >> 2);\n    float4 _14920 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _14923 = _14912 & 3;\n    float _14927;\n    if (_14923 == 0)\n    {\n        _14927 = _14920.x;\n    }\n    else\n    {\n        float _14935;\n        if (_14923 == 1)\n        {\n            _14935 = _14920.y;\n        }\n        else\n        {\n            float _14943;\n            if (_14923 == 2)\n            {\n                _14943 = _14920.z;\n            }\n            else\n            {\n                _14943 = _14920.w;\n            }\n            _14935 = _14943;\n        }\n        _14927 = _14935;\n    }\n    float _14957 = fast::max(_14927 - 1.0, 0.0);\n    float _14961 = floor(_14957 * 0.000244140625);\n    float _14966 = _14957 - (_14961 * 4096.0);\n    float _14970 = floor(_14966 * 0.015625);\n    float2 _14986 = fast::max(floor(g0.yz * exp2(-_14961)), float2(1.0));\n    return float4(((float2(_14966 - (_14970 * 64.0), _14970) * 136.0) + float2(4.0)) + fast::clamp((uv * _14986) - (fast::min(floor(_14896 * exp2(float(level0) - _14961)), ceil(_14986 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14986);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _15033 = int(_1277.fa_retro_b.w + 0.5);\n    int param = _15033 - 1;\n    float4 _15038 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _15033;\n    float4 _15043 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _15033 + 1;\n    float4 _15048 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _15033 + 2;\n    float4 _15053 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _15033 + 3;\n    float4 _15058 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _15033 + 4;\n    float4 _15063 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _15069 = float4(world, 1.0);\n    float _15076 = dot(_15043, _15069);\n    float3 _15083 = dfdx(world);\n    float3 _15086 = dfdy(world);\n    float2 _15091 = _15058.xy;\n    float2 _15094 = (float3(dot(_15038, _15069), _15076, dot(_15048, _15069)).xz * _15091) + float2(0.5);\n    bool _15098 = any(_15094 < float2(0.0));\n    bool _15105;\n    if (!_15098)\n    {\n        _15105 = any(_15094 > float2(1.0));\n    }\n    else\n    {\n        _15105 = _15098;\n    }\n    if (_15105)\n    {\n        return;\n    }\n    float3 _15111 = _15038.xyz;\n    float3 _15115 = _15048.xyz;\n    float2 _15123 = _15053.yz;\n    float2 _15124 = (float2(dot(_15111, _15083), dot(_15115, _15083)) * _15091) * _15123;\n    float2 _15140 = (float2(dot(_15111, _15086), dot(_15115, _15086)) * _15091) * _15123;\n    float _15144 = dot(_15124, _15124);\n    float _15148 = dot(_15140, _15140);\n    float4 param_6 = _15053;\n    int param_7 = int(_15053.x + 0.5);\n    float2 param_8 = _15094;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_15144, _15148), fast::max(_15144, _15148) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15058.z - 1.0));\n    float4 _15181 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _15186 = _15181.xy - float2(0.5);\n    float2 _15189 = floor(_15186);\n    int2 _15190 = int2(_15189);\n    float2 _15201 = _15186 - _15189;\n    float4 _15208 = fa_emissive_tex.read(uint2(_15190), 0);\n    float4 _15216 = fa_emissive_tex.read(uint2((_15190 + int2(1, 0))), 0);\n    float4 _15224 = fa_emissive_tex.read(uint2((_15190 + int2(0, 1))), 0);\n    float4 _15232 = fa_emissive_tex.read(uint2((_15190 + int2(1))), 0);\n    int2 _15239 = _15190 + int2(int(_15053.w + 0.5), 0);\n    float4 _15241 = fa_emissive_tex.read(uint2(_15239), 0);\n    float4 _15251 = fa_emissive_tex.read(uint2((_15239 + int2(1, 0))), 0);\n    float4 _15261 = fa_emissive_tex.read(uint2((_15239 + int2(0, 1))), 0);\n    float4 _15271 = fa_emissive_tex.read(uint2((_15239 + int2(1))), 0);\n    float _15282 = ((_15208.w * 65280.0) + (_15241.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15291 = ((_15216.w * 65280.0) + (_15251.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15300 = ((_15224.w * 65280.0) + (_15261.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15309 = ((_15232.w * 65280.0) + (_15271.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15316 = _15201.x;\n    float _15324 = _15201.y;\n    float _15327 = _15063.y;\n    float _15342 = 1.0 - smoothstep(0.0, _1277.fa_leaf_b.w, (_15076 - (_15063.x + (mix(mix(_15282, _15291, _15316), mix(_15300, _15309, _15316), _15324) * _15327))) * _15063.z);\n    if (_15342 <= 0.0)\n    {\n        return;\n    }\n    float4 _15353 = float4(_15316);\n    float4 _15363 = float4(_15324);\n    float4 _15364 = mix(mix(_15208, _15216, _15353), mix(_15224, _15232, _15353), _15363);\n    float4 _15381 = mix(mix(_15241, _15251, _15353), mix(_15261, _15271, _15353), _15363);\n    float2 _15391 = float2(1.0) / fast::max(_15091 * _15181.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15429 = (_15381.xy * 2.0) - float2(1.0);\n    float3 _15449 = (fast::normalize(float3(-((mix(_15291 - _15282, _15309 - _15300, _15324) * _15327) / _15391.x), 1.0, -((mix(_15300 - _15282, _15309 - _15291, _15316) * _15327) / _15391.y))) * sqrt(fast::max(1.0 - dot(_15429, _15429), 0.0))) + float3(_15429.x, 0.0, _15429.y);\n    float3 _15474;\n    if (_15058.w > 0.5)\n    {\n        float3 param_10 = _15364.xyz;\n        float param_11 = 1.0;\n        float3 _15481 = fa_tex_fix(param_10, param_11);\n        _15474 = _15481;\n    }\n    else\n    {\n        _15474 = _15364.xyz;\n    }\n    float3 _15487 = float3(_15342);\n    s.albedo = mix(s.albedo, _15474, _15487);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_15111 * _15449.x) + (_15043.xyz * _15449.y)) + (_15115 * _15449.z)), _15487));\n    s.roughness = mix(s.roughness, _15381.z, _15342);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2581 = rect.zw - rect.xy;\n    float2 _2585 = _2581 * atlas;\n    float2 _2589 = ddx * _2585;\n    float2 _2593 = ddy * _2585;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2581)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2626 = _1277.fa_counts.y < 0.5;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = _1277.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    float3 _2639 = dfdx(world_pos);\n    float3 _2642 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2646 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(_1277.fa_counts.y + 0.5);\n    int param_1 = _2660;\n    float4 _2664 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    float4 _2676 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2677 = _2676.x;\n    int _2683 = int(_1277.fa_counts.w + 0.5) - 1;\n    int _2687 = int(_2646.z);\n    float3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        float4 _2722 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2722.w + 0.5) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        float4 _2737 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2717 + 1;\n        float4 _2742 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2717 + 2;\n        float4 _2747 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        float3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        float3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = fast::clamp(dot(geo_normal, fast::normalize(_2764)) * _2722.z, 0.0, 1.0);\n        if (_2805 <= 0.0)\n        {\n            continue;\n        }\n        float _2825 = (fast::clamp((0.5 - abs(_2769)) * 10.0, 0.0, 1.0) * _2805) * _2722.x;\n        float2 _2833 = float2(_2755 + 0.5, 0.5 - _2762);\n        float2 _2843 = float2(dot(_2750, _2639), dot(_2757, _2639));\n        float2 _2853 = float2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        float4 _2858 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2717 + 3;\n        float4 _2863 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2717 + 4;\n        float4 _2868 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            float4 param_11 = _2863;\n            float2 param_12 = _2833;\n            float2 param_13 = _2667;\n            float2 param_14 = _2843;\n            float2 param_15 = _2853;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2677 > 0.5) && (_2677 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2904 = fa_dc_to_linear(param_16);\n                float4 _17255 = tx;\n                _17255.x = _2904.x;\n                _17255.y = _2904.y;\n                _17255.z = _2904.z;\n                tx = _17255;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2825 * tex_a) * _2858.w, 0.0, 1.0)));\n        if (_2868.z > _2868.x)\n        {\n            float4 param_17 = _2868;\n            float2 param_18 = _2833;\n            float2 param_19 = _2667;\n            float2 param_20 = _2843;\n            float2 param_21 = _2853;\n            float4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2677 > 1.5)\n            {\n                float3 param_22 = _2948.xyz;\n                float3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            float3 _2967 = (_2952 * 2.0) - float3(1.0);\n            float2 _2972 = _2967.xy * _2722.y;\n            float3 _2994 = (fast::normalize(_2750) * _2972.x) + (fast::normalize(_2757) * _2972.y);\n            float3 _2997 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2997, fast::normalize((_2997 * fast::max(_2967.z, 0.0500000007450580596923828125)) + (_2994 - (_2997 * dot(_2997, _2994)))), float3(fast::clamp(_2825 * (_2878 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _12295 = ix < org.x;\n    bool _12304;\n    if (!_12295)\n    {\n        _12304 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12304 = _12295;\n    }\n    bool _12312;\n    if (!_12304)\n    {\n        _12312 = iz < org.y;\n    }\n    else\n    {\n        _12312 = _12304;\n    }\n    bool _12321;\n    if (!_12312)\n    {\n        _12321 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12321 = _12312;\n    }\n    if (_12321)\n    {\n        return 0.0;\n    }\n    int _12331 = ((ix & 31) * 32) + (iz & 31);\n    int _12336 = base + (_12331 >> 2);\n    float4 _12347 = fa_light_tex.read(uint2(int2(_12336 & 1023, _12336 >> 10)), 0);\n    int _12350 = _12331 & 3;\n    float _12354;\n    if (_12350 == 0)\n    {\n        _12354 = _12347.x;\n    }\n    else\n    {\n        float _12362;\n        if (_12350 == 1)\n        {\n            _12362 = _12347.y;\n        }\n        else\n        {\n            float _12370;\n            if (_12350 == 2)\n            {\n                _12370 = _12347.z;\n            }\n            else\n            {\n                _12370 = _12347.w;\n            }\n            _12362 = _12370;\n        }\n        _12354 = _12362;\n    }\n    return float(y < (_12354 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1277.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12400 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12405 = _12400.xz - float2(0.5);\n    float2 _12408 = floor(_12405);\n    float2 _12412 = _12405 - _12408;\n    int _12416 = int(_12408.x);\n    int _12420 = int(_12408.y);\n    int _12424 = int(_1277.fa_weather3.x);\n    int2 _12432 = int2(int(_1277.fa_weather3.y), int(_1277.fa_weather3.z));\n    int param = _12416;\n    int param_1 = _12420;\n    float _12440 = _12400.y;\n    float param_2 = _12440;\n    int param_3 = _12424;\n    int2 param_4 = _12432;\n    int _12448 = _12416 + 1;\n    int param_5 = _12448;\n    int param_6 = _12420;\n    float param_7 = _12440;\n    int param_8 = _12424;\n    int2 param_9 = _12432;\n    int _12462 = _12420 + 1;\n    int param_10 = _12416;\n    int param_11 = _12462;\n    float param_12 = _12440;\n    int param_13 = _12424;\n    int2 param_14 = _12432;\n    int param_15 = _12448;\n    int param_16 = _12462;\n    float param_17 = _12440;\n    int param_18 = _12424;\n    int2 param_19 = _12432;\n    float _12492 = _12412.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _12492), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _12492), _12412.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1277)\n{\n    return _1277.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _12082 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _12092 = _12082 + float3(dot(_12082, _12082.yzx + float3(33.3300018310546875)));\n    return fract((_12092.x + _12092.y) * _12092.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _12106 = floor(p);\n    float2 _12109 = fract(p);\n    float2 _12117 = (_12109 * _12109) * (float2(3.0) - (_12109 * 2.0));\n    float2 _12122 = mod(_12106, float2(period));\n    float2 _12129 = mod(_12106 + float2(1.0), float2(period));\n    float2 param = _12122;\n    float2 param_1 = float2(_12129.x, _12122.y);\n    float _12141 = _12117.x;\n    float2 param_2 = float2(_12122.x, _12129.y);\n    float2 param_3 = _12129;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12141), mix(fa_hash21(param_2), fa_hash21(param_3), _12141), _12117.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1277)\n{\n    float _12184 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12184 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _12192 = xz * 3.0;\n    float2 _12198 = mod(floor(_12192), float2(3840.0));\n    float2 param = _12198 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _12216 = fract(_12192) - float2(0.5);\n    float2 param_1 = _12198 + float2(3.0);\n    float2 param_2 = _12198 + float2(29.0);\n    float2 _12234 = _12216 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _12198 + float2(17.0);\n    float _12246 = fract((_1277.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _12249 = length(_12234);\n    float _12254 = _12249 - (_12246 * 0.3499999940395355224609375);\n    return (_12234 / float2(fast::max(_12249, 9.9999997473787516355514526367188e-05))) * ((sin(_12254 * 70.0) * (((1.0 - _12246) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12254)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_12216.x), abs(_12216.y))))) * _12184);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _12508 = fast::clamp(_1277.fa_weather.x, 0.0, 1.0);\n    float wet = _12508;\n    float _12512 = fast::clamp(_1277.fa_weather.y, 0.0, 1.0);\n    float snow = _12512;\n    float _12516 = fast::clamp(_1277.fa_weather.w, 0.0, 1.0);\n    float pud = _12516;\n    if (((_12508 <= 0.0) && (_12512 <= 0.0)) && (_12516 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12534 = 1.0 - fa_shelter(param, fa_shadow_smp, _1277, fa_light_tex, fa_world_pos);\n    float _12536 = wet;\n    float _12537 = _12536 * _12534;\n    wet = _12537;\n    float _12539 = snow;\n    float _12540 = _12539 * _12534;\n    snow = _12540;\n    float _12542 = pud;\n    float _12543 = _12542 * _12534;\n    pud = _12543;\n    if (((_12537 <= 0.0) && (_12540 <= 0.0)) && (_12543 <= 0.0))\n    {\n        return;\n    }\n    float3 _12558 = s.normal;\n    float _12562 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12558).y);\n    float _12565 = s.metallic;\n    float _12567 = 1.0 - fast::clamp(_12565, 0.0, 1.0);\n    float _12571 = 1.0 - _12562;\n    float _12572 = wet * _12571;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12572) * _12567));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12572);\n    float _12595 = (0.300000011920928955078125 * _12572) * _12567;\n    if (_12595 > s.clearcoat)\n    {\n        s.clearcoat = _12595;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12608;\n    if (pud > 0.0)\n    {\n        _12608 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12608 = 0.0;\n    }\n    if (_12608 > 0.0)\n    {\n        float2 _12626 = fa_world_pos.xz + fa_weather_origin(_1277);\n        float2 param_1 = _12626 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12626 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12658 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12608) * _12571;\n        if (_12658 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12658));\n            float _12673 = fast::clamp(_1277.fa_weather2.x, 0.0, 1.0);\n            if (_12673 > 0.0)\n            {\n                float2 param_5 = _12626;\n                float param_6 = _12673;\n                float param_7 = fa_footprint;\n                float2 _12685 = fa_ripples(param_5, param_6, param_7, _1277);\n                n += (float3(_12685.x, 0.0, _12685.y) * _12658);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12658));\n            s.metallic *= (1.0 - _12658);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12658);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12658);\n            s.clearcoat = fast::max(s.clearcoat, _12658);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1277.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12562 * 0.949999988079071044921875));\n    s.metallic *= _12571;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12562);\n    s.clearcoat *= _12571;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _13387 = float(3 << rootLevel);\n    float span = _13387;\n    float3 _13393 = floor(rel / float3(_13387));\n    bool _13396 = any(_13393 < float3(0.0));\n    bool _13404;\n    if (!_13396)\n    {\n        _13404 = any(_13393 >= dims);\n    }\n    else\n    {\n        _13404 = _13396;\n    }\n    if (_13404)\n    {\n        return 0;\n    }\n    int _13424 = int((_13393.x + (dims.x * (_13393.y + (dims.y * _13393.z)))) + 0.5);\n    int param = base + (_13424 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_13424 & 3]);\n    float3 org = _13393 * span;\n    int _13442 = rootLevel + 2;\n    for (int k = 0; (k < _13442) && (code > 0); k++)\n    {\n        float _13455 = span;\n        float _13456 = _13455 * 0.5;\n        span = _13456;\n        float3 _13458 = org;\n        float3 _13463 = step(_13458 + float3(_13456), rel);\n        org = _13458 + (_13463 * _13456);\n        int _13481 = int(((_13463.x + (2.0 * _13463.y)) + (4.0 * _13463.z)) + 0.5);\n        int param_1 = (base + code) + (_13481 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_13481 & 3]);\n    }\n    int _13498;\n    if (code < 0)\n    {\n        _13498 = -code;\n    }\n    else\n    {\n        _13498 = 0;\n    }\n    return _13498;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6590 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    float2 e = float2(_6593, _6595);\n    if (_6590.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6595)) * ((_6593 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6593)) * ((_6595 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13513 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13521 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13529 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _13533 = fast::max(_13513.w, 9.9999997473787516355514526367188e-05);\n    float3 _13541 = (fa_world_pos - _13513.xyz) / float3(_13533);\n    int _13548 = region + int(_13529.x + 0.5);\n    int param_3 = _13548;\n    float3 param_4 = _13541;\n    float3 param_5 = _13521.xyz;\n    int param_6 = int(_13521.w + 0.5);\n    int _13562 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_13562 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13576 = _13541 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13580 = _13548 + _13562;\n    int param_7 = _13580;\n    float4 _13582 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _13586 = _13582.x < 0.0;\n    int _13589;\n    if (_13586)\n    {\n        _13589 = min(int(_13582.y + 0.5), 8);\n    }\n    else\n    {\n        _13589 = 1;\n    }\n    float _13603 = 0.3257350027561187744140625 * n.y;\n    float _13607 = 0.3257350027561187744140625 * n.z;\n    float _13611 = 0.3257350027561187744140625 * n.x;\n    float _13618 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13625 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13634 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13641 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13654 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13664 = 8 + int(_13529.w);\n    int _13676;\n    float _13832;\n    float _13845;\n    float _13859;\n    for (int i = 0; i < _13589; i++)\n    {\n        if (_13586)\n        {\n            int param_8 = (_13580 + 1) + (i / 4);\n            _13676 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _13676 = _13562;\n        }\n        float4 brick = _13582;\n        if (_13586)\n        {\n            int param_9 = _13548 + _13676;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _13709 = int(brick.x + 0.5);\n        int _13712 = _13709 & 15;\n        float _13716 = float(1 << _13712);\n        bool _13719 = !_13586;\n        bool _13725;\n        if (_13719)\n        {\n            _13725 = (_13709 & 16) != 0;\n        }\n        else\n        {\n            _13725 = _13719;\n        }\n        bool _13729 = (_13709 & 32) != 0;\n        float3 spot = _13541;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13586)\n        {\n            float3 _13738 = spot;\n            float3 _13747 = fast::clamp(_13738, brick.yzw, brick.yzw + float3(3.0 * _13716));\n            float _13754 = 1.0 - (length(_13738 - _13747) / _13716);\n            within = _13754;\n            spot = _13747;\n            if (!(_13754 > 0.0))\n            {\n                continue;\n            }\n            float _13764 = 1.0 - within;\n            pull = within / fast::max(_13764 * _13764, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13533 * _13716;\n            info.x = float(_13712);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13791 = (spot - brick.yzw) / float3(_13716);\n        float3 _13794 = floor(_13791);\n        float3 _13795 = fast::clamp(_13794, float3(0.0), float3(2.0));\n        float3 _13800 = fast::clamp(_13791 - _13795, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13664; k++)\n        {\n            float _13818 = float(k & 1);\n            float _13822 = float((k >> 1) & 1);\n            float _13826 = float((k >> 2) & 1);\n            if (_13818 > 0.5)\n            {\n                _13832 = _13800.x;\n            }\n            else\n            {\n                _13832 = 1.0 - _13800.x;\n            }\n            if (_13822 > 0.5)\n            {\n                _13845 = _13800.y;\n            }\n            else\n            {\n                _13845 = 1.0 - _13800.y;\n            }\n            if (_13826 > 0.5)\n            {\n                _13859 = _13800.z;\n            }\n            else\n            {\n                _13859 = 1.0 - _13800.z;\n            }\n            float w = (_13832 * _13845) * _13859;\n            float3 _13873 = _13795 + float3(_13818, _13822, _13826);\n            int _13886 = int(((_13873.x + (4.0 * _13873.y)) + (16.0 * _13873.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13548 + _13676) + 1) + (_13886 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _13906 = int(blocks[_13886 & 3]);\n            if (_13906 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13906 < 0))\n            {\n                continue;\n            }\n            float2 _13933 = float2(float(_13906 % 102) * 10.0, 1024.0 + (float(_13906 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13729)\n            {\n                float2 param_11 = _13933 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13956 = ((_13576 - (brick.yzw + (_13873 * _13716))) * _13533) - moved;\n            float _13959 = length(_13956);\n            if (_13959 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13968 = _13956 / float3(_13959);\n                float _13975 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13968, n)) * 0.5);\n                w *= (_13975 * _13975);\n                if (!_13725)\n                {\n                    float3 param_12 = _13968;\n                    float2 param_13 = (_13933 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13996 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _14003 = fast::min(_13959 / _13529.y, 1.0);\n                    float _14006 = _13996.x;\n                    if (_14003 > _14006)\n                    {\n                        float _14019 = fast::max(_13996.y - (_14006 * _14006), 0.0);\n                        float _14024 = _14003 - _14006;\n                        float _14033 = _14019 / fast::max(_14019 + (_14024 * _14024), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14033 * _14033) * _14033);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13933 + float2(0.5, 10.5);\n            float4 _14053 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13933 + float2(1.5, 10.5);\n            float4 _14058 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13933 + float2(2.5, 10.5);\n            float4 _14063 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13933 + float2(3.5, 10.5);\n            float4 _14068 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13933 + float2(4.5, 10.5);\n            float4 _14073 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13933 + float2(5.5, 10.5);\n            float4 _14078 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13933 + float2(6.5, 10.5);\n            here += ((((((((((_14053.xyz * 0.2820948064327239990234375) + (float3(_14053.w, _14058.xy) * _13603)) + (float3(_14058.zw, _14063.x) * _13607)) + (_14063.yzw * _13611)) + (_14068.xyz * _13618)) + (float3(_14068.w, _14073.xy) * _13625)) + (float3(_14073.zw, _14078.x) * _13634)) + (_14078.yzw * _13641)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13654)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14169 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14169 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14169 / total));\n        weights += _14169;\n        if (_13719 || (_14169 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13794, float3(1.0)), 2.0);\n        }\n        if (_13586 && (_14169 > strongest))\n        {\n            strongest = _14169;\n            spacing = _13533 * _13716;\n            info.x = float(_13712);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13529.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _14243 = !moving;\n    bool _14250;\n    if (_14243)\n    {\n        _14250 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14250 = _14243;\n    }\n    if (_14250)\n    {\n        return;\n    }\n    float4 _14255 = slot;\n    float _14257 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14255;\n    spacing = _14257;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _14266 = left * layer.w;\n    bool _14269 = !(left > 0.001000000047497451305389404296875);\n    bool _14276;\n    if (!_14269)\n    {\n        _14276 = !(_14266 > 0.0);\n    }\n    else\n    {\n        _14276 = _14269;\n    }\n    if (_14276)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14266);\n    left -= _14266;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _14294 = int(_1277.fa_pv.x + 0.5);\n    int _14299 = int(_1277.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14299) && (i < 8); i++)\n    {\n        int param = _14294;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14341 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _14341;\n        if (!(_14341.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14299 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _7410 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7418 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return mix(mix(_7484[_7488], _7484[_7488 + 1], _7434), mix(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _17045 = false;\n    float _17046 = 1.0;\n    float _17047 = 1.0;\n    float _17048 = 1.0;\n    float _17049 = 0.0;\n    float _17050 = 0.0;\n    float _17051 = 0.0;\n    float _17052 = 0.0;\n    float _17054 = 1.0;\n    bool _17055 = false;\n    float3 _17056 = float3(0.0);\n    float _17057 = 1.0;\n    float _17058 = 1.0;\n    float _17059 = 1.0;\n    float _17060 = 0.0;\n    float _17061 = 0.0;\n    float3 _17062 = float3(1.0, 0.0, 0.0);\n    float3 _17063 = float3(0.0, 0.0, 1.0);\n    float _17064 = 1.0;\n    float _17065 = 1.0;\n    bool _17066 = false;\n    float _17067 = 0.0;\n    float3 _17068 = float3(1.0, 0.0, 0.0);\n    float _17069 = 0.0;\n    float _17070 = 0.0;\n    float3 _17071 = float3(1.0);\n    float _17072 = 0.0;\n    float _7567 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7571 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7576 = (_7567 != 1.0) || (_7571 != 1.5);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0) / (_7571 + 1.0);\n        f0 = mix(fast::min(float3(_7592 * _7592) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7567, s.albedo, float3(metallic));\n        _17046 = mix(_7567, 1.0, metallic);\n        _17045 = true;\n    }\n    float _7619 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7619 > 0.0)\n    {\n        float _7627 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17049 = _7619;\n        _17050 = _7627;\n        float _7634 = _7627 * _7627;\n        _17051 = _7634;\n        _17052 = _7634 * _7634;\n        float _7646 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17054 = _7646;\n        _17047 = 1.0 - (_7619 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7646, 0.0, 1.0), 5.0))));\n        _17045 = true;\n    }\n    float3 _7665 = fast::max(s.sheen_color, float3(0.0));\n    float _7674 = fast::max(_7665.x, fast::max(_7665.y, _7665.z));\n    if (_7674 > 0.0)\n    {\n        float _7682 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17055 = true;\n        _17056 = _7665;\n        _17057 = _7682;\n        _17058 = _7682 * _7682;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17060 = _7699;\n        _17059 = 1.0 - fast::min(_7674 * _7699, 1.0);\n        _17045 = true;\n    }\n    _17048 = _17047 * _17059;\n    float _7718 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7718 != 0.0)\n    {\n        float3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7749 = t;\n        float3 _7750 = fast::normalize(_7749);\n        t = _7750;\n        float3 _7775 = fast::normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17062 = _7775;\n        _17063 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = mix(_7785, 1.0, _7718 * _7718);\n        bool _7793 = _7718 > 0.0;\n        _17064 = _7793 ? _7791 : _7785;\n        _17065 = _7793 ? _7785 : _7791;\n        _17061 = _7718;\n        _17045 = true;\n    }\n    float _7810 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7810 > 0.0)\n    {\n        float3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7840 = t_1;\n        float3 _7841 = fast::normalize(_7840);\n        t_1 = _7841;\n        float3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17068 = fast::normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17068 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17066 = true;\n        _17067 = _7810;\n        _17069 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _17070 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17071 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _17072 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7810;\n        _17045 = true;\n    }\n    return FaLayers{ short(_17045), _17046, _17047, _17048, _17049, _17050, _17051, _17052, i.world_normal, _17054, short(_17055), _17056, _17057, _17058, _17059, _17060, _17061, _17062, _17063, _17064, _17065, short(_17066), _17067, _17068, _17069, _17070, _17071, _17072 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1277.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6570 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6570;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1277)\n{\n    return 1.0 + (3.0 * fast::clamp(_1277.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _7222 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _7227 = _1277.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_7222 > 0.0005000000237487256526947021484375)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1277.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1277, fa_env_smp, fa_probe_atlas) * _7222;\n            }\n        }\n        else\n        {\n            amb = _1277.fa_ambient.xyz * _7222;\n        }\n    }\n    bool _7277 = _1277.fa_rpa_tile.w > 0.0;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1277.fa_rpa_tile.xy;\n            float param_4 = _1277.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpa_tile.w);\n        }\n    }\n    bool _7308 = _1277.fa_rpb_tile.w > 0.0;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1277.fa_rpb_tile.xy;\n            float param_7 = _1277.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpb_tile.w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12773 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _12778 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _12783 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _12788 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _12791 = _12788.z < 0.5;\n    bool _12799;\n    if (!_12791)\n    {\n        _12799 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12799 = _12791;\n    }\n    if (_12799)\n    {\n        return float3(0.0);\n    }\n    float _12806 = fast::max(_12773.w, 9.9999997473787516355514526367188e-05);\n    float3 _12809 = _12778.xyz;\n    float3 _12813 = _12773.xyz;\n    float3 _12817 = (fa_world_pos - _12813) / float3(_12806);\n    float3 _12826 = fast::min(_12817 + float3(0.5), (_12809 - float3(0.5)) - _12817);\n    float _12835 = fast::min(_12826.x, fast::min(_12826.y, _12826.z));\n    if (!(_12835 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12850 = _12809 - float3(1.0);\n    float3 _12851 = fast::clamp(_12817, float3(0.0), _12850);\n    float3 _12859 = fast::min(floor(_12851), fast::max(_12809 - float3(2.0), float3(0.0)));\n    float3 _12863 = _12851 - _12859;\n    float3 _12874 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12806));\n    int _12879 = int(_12783.y + 0.5);\n    float _12884 = 0.3257350027561187744140625 * n.y;\n    float _12888 = 0.3257350027561187744140625 * n.z;\n    float _12892 = 0.3257350027561187744140625 * n.x;\n    float _12899 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12906 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12915 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12922 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12935 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12942 = 8 + int(_12788.w);\n    float _12969;\n    float _12982;\n    float _12996;\n    for (int k = 0; k < _12942; k++)\n    {\n        float _12955 = float(k & 1);\n        float _12959 = float((k >> 1) & 1);\n        float _12963 = float((k >> 2) & 1);\n        if (_12955 > 0.5)\n        {\n            _12969 = _12863.x;\n        }\n        else\n        {\n            _12969 = 1.0 - _12863.x;\n        }\n        if (_12959 > 0.5)\n        {\n            _12982 = _12863.y;\n        }\n        else\n        {\n            _12982 = 1.0 - _12863.y;\n        }\n        if (_12963 > 0.5)\n        {\n            _12996 = _12863.z;\n        }\n        else\n        {\n            _12996 = 1.0 - _12863.z;\n        }\n        float _13006 = (_12969 * _12982) * _12996;\n        if (!(_13006 > 0.0))\n        {\n            continue;\n        }\n        float3 _13019 = fast::min(_12859 + float3(_12955, _12959, _12963), _12850);\n        int _13039 = int(((_12783.x + _13019.x) + (_12778.x * (_13019.y + (_12778.y * _13019.z)))) + 0.5);\n        float2 _13053 = float2(float(_13039 % _12879) * 10.0, 1024.0 + (float(_13039 / _12879) * 11.0));\n        float2 param_4 = _13053 + float2(9.5, 10.5);\n        float4 _13061 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _13064 = _13061.y < 0.5;\n        bool _13073;\n        if (!_13064)\n        {\n            _13073 = _13061.x > _12788.y;\n        }\n        else\n        {\n            _13073 = _13064;\n        }\n        if (_13073)\n        {\n            continue;\n        }\n        float3 _13085 = _12874 - (_12813 + (_13019 * _12806));\n        float _13088 = length(_13085);\n        float3 _13094 = _13085 / float3(fast::max(_13088, 9.9999997473787516355514526367188e-05));\n        float _13104 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_13094, n) + 1.0) * 0.5);\n        float w = _13006 * (_13104 * _13104);\n        float3 param_5 = _13094;\n        float2 param_6 = (_13053 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _13123 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _13130 = _13088 / fast::max(_12783.z, 9.9999997473787516355514526367188e-05);\n        float _13133 = _13123.x;\n        if (_13130 > _13133)\n        {\n            float _13146 = fast::max(_13123.y - (_13133 * _13133), 0.0);\n            float _13151 = _13130 - _13133;\n            float _13160 = _13146 / fast::max(_13146 + (_13151 * _13151), 9.9999999600419720025001879548654e-13);\n            w *= ((_13160 * _13160) * _13160);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _13053 + float2(0.5, 10.5);\n        float2 param_8 = _13053 + float2(1.5, 10.5);\n        float2 param_9 = _13053 + float2(2.5, 10.5);\n        float2 param_10 = _13053 + float2(3.5, 10.5);\n        float2 param_11 = _13053 + float2(4.5, 10.5);\n        float2 param_12 = _13053 + float2(5.5, 10.5);\n        float2 param_13 = _13053 + float2(6.5, 10.5);\n        float2 param_14 = _13053 + float2(7.5, 10.5);\n        float2 param_15 = _13053 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12884)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12888)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12892)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12899)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12906)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12915)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12922)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12935)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12835 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13284;\n    if (_1277.fa_gi.z > 0.5)\n    {\n        _13284 = _12788.x;\n    }\n    else\n    {\n        _13284 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12783.w * _13284);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _13304 = _1277.fa_stereo_px.x > 0.0;\n    bool _13312;\n    if (_13304)\n    {\n        _13312 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _13312 = _13304;\n    }\n    float4 _13313;\n    if (_13312)\n    {\n        _13313 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _13313 = _1277.fa_camera_pos;\n    }\n    float3 _13325 = fast::normalize(_13313.xyz - fa_world_pos);\n    int _13330 = int(_1277.fa_gi.x + 0.5);\n    int _13335 = int(_1277.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13335) && (k < 8); k++)\n    {\n        int param = _13330 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13325;\n        float3 _13360 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _13365 = param_3 * left;\n        acc += (_13360 * _13365);\n        left -= _13365;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14678 = 1.0 - fa_pv_cover;\n    float left = _14678;\n    if ((_1277.fa_gi.y > 0.5) && (_14678 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14693 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14693;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1277, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1277.fa_gi_px.x > 0.5)\n    {\n        float4 _14734 = float4(fa_world_pos, 1.0);\n        float2 _14753 = float2(dot(_1277.fa_ct_vpx, _14734), dot(_1277.fa_ct_vpy, _14734)) / float2(fast::max(dot(_1277.fa_ct_vpw, _14734), 9.9999997473787516355514526367188e-05));\n        float _14762;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _14762 = (_14753.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14762 = 0.5 - (_14753.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14753.x * 0.5) + 0.5, _14762) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1277.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1277.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1277.fa_cl_info.x) + int(_1277.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1277, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1277)\n{\n    return li * ((_1277.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _9396;\n    if (fa_lm.z > 0.5)\n    {\n        _9396 = 0.0;\n    }\n    else\n    {\n        _9396 = (1.0 - fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9412 = _1277.fa_gi_px.y > 0.5;\n    if ((_9396 >= 1.0) && (!_9412))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    float4 _9427 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5) & (int(_1277.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0;\n    }\n    bool _9447 = _9396 < 1.0;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277);\n    float3 _9715 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n    int param_2 = li;\n    float3 _9721;\n    if (fa_light_type(param_2, fa_shadow_smp, _1277, fa_light_tex) < 0.5)\n    {\n        _9721 = fast::normalize(_9715);\n    }\n    else\n    {\n        _9721 = fast::normalize(_9715 - world_pos);\n    }\n    float3 _9736;\n    if (dot(gn, _9721) < 0.0)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1390 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1403 = abs(_1390 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1409 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1409 * 4096.0), _1409);\n    float2 param_1 = fract(_1390);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1403.x, _1403.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1544 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1557 = (c - (ru * hx)) - p;\n        float3 _1563 = ru * (2.0 * hx);\n        float _1569 = fast::max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09);\n        float _1573 = dot(_1557, _1563);\n        float t = fast::clamp((-_1573) / _1569, 0.0, 1.0);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06 * _1569))\n            {\n                t = fast::clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0, 1.0);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    float3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    float3 _1656 = q - c;\n    float2 xy = float2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1479 = precise::atan2(_1468, _1464) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1479 - floor(_1479)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1709 = fa_light_base(param, _1277);\n    bool _1713 = _1277.fa_ambient.w > 4.5;\n    int param_1 = _1709;\n    float4 _1717 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1709 + 1;\n    float4 _1722 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1725 = _1722.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1735 = _1713 && (_1725 > 2.5);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5;\n    float3 l;\n    if (_1737)\n    {\n        l = fast::normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            float4 _1751 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5)\n            {\n                int param_4 = _1709 + 4;\n                float4 _1761 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1709 + 5;\n                float4 _1766 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1787 = _1753 < 1.5;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    float2 param_6 = _1751.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1753 > 1.5)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1751.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1834 = _1717.xyz;\n        float3 _1836 = _1834 - world_pos;\n        float3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = fast::max(_1839 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1709 + 4;\n            float4 _1862 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1709 + 5;\n            float4 _1867 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1709 + 6;\n            float4 _1872 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            float3 _1880 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1882 = _1873 > 1.5;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            float3 r = float3(0.0);\n            bool _1896 = _1277.fa_stereo_px.x > 0.0;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            float4 _1908;\n            if (_1907)\n            {\n                _1908 = _1277.fa_camera_pos_r;\n            }\n            else\n            {\n                _1908 = _1277.fa_camera_pos;\n            }\n            float3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-fast::normalize(_1921), fast::normalize(n));\n            }\n            float3 param_19 = _1834;\n            float3 param_20 = _1880;\n            float3 param_21 = _1862.xyz;\n            float3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / float3(fast::max(_1969, 9.9999997473787516355514526367188e-05));\n        float _1983 = reach / fast::max(_1717.w, 0.001000000047497451305389404296875);\n        float _1989 = fast::clamp(1.0 - (_1983 * _1983), 0.0, 1.0);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5;\n        if ((_1725 > 1.5) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            float4 _2010 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            float4 _2025 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5)\n            {\n                cos_inner = mix(_2020, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, fast::normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5))\n        {\n            int param_30 = _1709 + 6;\n            float4 _2050 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_2050.z > 0.5)\n            {\n                float3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                float3 _2072 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2076 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2085 = float3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                float3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2116 = float2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / float2(fast::max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05));\n                int _2120 = _2089 / 3;\n                float2 param_37 = _2050.xy + (float2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _2116.x), 0.5 - (0.5 * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1709 + 7;\n            float4 _2150 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_2150.z > 0.5)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                float2 param_43 = _2150.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                float4 _2197 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1709 + 7;\n                float4 _2202 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _2205 = _2197.z > 0.5;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    float4 _2219 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2223 = fast::normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    float4 _2228 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1709 + 5;\n                    float4 _2233 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_2205)\n                    {\n                        float3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5 / fast::max(dot(_2241, _2223) * (sqrt(fast::max(1.0 - (_2248 * _2248), 0.0)) / fast::max(_2248, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _2197.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2241, _2228.xyz) * _2264), 0.5 - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_2202.z > 0.5)\n                    {\n                        float2 param_55 = _2202.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2223;\n                        float3 param_58 = _2228.xyz;\n                        float3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17033 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17033 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5) && (_1725 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _17033, atten, 1.0, dist, _2333 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _3088)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = _3088.fa_shadow_split.z;\n            }\n            else\n            {\n                _3102 = _3088.fa_shadow_split.w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (int(_3088.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3544 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _3088);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _3088)\n{\n    float _3593 = 0.125 * exp2(float(level0));\n    float _3599 = exp2(float(got - level0));\n    float _3622 = _3593 * _3599;\n    return float4(_3088.fa_vsm_win[got].xy + (floor((page + floor(((_3088.fa_vsm_win[level0].xy - _3088.fa_vsm_win[got].xy) / float2(_3593)) + float2(0.5))) / float2(_3599)) * _3622), _3622, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    float _3641 = 0.125 * exp2(float(level0));\n    float2 _3650 = floor((at - _3088.fa_vsm_win[level0].xy) / float2(_3641));\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3690 = (int2(_3088.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3650)) & int2(63);\n    int param = level0;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _3088);\n    if (_3702 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3714 = (int(_3702 + 0.5) >> 14) & 15;\n    if (_3714 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3714;\n        float2 param_4 = _3650;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _3088).xyz, _3702);\n    }\n    return float4(_3088.fa_vsm_win[level0].xy + (_3650 * _3641), _3641, _3702);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    int _3751 = int(found.w + 0.5);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(_3088.fa_vsm_az.w + 0.5);\n    float _3769 = found.z * 0.0078125;\n    float _3774;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3774 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    float2 _3824 = float2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0;\n    uv = ((_3824 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3787)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_3824 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_3824 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _3858 = fast::max(_3088.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3863;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3863 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3787)) - _3088.fa_vsm_ax.w) * _3088.fa_vsm_ay.w, 0.0, 1.0) - ((_3863 * (1.0 + (0.5 * b.w))) / _3858), _3769, _3858, ((_3769 * fast::min(b.w, 3.0)) * 0.5) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _3088)\n{\n    float _3391 = fast::max(_3088.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3396 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3402 = sqrt(1.0 - (_3396 * _3396));\n    float _3410 = fast::min(_3402 / fast::max(_3396, 0.20000000298023223876953125), 4.0);\n    float _3415;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3415 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3415 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    float4 _3440 = _3088.fa_shadow_mat[ci] * float4(world + (n * (_3415 * _3402)), 1.0);\n    rect = _3088.fa_shadow_rect[ci];\n    uv = _3440.xy;\n    z = float4(0.0);\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3494 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3494 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    z = float4(_3440.z - ((_3494 * (1.0 + (0.5 * _3410))) / _3391), _3088.fa_shadow_info[ci].x, _3391, ((_3088.fa_shadow_info[ci].x * fast::min(_3410, 3.0)) * 0.5) / _3391);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _3139;\n    if (conv.x < 0.5)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float _3037;\n    if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n    {\n        _3037 = _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _3037 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_3037, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _3185 = fa_shadow_noise(_1277, gl_FragCoord) * 6.283185482025146484375;\n    float2 _3191 = float2(cos(_3185), sin(_3185));\n    float2 dir = _3191;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0)\n        {\n            _3200 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = fast::clamp((_3200 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5) * 0.0625) * _3222;\n            float2 param_3 = uv + (dir * (_3088.fa_shadow_bias.zw * _3240));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0)\n        {\n            _3292 = (-k) / fast::max(_3282, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3282, 0.0) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5) / float(_3326)) * radius;\n        float2 param_7 = uv + (dir * (_3088.fa_shadow_bias.zw * _3345));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (_1277.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4846 = int(_3088.fa_shadow_cfg.x + 0.5);\n    if (_4846 < 1)\n    {\n        return 1.0;\n    }\n    bool _4855 = _3088.fa_shadow_lcfg.y > 0.5;\n    float _4865 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param, _3088);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0;\n    }\n    int _4890 = int(_3088.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(_3088.fa_vsm_sel.w + 0.5);\n        float _4922 = log2(fast::max(((_3088.fa_vsm_sel.x * _4865) + _3088.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3088.fa_vsm_sel.z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((_3088.fa_shadow_cfg.y > 0.0) && (_4922 > 0.0)) && (_4927 < _4907))\n        {\n            t = fast::clamp((fract(_4922) - (1.0 - _3088.fa_shadow_cfg.y)) / _3088.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4855)\n    {\n        pa = float4(dot(world, _3088.fa_vsm_ax.xyz), dot(world, _3088.fa_vsm_ay.xyz), dot(n, _3088.fa_vsm_ax.xyz), dot(n, _3088.fa_vsm_ay.xyz));\n        float _5039 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _5045 = sqrt(1.0 - (_5039 * _5039));\n        pb = float4(dot(world, _3088.fa_vsm_az.xyz), dot(n, _3088.fa_vsm_az.xyz), _5045, fast::min(_5045 / fast::max(_5039, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5092 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _3088);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0;\n            has = _5095;\n            none = (_5094 > (-1.5)) && (!_5095);\n            if (_5095)\n            {\n                float4 param_3 = _5092;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _3088);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _3088);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5138 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4890;\n            float param_25 = _3088.fa_shadow_cfg.w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_3088.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27, _3088);\n                }\n                else\n                {\n                    _5237 = _3088.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5256 = _3088.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _3088) - _5237, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4865 - (fa_shadow_split_at(param_29, _3088) - _5256)) / _5256, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5305 = fast::max(_3088.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _3088.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4865 - (_3088.fa_shadow_split.x - _5305)) / _5305, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0;\n        }\n        s = mix(s, _5326, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5516 = _1277.fa_ct_b.y > 0.5;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(_1277.fa_ct_fwd.xyz, fa_world_pos) + _1277.fa_ct_fwd.w;\n        float4 _5544 = float4(fa_world_pos, 1.0);\n        float _5550 = dot(_1277.fa_ct_vpw, _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5569 = float2(dot(_1277.fa_ct_vpx, _5544), dot(_1277.fa_ct_vpy, _5544)) / float2(_5550);\n            float _5574 = (_5569.x * 0.5) + 0.5;\n            float _5578;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _5578 = (_5569.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5578 = 0.5 - (_5569.y * 0.5);\n            }\n            bool _5594 = _5574 >= 0.0;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                int2 _5628 = clamp(int2(float2(_5574, _5578) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1));\n                float4 _5635 = fa_screen_tex.read(uint2(_5628), 0);\n                bool _5638 = _5635.w > 0.5;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (_1277.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5674 = fa_screen_tex.read(uint2((_5628 + int2(int(_1277.fa_ct_a.z), 0))), 0);\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5688 = _1277.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5688)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5724 = clamp(p, int2(0), size - int2(1));\n    float4 _5731 = fa_screen_tex.read(uint2(_5724), 0);\n    bool _5734 = _5731.w > 0.5;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = fast::min(best, mod(floor(_5731.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3921 = int(face.y + 0.5);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    float2 _3947 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3959 = int2(fast::clamp(floor(_3947 * float(_3935)), float2(0.0), float2(float(_3935 - 1))));\n    int2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5) + (_3977 >> 2);\n    float4 _3987 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = int2(fast::clamp(floor(_3947 * _4038), float2(0.0), float2(float(_4035 - 1))));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(_3088.fa_vsm_az.w + 0.5);\n    float _4066 = ((2.0 * face.z) * q.z) / (_4038 * 128.0);\n    float _4071;\n    if (biases.y > 0.0)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5 * _4066;\n    }\n    float3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    float2 _4123 = float2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0;\n    uv = ((_4123 + float2(4.0)) + fast::clamp(((((_4085.xy / float2((2.0 * face.z) * fast::max(_4093, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_4123 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_4123 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _4153;\n    if (biases.x > 0.0)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5 * _4066;\n    }\n    z = float4(_4093 - (_4153 * (1.0 + (0.5 * biases.z))), _4066, (_4066 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool _4187 = _1277.fa_pbr.z < 0.5;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4207 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4217 = int(_4208 + 0.5);\n    int param_1 = _4217;\n    float4 _4221 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4217 + 1;\n    float4 _4226 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0)\n    {\n        float _4246 = 1.0 - smoothstep(0.75 * _4229, _4229, length(world - _3088.fa_shadow_eye.xyz));\n        fade = _4246;\n        if (_4246 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5;\n    int face = 0;\n    bool _4259 = _4254 > 3.5;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4291 = sqrt(1.0 - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        float4 _4315 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4217 + 3) + face;\n        float4 _4322 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4322.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4333 = world - lpos;\n        float3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            float3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            float3 _4363 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4217 + 5;\n            float3 _4369 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4217 + 6;\n            float3 _4375 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            float3 _4395 = float3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0;\n        }\n        float _4447 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4226.xy, fast::min(sqrt(1.0 - (_4447 * _4447)) / fast::max(abs(dot(n, _4333)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4322.xy, _4315.w, 0.0);\n        int _4520 = clamp(int(floor(log2(fast::max(fast::max((_3088.fa_vsm_sel.x * dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz)) + _3088.fa_vsm_sel.y, 0.0) / fast::max(_4315.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4226.z)), int(_4322.z + 0.5), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        float4 _4548 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4534 + 5;\n        float4 _4557 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4569 = _4557.x * fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4586 = fast::clamp(dot(n, _4548.xyz), -1.0, 1.0);\n        float _4605 = fast::min(sqrt(1.0 - (_4586 * _4586)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5 * _4569;\n        }\n        float4 _4630 = float4(world + (n * (_4610 * _4291)), 1.0);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0;\n        }\n        float2 _4651 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4630), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4630)) / float2(_4634);\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5 * _4569;\n        }\n        z = float4(_4634 - (_4691 * (1.0 + (0.5 * _4605))), _4569, (_4569 * fast::min(_4605, 3.0)) * 0.5, 0.0);\n        planes = _4557.yz;\n    }\n    float s = -1.0;\n    int _4731;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _3088);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4826;\n    if (s < 0.0)\n    {\n        _4826 = 1.0;\n    }\n    else\n    {\n        _4826 = mix(1.0, s, fade);\n    }\n    return _4826;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _6107 = _1277.fa_ct_b.w > 0.5;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _3088.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _6131 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5)\n        {\n            traced = true;\n            float _6145 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n            float _6151 = ((0.00200000009499490261077880859375 * _6145) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _6157 = float4(world, 1.0);\n            float _6162 = dot(_1277.fa_ct_vpw, _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _6179 = float2(dot(_1277.fa_ct_vpx, _6157), dot(_1277.fa_ct_vpy, _6157)) / float2(_6162);\n                float _6184 = (_6179.x * 0.5) + 0.5;\n                float _6188;\n                if (_1277.fa_ct_a.y > 0.5)\n                {\n                    _6188 = (_6179.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6188 = 0.5 - (_6179.y * 0.5);\n                }\n                bool _6204 = _6184 >= 0.0;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    int2 _6229 = int2(_1277.fa_ct_a.zw);\n                    int2 _6240 = clamp(int2(float2(_6184, _6188) * _1277.fa_ct_a.zw), int2(0), _6229 - int2(1));\n                    bool _6243 = _6132 < 1.5;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _6258 = fa_screen_tex.read(uint2(_6240), 0);\n                    bool _6261 = _6258.w > 0.5;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6240 + int2(-1);\n                        int2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6296;\n                        int2 param_7 = _6240 + int2(0, -1);\n                        int2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6310;\n                        int2 param_13 = _6240 + int2(1, -1);\n                        int2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6324;\n                        int2 param_19 = _6240 + int2(-1, 0);\n                        int2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6338;\n                        int2 param_25 = _6240 + int2(1, 0);\n                        int2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6352;\n                        int2 param_31 = _6240 + int2(-1, 1);\n                        int2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6366;\n                        int2 param_37 = _6240 + int2(0, 1);\n                        int2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6380;\n                        int2 param_43 = _6240 + int2(1);\n                        int2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6394;\n                    }\n                    if ((_1277.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _6413 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_6229.x, 0))), 0);\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = _1277.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088)\n{\n    bool _8595 = _1277.fa_ct_a.x < 0.5;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8615 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8626 = _1277.fa_stereo_px.x > 0.0;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    float4 _8635;\n    if (_8634)\n    {\n        _8635 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _8635 = _1277.fa_camera_pos;\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0 - smoothstep(0.5 * _1277.fa_ct_b.x, _1277.fa_ct_b.x, _8646);\n    if (_8655 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8661 = len;\n    float _8664 = fast::min(_8661, 0.89999997615814208984375 * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8646);\n    float _8674 = _8669 + (0.5 * _8664);\n    float3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise(_1277, gl_FragCoord);\n    float occ = 0.0;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375;\n        float3 _8705 = _8680 + (l * (_8697 * len));\n        float4 _8711 = float4(_8705, 1.0);\n        float _8716 = dot(_1277.fa_ct_vpw, _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8734 = float2(dot(_1277.fa_ct_vpx, _8711), dot(_1277.fa_ct_vpy, _8711)) / float2(_8716);\n        float _8738 = _8734.x * 0.5;\n        float _8739 = _8738 + 0.5;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _8743 = (_8734.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8734.y * 0.5);\n        }\n        bool _8759 = _8739 < 0.0;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        float4 _8804 = fa_screen_tex.read(uint2(clamp(int2(float2(_8739, _8743) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0);\n        if (_8804.w < 0.5)\n        {\n            continue;\n        }\n        float _8822 = (dot(_1277.fa_ct_fwd.xyz, _8705) + _1277.fa_ct_fwd.w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = fast::max(occ, (1.0 - (_8697 * _8697)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8739, 0.5 - _8738), fast::min(_8743, 1.0 - _8743))));\n        }\n    }\n    return 1.0 - (occ * _8655);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_lm);\n    if (_9520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1277, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _17116 = _9546.color;\n    float _17117 = _9546.attenuation;\n    float _17118 = _9546.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = _3088.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex, fa_world_pos);\n        _17118 = _9593;\n        _17116 = (_17116 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17117 > 0.0;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1277);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n            _17118 = _9635;\n            _17116 = (_17116 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = _1277.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17117 > 0.0;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088);\n        _17118 *= _9685;\n        _17116 *= _9685;\n    }\n    float _9698 = _17117;\n    float _9699 = _9698 * _9520;\n    _17117 = _9699;\n    float3 _9703 = _17116;\n    float3 _9704 = _9703 * _9520;\n    _17116 = _9704;\n    return LightSample{ _9546.direction, _9704, _9699, _17118, _9546._distance, _9546.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9775 = v - (n * dot(v, n));\n    float3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9789 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9789 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24) || (_9828 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9842 = a * rsqrt(_9824);\n    float3 _9847 = b * rsqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875 * _9854) - 0.1924748718738555908203125) * _9854) + 0.4179156124591827392578125) * _9854) - 0.616057217121124267578125) * _9854) + 0.777722418308258056640625) * _9854) - 0.999542415142059326171875) * _9854) + 1.570791721343994140625;\n    if (_9851 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9851 * _9851), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9911 = a.z > 0.0;\n    bool _9915 = b.z > 0.0;\n    if (_9911 && _9915)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            float3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0;\n            if (_9911)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9950;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9999 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10025 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10051 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10077 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9999;\n    float3 param_1 = _10025;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10025;\n    float3 param_7 = _10051;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10051;\n    float3 param_13 = _10077;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10077;\n    float3 param_19 = _9999;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _10245 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_10260));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            float2 _17471 = sum;\n            _17471.y = _17471.y + _10357;\n            sum = _17471;\n        }\n        else\n        {\n            float2 _17474 = sum;\n            _17474.x = _17474.x + _10357;\n            sum = _17474;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _10381 = fa_light_base(param, _1277);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    float4 _10403 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10381 + 5;\n    float4 _10408 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    int param_6 = _10381 + 6;\n    float4 _10413 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n    float _10414 = _10413.w;\n    float3 _10419 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz - world_pos;\n    bool _10421 = _10414 < 1.5;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(fast::normalize(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex).xyz), _10419) >= 0.0;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return float3(0.0);\n    }\n    bool _10437 = (_10414 > 0.5) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625 : 1.0;\n    float3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    float3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    float3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875 * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0 * _10446) * _10454;\n    }\n    if (_10414 > 1.5)\n    {\n        float3 _10486 = cross(_10444, -_10419);\n        float3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        float3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10)\n        {\n            _10493 = perp * rsqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = fast::max(_10460, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10524 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10524;\n    float3 param_10 = n;\n    float3 param_11 = _10419;\n    float3 param_12 = _10524;\n    float3 param_13 = n;\n    float3 param_14 = _10444 * (_10446 * _10441);\n    float3 param_15 = _10524;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10555;\n    float2 param_21 = _10555 + float2(64.0, 0.0);\n    float4 _10565 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10414;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((float3(f90) - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2, fa_shadow_smp, fa_light_tex).xyz) * ((((3.1415927410125732421875 * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _8206 = 1.0 / alpha;\n    return ((2.0 + _8206) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8206)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _8241 = fast::max(dot(L.nc, l), 0.0);\n    float _8247 = fast::max(dot(L.nc, h), 0.0);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8256) * _8256)) * (0.5 / fast::max(mix((2.0 * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8241)) * _8241;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float _10614;\n    if (bool(L.sheen_on))\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0;\n    }\n    float3 result = base * (L.keep * _10614);\n    float3 _10627 = fast::normalize(l + v);\n    int param = li;\n    float3 _10638 = fa_light_rgb(param, fa_shadow_smp, _1277, fa_light_tex) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10647 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10627), 0.0);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10627;\n        float param_8 = fast::max(dot(v, _10627), 0.0);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8125) * _8125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _8309 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8313 = fast::max(_8309 * 0.25, 1.0);\n    float _8335 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8335) * powr(sqrt(fast::max(1.0 - (_8335 * _8335), 0.0)), _8309)) * (_8309 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8339) * powr(sqrt(fast::max(1.0 - (_8339 * _8339), 0.0)), _8313)) * (_8313 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _8399 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8465) * _8465);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8386));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5765 = clamp(p, int2(0), size - int2(1));\n    float4 _5772 = fa_screen_tex.read(uint2(_5765), 0);\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float4 _5795 = float4(world, 1.0);\n    float2 _5814 = float2(dot(_1277.fa_ct_vpx, _5795), dot(_1277.fa_ct_vpy, _5795)) / float2(fast::max(dot(_1277.fa_ct_vpw, _5795), 9.9999997473787516355514526367188e-05));\n    float _5823;\n    if (_1277.fa_ct_a.y > 0.5)\n    {\n        _5823 = (_5814.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5823 = 0.5 - (_5814.y * 0.5);\n    }\n    int2 _5841 = int2(_1277.fa_ct_a.zw);\n    int2 _5852 = clamp(int2(float2((_5814.x * 0.5) + 0.5, _5823) * _1277.fa_ct_a.zw), int2(0), _5841 - int2(1));\n    float _5861 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5852;\n    int2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5861)))\n    {\n        int2 param_3 = _5852 + int2(-1, 0);\n        int2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_6 = _5852 + int2(1, 0);\n        int2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_9 = _5852 + int2(0, -1);\n        int2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_12 = _5852 + int2(0, 1);\n        int2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_15 = _5852 + int2(-1);\n        int2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_18 = _5852 + int2(1, -1);\n        int2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_21 = _5852 + int2(-1, 1);\n        int2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_24 = _5852 + int2(1);\n        int2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5852 + int2(-2, 0);\n        int2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_30 = _5852 + int2(2, 0);\n        int2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_33 = _5852 + int2(0, -2);\n        int2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_36 = _5852 + int2(0, 2);\n        int2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_39 = _5852 + int2(-2);\n        int2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_42 = _5852 + int2(2, -2);\n        int2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_45 = _5852 + int2(-2, 2);\n        int2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_48 = _5852 + int2(2);\n        int2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_51 = _5852 + int2(-3, 0);\n        int2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_54 = _5852 + int2(3, 0);\n        int2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_57 = _5852 + int2(0, -3);\n        int2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_60 = _5852 + int2(0, 3);\n        int2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _6075, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_6075, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _7374 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7377 = _7374.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_7377 * _7377, exp2((-9.27999973297119140625) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6857 = ((-1.0) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07)\n    {\n        _6874 = (1.0 - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6887 = ((-1.0) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07)\n    {\n        _6903 = (1.0 - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6916 = ((-1.0) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0) ? _6928 : 1000000015047466219876688855040.0;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0) ? _6932 : 1000000015047466219876688855040.0;\n    ty = _6935;\n    float _6945 = fast::min(_6931, fast::min(_6935, (_6903 > 0.0) ? _6903 : 1000000015047466219876688855040.0));\n    if (_6945 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    float3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10)\n    {\n        _6966 = fast::normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0;\n    }\n    else\n    {\n        _6642 = res + 2.0;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6642, _6652)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6698;\n    if (res > 64.5)\n    {\n        _6698 = 5.0;\n    }\n    else\n    {\n        _6698 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6713 = fast::clamp(rough, 0.0, 1.0) * (_6698 - 1.0);\n    int _6720 = int(fast::min(floor(_6713), _6698 - 2.0));\n    float _6725 = _6713 - float(_6720);\n    float3 param = d;\n    float2 _6729 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    float2 param_4 = _6729;\n    float3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6725 < 0.00200000009499490261077880859375)\n    {\n        return _6739;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    float2 param_8 = _6729;\n    return mix(_6739, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6725));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6992 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = _1277.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625 * _7008;\n        outc = mix(mix(_1277.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1277.fa_env_horizon.xyz, _1277.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _7008)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _7037, 0.0500000007450580596923828125 + _7037, d.y))), ((_1277.fa_env_sky.xyz + _1277.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_7008 * 0.60000002384185791015625)) * _6992;\n    }\n    float4 _7101;\n    float4 _7122;\n    float4 _7136;\n    float4 _7150;\n    float4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1277.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = _1277.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = _1277.fa_rpa_tile;\n            }\n            else\n            {\n                _7101 = _1277.fa_rpb_tile;\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0;\n            if (t == 1)\n            {\n                _7122 = _1277.fa_rpa_pos;\n            }\n            else\n            {\n                _7122 = _1277.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7136 = _1277.fa_rpa_bx;\n            }\n            else\n            {\n                _7136 = _1277.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7150 = _1277.fa_rpa_by;\n            }\n            else\n            {\n                _7150 = _1277.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7164 = _1277.fa_rpa_bz;\n            }\n            else\n            {\n                _7164 = _1277.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7122;\n                float4 param_2 = _7136;\n                float4 param_3 = _7150;\n                float4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7929), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7957;\n            if (L.aniso >= 0.0)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7957, v), _7957), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7988 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7988.x) + (float3(L.f90) * _7988.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8058 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _8058.x) + _8058.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1277, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14575 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14575 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14575);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    return fast::max(floor(_1277.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _1277).y;\n    }\n    return float2(_1277.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    int param = k;\n    float2 _8925 = fa_xm_size(param, _1277);\n    int param_1 = k;\n    float2 _8929 = fa_xm_origin(param_1, _1277);\n    float2 _8935 = (uv * _8925) - float2(0.5);\n    float2 _8938 = fract(_8935);\n    float2 _8941 = floor(_8935);\n    float2 param_2 = _8925;\n    float2 param_3 = _8929;\n    float2 param_4 = _8941;\n    float2 param_5 = _8925;\n    float2 param_6 = _8929;\n    float2 param_7 = _8941 + float2(1.0, 0.0);\n    float2 param_8 = _8925;\n    float2 param_9 = _8929;\n    float2 param_10 = _8941 + float2(0.0, 1.0);\n    float2 param_11 = _8925;\n    float2 param_12 = _8929;\n    float2 param_13 = _8941 + float2(1.0);\n    float3 _8983 = float3(_8938.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp), _8983), mix(fa_xm_texel(param_8, param_9, param_10, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_11, param_12, param_13, fa_screen_tex, fa_shadow_smp), _8983), float3(_8938.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float _9002 = fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    float _9006 = fast::clamp(lod, 0.0, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, fa_screen_tex, fa_shadow_smp, _1277);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, fa_screen_tex, fa_shadow_smp, _1277), float3(_9021));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float3& fa_world_pos)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _9056 = fa_env_brdf(param, param_1);\n    float3 _9080 = ((float3(1.0) - fast::clamp((f0 * _9056.x) + (float3(f90) * _9056.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _9080;\n    float _9086 = fast::max(s.thickness, 0.0);\n    bool _9091 = _9086 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9091)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _9086);\n    }\n    bool _9116 = _1277.fa_tr_a.w > 1.5;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = _1277.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = _1277.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _9144 = float4(fa_world_pos, 1.0);\n    float _9149 = dot(_1277.fa_ct_vpw, _9144);\n    float2 uv0 = float2(0.5);\n    if (_9149 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _9167 = float2(dot(_1277.fa_ct_vpx, _9144), dot(_1277.fa_ct_vpy, _9144)) / float2(_9149);\n        float _9175;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _9175 = (_9167.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9175 = 0.5 - (_9167.y * 0.5);\n        }\n        uv0 = float2((_9167.x * 0.5) + 0.5, _9175);\n    }\n    if (_1277.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _9196 = fa_xm_size(param_2, _1277);\n        float2 _9204 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _9196);\n        if (fa_screen_tex.read(uint2(int2(_9204)), 0).w > 0.5)\n        {\n            int _9224 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    float4 _9275 = fa_screen_tex.read(uint2(int2(fast::clamp(_9204 + float2(float(dx), float(dy)), float2(0.0), _9196 - float2(1.0)))), 0);\n                    if (_9275.w > 0.5)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9080 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_9091)\n    {\n        float4 _9323 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _9086), 1.0);\n        float _9328 = dot(_1277.fa_ct_vpw, _9323);\n        uv = float2(0.5);\n        if (_9328 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _9345 = float2(dot(_1277.fa_ct_vpx, _9323), dot(_1277.fa_ct_vpy, _9323)) / float2(_9328);\n            float _9353;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _9353 = (_9345.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9353 = 0.5 - (_9345.y * 0.5);\n            }\n            uv = float2((_9345.x * 0.5) + 0.5, _9353);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, fa_screen_tex, fa_shadow_smp, _1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    if (_3088.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_3088.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5397 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5370 == 4));\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = mix(_5373, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5429 = int(_3088.fa_shadow_cfg.x + 0.5);\n    float _5439 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param, _3088);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1277)\n{\n    if (_1277.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14627 = int(fa_pv_info.x + 0.5);\n    float3 _14631;\n    if (_14627 == 0)\n    {\n        _14631 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14638;\n        if (_14627 == 1)\n        {\n            _14638 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14638 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14627 == 2));\n        }\n        _14631 = _14638;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14631 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _800 = int(g0.w);\n    float2 _814 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _817 = int2(_814);\n    int2 _828 = min((_817 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _833 = _814 - float2(_817);\n    int2 _859 = int2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    float4 _890 = float4(_833.x);\n    return mix(mix(fa_screen_tex.read(uint2((_859 + _817)), 0), fa_screen_tex.read(uint2((_859 + int2(_828.x, _817.y))), 0), _890), mix(fa_screen_tex.read(uint2((_859 + int2(_817.x, _828.y))), 0), fa_screen_tex.read(uint2((_859 + _828)), 0), _890), float4(_833.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _936 = fast::clamp(r, 0.0, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0 + (((g0.z - 1.0) * log(_936 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _966 = g0.z - 1.0;\n    int _968 = int(fast::clamp(floor(_941), 0.0, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = fast::clamp((_936 - _972) / fast::max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_968 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _968 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _968;\n    float2 param_7 = s;\n    float4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _1039 = _1036.w;\n    float _1043 = fast::max(_1039 - lo.w, 0.0);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0 - exp(_1051 * _1010)) / (1.0 - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return float4(mix(lo.xyz, _1036.xyz, float3(_1047)), exp(-mix(lo.w, _1039, _1010)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _11168 = int2(frag) & int2(3);\n    int _11171 = _11168.x;\n    int _11174 = _11168.y;\n    int _11175 = _11174 & 1;\n    int _11188 = _11174 >> 1;\n    return (float((4 * ((2 * ((_11171 & 1) ^ _11175)) + _11175)) + ((2 * ((_11171 >> 1) ^ _11188)) + _11188)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _11211 = _1277.fa_retro.z > 0.5;\n    if (_11211)\n    {\n        float3 param = c;\n        float3 _11216 = fa_linear_to_srgb(param);\n        c = _11216;\n    }\n    float _11221 = exp2(_1277.fa_retro.x) - 1.0;\n    float _11226;\n    if (_1277.fa_retro.y > 0.5)\n    {\n        float _11236;\n        if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n        {\n            _11236 = _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _11236 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11236, 0.0);\n        _11226 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11226 = 0.5;\n    }\n    c = floor((c * _11221) + float3(_11226)) / float3(_11221);\n    if (_11211)\n    {\n        float3 param_2 = c;\n        float3 _11266 = fa_srgb_to_linear(param_2);\n        c = _11266;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1277 [[buffer(1)]], constant fa_material& _10704 [[buffer(5)]], constant fa_shadows& _3088 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16584 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16584 = -_16584;\n    }\n    float2 param = in.fa_uv;\n    float2 _15534 = fa_retro_uv(param, _1277, gl_FragCoord);\n    bool _15541 = _1277.fa_stereo_px.x > 0.0;\n    bool _15549;\n    if (_15541)\n    {\n        _15549 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _15549 = _15541;\n    }\n    float4 _15550;\n    if (_15549)\n    {\n        _15550 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _15550 = _1277.fa_camera_pos;\n    }\n    float3 _15562 = fast::normalize(_15550.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16584, in.fa_world_tangent, _15534, in.fa_vertex_color, _15562, short(gl_FrontFacing) };\n    Surface _15570 = fa_standard_surface(param_2, fa_shadow_smp, _1277, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16615 = _15570.albedo;\n    float _16616 = _15570.alpha;\n    float3 _16617 = _15570.normal;\n    float _16618 = _15570.metallic;\n    float _16619 = _15570.roughness;\n    float _16620 = _15570.occlusion;\n    float3 _16621 = _15570.emission;\n    float _16622 = _15570.clearcoat;\n    float _16623 = _15570.clearcoat_roughness;\n    float3 _16624 = _15570.sheen_color;\n    float _16625 = _15570.sheen_roughness;\n    float _16626 = _15570.anisotropy;\n    float _16627 = _15570.anisotropy_rotation;\n    float _16628 = _15570.specular;\n    float _16629 = _15570.ior;\n    float3 _16630 = _15570.specular_color;\n    float _16631 = _15570.transmission;\n    float _16632 = _15570.thickness;\n    float3 _16633 = _15570.attenuation_color;\n    float _16634 = _15570.attenuation_distance;\n    float _16635 = _15570.hair;\n    float _16636 = _15570.hair_shift;\n    float _16637 = _15570.hair_secondary_shift;\n    float3 _16638 = _15570.hair_secondary_color;\n    float _16639 = _15570.hair_wrap;\n    float2 _16640 = _15570.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16584, in.fa_world_tangent, _15534, in.fa_vertex_color, _15562, short(gl_FrontFacing) };\n    Surface param_4 = _15570;\n    surface(param_3, param_4, _10704);\n    _16615 = param_4.albedo;\n    _16616 = param_4.alpha;\n    _16617 = param_4.normal;\n    _16618 = param_4.metallic;\n    _16619 = param_4.roughness;\n    _16620 = param_4.occlusion;\n    _16621 = param_4.emission;\n    _16622 = param_4.clearcoat;\n    _16623 = param_4.clearcoat_roughness;\n    _16624 = param_4.sheen_color;\n    _16625 = param_4.sheen_roughness;\n    _16626 = param_4.anisotropy;\n    _16627 = param_4.anisotropy_rotation;\n    _16628 = param_4.specular;\n    _16629 = param_4.ior;\n    _16630 = param_4.specular_color;\n    _16631 = param_4.transmission;\n    _16632 = param_4.thickness;\n    _16633 = param_4.attenuation_color;\n    _16634 = param_4.attenuation_distance;\n    _16635 = param_4.hair;\n    _16636 = param_4.hair_shift;\n    _16637 = param_4.hair_secondary_shift;\n    _16638 = param_4.hair_secondary_color;\n    _16639 = param_4.hair_wrap;\n    _16640 = param_4.hair_flow;\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1277, fa_light_tex, fa_smp, fa_emissive_tex);\n        _16615 = param_6.albedo;\n        _16616 = param_6.alpha;\n        _16617 = param_6.normal;\n        _16618 = param_6.metallic;\n        _16619 = param_6.roughness;\n        _16620 = param_6.occlusion;\n        _16621 = param_6.emission;\n        _16622 = param_6.clearcoat;\n        _16623 = param_6.clearcoat_roughness;\n        _16624 = param_6.sheen_color;\n        _16625 = param_6.sheen_roughness;\n        _16626 = param_6.anisotropy;\n        _16627 = param_6.anisotropy_rotation;\n        _16628 = param_6.specular;\n        _16629 = param_6.ior;\n        _16630 = param_6.specular_color;\n        _16631 = param_6.transmission;\n        _16632 = param_6.thickness;\n        _16633 = param_6.attenuation_color;\n        _16634 = param_6.attenuation_distance;\n        _16635 = param_6.hair;\n        _16636 = param_6.hair_shift;\n        _16637 = param_6.hair_secondary_shift;\n        _16638 = param_6.hair_secondary_color;\n        _16639 = param_6.hair_wrap;\n        _16640 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16584;\n    float3 param_9 = _16615;\n    float3 param_10 = _16617;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _16615 = param_9;\n    _16617 = param_10;\n    if (_1277.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640 };\n        float3 param_12 = _16584;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1277, fa_light_tex, in.fa_world_pos);\n        _16615 = param_11.albedo;\n        _16616 = param_11.alpha;\n        _16617 = param_11.normal;\n        _16618 = param_11.metallic;\n        _16619 = param_11.roughness;\n        _16620 = param_11.occlusion;\n        _16621 = param_11.emission;\n        _16622 = param_11.clearcoat;\n        _16623 = param_11.clearcoat_roughness;\n        _16624 = param_11.sheen_color;\n        _16625 = param_11.sheen_roughness;\n        _16626 = param_11.anisotropy;\n        _16627 = param_11.anisotropy_rotation;\n        _16628 = param_11.specular;\n        _16629 = param_11.ior;\n        _16630 = param_11.specular_color;\n        _16631 = param_11.transmission;\n        _16632 = param_11.thickness;\n        _16633 = param_11.attenuation_color;\n        _16634 = param_11.attenuation_distance;\n        _16635 = param_11.hair;\n        _16636 = param_11.hair_shift;\n        _16637 = param_11.hair_secondary_shift;\n        _16638 = param_11.hair_secondary_color;\n        _16639 = param_11.hair_wrap;\n        _16640 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_1277.fa_emissive.w > 0.5)\n    {\n        result = _16615;\n    }\n    else\n    {\n        float3 _15634 = fast::normalize(_16617);\n        bool _15640 = _1277.fa_pv.y > 0.5;\n        bool _15646;\n        if (_15640)\n        {\n            _15646 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15646 = _15640;\n        }\n        if (_15646)\n        {\n            float3 param_13 = _15634;\n            float3 param_14 = _15562;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15657 = fast::clamp(_16618, 0.0, 1.0);\n        float _15661 = fast::clamp(_16619, 0.0500000007450580596923828125, 1.0);\n        float _15665 = _15661 * _15661;\n        float _15669 = _15665 * _15665;\n        float _15674 = fast::max(dot(_15634, _15562), 9.9999997473787516355514526367188e-05);\n        float _15680 = 1.0 - _15657;\n        float _15681 = fast::clamp(_16631, 0.0, 1.0) * _15680;\n        float3 _15690 = (_16615 * _15680) * (1.0 - _15681);\n        float3 _15697 = mix(float3(0.039999999105930328369140625), _16615, float3(_15657));\n        float3 f0 = _15697;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _16584, in.fa_world_tangent, _15534, in.fa_vertex_color, _15562, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640 };\n        float3 param_17 = _15634;\n        float3 param_18 = _15562;\n        float param_19 = _15657;\n        float param_20 = _15661;\n        float3 param_21 = _15697;\n        FaLayers _15713 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15634;\n        float3 lit = (fa_indirect_diffuse(param_22, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15690) * _16620;\n        if (_15713.on)\n        {\n            lit *= _15713.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1277.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15811;\n        float _15882;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15754 = fa_cl_light(param_23, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_24 = _15754;\n            if (fa_baked_keep(param_24, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15768 = (_1277.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15775;\n            if (_15768)\n            {\n                int param_25 = _15754;\n                _15775 = !fa_light_looped(param_25, fa_shadow_smp, _1277, fa_light_tex);\n            }\n            else\n            {\n                _15775 = _15768;\n            }\n            if (_15775)\n            {\n                continue;\n            }\n            float3 sgn = _16584;\n            bool _15784 = _1277.fa_leaf_a.x > 0.0;\n            bool _15791;\n            if (_15784)\n            {\n                int param_26 = _15754;\n                _15791 = fa_light_type(param_26, fa_shadow_smp, _1277, fa_light_tex) < 2.5;\n            }\n            else\n            {\n                _15791 = _15784;\n            }\n            if (_15791)\n            {\n                int param_27 = _15754;\n                float3 param_28 = in.fa_world_pos;\n                float3 param_29 = _16584;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29, fa_shadow_smp, _1277, fa_light_tex);\n            }\n            bool _15810;\n            if (_15713.on)\n            {\n                _15810 = _15713.coat > 0.0;\n            }\n            else\n            {\n                _15810 = _15713.on;\n            }\n            if (_15810)\n            {\n                _15811 = _15713.nc;\n            }\n            else\n            {\n                _15811 = _15634;\n            }\n            bool _15831;\n            if (!_15784)\n            {\n                _15831 = _15713.on && _15713.hair_on;\n            }\n            else\n            {\n                _15831 = _15784;\n            }\n            int param_30 = _15754;\n            float3 param_31 = in.fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15634;\n            float3 param_34 = _15811;\n            bool param_35 = _15831;\n            LightSample _15846 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _3088, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            float _15853 = dot(_15634, _15846.direction);\n            float _15854 = fast::max(_15853, 0.0);\n            float _15860 = _15846.attenuation * _15846.shadow;\n            float3 _15865 = fast::normalize(_15846.direction + _15562);\n            float _15870 = fast::max(dot(_15634, _15865), 0.0);\n            float _15875 = fast::max(dot(_15562, _15865), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15713.on)\n                {\n                    _15882 = _15713.f90;\n                }\n                else\n                {\n                    _15882 = 1.0;\n                }\n                int param_36 = _15754;\n                float3 param_37 = in.fa_world_pos;\n                float3 param_38 = _15634;\n                float3 param_39 = _15562;\n                float3 param_40 = _15690;\n                float3 param_41 = f0;\n                float param_42 = _15882;\n                float param_43 = _15661;\n                float param_44 = _15674;\n                float param_45 = _15860;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp);\n                if (_15713.on)\n                {\n                    FaLayers param_46 = _15713;\n                    float3 param_47 = area;\n                    int param_48 = _15754;\n                    float3 param_49 = _15634;\n                    float3 param_50 = _15562;\n                    float3 param_51 = _15846.direction;\n                    float param_52 = _15674;\n                    float param_53 = _15860;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, fa_shadow_smp, _1277, fa_light_tex);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15713.on)\n                {\n                    FaLayers param_54 = _15713;\n                    float3 param_55 = _15690;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15634;\n                    float3 param_58 = _15562;\n                    float3 param_59 = _15846.direction;\n                    float3 param_60 = _15865;\n                    float param_61 = _15854;\n                    float param_62 = _15674;\n                    float param_63 = _15870;\n                    float param_64 = _15875;\n                    float param_65 = _15665;\n                    float param_66 = _15669;\n                    int param_67 = _15754;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint) * _15860));\n                }\n                else\n                {\n                    float _15986 = ((_15870 * _15870) * (_15669 - 1.0)) + 1.0;\n                    int param_68 = _15754;\n                    lit += (((_15690 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15875, 5.0))) * (((_15669 / ((3.1415927410125732421875 * _15986) * _15986)) * (0.5 / fast::max(mix((2.0 * _15854) * _15674, _15854 + _15674, _15665), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15854))) * (fa_light_rgb(param_68, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (_15854 * _15860));\n                }\n            }\n            if (_15784 && (!fa_light_is_area))\n            {\n                float _16054 = fast::clamp(-_15853, 0.0, 1.0);\n                if (_16054 > 0.0)\n                {\n                    int param_69 = _15754;\n                    lit += (((_15690 * _1277.fa_leaf_b.xyz) * (fa_light_rgb(param_69, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (((_15860 * _16054) * powr(fast::clamp(dot(_15562, -_15846.direction), 9.9999997473787516355514526367188e-05, 1.0), _1277.fa_leaf_a.y)) * _1277.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1277.fa_gi_px.z > 0.5)\n        {\n            float3 param_70 = in.fa_world_pos;\n            float3 param_71 = _15690;\n            float3 param_72 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _16105 = fa_rt_many(param_70, param_71, param_72, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp, _1277);\n            lit += _16105;\n        }\n        FaLayers param_73 = _15713;\n        float3 param_74 = _15634;\n        float3 param_75 = _15562;\n        float3 param_76 = f0;\n        float param_77 = _15661;\n        float param_78 = _16620;\n        float3 param_79 = _15634;\n        float param_80 = _15661;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78, _1277, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_79, param_80, fa_pv_light, fa_pv_cover, _1277, fa_env_smp, fa_probe_atlas));\n        if (_15681 > 0.0)\n        {\n            float _16137;\n            if (_15713.on)\n            {\n                _16137 = _15713.f90;\n            }\n            else\n            {\n                _16137 = 1.0;\n            }\n            float _16145;\n            if (_15713.on)\n            {\n                _16145 = _15713.base_scale;\n            }\n            else\n            {\n                _16145 = 1.0;\n            }\n            Surface param_81 = Surface{ _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640 };\n            float3 param_82 = _15634;\n            float3 param_83 = _15562;\n            float param_84 = _15661;\n            float3 param_85 = f0;\n            float param_86 = _16137;\n            float param_87 = _16145;\n            float param_88 = _15681;\n            float param_89 = fa_tr_blend;\n            float3 _16169 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, fa_screen_tex, fa_shadow_smp, _1277, in.fa_world_pos);\n            fa_tr_blend = param_89;\n            lit += _16169;\n            fa_fog_behind += _16169;\n            fa_fog_behind_k = _15681 * dot(fast::clamp(_16615, float3(0.0), float3(1.0)), float3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    float3 _16186 = result;\n    float3 _16187 = _16186 + _16621;\n    result = _16187;\n    float3 param_90 = _16187;\n    float3 param_91 = in.fa_world_pos;\n    float3 _16193 = fa_shadow_debug(param_90, param_91, fa_vsm_level, fa_vsm_fresh, _3088);\n    result = _16193;\n    float3 param_92 = _16193;\n    result = fa_pv_debug(param_92, fa_pv_cover, fa_pv_info, _1277);\n    bool _16199 = _1277.fa_fog.w > 0.0;\n    bool _16206;\n    if (!_16199)\n    {\n        _16206 = _1277.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _16206 = _16199;\n    }\n    if (_16206)\n    {\n        bool _16222;\n        if (_15541)\n        {\n            _16222 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16222 = _15541;\n        }\n        float4 _16223;\n        if (_16222)\n        {\n            _16223 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16223 = _1277.fa_camera_pos;\n        }\n        float3 _16233 = in.fa_world_pos - _16223.xyz;\n        float _16239 = dot(_16233, _1277.fa_fog_c.xyz);\n        bool _16243 = _1277.fa_fog_c.w > 0.5;\n        float _16244;\n        if (_16243)\n        {\n            _16244 = _16239;\n        }\n        else\n        {\n            _16244 = length(_16233);\n        }\n        float _16256 = _16244 - _1277.fa_fog_b.x;\n        if (_16256 > 0.0)\n        {\n            float _16265 = _1277.fa_fog.w * _16256;\n            float tau = _16265 * _16265;\n            if (_1277.fa_fog_b.y > 0.0)\n            {\n                float _16281;\n                if (_16243)\n                {\n                    _16281 = in.fa_world_pos.y - (_1277.fa_fog_c.y * _16239);\n                }\n                else\n                {\n                    bool _16301;\n                    if (_15541)\n                    {\n                        _16301 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16301 = _15541;\n                    }\n                    float4 _16302;\n                    if (_16301)\n                    {\n                        _16302 = _1277.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16302 = _1277.fa_camera_pos;\n                    }\n                    _16281 = _16302.y;\n                }\n                float _16321 = mix(_16281, in.fa_world_pos.y, fast::clamp(_1277.fa_fog_b.x / _16244, 0.0, 1.0));\n                float _16325 = in.fa_world_pos.y - _16321;\n                float _16330 = _16321 - _1277.fa_fog_b.z;\n                float _16335 = in.fa_world_pos.y - _1277.fa_fog_b.z;\n                bool _16338 = _16330 <= 0.0;\n                bool _16339 = !_16338;\n                bool _16345;\n                if (_16339)\n                {\n                    _16345 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16345 = _16338;\n                }\n                float _16346;\n                if (_16345)\n                {\n                    _16346 = _1277.fa_fog_b.y;\n                }\n                else\n                {\n                    _16346 = _1277.fa_fog_b.y * exp(-fast::min(_1277.fa_fog_b.w * _16330, 80.0));\n                }\n                bool _16373;\n                if (_16339)\n                {\n                    _16373 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16373 = _16338;\n                }\n                float _16374;\n                if (_16373)\n                {\n                    _16374 = _1277.fa_fog_b.y * _16330;\n                }\n                else\n                {\n                    _16374 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16330, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                bool _16399 = _16335 <= 0.0;\n                bool _16406;\n                if (!_16399)\n                {\n                    _16406 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16406 = _16399;\n                }\n                float _16407;\n                if (_16406)\n                {\n                    _16407 = _1277.fa_fog_b.y * _16335;\n                }\n                else\n                {\n                    _16407 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16335, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                float _16434;\n                if (abs(_16325) < 0.001000000047497451305389404296875)\n                {\n                    _16434 = _16346;\n                }\n                else\n                {\n                    _16434 = (_16407 - _16374) / _16325;\n                }\n                tau += (_16256 * fast::max(_16434, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1277.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_16244 - _1277.fa_retro_b.x) / fast::max(_1277.fa_retro_b.y - _1277.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1277.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16487 = 1.0 - fa_tr_blend;\n        result /= float3(_16487);\n        _16616 *= _16487;\n    }\n    if (_1277.fa_fg0.x > 0.0)\n    {\n        bool _16528;\n        if (_15541)\n        {\n            _16528 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16528 = _15541;\n        }\n        float4 _16529;\n        if (_16528)\n        {\n            _16529 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16529 = _1277.fa_camera_pos;\n        }\n        float4 param_93 = _1277.fa_fg0;\n        float4 param_94 = _1277.fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1277.fa_fg_rect.xy) * _1277.fa_fg_rect.zw;\n        float param_96 = length(in.fa_world_pos - _16529.xyz);\n        float4 _16549 = fa_fog_read(param_93, param_94, param_95, param_96, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _16549.w) + (_16549.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1277.fa_retro.x > 0.0)\n    {\n        float3 param_97 = result;\n        float3 _16572 = fa_retro_depth(param_97, _1277, gl_FragCoord);\n        result = _16572;\n    }\n    out.fa_frag_color = float4(result, _16616);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10704",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int param = int(_389.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _398 = fa_morph_header(fa_anim_header, _389);\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _417)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + int(gl_VertexIndex)) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(fast::max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex)\n{\n    bool _105 = _97.fa_stereo.x > 0.5;\n    bool _115;\n    if (_105)\n    {\n        _115 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97.fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97.fa_view_proj;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _97)\n{\n    bool _134 = _97.fa_retro.x > 0.0;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97.fa_retro.x * _97.fa_retro.y, _97.fa_retro.x) * 0.5;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / float2(_158)) * _154) + float2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _97)\n{\n    float2 _182;\n    if (_97.fa_retro.z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _97);\n    float3 _814 = _623.world_pos;\n    fa_world_pos = _814;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = fa_view_proj_eye(_97, gl_InstanceIndex) * float4(_814, 1.0);\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6, _97);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _97);\n    float inside = 1.0;\n    if (_97.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _827 = clip;\n        inside = _827.w + (_670 * _827.x);\n        _827.x = (0.5 * _827.x) + ((0.5 * _670) * _827.w);\n        clip = _827;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _97 [[buffer(0)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _97, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_93",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_360",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10704",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _782 = _596.world_pos;\n    fa_world_pos = _782;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_782, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _799 = clip;\n        inside = _799.w + (_643 * _799.x);\n        _799.x = (0.5 * _799.x) + ((0.5 * _643) * _799.w);\n        clip = _799;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10704",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _405)\n{\n    int param = int(_405.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _657 = fa_morph_header(fa_anim_header, _405);\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _676)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + int(gl_VertexIndex)) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(fast::max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_405.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_405.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _149 = _113.fa_retro.x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / float2(_173)) * _169) + float2(0.5)) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _197;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1086 = _882.world_pos;\n    fa_world_pos = _1086;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = fa_view_proj_eye(_113, gl_InstanceIndex) * float4(_1086, 1.0);\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6, _113);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _113);\n    float inside = 1.0;\n    if (_113.fa_stereo.x > 0.5)\n    {\n        float _929 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1111 = clip;\n        inside = _1111.w + (_929 * _1111.x);\n        _1111.x = (0.5 * _1111.x) + ((0.5 * _929) * _1111.w);\n        clip = _1111;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_skin& _405 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _966 = int(in.fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _405);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1046;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _113, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_109",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_376",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10704",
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
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_642 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float4 glow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _670, thread float4& gl_FragCoord)\n{\n    float2 _675;\n    if (_670.fa_retro_b.z > 0.5)\n    {\n        _675 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _675 = uv;\n    }\n    return _675;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _217;\n    if (info.x < 0.0)\n    {\n        _217 = (-1.0) - info.x;\n    }\n    else\n    {\n        _217 = info.x;\n    }\n    int _229 = int(_217);\n    int param = _229 + (level0 >> 1);\n    float4 _236 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _241;\n    if ((level0 & 1) == 0)\n    {\n        _241 = _236.xy;\n    }\n    else\n    {\n        _241 = _236.zw;\n    }\n    float2 _260 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _263 = fract(uv);\n    float2 _278 = fast::min(floor((_263 * _260) * float2(0.0078125)), ceil(_260 * float2(0.0078125)) - float2(1.0));\n    int _294 = (int(_241.x) + (int(_278.y) * int(_241.y))) + int(_278.x);\n    int param_1 = (_229 + 8) + (_294 >> 2);\n    float4 _303 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _307 = _294 & 3;\n    float _311;\n    if (_307 == 0)\n    {\n        _311 = _303.x;\n    }\n    else\n    {\n        float _319;\n        if (_307 == 1)\n        {\n            _319 = _303.y;\n        }\n        else\n        {\n            float _327;\n            if (_307 == 2)\n            {\n                _327 = _303.z;\n            }\n            else\n            {\n                _327 = _303.w;\n            }\n            _319 = _327;\n        }\n        _311 = _319;\n    }\n    float _341 = fast::max(_311 - 1.0, 0.0);\n    float _346 = floor(_341 * 0.000244140625);\n    float _351 = _341 - (_346 * 4096.0);\n    float _356 = floor(_351 * 0.015625);\n    float2 _372 = fast::max(floor(info.yz * exp2(-_346)), float2(1.0));\n    return float4((((float2(_351 - (_356 * 64.0), _356) * 136.0) + float2(4.0)) + fast::clamp((_263 * _372) - (fast::min(floor(_278 * exp2(float(level0) - _346)), ceil(_372 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _372 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _429 = dx * info.yz;\n    float2 _434 = dy * info.yz;\n    float _438 = dot(_429, _429);\n    float _442 = dot(_434, _434);\n    float _464 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _475 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_438, _442), fast::max(_438, _442) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _464);\n    float _478 = floor(_475);\n    weight = _475 - _478;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_478);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_478 + 1.0, _464));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _505 = dx * tap.zw;\n    float2 _510 = dy * tap.zw;\n    float _518 = fast::max(length(_505), length(_510)) * side;\n    float _522;\n    if (_518 > 4.0)\n    {\n        _522 = 4.0 / _518;\n    }\n    else\n    {\n        _522 = 1.0;\n    }\n    return float4(_505 * _522, _510 * _522);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _564 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _570 = fast::min(_564, float2(128.0) - _564);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_570.x, _570.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _652 = fa_linear_to_srgb(param);\n        c = _652;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _660 = fa_srgb_to_linear(param_1);\n            c = _660;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _670, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _702 = dfdx(i.uv);\n    float2 _706 = dfdy(i.uv);\n    float4 base_t;\n    if (_670.fa_vt[0].z > 0.5)\n    {\n        float4 param = _670.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _702;\n        float2 param_3 = _706;\n        float param_4 = _670.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _702;\n        float2 param_9 = _706;\n        float4 param_10 = param_5;\n        float param_11 = _670.fa_vt[0].w;\n        float4 _747 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _702;\n        float2 param_13 = _706;\n        float4 param_14 = param_6;\n        float param_15 = _670.fa_vt[0].w;\n        float4 _758 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_747.xy, _747.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_758.xy, _758.zw)), float4(param_7));\n        if (_670.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _670.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    }\n    float param_19 = _670.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _817 = fa_tex_fix(param_21, param_22);\n    float4 _1925 = base_t;\n    _1925.x = _817.x;\n    _1925.y = _817.y;\n    _1925.z = _817.z;\n    base_t = _1925;\n    float4 _832 = (_1925 * _670.fa_base_color) * i.vertex_color;\n    float3 _1857 = i.world_normal;\n    float2 _1880 = float2(0.0);\n    if (_670.fa_maps.z > 0.5)\n    {\n        float2 _854 = dfdx(i.uv);\n        float2 _858 = dfdy(i.uv);\n        float4 normal_t;\n        if (_670.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _670.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _854;\n            float2 param_26 = _858;\n            float param_27 = _670.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _854;\n            float2 param_32 = _858;\n            float4 param_33 = param_28;\n            float param_34 = _670.fa_vt[1].w;\n            float4 _897 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _854;\n            float2 param_36 = _858;\n            float4 param_37 = param_29;\n            float param_38 = _670.fa_vt[1].w;\n            float4 _908 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_897.xy, _897.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_908.xy, _908.zw)), float4(param_30));\n            if (_670.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _670.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n        }\n        float param_42 = _670.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _967 = fa_tex_fix(param_44, param_45);\n        float3 m = (_967 * 2.0) - float3(1.0);\n        bool _974 = _670.fa_layers_f.w > 0.5;\n        bool _981;\n        if (_974)\n        {\n            _981 = _670.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _981 = _974;\n        }\n        if (_981)\n        {\n            _1880 = m.xy;\n        }\n        else\n        {\n            float3 _990 = m;\n            float2 _992 = _990.xy * _670.fa_maps.x;\n            float3 _1934 = _990;\n            _1934.x = _992.x;\n            _1934.y = _992.y;\n            m = _1934;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1934;\n            _1857 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1006 = dfdx(i.uv);\n    float2 _1010 = dfdy(i.uv);\n    float4 mrt;\n    if (_670.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _670.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1006;\n        float2 param_51 = _1010;\n        float param_52 = _670.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1006;\n        float2 param_57 = _1010;\n        float4 param_58 = param_53;\n        float param_59 = _670.fa_vt[2].w;\n        float4 _1049 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1006;\n        float2 param_61 = _1010;\n        float4 param_62 = param_54;\n        float param_63 = _670.fa_vt[2].w;\n        float4 _1060 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1049.xy, _1049.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1060.xy, _1060.zw)), float4(param_55));\n        if (_670.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _670.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    }\n    float param_67 = _670.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1118 = fa_tex_fix(param_69, param_70);\n    float4 _1938 = mrt;\n    _1938.x = _1118.x;\n    _1938.y = _1118.y;\n    _1938.z = _1118.z;\n    mrt = _1938;\n    float2 _1144 = dfdx(i.uv);\n    float2 _1148 = dfdy(i.uv);\n    float4 occ_t;\n    if (_670.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _670.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1144;\n        float2 param_74 = _1148;\n        float param_75 = _670.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1144;\n        float2 param_80 = _1148;\n        float4 param_81 = param_76;\n        float param_82 = _670.fa_vt[3].w;\n        float4 _1187 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1144;\n        float2 param_84 = _1148;\n        float4 param_85 = param_77;\n        float param_86 = _670.fa_vt[3].w;\n        float4 _1198 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1187.xy, _1187.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1198.xy, _1198.zw)), float4(param_78));\n        if (_670.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _670.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    }\n    float param_90 = _670.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1258 = fa_tex_fix(param_92, param_93);\n    float2 _1270 = dfdx(i.uv);\n    float2 _1274 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_670.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _670.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1270;\n        float2 param_97 = _1274;\n        float param_98 = _670.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1270;\n        float2 param_103 = _1274;\n        float4 param_104 = param_99;\n        float param_105 = _670.fa_vt[4].w;\n        float4 _1313 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1270;\n        float2 param_107 = _1274;\n        float4 param_108 = param_100;\n        float param_109 = _670.fa_vt[4].w;\n        float4 _1324 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1313.xy, _1313.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1324.xy, _1324.zw)), float4(param_101));\n        if (_670.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _670.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    }\n    if (_670.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _670.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1394 = fa_tex_fix(param_115, param_116);\n    float _1862 = _670.fa_layers_a.x;\n    float _1863 = _670.fa_layers_a.y;\n    float _1866 = _670.fa_layers_a.z;\n    float _1865 = _670.fa_layers_b.w;\n    float _1868 = _670.fa_layers_c.x;\n    if (_670.fa_layers_c.z > 0.5)\n    {\n        if (mod(_670.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1862 *= _1258.y;\n            _1863 *= _1258.z;\n            _1865 *= occ_t.w;\n        }\n        if (_670.fa_layers_c.z > 1.5)\n        {\n            _1866 *= mrt.x;\n            _1868 *= mrt.w;\n        }\n    }\n    return Surface{ _832.xyz, _832.w, _1857, fast::clamp(_670.fa_pbr.x * _1118.z, 0.0, 1.0), fast::clamp(_670.fa_pbr.y * _1118.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_670.fa_maps.y * (_1258.x - 1.0)), _670.fa_emissive.xyz + (_670.fa_model_emissive.xyz * _1394), _1862, _1863, _670.fa_layers_b.xyz, _1865, _1866, _670.fa_layers_a.w, _1868, _670.fa_layers_c.y, _670.fa_layers_d.xyz, _670.fa_tr_a.x, _670.fa_tr_a.y, _670.fa_tr_b.xyz, _670.fa_tr_a.z, _670.fa_layers_e.x, _670.fa_layers_e.y, _670.fa_layers_e.z, _670.fa_layers_f.xyz, _670.fa_layers_e.w, _1880 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, constant fa_material& _177)\n{\n    s.emission += (_177.glow.xyz * _177.glow.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _670 [[buffer(1)]], constant fa_material& _177 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1728 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1728 = -_1728;\n    }\n    float2 param = in.fa_uv;\n    float2 _1562 = fa_retro_uv(param, _670, gl_FragCoord);\n    bool _1570 = _670.fa_stereo_px.x > 0.0;\n    bool _1578;\n    if (_1570)\n    {\n        _1578 = gl_FragCoord.x >= _670.fa_stereo_px.x;\n    }\n    else\n    {\n        _1578 = _1570;\n    }\n    float4 _1579;\n    if (_1578)\n    {\n        _1579 = _670.fa_camera_pos_r;\n    }\n    else\n    {\n        _1579 = _670.fa_camera_pos;\n    }\n    float3 _1592 = fast::normalize(_1579.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1728, in.fa_world_tangent, _1562, in.fa_vertex_color, _1592, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1728, in.fa_world_tangent, _1562, in.fa_vertex_color, _1592, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _670, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, _177);\n    float3 _1607 = fast::normalize(param_3.normal);\n    float3 _1622 = fast::normalize(float3(dot(in.fa_pre_r0, _1607), dot(in.fa_pre_r1, _1607), dot(in.fa_pre_r2, _1607)));\n    float _1634 = _1622.z;\n    float2 e = _1622.xy / float2((abs(_1622.x) + abs(_1622.y)) + abs(_1634));\n    if (_1634 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1677 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1684;\n    if (_1677)\n    {\n        _1684 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1684 = _1677;\n    }\n    if (_1684)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_177",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 5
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _414)\n{\n    int param = int(_414.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _414);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _119.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_414.fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _414);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, constant fa_vel_params& _851, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1143 = _870.world_pos;\n    float4 _880 = float4(_1143, 1.0);\n    fa_world_pos = _1143;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = fa_view_proj_eye(_119, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6, _119);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _880).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0);\n        fa_vel_cur = float3((_851.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_851.fa_vel_prev_vp * float4((_1143 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _967).xyz) - (model * _967).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _851 [[buffer(2)]], constant fa_skin& _414 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _119, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, _851, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_386",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_824",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_177",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1179 = _902.world_pos;\n    float4 _912 = float4(_1179, 1.0);\n    fa_world_pos = _1179;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1179 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_177",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _438)\n{\n    int param = int(_438.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _438);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _450 = int(_438.fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = as_type<float>(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0))\n        {\n            float4 _583 = float4(total);\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _143)\n{\n    return _143.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _143)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex)\n{\n    bool _150 = _143.fa_stereo.x > 0.5;\n    bool _160;\n    if (_150)\n    {\n        _160 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143.fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143.fa_view_proj;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _143)\n{\n    bool _178 = _143.fa_retro.x > 0.0;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143.fa_retro.x * _143.fa_retro.y, _143.fa_retro.x) * 0.5;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / float2(_202)) * _198) + float2(0.5)) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _143)\n{\n    float2 _226;\n    if (_143.fa_retro.z > 0.5)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _668 = int(_438.fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = as_type<float>(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0))\n        {\n            float4 _800 = float4(total);\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_438.fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _438);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _438, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1516) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1329, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now(_143);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _143);\n    float3 _1645 = _1348.world_pos;\n    float4 _1358 = float4(_1645, 1.0);\n    fa_world_pos = _1645;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = fa_view_proj_eye(_143, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6, _143);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _143);\n    fa_pre_depth = -(_143.fa_light_vp * _1358).z;\n    fa_pre_r0 = float3(_143.fa_light_vp[0].x, _143.fa_light_vp[1].x, _143.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143.fa_light_vp[0].y, _143.fa_light_vp[1].y, _143.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143.fa_light_vp[0].z, _143.fa_light_vp[1].z, _143.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0);\n        fa_vel_cur = float3((_1329.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1329.fa_vel_prev_vp * float4((_1645 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1445).xyz) - (model * _1445).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _143 [[buffer(0)]], constant fa_vel_params& _1329 [[buffer(2)]], constant fa_skin& _438 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1525 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _438);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1601;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _143, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1329, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_140",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_410",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1302",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_177",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
          }
        ]
      },
      "fsFrom": "prepass"
    }
  }
}
