{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "metal_macos",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _488 = _309.world_pos;\n    fa_world_pos = _488;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_488, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _493 = clip;\n        inside = _493.w + (_356 * _493.x);\n        _493.x = (0.5 * _493.x) + ((0.5 * _356) * _493.w);\n        clip = _493;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _7453 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166)\n{\n    float2 _11132;\n    if (_1166.fa_retro_b.z > 0.5)\n    {\n        _11132 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11132 = uv;\n    }\n    return _11132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    bool _2410 = _1166.fa_cl_info.x < 0.0;\n    bool _2417;\n    if (!_2410)\n    {\n        _2417 = _1166.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2417 = _2410;\n    }\n    bool _2425;\n    if (!_2417)\n    {\n        _2425 = _1166.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2425 = _2417;\n    }\n    bool _2432;\n    if (!_2425)\n    {\n        _2432 = _1166.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2432 = _2425;\n    }\n    bool _2439;\n    if (!_2432)\n    {\n        _2439 = _1166.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2439 = _2432;\n    }\n    if (_2439)\n    {\n        return float4(0.0);\n    }\n    float4 _2448 = float4(world_pos, 1.0);\n    float _2454 = dot(_1166.fa_cl_vpw, _2448);\n    if (!(_2454 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2476 = float2(dot(_1166.fa_cl_vpx, _2448), dot(_1166.fa_cl_vpy, _2448)) / float2(_2454);\n    int _2480 = int(_1166.fa_cl_grid.x);\n    int _2484 = int(_1166.fa_cl_grid.y);\n    int param = (int(_1166.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1166.fa_cl_fwd.xyz, world_pos) + _1166.fa_cl_fwd.w, _1166.fa_cl_grid.w) / _1166.fa_cl_grid.w) * _1166.fa_cl_grid.z)), 0, int(_1166.fa_cl_info.y) - 1) * _2484) + clamp(int(floor(((_2476.y * 0.5) + 0.5) * _1166.fa_cl_grid.y)), 0, _2484 - 1)) * _2480)) + clamp(int(floor(((_2476.x * 0.5) + 0.5) * _1166.fa_cl_grid.x)), 0, _2480 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2560 = fa_cluster_texel(param, fa_shadow_smp, _1166, fa_light_tex);\n    return int2(int(_2560.x), int(_2560.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9435 = dot(_1166.fa_ct_fwd.xyz, world_pos) + _1166.fa_ct_fwd.w;\n    float _9438 = fwidth(_9435);\n    bool _9441 = _1166.fa_ct_b.y > 0.5;\n    bool _9448;\n    if (!_9441)\n    {\n        _9448 = _1166.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9448 = _9441;\n    }\n    if (_9448)\n    {\n        fa_rt_slope = fast::min(1.5 * _9438, 0.100000001490116119384765625 * _9435);\n    }\n    fa_cl_ndir = int(_1166.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9463 = fa_cluster_lookup(param, fa_shadow_smp, _1166, fa_light_tex);\n    fa_cl_slot = _9463.x;\n    fa_cl_local = _9463.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10698;\n    if (info.x < 0.0)\n    {\n        _10698 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10698 = info.x;\n    }\n    int _10709 = int(_10698);\n    int param = _10709 + (level0 >> 1);\n    float4 _10716 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10721;\n    if ((level0 & 1) == 0)\n    {\n        _10721 = _10716.xy;\n    }\n    else\n    {\n        _10721 = _10716.zw;\n    }\n    float2 _10739 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10742 = fract(uv);\n    float2 _10756 = fast::min(floor((_10742 * _10739) * float2(0.0078125)), ceil(_10739 * float2(0.0078125)) - float2(1.0));\n    int _10772 = (int(_10721.x) + (int(_10756.y) * int(_10721.y))) + int(_10756.x);\n    int param_1 = (_10709 + 8) + (_10772 >> 2);\n    float4 _10780 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10783 = _10772 & 3;\n    float _10787;\n    if (_10783 == 0)\n    {\n        _10787 = _10780.x;\n    }\n    else\n    {\n        float _10795;\n        if (_10783 == 1)\n        {\n            _10795 = _10780.y;\n        }\n        else\n        {\n            float _10803;\n            if (_10783 == 2)\n            {\n                _10803 = _10780.z;\n            }\n            else\n            {\n                _10803 = _10780.w;\n            }\n            _10795 = _10803;\n        }\n        _10787 = _10795;\n    }\n    float _10817 = fast::max(_10787 - 1.0, 0.0);\n    float _10821 = floor(_10817 * 0.000244140625);\n    float _10826 = _10817 - (_10821 * 4096.0);\n    float _10830 = floor(_10826 * 0.015625);\n    float2 _10846 = fast::max(floor(info.yz * exp2(-_10821)), float2(1.0));\n    return float4((((float2(_10826 - (_10830 * 64.0), _10830) * 136.0) + float2(4.0)) + fast::clamp((_10742 * _10846) - (fast::min(floor(_10756 * exp2(float(level0) - _10821)), ceil(_10846 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10846 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _10899 = dx * info.yz;\n    float2 _10904 = dy * info.yz;\n    float _10908 = dot(_10899, _10899);\n    float _10912 = dot(_10904, _10904);\n    float _10933 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10942 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10908, _10912), fast::max(_10908, _10912) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10933);\n    float _10945 = floor(_10942);\n    weight = _10942 - _10945;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10945);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10945 + 1.0, _10933));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10972 = dx * tap.zw;\n    float2 _10977 = dy * tap.zw;\n    float _10985 = fast::max(length(_10972), length(_10977)) * side;\n    float _10989;\n    if (_10985 > 4.0)\n    {\n        _10989 = 4.0 / _10985;\n    }\n    else\n    {\n        _10989 = 1.0;\n    }\n    return float4(_10972 * _10989, _10977 * _10989);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _11031 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _11037 = fast::min(_11031, float2(128.0) - _11031);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_11037.x, _11037.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _11116 = fa_linear_to_srgb(param);\n        c = _11116;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _11124 = fa_srgb_to_linear(param_1);\n            c = _11124;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _1093;\n    if (bool(i.front_facing))\n    {\n        _1093 = i.world_normal;\n    }\n    else\n    {\n        _1093 = -i.world_normal;\n    }\n    float3 _1116 = fast::normalize(i.world_tangent.xyz - (_1093 * dot(_1093, i.world_tangent.xyz)));\n    float3 _1139 = fast::normalize(((_1116 * m.x) + ((cross(_1093, _1116) * i.world_tangent.w) * m.y)) + (_1093 * m.z));\n    float3 _1142;\n    if (bool(i.front_facing))\n    {\n        _1142 = _1139;\n    }\n    else\n    {\n        _1142 = -_1139;\n    }\n    return _1142;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _11261 = dfdx(i.uv);\n    float2 _11265 = dfdy(i.uv);\n    float4 base_t;\n    if (_1166.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1166.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11261;\n        float2 param_3 = _11265;\n        float param_4 = _1166.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _11261;\n        float2 param_9 = _11265;\n        float4 param_10 = param_5;\n        float param_11 = _1166.fa_vt[0].w;\n        float4 _11305 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11261;\n        float2 param_13 = _11265;\n        float4 param_14 = param_6;\n        float param_15 = _1166.fa_vt[0].w;\n        float4 _11316 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_11305.xy, _11305.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_11316.xy, _11316.zw)), float4(param_7));\n        if (_1166.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1166.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1166.fa_env_horizon.w));\n    }\n    float param_19 = _1166.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11375 = fa_tex_fix(param_21, param_22);\n    float4 _17486 = base_t;\n    _17486.x = _11375.x;\n    _17486.y = _11375.y;\n    _17486.z = _11375.z;\n    base_t = _17486;\n    float4 _11389 = (_17486 * _1166.fa_base_color) * i.vertex_color;\n    float3 _17121 = i.world_normal;\n    float2 _17144 = float2(0.0);\n    if (_1166.fa_maps.z > 0.5)\n    {\n        float2 _11409 = dfdx(i.uv);\n        float2 _11413 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1166.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1166.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11409;\n            float2 param_26 = _11413;\n            float param_27 = _1166.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _11409;\n            float2 param_32 = _11413;\n            float4 param_33 = param_28;\n            float param_34 = _1166.fa_vt[1].w;\n            float4 _11452 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11409;\n            float2 param_36 = _11413;\n            float4 param_37 = param_29;\n            float param_38 = _1166.fa_vt[1].w;\n            float4 _11463 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11452.xy, _11452.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11463.xy, _11463.zw)), float4(param_30));\n            if (_1166.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1166.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1166.fa_env_horizon.w));\n        }\n        float param_42 = _1166.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11522 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11522 * 2.0) - float3(1.0);\n        bool _11529 = _1166.fa_layers_f.w > 0.5;\n        bool _11536;\n        if (_11529)\n        {\n            _11536 = _1166.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11536 = _11529;\n        }\n        if (_11536)\n        {\n            _17144 = m.xy;\n        }\n        else\n        {\n            float3 _11545 = m;\n            float2 _11547 = _11545.xy * _1166.fa_maps.x;\n            float3 _17495 = _11545;\n            _17495.x = _11547.x;\n            _17495.y = _11547.y;\n            m = _17495;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17495;\n            _17121 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11561 = dfdx(i.uv);\n    float2 _11565 = dfdy(i.uv);\n    float4 mrt;\n    if (_1166.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1166.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11561;\n        float2 param_51 = _11565;\n        float param_52 = _1166.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _11561;\n        float2 param_57 = _11565;\n        float4 param_58 = param_53;\n        float param_59 = _1166.fa_vt[2].w;\n        float4 _11604 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11561;\n        float2 param_61 = _11565;\n        float4 param_62 = param_54;\n        float param_63 = _1166.fa_vt[2].w;\n        float4 _11615 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11604.xy, _11604.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11615.xy, _11615.zw)), float4(param_55));\n        if (_1166.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1166.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1166.fa_env_horizon.w));\n    }\n    float param_67 = _1166.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11673 = fa_tex_fix(param_69, param_70);\n    float4 _17499 = mrt;\n    _17499.x = _11673.x;\n    _17499.y = _11673.y;\n    _17499.z = _11673.z;\n    mrt = _17499;\n    float2 _11697 = dfdx(i.uv);\n    float2 _11701 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1166.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1166.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11697;\n        float2 param_74 = _11701;\n        float param_75 = _1166.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _11697;\n        float2 param_80 = _11701;\n        float4 param_81 = param_76;\n        float param_82 = _1166.fa_vt[3].w;\n        float4 _11740 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11697;\n        float2 param_84 = _11701;\n        float4 param_85 = param_77;\n        float param_86 = _1166.fa_vt[3].w;\n        float4 _11751 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11740.xy, _11740.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11751.xy, _11751.zw)), float4(param_78));\n        if (_1166.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1166.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1166.fa_env_horizon.w));\n    }\n    float param_90 = _1166.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11810 = fa_tex_fix(param_92, param_93);\n    float2 _11822 = dfdx(i.uv);\n    float2 _11826 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1166.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1166.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11822;\n        float2 param_97 = _11826;\n        float param_98 = _1166.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _11822;\n        float2 param_103 = _11826;\n        float4 param_104 = param_99;\n        float param_105 = _1166.fa_vt[4].w;\n        float4 _11865 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11822;\n        float2 param_107 = _11826;\n        float4 param_108 = param_100;\n        float param_109 = _1166.fa_vt[4].w;\n        float4 _11876 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11865.xy, _11865.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11876.xy, _11876.zw)), float4(param_101));\n        if (_1166.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1166.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1166.fa_env_horizon.w));\n    }\n    if (_1166.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1166.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11946 = fa_tex_fix(param_115, param_116);\n    float _17126 = _1166.fa_layers_a.x;\n    float _17127 = _1166.fa_layers_a.y;\n    float _17130 = _1166.fa_layers_a.z;\n    float _17129 = _1166.fa_layers_b.w;\n    float _17132 = _1166.fa_layers_c.x;\n    if (_1166.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1166.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _17126 *= _11810.y;\n            _17127 *= _11810.z;\n            _17129 *= occ_t.w;\n        }\n        if (_1166.fa_layers_c.z > 1.5)\n        {\n            _17130 *= mrt.x;\n            _17132 *= mrt.w;\n        }\n    }\n    return Surface{ _11389.xyz, _11389.w, _17121, fast::clamp(_1166.fa_pbr.x * _11673.z, 0.0, 1.0), fast::clamp(_1166.fa_pbr.y * _11673.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1166.fa_maps.y * (_11810.x - 1.0)), _1166.fa_emissive.xyz + (_1166.fa_model_emissive.xyz * _11946), _17126, _17127, _1166.fa_layers_b.xyz, _17129, _17130, _1166.fa_layers_a.w, _17132, _1166.fa_layers_c.y, _1166.fa_layers_d.xyz, _1166.fa_tr_a.x, _1166.fa_tr_a.y, _1166.fa_tr_b.xyz, _1166.fa_tr_a.z, _1166.fa_layers_e.x, _1166.fa_layers_e.y, _1166.fa_layers_e.z, _1166.fa_layers_f.xyz, _1166.fa_layers_e.w, _17144 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14838 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _14843;\n    if ((level0 & 1) == 0)\n    {\n        _14843 = _14838.xy;\n    }\n    else\n    {\n        _14843 = _14838.zw;\n    }\n    float2 _14861 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14875 = fast::min(floor((uv * _14861) * float2(0.0078125)), ceil(_14861 * float2(0.0078125)) - float2(1.0));\n    int _14891 = (int(_14843.x) + (int(_14875.y) * int(_14843.y))) + int(_14875.x);\n    int param_1 = (base_levels + 8) + (_14891 >> 2);\n    float4 _14899 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _14902 = _14891 & 3;\n    float _14906;\n    if (_14902 == 0)\n    {\n        _14906 = _14899.x;\n    }\n    else\n    {\n        float _14914;\n        if (_14902 == 1)\n        {\n            _14914 = _14899.y;\n        }\n        else\n        {\n            float _14922;\n            if (_14902 == 2)\n            {\n                _14922 = _14899.z;\n            }\n            else\n            {\n                _14922 = _14899.w;\n            }\n            _14914 = _14922;\n        }\n        _14906 = _14914;\n    }\n    float _14936 = fast::max(_14906 - 1.0, 0.0);\n    float _14940 = floor(_14936 * 0.000244140625);\n    float _14945 = _14936 - (_14940 * 4096.0);\n    float _14949 = floor(_14945 * 0.015625);\n    float2 _14965 = fast::max(floor(g0.yz * exp2(-_14940)), float2(1.0));\n    return float4(((float2(_14945 - (_14949 * 64.0), _14949) * 136.0) + float2(4.0)) + fast::clamp((uv * _14965) - (fast::min(floor(_14875 * exp2(float(level0) - _14940)), ceil(_14965 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14965);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _15012 = int(_1166.fa_retro_b.w + 0.5);\n    int param = _15012 - 1;\n    float4 _15017 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _15012;\n    float4 _15022 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _15012 + 1;\n    float4 _15027 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _15012 + 2;\n    float4 _15032 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _15012 + 3;\n    float4 _15037 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _15012 + 4;\n    float4 _15042 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _15048 = float4(world, 1.0);\n    float _15055 = dot(_15022, _15048);\n    float3 _15062 = dfdx(world);\n    float3 _15065 = dfdy(world);\n    float2 _15070 = _15037.xy;\n    float2 _15073 = (float3(dot(_15017, _15048), _15055, dot(_15027, _15048)).xz * _15070) + float2(0.5);\n    bool _15077 = any(_15073 < float2(0.0));\n    bool _15084;\n    if (!_15077)\n    {\n        _15084 = any(_15073 > float2(1.0));\n    }\n    else\n    {\n        _15084 = _15077;\n    }\n    if (_15084)\n    {\n        return;\n    }\n    float3 _15090 = _15017.xyz;\n    float3 _15094 = _15027.xyz;\n    float2 _15102 = _15032.yz;\n    float2 _15103 = (float2(dot(_15090, _15062), dot(_15094, _15062)) * _15070) * _15102;\n    float2 _15119 = (float2(dot(_15090, _15065), dot(_15094, _15065)) * _15070) * _15102;\n    float _15123 = dot(_15103, _15103);\n    float _15127 = dot(_15119, _15119);\n    float4 param_6 = _15032;\n    int param_7 = int(_15032.x + 0.5);\n    float2 param_8 = _15073;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_15123, _15127), fast::max(_15123, _15127) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15037.z - 1.0));\n    float4 _15160 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _15165 = _15160.xy - float2(0.5);\n    float2 _15168 = floor(_15165);\n    int2 _15169 = int2(_15168);\n    float2 _15180 = _15165 - _15168;\n    float4 _15187 = fa_emissive_tex.read(uint2(_15169), 0);\n    float4 _15195 = fa_emissive_tex.read(uint2((_15169 + int2(1, 0))), 0);\n    float4 _15203 = fa_emissive_tex.read(uint2((_15169 + int2(0, 1))), 0);\n    float4 _15211 = fa_emissive_tex.read(uint2((_15169 + int2(1))), 0);\n    int2 _15218 = _15169 + int2(int(_15032.w + 0.5), 0);\n    float4 _15220 = fa_emissive_tex.read(uint2(_15218), 0);\n    float4 _15230 = fa_emissive_tex.read(uint2((_15218 + int2(1, 0))), 0);\n    float4 _15240 = fa_emissive_tex.read(uint2((_15218 + int2(0, 1))), 0);\n    float4 _15250 = fa_emissive_tex.read(uint2((_15218 + int2(1))), 0);\n    float _15261 = ((_15187.w * 65280.0) + (_15220.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15270 = ((_15195.w * 65280.0) + (_15230.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15279 = ((_15203.w * 65280.0) + (_15240.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15288 = ((_15211.w * 65280.0) + (_15250.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15295 = _15180.x;\n    float _15303 = _15180.y;\n    float _15306 = _15042.y;\n    float _15321 = 1.0 - smoothstep(0.0, _1166.fa_leaf_b.w, (_15055 - (_15042.x + (mix(mix(_15261, _15270, _15295), mix(_15279, _15288, _15295), _15303) * _15306))) * _15042.z);\n    if (_15321 <= 0.0)\n    {\n        return;\n    }\n    float4 _15332 = float4(_15295);\n    float4 _15342 = float4(_15303);\n    float4 _15343 = mix(mix(_15187, _15195, _15332), mix(_15203, _15211, _15332), _15342);\n    float4 _15360 = mix(mix(_15220, _15230, _15332), mix(_15240, _15250, _15332), _15342);\n    float2 _15370 = float2(1.0) / fast::max(_15070 * _15160.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15408 = (_15360.xy * 2.0) - float2(1.0);\n    float3 _15428 = (fast::normalize(float3(-((mix(_15270 - _15261, _15288 - _15279, _15303) * _15306) / _15370.x), 1.0, -((mix(_15279 - _15261, _15288 - _15270, _15295) * _15306) / _15370.y))) * sqrt(fast::max(1.0 - dot(_15408, _15408), 0.0))) + float3(_15408.x, 0.0, _15408.y);\n    float3 _15453;\n    if (_15037.w > 0.5)\n    {\n        float3 param_10 = _15343.xyz;\n        float param_11 = 1.0;\n        float3 _15460 = fa_tex_fix(param_10, param_11);\n        _15453 = _15460;\n    }\n    else\n    {\n        _15453 = _15343.xyz;\n    }\n    float3 _15466 = float3(_15321);\n    s.albedo = mix(s.albedo, _15453, _15466);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_15090 * _15428.x) + (_15022.xyz * _15428.y)) + (_15094 * _15428.z)), _15466));\n    s.roughness = mix(s.roughness, _15360.z, _15321);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2640 = rect.zw - rect.xy;\n    float2 _2644 = _2640 * atlas;\n    float2 _2648 = ddx * _2644;\n    float2 _2652 = ddy * _2644;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2640)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2648, _2648), dot(_2652, _2652)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2685 = _1166.fa_counts.y < 0.5;\n    bool _2692;\n    if (!_2685)\n    {\n        _2692 = _1166.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2692 = _2685;\n    }\n    if (_2692)\n    {\n        return;\n    }\n    float3 _2698 = dfdx(world_pos);\n    float3 _2701 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2705 = fa_cluster_texel(param, fa_shadow_smp, _1166, fa_light_tex);\n    int _2709 = int(_2705.w);\n    if (_2709 < 1)\n    {\n        return;\n    }\n    int _2719 = int(_1166.fa_counts.y + 0.5);\n    int param_1 = _2719;\n    float4 _2723 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2726 = _2723.yz;\n    int _2730 = int(_2723.w);\n    int param_2 = _2719 + 1;\n    float4 _2735 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2736 = _2735.x;\n    int _2742 = int(_1166.fa_counts.w + 0.5) - 1;\n    int _2746 = int(_2705.z);\n    float3 _3011;\n    for (int k = 0; k < _2709; k++)\n    {\n        int _2759 = _2746 + k;\n        int param_3 = _2730 + (_2759 >> 2);\n        int _2776 = (_2719 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2759 & 3]) * 7);\n        int param_4 = _2776 + 6;\n        float4 _2781 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2781.w + 0.5) >> _2742) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2776;\n        float4 _2796 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2776 + 1;\n        float4 _2801 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2776 + 2;\n        float4 _2806 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2809 = _2796.xyz;\n        float _2814 = dot(_2809, world_pos) + _2796.w;\n        float3 _2816 = _2801.xyz;\n        float _2821 = dot(_2816, world_pos) + _2801.w;\n        float3 _2823 = _2806.xyz;\n        float _2828 = dot(_2823, world_pos) + _2806.w;\n        bool _2833 = abs(_2814) > 0.5;\n        bool _2841;\n        if (!_2833)\n        {\n            _2841 = abs(_2821) > 0.5;\n        }\n        else\n        {\n            _2841 = _2833;\n        }\n        bool _2849;\n        if (!_2841)\n        {\n            _2849 = abs(_2828) > 0.5;\n        }\n        else\n        {\n            _2849 = _2841;\n        }\n        if (_2849)\n        {\n            continue;\n        }\n        float _2864 = fast::clamp(dot(geo_normal, fast::normalize(_2823)) * _2781.z, 0.0, 1.0);\n        if (_2864 <= 0.0)\n        {\n            continue;\n        }\n        float _2884 = (fast::clamp((0.5 - abs(_2828)) * 10.0, 0.0, 1.0) * _2864) * _2781.x;\n        float2 _2892 = float2(_2814 + 0.5, 0.5 - _2821);\n        float2 _2902 = float2(dot(_2809, _2698), dot(_2816, _2698));\n        float2 _2912 = float2(dot(_2809, _2701), dot(_2816, _2701));\n        int param_8 = _2776 + 5;\n        float4 _2917 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2776 + 3;\n        float4 _2922 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2776 + 4;\n        float4 _2927 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2917.xyz;\n        bool _2937 = _2922.z > _2922.x;\n        if (_2937)\n        {\n            float4 param_11 = _2922;\n            float2 param_12 = _2892;\n            float2 param_13 = _2726;\n            float2 param_14 = _2902;\n            float2 param_15 = _2912;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2736 > 0.5) && (_2736 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2963 = fa_dc_to_linear(param_16);\n                float4 _17240 = tx;\n                _17240.x = _2963.x;\n                _17240.y = _2963.y;\n                _17240.z = _2963.z;\n                tx = _17240;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2884 * tex_a) * _2917.w, 0.0, 1.0)));\n        if (_2927.z > _2927.x)\n        {\n            float4 param_17 = _2927;\n            float2 param_18 = _2892;\n            float2 param_19 = _2726;\n            float2 param_20 = _2902;\n            float2 param_21 = _2912;\n            float4 _3007 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2736 > 1.5)\n            {\n                float3 param_22 = _3007.xyz;\n                float3 _3017 = fa_dc_to_srgb(param_22);\n                _3011 = _3017;\n            }\n            else\n            {\n                _3011 = _3007.xyz;\n            }\n            float3 _3026 = (_3011 * 2.0) - float3(1.0);\n            float2 _3031 = _3026.xy * _2781.y;\n            float3 _3053 = (fast::normalize(_2809) * _3031.x) + (fast::normalize(_2816) * _3031.y);\n            float3 _3056 = fast::normalize(normal);\n            normal = fast::normalize(mix(_3056, fast::normalize((_3056 * fast::max(_3026.z, 0.0500000007450580596923828125)) + (_3053 - (_3056 * dot(_3056, _3053)))), float3(fast::clamp(_2884 * (_2937 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _12275 = ix < org.x;\n    bool _12284;\n    if (!_12275)\n    {\n        _12284 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12284 = _12275;\n    }\n    bool _12292;\n    if (!_12284)\n    {\n        _12292 = iz < org.y;\n    }\n    else\n    {\n        _12292 = _12284;\n    }\n    bool _12301;\n    if (!_12292)\n    {\n        _12301 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12301 = _12292;\n    }\n    if (_12301)\n    {\n        return 0.0;\n    }\n    int _12311 = ((ix & 31) * 32) + (iz & 31);\n    int _12316 = base + (_12311 >> 2);\n    float4 _12327 = fa_light_tex.read(uint2(int2(_12316 & 1023, _12316 >> 10)), 0);\n    int _12330 = _12311 & 3;\n    float _12334;\n    if (_12330 == 0)\n    {\n        _12334 = _12327.x;\n    }\n    else\n    {\n        float _12342;\n        if (_12330 == 1)\n        {\n            _12342 = _12327.y;\n        }\n        else\n        {\n            float _12350;\n            if (_12330 == 2)\n            {\n                _12350 = _12327.z;\n            }\n            else\n            {\n                _12350 = _12327.w;\n            }\n            _12342 = _12350;\n        }\n        _12334 = _12342;\n    }\n    return float(y < (_12334 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1166.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12380 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12385 = _12380.xz - float2(0.5);\n    float2 _12388 = floor(_12385);\n    float2 _12392 = _12385 - _12388;\n    int _12396 = int(_12388.x);\n    int _12400 = int(_12388.y);\n    int _12404 = int(_1166.fa_weather3.x);\n    int2 _12412 = int2(int(_1166.fa_weather3.y), int(_1166.fa_weather3.z));\n    int param = _12396;\n    int param_1 = _12400;\n    float _12420 = _12380.y;\n    float param_2 = _12420;\n    int param_3 = _12404;\n    int2 param_4 = _12412;\n    int _12428 = _12396 + 1;\n    int param_5 = _12428;\n    int param_6 = _12400;\n    float param_7 = _12420;\n    int param_8 = _12404;\n    int2 param_9 = _12412;\n    int _12442 = _12400 + 1;\n    int param_10 = _12396;\n    int param_11 = _12442;\n    float param_12 = _12420;\n    int param_13 = _12404;\n    int2 param_14 = _12412;\n    int param_15 = _12428;\n    int param_16 = _12442;\n    float param_17 = _12420;\n    int param_18 = _12404;\n    int2 param_19 = _12412;\n    float _12472 = _12392.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _12472), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _12472), _12392.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1166)\n{\n    return _1166.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _12062 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _12072 = _12062 + float3(dot(_12062, _12062.yzx + float3(33.3300018310546875)));\n    return fract((_12072.x + _12072.y) * _12072.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _12086 = floor(p);\n    float2 _12089 = fract(p);\n    float2 _12097 = (_12089 * _12089) * (float2(3.0) - (_12089 * 2.0));\n    float2 _12102 = mod(_12086, float2(period));\n    float2 _12109 = mod(_12086 + float2(1.0), float2(period));\n    float2 param = _12102;\n    float2 param_1 = float2(_12109.x, _12102.y);\n    float _12121 = _12097.x;\n    float2 param_2 = float2(_12102.x, _12109.y);\n    float2 param_3 = _12109;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12121), mix(fa_hash21(param_2), fa_hash21(param_3), _12121), _12097.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1166)\n{\n    float _12164 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12164 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _12172 = xz * 3.0;\n    float2 _12178 = mod(floor(_12172), float2(3840.0));\n    float2 param = _12178 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _12196 = fract(_12172) - float2(0.5);\n    float2 param_1 = _12178 + float2(3.0);\n    float2 param_2 = _12178 + float2(29.0);\n    float2 _12214 = _12196 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _12178 + float2(17.0);\n    float _12226 = fract((_1166.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _12229 = length(_12214);\n    float _12234 = _12229 - (_12226 * 0.3499999940395355224609375);\n    return (_12214 / float2(fast::max(_12229, 9.9999997473787516355514526367188e-05))) * ((sin(_12234 * 70.0) * (((1.0 - _12226) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12234)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_12196.x), abs(_12196.y))))) * _12164);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _12488 = fast::clamp(_1166.fa_weather.x, 0.0, 1.0);\n    float wet = _12488;\n    float _12492 = fast::clamp(_1166.fa_weather.y, 0.0, 1.0);\n    float snow = _12492;\n    float _12496 = fast::clamp(_1166.fa_weather.w, 0.0, 1.0);\n    float pud = _12496;\n    if (((_12488 <= 0.0) && (_12492 <= 0.0)) && (_12496 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12514 = 1.0 - fa_shelter(param, fa_shadow_smp, _1166, fa_light_tex, fa_world_pos);\n    float _12516 = wet;\n    float _12517 = _12516 * _12514;\n    wet = _12517;\n    float _12519 = snow;\n    float _12520 = _12519 * _12514;\n    snow = _12520;\n    float _12522 = pud;\n    float _12523 = _12522 * _12514;\n    pud = _12523;\n    if (((_12517 <= 0.0) && (_12520 <= 0.0)) && (_12523 <= 0.0))\n    {\n        return;\n    }\n    float3 _12538 = s.normal;\n    float _12542 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12538).y);\n    float _12545 = s.metallic;\n    float _12547 = 1.0 - fast::clamp(_12545, 0.0, 1.0);\n    float _12551 = 1.0 - _12542;\n    float _12552 = wet * _12551;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12552) * _12547));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12552);\n    float _12575 = (0.300000011920928955078125 * _12552) * _12547;\n    if (_12575 > s.clearcoat)\n    {\n        s.clearcoat = _12575;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12588;\n    if (pud > 0.0)\n    {\n        _12588 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12588 = 0.0;\n    }\n    if (_12588 > 0.0)\n    {\n        float2 _12606 = fa_world_pos.xz + fa_weather_origin(_1166);\n        float2 param_1 = _12606 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12606 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12638 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12588) * _12551;\n        if (_12638 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12638));\n            float _12653 = fast::clamp(_1166.fa_weather2.x, 0.0, 1.0);\n            if (_12653 > 0.0)\n            {\n                float2 param_5 = _12606;\n                float param_6 = _12653;\n                float param_7 = fa_footprint;\n                float2 _12665 = fa_ripples(param_5, param_6, param_7, _1166);\n                n += (float3(_12665.x, 0.0, _12665.y) * _12638);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12638));\n            s.metallic *= (1.0 - _12638);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12638);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12638);\n            s.clearcoat = fast::max(s.clearcoat, _12638);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1166.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12542 * 0.949999988079071044921875));\n    s.metallic *= _12551;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12542);\n    s.clearcoat *= _12551;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _11070)\n{\n    if (alpha < _11070.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166)\n{\n    float _1172;\n    if (gl_FragCoord.x >= _1166.fa_stereo_px.x)\n    {\n        _1172 = _1166.fa_stereo_px.x;\n    }\n    else\n    {\n        _1172 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_1172, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166)\n{\n    if (_1166.fa_gi.w != 0.0)\n    {\n        float _1200 = fa_dither_noise(gl_FragCoord, _1166);\n        bool _1203;\n        if (_1166.fa_gi.w > 0.0)\n        {\n            _1203 = _1200 >= _1166.fa_gi.w;\n        }\n        else\n        {\n            _1203 = _1200 < (-_1166.fa_gi.w);\n        }\n        if (_1203)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _13366 = float(3 << rootLevel);\n    float span = _13366;\n    float3 _13372 = floor(rel / float3(_13366));\n    bool _13375 = any(_13372 < float3(0.0));\n    bool _13383;\n    if (!_13375)\n    {\n        _13383 = any(_13372 >= dims);\n    }\n    else\n    {\n        _13383 = _13375;\n    }\n    if (_13383)\n    {\n        return 0;\n    }\n    int _13403 = int((_13372.x + (dims.x * (_13372.y + (dims.y * _13372.z)))) + 0.5);\n    int param = base + (_13403 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_13403 & 3]);\n    float3 org = _13372 * span;\n    int _13421 = rootLevel + 2;\n    for (int k = 0; (k < _13421) && (code > 0); k++)\n    {\n        float _13434 = span;\n        float _13435 = _13434 * 0.5;\n        span = _13435;\n        float3 _13437 = org;\n        float3 _13442 = step(_13437 + float3(_13435), rel);\n        org = _13437 + (_13442 * _13435);\n        int _13460 = int(((_13442.x + (2.0 * _13442.y)) + (4.0 * _13442.z)) + 0.5);\n        int param_1 = (base + code) + (_13460 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_13460 & 3]);\n    }\n    int _13477;\n    if (code < 0)\n    {\n        _13477 = -code;\n    }\n    else\n    {\n        _13477 = 0;\n    }\n    return _13477;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6559 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6562 = _6559.x;\n    float _6564 = _6559.z;\n    float2 e = float2(_6562, _6564);\n    if (_6559.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6564)) * ((_6562 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6562)) * ((_6564 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13492 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13500 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13508 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _13512 = fast::max(_13492.w, 9.9999997473787516355514526367188e-05);\n    float3 _13520 = (fa_world_pos - _13492.xyz) / float3(_13512);\n    int _13527 = region + int(_13508.x + 0.5);\n    int param_3 = _13527;\n    float3 param_4 = _13520;\n    float3 param_5 = _13500.xyz;\n    int param_6 = int(_13500.w + 0.5);\n    int _13541 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_13541 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13555 = _13520 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13559 = _13527 + _13541;\n    int param_7 = _13559;\n    float4 _13561 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _13565 = _13561.x < 0.0;\n    int _13568;\n    if (_13565)\n    {\n        _13568 = min(int(_13561.y + 0.5), 8);\n    }\n    else\n    {\n        _13568 = 1;\n    }\n    float _13582 = 0.3257350027561187744140625 * n.y;\n    float _13586 = 0.3257350027561187744140625 * n.z;\n    float _13590 = 0.3257350027561187744140625 * n.x;\n    float _13597 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13604 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13613 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13620 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13633 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13643 = 8 + int(_13508.w);\n    int _13655;\n    float _13811;\n    float _13824;\n    float _13838;\n    for (int i = 0; i < _13568; i++)\n    {\n        if (_13565)\n        {\n            int param_8 = (_13559 + 1) + (i / 4);\n            _13655 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _13655 = _13541;\n        }\n        float4 brick = _13561;\n        if (_13565)\n        {\n            int param_9 = _13527 + _13655;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _13688 = int(brick.x + 0.5);\n        int _13691 = _13688 & 15;\n        float _13695 = float(1 << _13691);\n        bool _13698 = !_13565;\n        bool _13704;\n        if (_13698)\n        {\n            _13704 = (_13688 & 16) != 0;\n        }\n        else\n        {\n            _13704 = _13698;\n        }\n        bool _13708 = (_13688 & 32) != 0;\n        float3 spot = _13520;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13565)\n        {\n            float3 _13717 = spot;\n            float3 _13726 = fast::clamp(_13717, brick.yzw, brick.yzw + float3(3.0 * _13695));\n            float _13733 = 1.0 - (length(_13717 - _13726) / _13695);\n            within = _13733;\n            spot = _13726;\n            if (!(_13733 > 0.0))\n            {\n                continue;\n            }\n            float _13743 = 1.0 - within;\n            pull = within / fast::max(_13743 * _13743, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13512 * _13695;\n            info.x = float(_13691);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13770 = (spot - brick.yzw) / float3(_13695);\n        float3 _13773 = floor(_13770);\n        float3 _13774 = fast::clamp(_13773, float3(0.0), float3(2.0));\n        float3 _13779 = fast::clamp(_13770 - _13774, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13643; k++)\n        {\n            float _13797 = float(k & 1);\n            float _13801 = float((k >> 1) & 1);\n            float _13805 = float((k >> 2) & 1);\n            if (_13797 > 0.5)\n            {\n                _13811 = _13779.x;\n            }\n            else\n            {\n                _13811 = 1.0 - _13779.x;\n            }\n            if (_13801 > 0.5)\n            {\n                _13824 = _13779.y;\n            }\n            else\n            {\n                _13824 = 1.0 - _13779.y;\n            }\n            if (_13805 > 0.5)\n            {\n                _13838 = _13779.z;\n            }\n            else\n            {\n                _13838 = 1.0 - _13779.z;\n            }\n            float w = (_13811 * _13824) * _13838;\n            float3 _13852 = _13774 + float3(_13797, _13801, _13805);\n            int _13865 = int(((_13852.x + (4.0 * _13852.y)) + (16.0 * _13852.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13527 + _13655) + 1) + (_13865 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _13885 = int(blocks[_13865 & 3]);\n            if (_13885 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13885 < 0))\n            {\n                continue;\n            }\n            float2 _13912 = float2(float(_13885 % 102) * 10.0, 1024.0 + (float(_13885 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13708)\n            {\n                float2 param_11 = _13912 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13935 = ((_13555 - (brick.yzw + (_13852 * _13695))) * _13512) - moved;\n            float _13938 = length(_13935);\n            if (_13938 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13947 = _13935 / float3(_13938);\n                float _13954 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13947, n)) * 0.5);\n                w *= (_13954 * _13954);\n                if (!_13704)\n                {\n                    float3 param_12 = _13947;\n                    float2 param_13 = (_13912 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13975 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _13982 = fast::min(_13938 / _13508.y, 1.0);\n                    float _13985 = _13975.x;\n                    if (_13982 > _13985)\n                    {\n                        float _13998 = fast::max(_13975.y - (_13985 * _13985), 0.0);\n                        float _14003 = _13982 - _13985;\n                        float _14012 = _13998 / fast::max(_13998 + (_14003 * _14003), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14012 * _14012) * _14012);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13912 + float2(0.5, 10.5);\n            float4 _14032 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13912 + float2(1.5, 10.5);\n            float4 _14037 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13912 + float2(2.5, 10.5);\n            float4 _14042 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13912 + float2(3.5, 10.5);\n            float4 _14047 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13912 + float2(4.5, 10.5);\n            float4 _14052 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13912 + float2(5.5, 10.5);\n            float4 _14057 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13912 + float2(6.5, 10.5);\n            here += ((((((((((_14032.xyz * 0.2820948064327239990234375) + (float3(_14032.w, _14037.xy) * _13582)) + (float3(_14037.zw, _14042.x) * _13586)) + (_14042.yzw * _13590)) + (_14047.xyz * _13597)) + (float3(_14047.w, _14052.xy) * _13604)) + (float3(_14052.zw, _14057.x) * _13613)) + (_14057.yzw * _13620)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13633)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14148 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14148 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14148 / total));\n        weights += _14148;\n        if (_13698 || (_14148 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13773, float3(1.0)), 2.0);\n        }\n        if (_13565 && (_14148 > strongest))\n        {\n            strongest = _14148;\n            spacing = _13512 * _13695;\n            info.x = float(_13691);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13508.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _14222 = !moving;\n    bool _14229;\n    if (_14222)\n    {\n        _14229 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14229 = _14222;\n    }\n    if (_14229)\n    {\n        return;\n    }\n    float4 _14234 = slot;\n    float _14236 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14234;\n    spacing = _14236;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _14245 = left * layer.w;\n    bool _14248 = !(left > 0.001000000047497451305389404296875);\n    bool _14255;\n    if (!_14248)\n    {\n        _14255 = !(_14245 > 0.0);\n    }\n    else\n    {\n        _14255 = _14248;\n    }\n    if (_14255)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14245);\n    left -= _14245;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _14273 = int(_1166.fa_pv.x + 0.5);\n    int _14278 = int(_1166.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14278) && (i < 8); i++)\n    {\n        int param = _14273;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14320 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _14320;\n        if (!(_14320.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14278 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _7379 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7387 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7390 = int(_7379);\n    int _7393 = int(_7387);\n    float _7403 = _7387 - float(_7393);\n    int _7457 = (_7390 * 9) + _7393;\n    int _7477 = ((_7390 + 1) * 9) + _7393;\n    return mix(mix(_7453[_7457], _7453[_7457 + 1], _7403), mix(_7453[_7477], _7453[_7477 + 1], _7403), _7379 - float(_7390));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _17030 = false;\n    float _17031 = 1.0;\n    float _17032 = 1.0;\n    float _17033 = 1.0;\n    float _17034 = 0.0;\n    float _17035 = 0.0;\n    float _17036 = 0.0;\n    float _17037 = 0.0;\n    float _17039 = 1.0;\n    bool _17040 = false;\n    float3 _17041 = float3(0.0);\n    float _17042 = 1.0;\n    float _17043 = 1.0;\n    float _17044 = 1.0;\n    float _17045 = 0.0;\n    float _17046 = 0.0;\n    float3 _17047 = float3(1.0, 0.0, 0.0);\n    float3 _17048 = float3(0.0, 0.0, 1.0);\n    float _17049 = 1.0;\n    float _17050 = 1.0;\n    bool _17051 = false;\n    float _17052 = 0.0;\n    float3 _17053 = float3(1.0, 0.0, 0.0);\n    float _17054 = 0.0;\n    float _17055 = 0.0;\n    float3 _17056 = float3(1.0);\n    float _17057 = 0.0;\n    float _7536 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7540 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7545 = (_7536 != 1.0) || (_7540 != 1.5);\n    bool _7553;\n    if (!_7545)\n    {\n        _7553 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7553 = _7545;\n    }\n    if (_7553)\n    {\n        float _7561 = (_7540 - 1.0) / (_7540 + 1.0);\n        f0 = mix(fast::min(float3(_7561 * _7561) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7536, s.albedo, float3(metallic));\n        _17031 = mix(_7536, 1.0, metallic);\n        _17030 = true;\n    }\n    float _7588 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7588 > 0.0)\n    {\n        float _7596 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17034 = _7588;\n        _17035 = _7596;\n        float _7603 = _7596 * _7596;\n        _17036 = _7603;\n        _17037 = _7603 * _7603;\n        float _7615 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17039 = _7615;\n        _17032 = 1.0 - (_7588 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7615, 0.0, 1.0), 5.0))));\n        _17030 = true;\n    }\n    float3 _7634 = fast::max(s.sheen_color, float3(0.0));\n    float _7643 = fast::max(_7634.x, fast::max(_7634.y, _7634.z));\n    if (_7643 > 0.0)\n    {\n        float _7651 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17040 = true;\n        _17041 = _7634;\n        _17042 = _7651;\n        _17043 = _7651 * _7651;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7651;\n        float _7668 = fa_sheen_albedo(param, param_1);\n        _17045 = _7668;\n        _17044 = 1.0 - fast::min(_7643 * _7668, 1.0);\n        _17030 = true;\n    }\n    _17033 = _17032 * _17044;\n    float _7687 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7687 != 0.0)\n    {\n        float3 _7702 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7702;\n        if (dot(_7702, _7702) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7718 = t;\n        float3 _7719 = fast::normalize(_7718);\n        t = _7719;\n        float3 _7744 = fast::normalize((_7719 * cos(s.anisotropy_rotation)) + ((cross(n, _7719) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17047 = _7744;\n        _17048 = cross(n, _7744);\n        float _7754 = roughness * roughness;\n        float _7760 = mix(_7754, 1.0, _7687 * _7687);\n        bool _7762 = _7687 > 0.0;\n        _17049 = _7762 ? _7760 : _7754;\n        _17050 = _7762 ? _7754 : _7760;\n        _17046 = _7687;\n        _17030 = true;\n    }\n    float _7779 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7779 > 0.0)\n    {\n        float3 _7794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7794;\n        if (dot(_7794, _7794) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7809 = t_1;\n        float3 _7810 = fast::normalize(_7809);\n        t_1 = _7810;\n        float3 _7819 = cross(n, _7810) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17053 = fast::normalize((t_1 * s.hair_flow.x) + (_7819 * s.hair_flow.y));\n        }\n        else\n        {\n            _17053 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7819 * sin(s.anisotropy_rotation)));\n        }\n        _17051 = true;\n        _17052 = _7779;\n        _17054 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _17055 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17056 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _17057 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7779;\n        _17030 = true;\n    }\n    return FaLayers{ short(_17030), _17031, _17032, _17033, _17034, _17035, _17036, _17037, i.world_normal, _17039, short(_17040), _17041, _17042, _17043, _17044, _17045, _17046, _17047, _17048, _17049, _17050, short(_17051), _17052, _17053, _17054, _17055, _17056, _17057 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1166, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1166.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6539 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6539;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1166)\n{\n    return 1.0 + (3.0 * fast::clamp(_1166.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1166, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _7191 = (1.0 - _1166.fa_rpa_tile.w) - _1166.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _7196 = _1166.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_7191 > 0.0005000000237487256526947021484375)\n    {\n        if (_7196)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1166.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1166, fa_env_smp, fa_probe_atlas) * _7191;\n            }\n        }\n        else\n        {\n            amb = _1166.fa_ambient.xyz * _7191;\n        }\n    }\n    bool _7246 = _1166.fa_rpa_tile.w > 0.0;\n    if (_7246)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1166.fa_rpa_tile.xy;\n            float param_4 = _1166.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1166, fa_env_smp, fa_probe_atlas) * _1166.fa_rpa_tile.w);\n        }\n    }\n    bool _7277 = _1166.fa_rpb_tile.w > 0.0;\n    if (_7277)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1166.fa_rpb_tile.xy;\n            float param_7 = _1166.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1166, fa_env_smp, fa_probe_atlas) * _1166.fa_rpb_tile.w);\n        }\n    }\n    if ((_7196 || _7246) || _7277)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1166);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12753 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _12758 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _12763 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _12768 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _12771 = _12768.z < 0.5;\n    bool _12779;\n    if (!_12771)\n    {\n        _12779 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12779 = _12771;\n    }\n    if (_12779)\n    {\n        return float3(0.0);\n    }\n    float _12786 = fast::max(_12753.w, 9.9999997473787516355514526367188e-05);\n    float3 _12789 = _12758.xyz;\n    float3 _12793 = _12753.xyz;\n    float3 _12797 = (fa_world_pos - _12793) / float3(_12786);\n    float3 _12806 = fast::min(_12797 + float3(0.5), (_12789 - float3(0.5)) - _12797);\n    float _12815 = fast::min(_12806.x, fast::min(_12806.y, _12806.z));\n    if (!(_12815 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12830 = _12789 - float3(1.0);\n    float3 _12831 = fast::clamp(_12797, float3(0.0), _12830);\n    float3 _12839 = fast::min(floor(_12831), fast::max(_12789 - float3(2.0), float3(0.0)));\n    float3 _12843 = _12831 - _12839;\n    float3 _12854 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12786));\n    int _12859 = int(_12763.y + 0.5);\n    float _12864 = 0.3257350027561187744140625 * n.y;\n    float _12868 = 0.3257350027561187744140625 * n.z;\n    float _12872 = 0.3257350027561187744140625 * n.x;\n    float _12879 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12886 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12895 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12902 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12915 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12922 = 8 + int(_12768.w);\n    float _12949;\n    float _12962;\n    float _12976;\n    for (int k = 0; k < _12922; k++)\n    {\n        float _12935 = float(k & 1);\n        float _12939 = float((k >> 1) & 1);\n        float _12943 = float((k >> 2) & 1);\n        if (_12935 > 0.5)\n        {\n            _12949 = _12843.x;\n        }\n        else\n        {\n            _12949 = 1.0 - _12843.x;\n        }\n        if (_12939 > 0.5)\n        {\n            _12962 = _12843.y;\n        }\n        else\n        {\n            _12962 = 1.0 - _12843.y;\n        }\n        if (_12943 > 0.5)\n        {\n            _12976 = _12843.z;\n        }\n        else\n        {\n            _12976 = 1.0 - _12843.z;\n        }\n        float _12986 = (_12949 * _12962) * _12976;\n        if (!(_12986 > 0.0))\n        {\n            continue;\n        }\n        float3 _12999 = fast::min(_12839 + float3(_12935, _12939, _12943), _12830);\n        int _13019 = int(((_12763.x + _12999.x) + (_12758.x * (_12999.y + (_12758.y * _12999.z)))) + 0.5);\n        float2 _13033 = float2(float(_13019 % _12859) * 10.0, 1024.0 + (float(_13019 / _12859) * 11.0));\n        float2 param_4 = _13033 + float2(9.5, 10.5);\n        float4 _13041 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _13044 = _13041.y < 0.5;\n        bool _13053;\n        if (!_13044)\n        {\n            _13053 = _13041.x > _12768.y;\n        }\n        else\n        {\n            _13053 = _13044;\n        }\n        if (_13053)\n        {\n            continue;\n        }\n        float3 _13065 = _12854 - (_12793 + (_12999 * _12786));\n        float _13068 = length(_13065);\n        float3 _13074 = _13065 / float3(fast::max(_13068, 9.9999997473787516355514526367188e-05));\n        float _13084 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_13074, n) + 1.0) * 0.5);\n        float w = _12986 * (_13084 * _13084);\n        float3 param_5 = _13074;\n        float2 param_6 = (_13033 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _13103 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _13110 = _13068 / fast::max(_12763.z, 9.9999997473787516355514526367188e-05);\n        float _13113 = _13103.x;\n        if (_13110 > _13113)\n        {\n            float _13126 = fast::max(_13103.y - (_13113 * _13113), 0.0);\n            float _13131 = _13110 - _13113;\n            float _13140 = _13126 / fast::max(_13126 + (_13131 * _13131), 9.9999999600419720025001879548654e-13);\n            w *= ((_13140 * _13140) * _13140);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _13033 + float2(0.5, 10.5);\n        float2 param_8 = _13033 + float2(1.5, 10.5);\n        float2 param_9 = _13033 + float2(2.5, 10.5);\n        float2 param_10 = _13033 + float2(3.5, 10.5);\n        float2 param_11 = _13033 + float2(4.5, 10.5);\n        float2 param_12 = _13033 + float2(5.5, 10.5);\n        float2 param_13 = _13033 + float2(6.5, 10.5);\n        float2 param_14 = _13033 + float2(7.5, 10.5);\n        float2 param_15 = _13033 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12864)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12868)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12872)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12879)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12886)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12895)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12902)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12915)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12815 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13263;\n    if (_1166.fa_gi.z > 0.5)\n    {\n        _13263 = _12768.x;\n    }\n    else\n    {\n        _13263 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12763.w * _13263);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _13283 = _1166.fa_stereo_px.x > 0.0;\n    bool _13291;\n    if (_13283)\n    {\n        _13291 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n    }\n    else\n    {\n        _13291 = _13283;\n    }\n    float4 _13292;\n    if (_13291)\n    {\n        _13292 = _1166.fa_camera_pos_r;\n    }\n    else\n    {\n        _13292 = _1166.fa_camera_pos;\n    }\n    float3 _13304 = fast::normalize(_13292.xyz - fa_world_pos);\n    int _13309 = int(_1166.fa_gi.x + 0.5);\n    int _13314 = int(_1166.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13314) && (k < 8); k++)\n    {\n        int param = _13309 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13304;\n        float3 _13339 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1166, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _13344 = param_3 * left;\n        acc += (_13339 * _13344);\n        left -= _13344;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14657 = 1.0 - fa_pv_cover;\n    float left = _14657;\n    if ((_1166.fa_gi.y > 0.5) && (_14657 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14672 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14672;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1166, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1166.fa_gi_px.x > 0.5)\n    {\n        float4 _14713 = float4(fa_world_pos, 1.0);\n        float2 _14732 = float2(dot(_1166.fa_ct_vpx, _14713), dot(_1166.fa_ct_vpy, _14713)) / float2(fast::max(dot(_1166.fa_ct_vpw, _14713), 9.9999997473787516355514526367188e-05));\n        float _14741;\n        if (_1166.fa_ct_a.y > 0.5)\n        {\n            _14741 = (_14732.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14741 = 0.5 - (_14732.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14732.x * 0.5) + 0.5, _14741) * _1166.fa_ct_a.zw), int2(0), int2(_1166.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1166.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1166.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1166, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1166.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1166.fa_cl_info.x) + int(_1166.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1166, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1166)\n{\n    return li * ((_1166.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _9365;\n    if (fa_lm.z > 0.5)\n    {\n        _9365 = 0.0;\n    }\n    else\n    {\n        _9365 = (1.0 - fast::clamp(_1166.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9381 = _1166.fa_gi_px.y > 0.5;\n    if ((_9365 >= 1.0) && (!_9381))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1166) + 3;\n    float4 _9396 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _9411;\n    if (_9381)\n    {\n        _9411 = (int(_9396.y + 0.5) & (int(_1166.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9411 = _9381;\n    }\n    if (_9411)\n    {\n        return 0.0;\n    }\n    bool _9416 = _9365 < 1.0;\n    bool _9422;\n    if (_9416)\n    {\n        _9422 = _9396.w > 0.5;\n    }\n    else\n    {\n        _9422 = _9416;\n    }\n    return _9422 ? _9365 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1166) + 3;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1166) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1166);\n    float3 _9684 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n    int param_2 = li;\n    float3 _9690;\n    if (fa_light_type(param_2, fa_shadow_smp, _1166, fa_light_tex) < 0.5)\n    {\n        _9690 = fast::normalize(_9684);\n    }\n    else\n    {\n        _9690 = fast::normalize(_9684 - world_pos);\n    }\n    float3 _9705;\n    if (dot(gn, _9690) < 0.0)\n    {\n        _9705 = -gn;\n    }\n    else\n    {\n        _9705 = gn;\n    }\n    return _9705;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1453 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1466 = abs(_1453 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1472 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1472 * 4096.0), _1472);\n    float2 param_1 = fract(_1453);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1466.x, _1466.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1607 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1620 = (c - (ru * hx)) - p;\n        float3 _1626 = ru * (2.0 * hx);\n        float _1632 = fast::max(dot(_1626, _1626), 9.9999999392252902907785028219223e-09);\n        float _1636 = dot(_1620, _1626);\n        float t = fast::clamp((-_1636) / _1632, 0.0, 1.0);\n        if (_1607)\n        {\n            float _1651 = dot(r, _1626);\n            float _1657 = _1632 - (_1651 * _1651);\n            if (abs(_1657) > (9.9999997473787516355514526367188e-06 * _1632))\n            {\n                t = fast::clamp(((dot(r, _1620) * _1651) - _1636) / _1657, 0.0, 1.0);\n            }\n        }\n        return (p + _1620) + (_1626 * t);\n    }\n    float3 q = p;\n    float _1689 = dot(r, axis);\n    bool _1696;\n    if (_1607)\n    {\n        _1696 = abs(_1689) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1696 = _1607;\n    }\n    if (_1696)\n    {\n        float _1706 = dot(c - p, axis) / _1689;\n        if (_1706 > 0.0)\n        {\n            q = p + (r * _1706);\n        }\n    }\n    float3 _1719 = q - c;\n    float2 xy = float2(dot(_1719, ru), dot(_1719, uu));\n    if (shape > 0.5)\n    {\n        float _1734 = length(xy);\n        if (_1734 > hx)\n        {\n            xy *= (hx / _1734);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _1220 = abs(d);\n    float _1222 = _1220.x;\n    float _1224 = _1220.y;\n    bool _1225 = _1222 >= _1224;\n    bool _1233;\n    if (_1225)\n    {\n        _1233 = _1222 >= _1220.z;\n    }\n    else\n    {\n        _1233 = _1225;\n    }\n    int _1234;\n    if (_1233)\n    {\n        _1234 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1247;\n        if (_1224 >= _1220.z)\n        {\n            _1247 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1247 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1234 = _1247;\n    }\n    return _1234;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1527 = dot(d, right);\n    float _1531 = dot(d, up);\n    float _1542;\n    if (((_1527 * _1527) + (_1531 * _1531)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1542 = precise::atan2(_1531, _1527) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1542 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1542 - floor(_1542)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1772 = fa_light_base(param, _1166);\n    bool _1776 = _1166.fa_ambient.w > 4.5;\n    int param_1 = _1772;\n    float4 _1780 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1772 + 1;\n    float4 _1785 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1788 = _1785.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1798 = _1776 && (_1788 > 2.5);\n    fa_light_is_area = _1798;\n    bool _1800 = _1788 < 0.5;\n    float3 l;\n    if (_1800)\n    {\n        l = fast::normalize(_1780.xyz);\n        if (_1776)\n        {\n            int param_3 = _1772 + 6;\n            float4 _1814 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1816 = _1814.z;\n            if (_1816 > 0.5)\n            {\n                int param_4 = _1772 + 4;\n                float4 _1824 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1772 + 5;\n                float4 _1829 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1850 = _1816 < 1.5;\n                bool _1857;\n                if (!_1850)\n                {\n                    _1857 = _1816 > 2.5;\n                }\n                else\n                {\n                    _1857 = _1850;\n                }\n                if (_1857)\n                {\n                    float2 param_6 = _1814.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1824.xyz) * _1824.w, (-dot(world_pos, _1829.xyz)) * _1829.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1816 > 1.5)\n                {\n                    int param_8 = _1772 + 7;\n                    int param_9 = _1772 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1814.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1897 = _1780.xyz;\n        float3 _1899 = _1897 - world_pos;\n        float3 to_light = _1899;\n        float _1902 = length(_1899);\n        float reach = _1902;\n        bool front = true;\n        if (_1798)\n        {\n            int param_14 = _1772 + 7;\n            reach = fast::max(_1902 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1772 + 4;\n            float4 _1925 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1772 + 5;\n            float4 _1930 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1772 + 6;\n            float4 _1935 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1936 = _1935.w;\n            int param_18 = _1772 + 2;\n            float3 _1943 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1945 = _1936 > 1.5;\n            bool _1953;\n            if (!_1945)\n            {\n                _1953 = dot(_1943, to_light) < 0.0;\n            }\n            else\n            {\n                _1953 = _1945;\n            }\n            front = _1953;\n            float3 r = float3(0.0);\n            bool _1958 = _1166.fa_stereo_px.x > 0.0;\n            bool _1966;\n            if (_1958)\n            {\n                _1966 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n            }\n            else\n            {\n                _1966 = _1958;\n            }\n            float4 _1967;\n            if (_1966)\n            {\n                _1967 = _1166.fa_camera_pos_r;\n            }\n            else\n            {\n                _1967 = _1166.fa_camera_pos;\n            }\n            float3 _1980 = _1967.xyz - world_pos;\n            bool _1984 = dot(n, n) > 0.5;\n            bool _1992;\n            if (_1984)\n            {\n                _1992 = dot(_1980, _1980) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1992 = _1984;\n            }\n            if (_1992)\n            {\n                r = reflect(-fast::normalize(_1980), fast::normalize(n));\n            }\n            float3 param_19 = _1897;\n            float3 param_20 = _1943;\n            float3 param_21 = _1925.xyz;\n            float3 param_22 = _1930.xyz;\n            float param_23 = _1925.w;\n            float param_24 = _1930.w;\n            float param_25 = _1936;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _2028 = length(to_light);\n        dist = _2028;\n        l = to_light / float3(fast::max(_2028, 9.9999997473787516355514526367188e-05));\n        float _2042 = reach / fast::max(_1780.w, 0.001000000047497451305389404296875);\n        float _2048 = fast::clamp(1.0 - (_2042 * _2042), 0.0, 1.0);\n        float _2050;\n        if (front)\n        {\n            _2050 = _2048 * _2048;\n        }\n        else\n        {\n            _2050 = 0.0;\n        }\n        atten = _2050;\n        bool _2061 = _1788 < 2.5;\n        if ((_1788 > 1.5) && _2061)\n        {\n            int param_28 = _1772 + 2;\n            float4 _2069 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _2079 = _2069.w;\n            int param_29 = _1772 + 3;\n            float4 _2084 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _2085 = _2084.x;\n            float cos_inner = _2085;\n            if (_2085 > 1.5)\n            {\n                cos_inner = mix(_2079, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2079, cos_inner, dot(-l, fast::normalize(_2069.xyz)));\n        }\n        if (_1776 && (_1788 < 1.5))\n        {\n            int param_30 = _1772 + 6;\n            float4 _2109 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_2109.z > 0.5)\n            {\n                float3 _2117 = -to_light;\n                int param_31 = _1772 + 4;\n                int param_32 = _1772 + 5;\n                float3 _2131 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2135 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2144 = float3(dot(_2117, _2131), dot(_2117, _2135), dot(_2117, cross(_2131, _2135)));\n                float3 param_33 = _2144;\n                int _2148 = fa_cube_face(param_33);\n                int param_34 = _2148;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2175 = float2(dot(_2144, cross(param_35, param_36)), dot(_2144, param_36)) / float2(fast::max(dot(_2144, param_35), 9.9999997473787516355514526367188e-05));\n                int _2179 = _2148 / 3;\n                float2 param_37 = _2109.xy + (float2(float(_2148 - (_2179 * 3)), float(_2179)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _2175.x), 0.5 - (0.5 * _2175.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1772 + 7;\n            float4 _2209 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_2209.z > 0.5)\n            {\n                int param_40 = _1772 + 2;\n                int param_41 = _1772 + 4;\n                int param_42 = _1772 + 5;\n                float2 param_43 = _2209.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1776 && _2061)\n            {\n                int param_48 = _1772 + 6;\n                float4 _2256 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1772 + 7;\n                float4 _2261 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _2264 = _2256.z > 0.5;\n                bool _2271;\n                if (!_2264)\n                {\n                    _2271 = _2261.z > 0.5;\n                }\n                else\n                {\n                    _2271 = _2264;\n                }\n                if (_2271)\n                {\n                    int param_50 = _1772 + 2;\n                    float4 _2278 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2282 = fast::normalize(_2278.xyz);\n                    int param_51 = _1772 + 4;\n                    float4 _2287 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1772 + 5;\n                    float4 _2292 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_2264)\n                    {\n                        float3 _2300 = -to_light;\n                        float _2307 = _2278.w;\n                        float _2323 = 0.5 / fast::max(dot(_2300, _2282) * (sqrt(fast::max(1.0 - (_2307 * _2307), 0.0)) / fast::max(_2307, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _2256.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2300, _2287.xyz) * _2323), 0.5 - (dot(_2300, _2292.xyz) * _2323));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_2261.z > 0.5)\n                    {\n                        float2 param_55 = _2261.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2282;\n                        float3 param_58 = _2287.xyz;\n                        float3 param_59 = _2292.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17018 = _1785.xyz * atten;\n    if (_1776)\n    {\n        _17018 *= fa_light_tint;\n    }\n    int _2392;\n    if (_1800)\n    {\n        _2392 = 0;\n    }\n    else\n    {\n        _2392 = ((_1788 > 1.5) && (_1788 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _17018, atten, 1.0, dist, _2392 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _3143)\n{\n    float _3131;\n    if (i == 0)\n    {\n        _3131 = _3143.fa_shadow_split.x;\n    }\n    else\n    {\n        float _3149;\n        if (i == 1)\n        {\n            _3149 = _3143.fa_shadow_split.y;\n        }\n        else\n        {\n            float _3157;\n            if (i == 2)\n            {\n                _3157 = _3143.fa_shadow_split.z;\n            }\n            else\n            {\n                _3157 = _3143.fa_shadow_split.w;\n            }\n            _3149 = _3157;\n        }\n        _3131 = _3149;\n    }\n    return _3131;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3143)\n{\n    int param = (int(_3143.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3143)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3599 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _3143);\n    int _3602 = entry & 3;\n    float _3605;\n    if (_3602 == 0)\n    {\n        _3605 = _3599.x;\n    }\n    else\n    {\n        float _3613;\n        if (_3602 == 1)\n        {\n            _3613 = _3599.y;\n        }\n        else\n        {\n            float _3621;\n            if (_3602 == 2)\n            {\n                _3621 = _3599.z;\n            }\n            else\n            {\n                _3621 = _3599.w;\n            }\n            _3613 = _3621;\n        }\n        _3605 = _3613;\n    }\n    return _3605;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _3143)\n{\n    float _3648 = 0.125 * exp2(float(level0));\n    float _3654 = exp2(float(got - level0));\n    float _3677 = _3648 * _3654;\n    return float4(_3143.fa_vsm_win[got].xy + (floor((page + floor(((_3143.fa_vsm_win[level0].xy - _3143.fa_vsm_win[got].xy) / float2(_3648)) + float2(0.5))) / float2(_3654)) * _3677), _3677, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3143)\n{\n    float _3696 = 0.125 * exp2(float(level0));\n    float2 _3705 = floor((at - _3143.fa_vsm_win[level0].xy) / float2(_3696));\n    float _3707 = _3705.x;\n    bool _3708 = _3707 < 0.0;\n    bool _3715;\n    if (!_3708)\n    {\n        _3715 = _3705.y < 0.0;\n    }\n    else\n    {\n        _3715 = _3708;\n    }\n    bool _3722;\n    if (!_3715)\n    {\n        _3722 = _3707 >= 64.0;\n    }\n    else\n    {\n        _3722 = _3715;\n    }\n    bool _3729;\n    if (!_3722)\n    {\n        _3729 = _3705.y >= 64.0;\n    }\n    else\n    {\n        _3729 = _3722;\n    }\n    if (_3729)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3745 = (int2(_3143.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3705)) & int2(63);\n    int param = level0;\n    int param_1 = (_3745.y * 64) + _3745.x;\n    float _3757 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _3143);\n    if (_3757 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3769 = (int(_3757 + 0.5) >> 14) & 15;\n    if (_3769 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3769;\n        float2 param_4 = _3705;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _3143).xyz, _3757);\n    }\n    return float4(_3143.fa_vsm_win[level0].xy + (_3705 * _3696), _3696, _3757);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _3143)\n{\n    int _3806 = int(found.w + 0.5);\n    int _3814 = (_3806 & 16383) - 1;\n    int _3820 = int(_3143.fa_vsm_az.w + 0.5);\n    float _3824 = found.z * 0.0078125;\n    float _3829;\n    if (_3143.fa_shadow_bias.y > 0.0)\n    {\n        _3829 = _3143.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3829 = found.z * 0.01171875;\n    }\n    float _3842 = _3829 * b.z;\n    int _3868 = _3814 / _3820;\n    float2 _3879 = float2(float(_3814 - (_3868 * _3820)), float(_3868)) * 136.0;\n    uv = ((_3879 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3842)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _3143.fa_vsm_atlas.xy;\n    rect = float4((_3879 + float2(0.5)) / _3143.fa_vsm_atlas.xy, (_3879 + float2(135.5)) / _3143.fa_vsm_atlas.xy);\n    float _3913 = fast::max(_3143.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3918;\n    if (_3143.fa_shadow_bias.x > 0.0)\n    {\n        _3918 = _3143.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3918 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3842)) - _3143.fa_vsm_ax.w) * _3143.fa_vsm_ay.w, 0.0, 1.0) - ((_3918 * (1.0 + (0.5 * b.w))) / _3913), _3824, _3913, ((_3824 * fast::min(b.w, 3.0)) * 0.5) / _3913);\n    fa_vsm_fresh = float(_3806 >> 18);\n    return (_3806 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _3143)\n{\n    float _3446 = fast::max(_3143.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3451 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3457 = sqrt(1.0 - (_3451 * _3451));\n    float _3465 = fast::min(_3457 / fast::max(_3451, 0.20000000298023223876953125), 4.0);\n    float _3470;\n    if (_3143.fa_shadow_bias.y > 0.0)\n    {\n        _3470 = _3143.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3470 = 1.5 * _3143.fa_shadow_info[ci].x;\n    }\n    float4 _3495 = _3143.fa_shadow_mat[ci] * float4(world + (n * (_3470 * _3457)), 1.0);\n    rect = _3143.fa_shadow_rect[ci];\n    uv = _3495.xy;\n    z = float4(0.0);\n    float _3503 = _3495.x;\n    bool _3506 = _3503 < rect.x;\n    bool _3515;\n    if (!_3506)\n    {\n        _3515 = _3503 > rect.z;\n    }\n    else\n    {\n        _3515 = _3506;\n    }\n    bool _3524;\n    if (!_3515)\n    {\n        _3524 = _3495.y < rect.y;\n    }\n    else\n    {\n        _3524 = _3515;\n    }\n    bool _3533;\n    if (!_3524)\n    {\n        _3533 = _3495.y > rect.w;\n    }\n    else\n    {\n        _3533 = _3524;\n    }\n    bool _3540;\n    if (!_3533)\n    {\n        _3540 = _3495.z > 1.0;\n    }\n    else\n    {\n        _3540 = _3533;\n    }\n    if (_3540)\n    {\n        return false;\n    }\n    float _3549;\n    if (_3143.fa_shadow_bias.x > 0.0)\n    {\n        _3549 = _3143.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3549 = 1.5 * _3143.fa_shadow_info[ci].x;\n    }\n    z = float4(_3495.z - ((_3549 * (1.0 + (0.5 * _3465))) / _3446), _3143.fa_shadow_info[ci].x, _3446, ((_3143.fa_shadow_info[ci].x * fast::min(_3465, 3.0)) * 0.5) / _3446);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3190 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _3194;\n    if (conv.x < 0.5)\n    {\n        _3194 = _3190;\n    }\n    else\n    {\n        _3194 = (conv.y * conv.z) / (conv.z - (_3190 * (conv.z - conv.y)));\n    }\n    return _3194;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166)\n{\n    float _3095;\n    if (gl_FragCoord.x >= _1166.fa_stereo_px.x)\n    {\n        _3095 = _1166.fa_stereo_px.x;\n    }\n    else\n    {\n        _3095 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_3095, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, constant fa_shadows& _3143, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _3240 = fa_shadow_noise(gl_FragCoord, _1166) * 6.283185482025146484375;\n    float2 _3246 = float2(cos(_3240), sin(_3240));\n    float2 dir = _3246;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3255;\n        if (k < 0.0)\n        {\n            _3255 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3255 = k;\n        }\n        float _3277 = fast::clamp((_3255 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3295 = sqrt((float(i) + 0.5) * 0.0625) * _3277;\n            float2 param_3 = uv + (dir * (_3143.fa_shadow_bias.zw * _3295));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3309 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3309 < (zr - (_3295 * plane)))\n            {\n                sum += _3309;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3337 = sum / cnt;\n        float _3347;\n        if (k < 0.0)\n        {\n            _3347 = (-k) / fast::max(_3337, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3347 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3337, 0.0) * unit) * _3347) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3246;\n    }\n    float lit = 0.0;\n    int _3381 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3381; i_1++)\n    {\n        float _3400 = sqrt((float(i_1) + 0.5) / float(_3381)) * radius;\n        float2 param_7 = uv + (dir * (_3143.fa_shadow_bias.zw * _3400));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3400 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3381);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, constant fa_shadows& _3143, texture2d<float> fa_shadow_tex)\n{\n    if (_1166.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4901 = int(_3143.fa_shadow_cfg.x + 0.5);\n    if (_4901 < 1)\n    {\n        return 1.0;\n    }\n    bool _4910 = _3143.fa_shadow_lcfg.y > 0.5;\n    float _4920 = dot(world - _3143.fa_shadow_eye.xyz, _3143.fa_shadow_fwd.xyz);\n    float _4923;\n    if (_4910)\n    {\n        _4923 = _3143.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4901 - 1;\n        _4923 = fa_shadow_split_at(param, _3143);\n    }\n    if (_4920 > _4923)\n    {\n        return 1.0;\n    }\n    int _4945 = int(_3143.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4910)\n    {\n        int _4962 = int(_3143.fa_vsm_sel.w + 0.5);\n        float _4977 = log2(fast::max(((_3143.fa_vsm_sel.x * _4920) + _3143.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3143.fa_vsm_sel.z;\n        int _4982 = clamp(int(floor(_4977)), 0, _4962);\n        own = _4982;\n        if (((_3143.fa_shadow_cfg.y > 0.0) && (_4977 > 0.0)) && (_4982 < _4962))\n        {\n            t = fast::clamp((fract(_4977) - (1.0 - _3143.fa_shadow_cfg.y)) / _3143.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _5007 = (_4945 == 2) && (own < _4962);\n        wide = _5007;\n        int _5009;\n        if (_5007)\n        {\n            _5009 = min((own + 2), _4962);\n        }\n        else\n        {\n            _5009 = own;\n        }\n        m = _5009;\n        end = _4962 + 1;\n        tries = _4962 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _5025 = _4901 > 1;\n        bool _5032;\n        if (_5025)\n        {\n            _5032 = _4920 > _3143.fa_shadow_split.x;\n        }\n        else\n        {\n            _5032 = _5025;\n        }\n        if (_5032)\n        {\n            m = 1;\n        }\n        bool _5036 = _4901 > 2;\n        bool _5043;\n        if (_5036)\n        {\n            _5043 = _4920 > _3143.fa_shadow_split.y;\n        }\n        else\n        {\n            _5043 = _5036;\n        }\n        if (_5043)\n        {\n            m = 2;\n        }\n        bool _5047 = _4901 > 3;\n        bool _5054;\n        if (_5047)\n        {\n            _5054 = _4920 > _3143.fa_shadow_split.z;\n        }\n        else\n        {\n            _5054 = _5047;\n        }\n        if (_5054)\n        {\n            m = 3;\n        }\n        int _5058 = min(_4901, 4);\n        end = _5058;\n        tries = _5058;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4910)\n    {\n        pa = float4(dot(world, _3143.fa_vsm_ax.xyz), dot(world, _3143.fa_vsm_ay.xyz), dot(n, _3143.fa_vsm_ax.xyz), dot(n, _3143.fa_vsm_ay.xyz));\n        float _5094 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _5100 = sqrt(1.0 - (_5094 * _5094));\n        pb = float4(dot(world, _3143.fa_vsm_az.xyz), dot(n, _3143.fa_vsm_az.xyz), _5100, fast::min(_5100 / fast::max(_5094, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5193;\n    int _5264;\n    float _5292;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4910)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5147 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _3143);\n            float _5149 = _5147.w;\n            bool _5150 = _5149 >= 0.0;\n            has = _5150;\n            none = (_5149 > (-1.5)) && (!_5150);\n            if (_5150)\n            {\n                float4 param_3 = _5147;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5170 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _3143);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5170;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5186 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _3143);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5186;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5193 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5193 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4945;\n            float param_25 = _3143.fa_shadow_cfg.w;\n            float param_26 = _5193;\n            float _5235 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, gl_FragCoord, _1166, _3143, fa_shadow_tex);\n            v = _5235;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5264 = end;\n            }\n            else\n            {\n                _5264 = m + 1;\n            }\n            m = _5264;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4910)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_3143.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5292 = fa_shadow_split_at(param_27, _3143);\n                }\n                else\n                {\n                    _5292 = _3143.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5311 = _3143.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _3143) - _5292, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4920 - (fa_shadow_split_at(param_29, _3143) - _5311)) / _5311, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4910)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4910)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5360 = fast::max(_3143.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _3143.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4920 - (_3143.fa_shadow_split.x - _5360)) / _5360, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5381;\n        if ((found + 1) < _4901)\n        {\n            _5381 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5381 = 1.0;\n        }\n        s = mix(s, _5381, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, constant fa_shadows& _3143, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5555 = _1166.fa_ct_b.y > 0.5;\n    bool _5561;\n    if (_5555)\n    {\n        _5561 = _1166.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5561 = _5555;\n    }\n    if (_5561)\n    {\n        float _5575 = dot(_1166.fa_ct_fwd.xyz, fa_world_pos) + _1166.fa_ct_fwd.w;\n        float4 _5583 = float4(fa_world_pos, 1.0);\n        float _5589 = dot(_1166.fa_ct_vpw, _5583);\n        if (_5589 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5608 = float2(dot(_1166.fa_ct_vpx, _5583), dot(_1166.fa_ct_vpy, _5583)) / float2(_5589);\n            float _5613 = (_5608.x * 0.5) + 0.5;\n            float _5617;\n            if (_1166.fa_ct_a.y > 0.5)\n            {\n                _5617 = (_5608.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5617 = 0.5 - (_5608.y * 0.5);\n            }\n            bool _5633 = _5613 >= 0.0;\n            bool _5639;\n            if (_5633)\n            {\n                _5639 = _5613 < 1.0;\n            }\n            else\n            {\n                _5639 = _5633;\n            }\n            bool _5645;\n            if (_5639)\n            {\n                _5645 = _5617 >= 0.0;\n            }\n            else\n            {\n                _5645 = _5639;\n            }\n            bool _5651;\n            if (_5645)\n            {\n                _5651 = _5617 < 1.0;\n            }\n            else\n            {\n                _5651 = _5645;\n            }\n            if (_5651)\n            {\n                float4 _5674 = fa_screen_tex.read(uint2(clamp(int2(float2(_5613, _5617) * _1166.fa_ct_a.zw), int2(0), int2(_1166.fa_ct_a.zw) - int2(1))), 0);\n                bool _5677 = _5674.w > 0.5;\n                bool _5693;\n                if (_5677)\n                {\n                    _5693 = abs(_5575 - _5674.x) <= (((0.00200000009499490261077880859375 * _5575) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5693 = _5677;\n                }\n                if (_5693)\n                {\n                    rt_hit = true;\n                    rt_vis = _5674.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5702 = _1166.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5702)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5715 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, _3143, fa_shadow_tex);\n        sun = _5715;\n    }\n    if (rt_hit)\n    {\n        float _5720;\n        if (_5702)\n        {\n            _5720 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5720 = rt_vis;\n        }\n        return _5720;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5738 = clamp(p, int2(0), size - int2(1));\n    float4 _5745 = fa_screen_tex.read(uint2(_5738), 0);\n    bool _5748 = _5745.w > 0.5;\n    bool _5758;\n    if (_5748)\n    {\n        _5758 = abs(d - _5745.x) <= tol;\n    }\n    else\n    {\n        _5758 = _5748;\n    }\n    if (_5758)\n    {\n        best = fast::min(best, mod(floor(_5745.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5738;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3143)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3976 = int(face.y + 0.5);\n    int _3987 = 32 >> _3976;\n    int _3990 = 32 >> ((want < _3976) ? _3976 : want);\n    int n = _3990;\n    float2 _4002 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _4014 = int2(fast::clamp(floor(_4002 * float(_3990)), float2(0.0), float2(float(_3990 - 1))));\n    int2 page = _4014;\n    int _4032 = (((((_3987 * _3987) - (_3990 * _3990)) * 4) / 3) + (_4014.y * _3990)) + _4014.x;\n    int param = int(face.x + 0.5) + (_4032 >> 2);\n    float4 _4042 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _4045 = _4032 & 3;\n    float _4049;\n    if (_4045 == 0)\n    {\n        _4049 = _4042.x;\n    }\n    else\n    {\n        float _4057;\n        if (_4045 == 1)\n        {\n            _4057 = _4042.y;\n        }\n        else\n        {\n            float _4065;\n            if (_4045 == 2)\n            {\n                _4065 = _4042.z;\n            }\n            else\n            {\n                _4065 = _4042.w;\n            }\n            _4057 = _4065;\n        }\n        _4049 = _4057;\n    }\n    if (_4049 < 0.5)\n    {\n        return -1;\n    }\n    int _4084 = int(_4049 + 0.5);\n    int _4088 = (_4084 >> 14) & 15;\n    int _4090 = 32 >> _4088;\n    n = _4090;\n    float _4093 = float(_4090);\n    page = int2(fast::clamp(floor(_4002 * _4093), float2(0.0), float2(float(_4090 - 1))));\n    int _4105 = (_4084 & 16383) - 1;\n    int _4110 = int(_3143.fa_vsm_az.w + 0.5);\n    float _4121 = ((2.0 * face.z) * q.z) / (_4093 * 128.0);\n    float _4126;\n    if (biases.y > 0.0)\n    {\n        _4126 = biases.y;\n    }\n    else\n    {\n        _4126 = 1.5 * _4121;\n    }\n    float3 _4140 = q + (dq * _4126);\n    float _4148 = _4140.z;\n    int _4168 = _4105 / _4110;\n    float2 _4178 = float2(float(_4105 - (_4168 * _4110)), float(_4168)) * 136.0;\n    uv = ((_4178 + float2(4.0)) + fast::clamp(((((_4140.xy / float2((2.0 * face.z) * fast::max(_4148, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _3143.fa_vsm_atlas.xy;\n    rect = float4((_4178 + float2(0.5)) / _3143.fa_vsm_atlas.xy, (_4178 + float2(135.5)) / _3143.fa_vsm_atlas.xy);\n    float _4208;\n    if (biases.x > 0.0)\n    {\n        _4208 = biases.x;\n    }\n    else\n    {\n        _4208 = 1.5 * _4121;\n    }\n    z = float4(_4148 - (_4208 * (1.0 + (0.5 * biases.z))), _4121, (_4121 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4084 >> 18);\n    return _4088;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, constant fa_shadows& _3143, texture2d<float> fa_shadow_tex)\n{\n    bool _4242 = _1166.fa_pbr.z < 0.5;\n    bool _4249;\n    if (!_4242)\n    {\n        _4249 = _3143.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4249 = _4242;\n    }\n    if (_4249)\n    {\n        return 1.0;\n    }\n    int param = (int(_3143.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4262 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4263 = _4262.x;\n    if (_4263 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4272 = int(_4263 + 0.5);\n    int param_1 = _4272;\n    float4 _4276 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4272 + 1;\n    float4 _4281 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4284 = _4276.y;\n    if (_4284 > 0.0)\n    {\n        float _4301 = 1.0 - smoothstep(0.75 * _4284, _4284, length(world - _3143.fa_shadow_eye.xyz));\n        fade = _4301;\n        if (_4301 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4309 = _4276.x;\n    bool _4310 = _4309 > 2.5;\n    int face = 0;\n    bool _4314 = _4309 > 3.5;\n    bool _4326;\n    if (!_4314)\n    {\n        bool _4319 = !_4310;\n        bool _4325;\n        if (_4319)\n        {\n            _4325 = _4309 > 1.5;\n        }\n        else\n        {\n            _4325 = _4319;\n        }\n        _4326 = _4325;\n    }\n    else\n    {\n        _4326 = _4314;\n    }\n    if (_4326)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4340 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4346 = sqrt(1.0 - (_4340 * _4340));\n    int _4351 = int(_4276.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4310)\n    {\n        int param_4 = _4272 + 2;\n        float4 _4370 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4272 + 3) + face;\n        float4 _4377 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4377.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4388 = world - lpos;\n        float3 axis;\n        if (_4314)\n        {\n            int param_6 = face;\n            float3 param_7 = _4388;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4346;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4272 + 4;\n            float3 _4418 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4272 + 5;\n            float3 _4424 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4272 + 6;\n            float3 _4430 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4388, _4418), dot(_4388, _4424), dot(_4388, _4430));\n            float3 _4450 = float3(dot(n, _4418), dot(n, _4424), dot(n, _4430));\n            axis = _4450;\n            dq = _4450 * _4346;\n        }\n        planes = _4370.xy;\n        bool _4460 = q.z < _4370.x;\n        bool _4469;\n        if (!_4460)\n        {\n            _4469 = q.z > planes.y;\n        }\n        else\n        {\n            _4469 = _4460;\n        }\n        bool _4482;\n        if (!_4469)\n        {\n            _4482 = abs(q.x) > (_4370.w * q.z);\n        }\n        else\n        {\n            _4482 = _4469;\n        }\n        bool _4495;\n        if (!_4482)\n        {\n            _4495 = abs(q.y) > (_4370.w * q.z);\n        }\n        else\n        {\n            _4495 = _4482;\n        }\n        if (_4495)\n        {\n            return 1.0;\n        }\n        float _4502 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4281.xy, fast::min(sqrt(1.0 - (_4502 * _4502)) / fast::max(abs(dot(n, _4388)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4377.xy, _4370.w, 0.0);\n        int _4575 = clamp(int(floor(log2(fast::max(fast::max((_3143.fa_vsm_sel.x * dot(world - _3143.fa_shadow_eye.xyz, _3143.fa_shadow_fwd.xyz)) + _3143.fa_vsm_sel.y, 0.0) / fast::max(_4370.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4281.z)), int(_4377.z + 0.5), 5);\n        own = _4575;\n        bool _4580 = (_4351 == 2) && (_4575 < 5);\n        wide = _4580;\n        tries = _4580 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4589 = (_4272 + 2) + (face * 6);\n        int param_15 = _4589;\n        int param_16 = _4589 + 1;\n        int param_17 = _4589 + 3;\n        float4 _4603 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4589 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4589 + 5;\n        float4 _4612 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4624 = _4612.x * fast::max(dot(_4603, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4641 = fast::clamp(dot(n, _4603.xyz), -1.0, 1.0);\n        float _4660 = fast::min(sqrt(1.0 - (_4641 * _4641)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4603, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4663 = _4281.y;\n        float _4665;\n        if (_4663 > 0.0)\n        {\n            _4665 = _4663;\n        }\n        else\n        {\n            _4665 = 1.5 * _4624;\n        }\n        float4 _4685 = float4(world + (n * (_4665 * _4346)), 1.0);\n        float _4689 = dot(_4603, _4685);\n        if (_4689 < _4612.y)\n        {\n            return 1.0;\n        }\n        float2 _4706 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4685), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4685)) / float2(_4689);\n        uv = _4706;\n        bool _4711 = _4706.x < rect.x;\n        bool _4720;\n        if (!_4711)\n        {\n            _4720 = uv.x > rect.z;\n        }\n        else\n        {\n            _4720 = _4711;\n        }\n        bool _4729;\n        if (!_4720)\n        {\n            _4729 = uv.y < rect.y;\n        }\n        else\n        {\n            _4729 = _4720;\n        }\n        bool _4738;\n        if (!_4729)\n        {\n            _4738 = uv.y > rect.w;\n        }\n        else\n        {\n            _4738 = _4729;\n        }\n        if (_4738)\n        {\n            return 1.0;\n        }\n        float _4744 = _4281.x;\n        float _4746;\n        if (_4744 > 0.0)\n        {\n            _4746 = _4744;\n        }\n        else\n        {\n            _4746 = 1.5 * _4624;\n        }\n        z = float4(_4689 - (_4746 * (1.0 + (0.5 * _4660))), _4624, (_4624 * fast::min(_4660, 3.0)) * 0.5, 0.0);\n        planes = _4612.yz;\n    }\n    float s = -1.0;\n    int _4786;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4818;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4310)\n        {\n            if (wide)\n            {\n                _4786 = min((own + 2), 5);\n            }\n            else\n            {\n                _4786 = own;\n            }\n            int param_20 = _4786;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4807 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _3143);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4807;\n            if (_4807 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4818 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4818 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4351;\n        float param_37 = _4276.w;\n        float param_38 = _4818;\n        float _4861 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, gl_FragCoord, _1166, _3143, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4861 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4861;\n        if (_4310)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4881;\n    if (s < 0.0)\n    {\n        _4881 = 1.0;\n    }\n    else\n    {\n        _4881 = mix(1.0, s, fade);\n    }\n    return _4881;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, constant fa_shadows& _3143, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _6122 = _1166.fa_ct_b.w > 0.5;\n    bool _6128;\n    if (_6122)\n    {\n        _6128 = _1166.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _6128 = _6122;\n    }\n    bool _6134;\n    if (_6128)\n    {\n        _6134 = _3143.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _6134 = _6128;\n    }\n    if (_6134)\n    {\n        int param = (int(_3143.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _6146 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _6147 = _6146.z;\n        if (_6147 > 0.5)\n        {\n            traced = true;\n            float _6160 = dot(_1166.fa_ct_fwd.xyz, world) + _1166.fa_ct_fwd.w;\n            float _6166 = ((0.00200000009499490261077880859375 * _6160) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _6172 = float4(world, 1.0);\n            float _6177 = dot(_1166.fa_ct_vpw, _6172);\n            if (_6177 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _6194 = float2(dot(_1166.fa_ct_vpx, _6172), dot(_1166.fa_ct_vpy, _6172)) / float2(_6177);\n                float _6199 = (_6194.x * 0.5) + 0.5;\n                float _6203;\n                if (_1166.fa_ct_a.y > 0.5)\n                {\n                    _6203 = (_6194.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6203 = 0.5 - (_6194.y * 0.5);\n                }\n                bool _6219 = _6199 >= 0.0;\n                bool _6225;\n                if (_6219)\n                {\n                    _6225 = _6199 < 1.0;\n                }\n                else\n                {\n                    _6225 = _6219;\n                }\n                bool _6231;\n                if (_6225)\n                {\n                    _6231 = _6203 >= 0.0;\n                }\n                else\n                {\n                    _6231 = _6225;\n                }\n                bool _6237;\n                if (_6231)\n                {\n                    _6237 = _6203 < 1.0;\n                }\n                else\n                {\n                    _6237 = _6231;\n                }\n                if (_6237)\n                {\n                    int2 _6244 = int2(_1166.fa_ct_a.zw);\n                    int2 _6255 = clamp(int2(float2(_6199, _6203) * _1166.fa_ct_a.zw), int2(0), _6244 - int2(1));\n                    float _6259;\n                    if (_6147 < 1.5)\n                    {\n                        _6259 = 1.0;\n                    }\n                    else\n                    {\n                        _6259 = (_6147 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _6274 = fa_screen_tex.read(uint2(_6255), 0);\n                    bool _6277 = _6274.w > 0.5;\n                    bool _6287;\n                    if (_6277)\n                    {\n                        _6287 = abs(_6160 - _6274.x) <= _6166;\n                    }\n                    else\n                    {\n                        _6287 = _6277;\n                    }\n                    if (_6287)\n                    {\n                        best = mod(floor(_6274.z / _6259), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6255;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6255 + int2(-1);\n                        int2 param_2 = _6244;\n                        float param_3 = _6160;\n                        float param_4 = _6166;\n                        float param_5 = _6259;\n                        float param_6 = best;\n                        float _6312 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6312;\n                        int2 param_7 = _6255 + int2(0, -1);\n                        int2 param_8 = _6244;\n                        float param_9 = _6160;\n                        float param_10 = _6166;\n                        float param_11 = _6259;\n                        float param_12 = _6312;\n                        float _6326 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6326;\n                        int2 param_13 = _6255 + int2(1, -1);\n                        int2 param_14 = _6244;\n                        float param_15 = _6160;\n                        float param_16 = _6166;\n                        float param_17 = _6259;\n                        float param_18 = _6326;\n                        float _6340 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6340;\n                        int2 param_19 = _6255 + int2(-1, 0);\n                        int2 param_20 = _6244;\n                        float param_21 = _6160;\n                        float param_22 = _6166;\n                        float param_23 = _6259;\n                        float param_24 = _6340;\n                        float _6354 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6354;\n                        int2 param_25 = _6255 + int2(1, 0);\n                        int2 param_26 = _6244;\n                        float param_27 = _6160;\n                        float param_28 = _6166;\n                        float param_29 = _6259;\n                        float param_30 = _6354;\n                        float _6368 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6368;\n                        int2 param_31 = _6255 + int2(-1, 1);\n                        int2 param_32 = _6244;\n                        float param_33 = _6160;\n                        float param_34 = _6166;\n                        float param_35 = _6259;\n                        float param_36 = _6368;\n                        float _6382 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6382;\n                        int2 param_37 = _6255 + int2(0, 1);\n                        int2 param_38 = _6244;\n                        float param_39 = _6160;\n                        float param_40 = _6166;\n                        float param_41 = _6259;\n                        float param_42 = _6382;\n                        float _6396 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6396;\n                        int2 param_43 = _6255 + int2(1);\n                        int2 param_44 = _6244;\n                        float param_45 = _6160;\n                        float param_46 = _6166;\n                        float param_47 = _6259;\n                        float param_48 = _6396;\n                        float _6410 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6410;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6413 = !traced;\n    bool _6420;\n    if (!_6413)\n    {\n        _6420 = _1166.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6420 = _6413;\n    }\n    if (_6420)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _6433 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, _3143, fa_shadow_tex);\n        m = _6433;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, constant fa_shadows& _3143)\n{\n    bool _8564 = _1166.fa_ct_a.x < 0.5;\n    bool _8571;\n    if (!_8564)\n    {\n        _8571 = _3143.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8571 = _8564;\n    }\n    if (_8571)\n    {\n        return 1.0;\n    }\n    int param = (int(_3143.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8584 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _8585 = _8584.y;\n    float len = _8585;\n    if (_8585 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8595 = _1166.fa_stereo_px.x > 0.0;\n    bool _8603;\n    if (_8595)\n    {\n        _8603 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n    }\n    else\n    {\n        _8603 = _8595;\n    }\n    float4 _8604;\n    if (_8603)\n    {\n        _8604 = _1166.fa_camera_pos_r;\n    }\n    else\n    {\n        _8604 = _1166.fa_camera_pos;\n    }\n    float _8615 = length(world - _8604.xyz);\n    float _8624 = 1.0 - smoothstep(0.5 * _1166.fa_ct_b.x, _1166.fa_ct_b.x, _8615);\n    if (_8624 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8630 = len;\n    float _8633 = fast::min(_8630, 0.89999997615814208984375 * dist);\n    len = _8633;\n    float _8638 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8615);\n    float _8643 = _8638 + (0.5 * _8633);\n    float3 _8649 = world + (gn * _8638);\n    float _8651 = fa_shadow_noise(gl_FragCoord, _1166);\n    float occ = 0.0;\n    float _8712;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8666 = (float(k) + _8651) * 0.083333335816860198974609375;\n        float3 _8674 = _8649 + (l * (_8666 * len));\n        float4 _8680 = float4(_8674, 1.0);\n        float _8685 = dot(_1166.fa_ct_vpw, _8680);\n        if (_8685 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8703 = float2(dot(_1166.fa_ct_vpx, _8680), dot(_1166.fa_ct_vpy, _8680)) / float2(_8685);\n        float _8707 = _8703.x * 0.5;\n        float _8708 = _8707 + 0.5;\n        if (_1166.fa_ct_a.y > 0.5)\n        {\n            _8712 = (_8703.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8712 = 0.5 - (_8703.y * 0.5);\n        }\n        bool _8728 = _8708 < 0.0;\n        bool _8735;\n        if (!_8728)\n        {\n            _8735 = _8708 >= 1.0;\n        }\n        else\n        {\n            _8735 = _8728;\n        }\n        bool _8742;\n        if (!_8735)\n        {\n            _8742 = _8712 < 0.0;\n        }\n        else\n        {\n            _8742 = _8735;\n        }\n        bool _8749;\n        if (!_8742)\n        {\n            _8749 = _8712 >= 1.0;\n        }\n        else\n        {\n            _8749 = _8742;\n        }\n        if (_8749)\n        {\n            break;\n        }\n        float4 _8773 = fa_screen_tex.read(uint2(clamp(int2(float2(_8708, _8712) * _1166.fa_ct_a.zw), int2(0), int2(_1166.fa_ct_a.zw) - int2(1))), 0);\n        if (_8773.w < 0.5)\n        {\n            continue;\n        }\n        float _8791 = (dot(_1166.fa_ct_fwd.xyz, _8674) + _1166.fa_ct_fwd.w) - _8773.x;\n        if ((_8791 > _8638) && (_8791 < _8643))\n        {\n            occ = fast::max(occ, (1.0 - (_8666 * _8666)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8708, 0.5 - _8707), fast::min(_8712, 1.0 - _8712))));\n        }\n    }\n    return 1.0 - (occ * _8624);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _3143, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _9489 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1166, fa_light_tex, fa_lm);\n    if (_9489 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1166, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9515 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _17101 = _9515.color;\n    float _17102 = _9515.attenuation;\n    float _17103 = _9515.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9519 = shadow_always || fa_light_is_area;\n    bool _9526;\n    if (!_9519)\n    {\n        _9526 = _3143.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9526 = _9519;\n    }\n    bool _9535;\n    if (!_9526)\n    {\n        _9535 = dot(seen, _9515.direction) > 0.0;\n    }\n    else\n    {\n        _9535 = _9526;\n    }\n    bool _9544;\n    if (!_9535)\n    {\n        _9544 = dot(coat, _9515.direction) > 0.0;\n    }\n    else\n    {\n        _9544 = _9535;\n    }\n    bool _9551;\n    if (_9544)\n    {\n        _9551 = _9515.type == 0;\n    }\n    else\n    {\n        _9551 = _9544;\n    }\n    if (_9551 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9515.direction;\n        float _9562 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, _3143, fa_shadow_tex, fa_world_pos);\n        _17103 = _9562;\n        _17101 = (_17101 * _9562) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9579;\n        if (_9544)\n        {\n            _9579 = _9515.type != 0;\n        }\n        else\n        {\n            _9579 = _9544;\n        }\n        bool _9585;\n        if (_9579)\n        {\n            _9585 = _17102 > 0.0;\n        }\n        else\n        {\n            _9585 = _9579;\n        }\n        if (_9585)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1166);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9515.direction;\n            float _9604 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, _3143, fa_shadow_tex);\n            _17103 = _9604;\n            _17101 = (_17101 * _9604) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9623;\n    if (_9544)\n    {\n        _9623 = _1166.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9623 = _9544;\n    }\n    bool _9629;\n    if (_9623)\n    {\n        _9629 = _17102 > 0.0;\n    }\n    else\n    {\n        _9629 = _9623;\n    }\n    if (_9629)\n    {\n        float _9636;\n        if (_9515.type == 0)\n        {\n            _9636 = 1000000000.0;\n        }\n        else\n        {\n            _9636 = _9515._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9515.direction;\n        float param_18 = _9636;\n        float _9654 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, _3143);\n        _17103 *= _9654;\n        _17101 *= _9654;\n    }\n    float _9667 = _17102;\n    float _9668 = _9667 * _9489;\n    _17102 = _9668;\n    float3 _9672 = _17101;\n    float3 _9673 = _9672 * _9489;\n    _17101 = _9673;\n    return LightSample{ _9515.direction, _9673, _9668, _17103, _9515._distance, _9515.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9744 = v - (n * dot(v, n));\n    float3 t = _9744;\n    float _9748 = dot(_9744, _9744);\n    float l2 = _9748;\n    if (_9748 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9758;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9758 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9758 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9758;\n        l2 = dot(_9758, _9758);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _10145;\n    if ((j == 0) || (j == 7))\n    {\n        _10145 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10155;\n        if ((j == 3) || (j == 4))\n        {\n            _10155 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10155 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10145 = _10155;\n    }\n    float _10176;\n    if ((j == 1) || (j == 2))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10185;\n        if ((j == 5) || (j == 6))\n        {\n            _10185 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10185 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10185;\n    }\n    return (pc + (ex * _10145)) + (ey * _10176);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9793 = dot(a, a);\n    float _9797 = dot(b, b);\n    if ((_9793 < 1.0000000195414813782625560981111e-24) || (_9797 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9811 = a * rsqrt(_9793);\n    float3 _9816 = b * rsqrt(_9797);\n    float _9820 = dot(_9811, _9816);\n    float _9823 = abs(_9820);\n    float g = (((((((((((0.0416471660137176513671875 * _9823) - 0.1924748718738555908203125) * _9823) + 0.4179156124591827392578125) * _9823) - 0.616057217121124267578125) * _9823) + 0.777722418308258056640625) * _9823) - 0.999542415142059326171875) * _9823) + 1.570791721343994140625;\n    if (_9820 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9820 * _9820), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9811, _9816) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9880 = a.z > 0.0;\n    bool _9884 = b.z > 0.0;\n    if (_9880 && _9884)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9880 != _9884)\n        {\n            float3 _9919 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9919.z = 0.0;\n            if (_9880)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9919;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9919;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9919;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9919;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9968 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9994 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10020 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10046 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9968;\n    float3 param_1 = _9994;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9994;\n    float3 param_7 = _10020;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10020;\n    float3 param_13 = _10046;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10046;\n    float3 param_19 = _9968;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _10214 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _10232;\n    for (int k = 0; k < (2 * _10214); k++)\n    {\n        bool _10229 = k >= _10214;\n        if (_10229)\n        {\n            _10232 = k - _10214;\n        }\n        else\n        {\n            _10232 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10214 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10278 = 2 * _10232;\n            int param_4 = _10278 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10278 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10278 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_10229));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10326 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10229)\n        {\n            float2 _17452 = sum;\n            _17452.y = _17452.y + _10326;\n            sum = _17452;\n        }\n        else\n        {\n            float2 _17455 = sum;\n            _17455.x = _17455.x + _10326;\n            sum = _17455;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _10350 = fa_light_base(param, _1166);\n    int param_1 = _10350;\n    int param_2 = _10350 + 1;\n    int param_3 = _10350 + 2;\n    int param_4 = _10350 + 4;\n    float4 _10372 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10350 + 5;\n    float4 _10377 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    int param_6 = _10350 + 6;\n    float4 _10382 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n    float _10383 = _10382.w;\n    float3 _10388 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz - world_pos;\n    bool _10390 = _10383 < 1.5;\n    bool _10397;\n    if (_10390)\n    {\n        _10397 = dot(fast::normalize(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex).xyz), _10388) >= 0.0;\n    }\n    else\n    {\n        _10397 = _10390;\n    }\n    if (_10397)\n    {\n        return float3(0.0);\n    }\n    bool _10406 = (_10383 > 0.5) && _10390;\n    float _10410 = _10406 ? 1.0539000034332275390625 : 1.0;\n    float3 _10413 = _10372.xyz;\n    float _10415 = _10372.w;\n    float3 _10421 = _10377.xyz;\n    float _10423 = _10377.w;\n    float3 up = _10421 * (_10423 * _10410);\n    float _10429;\n    if (_10406)\n    {\n        _10429 = (3.1415927410125732421875 * _10415) * _10415;\n    }\n    else\n    {\n        _10429 = (4.0 * _10415) * _10423;\n    }\n    if (_10383 > 1.5)\n    {\n        float3 _10455 = cross(_10413, -_10388);\n        float3 perp = _10455;\n        float _10459 = dot(_10455, _10455);\n        float3 _10462;\n        if (_10459 > 1.0000000133514319600180897396058e-10)\n        {\n            _10462 = perp * rsqrt(_10459);\n        }\n        else\n        {\n            _10462 = _10421;\n        }\n        perp = _10462;\n        up = _10462 * _10423;\n    }\n    float _10483 = fast::max(_10429, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10493 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10493;\n    float3 param_10 = n;\n    float3 param_11 = _10388;\n    float3 param_12 = _10493;\n    float3 param_13 = n;\n    float3 param_14 = _10413 * (_10415 * _10410);\n    float3 param_15 = _10493;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10524 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10524;\n    float2 param_21 = _10524 + float2(64.0, 0.0);\n    float4 _10534 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10383;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10546 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10546.x) + (((f0 * _10534.x) + ((float3(f90) - f0) * _10534.y)) * _10546.y)) * fa_light_texel(param_2, fa_shadow_smp, fa_light_tex).xyz) * ((((3.1415927410125732421875 * dot(_10388, _10388)) + _10483) / _10483) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1166) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _8175 = 1.0 / alpha;\n    return ((2.0 + _8175) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8175)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _8210 = fast::max(dot(L.nc, l), 0.0);\n    float _8216 = fast::max(dot(L.nc, h), 0.0);\n    float _8225 = ((_8216 * _8216) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8225) * _8225)) * (0.5 / fast::max(mix((2.0 * _8210) * L.coat_ndv, _8210 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8210)) * _8210;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, texture2d<float> fa_light_tex)\n{\n    float _10583;\n    if (bool(L.sheen_on))\n    {\n        _10583 = L.sheen_scale;\n    }\n    else\n    {\n        _10583 = 1.0;\n    }\n    float3 result = base * (L.keep * _10583);\n    float3 _10596 = fast::normalize(l + v);\n    int param = li;\n    float3 _10607 = fa_light_rgb(param, fa_shadow_smp, _1166, fa_light_tex) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10616 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10596), 0.0);\n        float param_3 = _10616;\n        float param_4 = ndv;\n        result += ((L.sheen * _10607) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10616)) * _10616) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10596;\n        float param_8 = fast::max(dot(v, _10596), 0.0);\n        result += (_10607 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _8078 = tdh / at;\n    float _8082 = bdh / ab;\n    float _8094 = ((_8078 * _8078) + (_8082 * _8082)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8094) * _8094);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _8278 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8282 = fast::max(_8278 * 0.25, 1.0);\n    float _8304 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _8308 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8304) * powr(sqrt(fast::max(1.0 - (_8304 * _8304), 0.0)), _8278)) * (_8278 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8308) * powr(sqrt(fast::max(1.0 - (_8308 * _8308), 0.0)), _8282)) * (_8282 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _8355 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _8368 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8434 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8434) * _8434);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_8368 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8355);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8368;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8368 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8355, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8355));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5780 = clamp(p, int2(0), size - int2(1));\n    float4 _5787 = fa_screen_tex.read(uint2(_5780), 0);\n    float _5793 = abs(d - _5787.x);\n    if ((_5787.w > 0.5) && (_5793 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5793;\n        fa_rt_many_px = _5780;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166)\n{\n    float4 _5810 = float4(world, 1.0);\n    float2 _5829 = float2(dot(_1166.fa_ct_vpx, _5810), dot(_1166.fa_ct_vpy, _5810)) / float2(fast::max(dot(_1166.fa_ct_vpw, _5810), 9.9999997473787516355514526367188e-05));\n    float _5838;\n    if (_1166.fa_ct_a.y > 0.5)\n    {\n        _5838 = (_5829.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5838 = 0.5 - (_5829.y * 0.5);\n    }\n    int2 _5856 = int2(_1166.fa_ct_a.zw);\n    int2 _5867 = clamp(int2(float2((_5829.x * 0.5) + 0.5, _5838) * _1166.fa_ct_a.zw), int2(0), _5856 - int2(1));\n    float _5876 = dot(_1166.fa_ct_fwd.xyz, world) + _1166.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5867;\n    int2 param_1 = _5856;\n    float param_2 = _5876;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5876)))\n    {\n        int2 param_3 = _5867 + int2(-1, 0);\n        int2 param_4 = _5856;\n        float param_5 = _5876;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_6 = _5867 + int2(1, 0);\n        int2 param_7 = _5856;\n        float param_8 = _5876;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_9 = _5867 + int2(0, -1);\n        int2 param_10 = _5856;\n        float param_11 = _5876;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_12 = _5867 + int2(0, 1);\n        int2 param_13 = _5856;\n        float param_14 = _5876;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_15 = _5867 + int2(-1);\n        int2 param_16 = _5856;\n        float param_17 = _5876;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_18 = _5867 + int2(1, -1);\n        int2 param_19 = _5856;\n        float param_20 = _5876;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_21 = _5867 + int2(-1, 1);\n        int2 param_22 = _5856;\n        float param_23 = _5876;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_24 = _5867 + int2(1);\n        int2 param_25 = _5856;\n        float param_26 = _5876;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5867 + int2(-2, 0);\n        int2 param_28 = _5856;\n        float param_29 = _5876;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_30 = _5867 + int2(2, 0);\n        int2 param_31 = _5856;\n        float param_32 = _5876;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_33 = _5867 + int2(0, -2);\n        int2 param_34 = _5856;\n        float param_35 = _5876;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_36 = _5867 + int2(0, 2);\n        int2 param_37 = _5856;\n        float param_38 = _5876;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_39 = _5867 + int2(-2);\n        int2 param_40 = _5856;\n        float param_41 = _5876;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_42 = _5867 + int2(2, -2);\n        int2 param_43 = _5856;\n        float param_44 = _5876;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_45 = _5867 + int2(-2, 2);\n        int2 param_46 = _5856;\n        float param_47 = _5876;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_48 = _5867 + int2(2);\n        int2 param_49 = _5856;\n        float param_50 = _5876;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_51 = _5867 + int2(-3, 0);\n        int2 param_52 = _5856;\n        float param_53 = _5876;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_54 = _5867 + int2(3, 0);\n        int2 param_55 = _5856;\n        float param_56 = _5876;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_57 = _5867 + int2(0, -3);\n        int2 param_58 = _5856;\n        float param_59 = _5876;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_60 = _5867 + int2(0, 3);\n        int2 param_61 = _5856;\n        float param_62 = _5876;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _6090 = _5856.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _6090, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_6090, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _7343 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7346 = _7343.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_7346 * _7346, exp2((-9.27999973297119140625) * ndv)) * _7346) + _7343.y)) + _7343.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6778 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6785 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6792 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6798 = dot(bx.xyz, d);\n    float _6802 = dot(by.xyz, d);\n    float _6806 = dot(bz.xyz, d);\n    float _6812;\n    if (_6798 > 9.9999999747524270787835121154785e-07)\n    {\n        _6812 = (1.0 - _6778) / _6798;\n    }\n    else\n    {\n        float _6826;\n        if (_6798 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6826 = ((-1.0) - _6778) / _6798;\n        }\n        else\n        {\n            _6826 = 1000000015047466219876688855040.0;\n        }\n        _6812 = _6826;\n    }\n    float tx = _6812;\n    float _6843;\n    if (_6802 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6785) / _6802;\n    }\n    else\n    {\n        float _6856;\n        if (_6802 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6856 = ((-1.0) - _6785) / _6802;\n        }\n        else\n        {\n            _6856 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6856;\n    }\n    float ty = _6843;\n    float _6872;\n    if (_6806 > 9.9999999747524270787835121154785e-07)\n    {\n        _6872 = (1.0 - _6792) / _6806;\n    }\n    else\n    {\n        float _6885;\n        if (_6806 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6885 = ((-1.0) - _6792) / _6806;\n        }\n        else\n        {\n            _6885 = 1000000015047466219876688855040.0;\n        }\n        _6872 = _6885;\n    }\n    float _6897 = tx;\n    float _6900 = (_6897 > 0.0) ? _6897 : 1000000015047466219876688855040.0;\n    tx = _6900;\n    float _6901 = ty;\n    float _6904 = (_6901 > 0.0) ? _6901 : 1000000015047466219876688855040.0;\n    ty = _6904;\n    float _6914 = fast::min(_6900, fast::min(_6904, (_6872 > 0.0) ? _6872 : 1000000015047466219876688855040.0));\n    if (_6914 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6930 = (fa_world_pos + (d * _6914)) - posw.xyz;\n    float3 _6935;\n    if (dot(_6930, _6930) > 1.0000000133514319600180897396058e-10)\n    {\n        _6935 = fast::normalize(_6930);\n    }\n    else\n    {\n        _6935 = d;\n    }\n    return _6935;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6611;\n    if (lv == 0)\n    {\n        _6611 = 0.0;\n    }\n    else\n    {\n        _6611 = res + 2.0;\n    }\n    float _6621;\n    if (lv == 0)\n    {\n        _6621 = 0.0;\n    }\n    else\n    {\n        _6621 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6611, _6621)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6667;\n    if (res > 64.5)\n    {\n        _6667 = 5.0;\n    }\n    else\n    {\n        _6667 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6682 = fast::clamp(rough, 0.0, 1.0) * (_6667 - 1.0);\n    int _6689 = int(fast::min(floor(_6682), _6667 - 2.0));\n    float _6694 = _6682 - float(_6689);\n    float3 param = d;\n    float2 _6698 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6689;\n    float2 param_4 = _6698;\n    float3 _6708 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6694 < 0.00200000009499490261077880859375)\n    {\n        return _6708;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6689 + 1;\n    float2 param_8 = _6698;\n    return mix(_6708, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6694));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1166, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6961 = (1.0 - _1166.fa_rpa_tile.w) - _1166.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6965 = _6961 > 0.0005000000237487256526947021484375;\n    bool _6971;\n    if (_6965)\n    {\n        _6971 = _1166.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6971 = _6965;\n    }\n    if (_6971)\n    {\n        float _6977 = rough * rough;\n        float _7006 = 0.60000002384185791015625 * _6977;\n        outc = mix(mix(_1166.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1166.fa_env_horizon.xyz, _1166.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6977)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _7006, 0.0500000007450580596923828125 + _7006, d.y))), ((_1166.fa_env_sky.xyz + _1166.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6977 * 0.60000002384185791015625)) * _6961;\n    }\n    float4 _7070;\n    float4 _7091;\n    float4 _7105;\n    float4 _7119;\n    float4 _7133;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1166.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6961;\n        bool _7060;\n        if (_6965)\n        {\n            _7060 = _1166.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _7060 = _6965;\n        }\n        bool run = _7060;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7070 = _1166.fa_rpa_tile;\n            }\n            else\n            {\n                _7070 = _1166.fa_rpb_tile;\n            }\n            origin = _7070.xy;\n            res = _7070.z;\n            wgt = _7070.w;\n            run = _7070.w > 0.0;\n            if (t == 1)\n            {\n                _7091 = _1166.fa_rpa_pos;\n            }\n            else\n            {\n                _7091 = _1166.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7105 = _1166.fa_rpa_bx;\n            }\n            else\n            {\n                _7105 = _1166.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7119 = _1166.fa_rpa_by;\n            }\n            else\n            {\n                _7119 = _1166.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7133 = _1166.fa_rpa_bz;\n            }\n            else\n            {\n                _7133 = _1166.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7091;\n                float4 param_2 = _7105;\n                float4 param_3 = _7119;\n                float4 param_4 = _7133;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1166);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1166, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7898 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7898, _7898) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7898), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7926;\n            if (L.aniso >= 0.0)\n            {\n                _7926 = L.b;\n            }\n            else\n            {\n                _7926 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7926, v), _7926), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7957 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7957.x) + (float3(L.f90) * _7957.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8027 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _8027.x) + _8027.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1166, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _1166, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14554 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14554 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _1166, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14554);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _1166)\n{\n    return fast::max(floor(_1166.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _1166)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _1166).y;\n    }\n    return float2(_1166.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166)\n{\n    int param = k;\n    float2 _8894 = fa_xm_size(param, _1166);\n    int param_1 = k;\n    float2 _8898 = fa_xm_origin(param_1, _1166);\n    float2 _8904 = (uv * _8894) - float2(0.5);\n    float2 _8907 = fract(_8904);\n    float2 _8910 = floor(_8904);\n    float2 param_2 = _8894;\n    float2 param_3 = _8898;\n    float2 param_4 = _8910;\n    float2 param_5 = _8894;\n    float2 param_6 = _8898;\n    float2 param_7 = _8910 + float2(1.0, 0.0);\n    float2 param_8 = _8894;\n    float2 param_9 = _8898;\n    float2 param_10 = _8910 + float2(0.0, 1.0);\n    float2 param_11 = _8894;\n    float2 param_12 = _8898;\n    float2 param_13 = _8910 + float2(1.0);\n    float3 _8952 = float3(_8907.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp), _8952), mix(fa_xm_texel(param_8, param_9, param_10, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_11, param_12, param_13, fa_screen_tex, fa_shadow_smp), _8952), float3(_8907.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166)\n{\n    float _8971 = fast::max(_1166.fa_tr_b.w - 1.0, 0.0);\n    float _8975 = fast::clamp(lod, 0.0, _8971);\n    int _8979 = int(floor(_8975));\n    int param = _8979;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, fa_screen_tex, fa_shadow_smp, _1166);\n    float _8989 = float(_8979);\n    float _8990 = _8975 - _8989;\n    bool _8992 = _8990 > 0.001000000047497451305389404296875;\n    bool _8999;\n    if (_8992)\n    {\n        _8999 = _8989 < _8971;\n    }\n    else\n    {\n        _8999 = _8992;\n    }\n    if (_8999)\n    {\n        int param_2 = _8979 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, fa_screen_tex, fa_shadow_smp, _1166), float3(_8990));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1166, thread float3& fa_world_pos)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _9025 = fa_env_brdf(param, param_1);\n    float3 _9049 = ((float3(1.0) - fast::clamp((f0 * _9025.x) + (float3(f90) * _9025.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _9049;\n    float _9055 = fast::max(s.thickness, 0.0);\n    bool _9060 = _9055 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9060)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _9055);\n    }\n    bool _9085 = _1166.fa_tr_a.w > 1.5;\n    bool _9091;\n    if (_9085)\n    {\n        _9091 = _1166.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _9091 = _9085;\n    }\n    bool _9098;\n    if (!_9091)\n    {\n        _9098 = _1166.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _9098 = _9091;\n    }\n    if (_9098)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _9113 = float4(fa_world_pos, 1.0);\n    float _9118 = dot(_1166.fa_ct_vpw, _9113);\n    float2 uv0 = float2(0.5);\n    if (_9118 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _9136 = float2(dot(_1166.fa_ct_vpx, _9113), dot(_1166.fa_ct_vpy, _9113)) / float2(_9118);\n        float _9144;\n        if (_1166.fa_ct_a.y > 0.5)\n        {\n            _9144 = (_9136.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9144 = 0.5 - (_9136.y * 0.5);\n        }\n        uv0 = float2((_9136.x * 0.5) + 0.5, _9144);\n    }\n    if (_1166.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _9165 = fa_xm_size(param_2, _1166);\n        float2 _9173 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _9165);\n        if (fa_screen_tex.read(uint2(int2(_9173)), 0).w > 0.5)\n        {\n            int _9193 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9215 = abs(dx) > _9193;\n                    bool _9223;\n                    if (!_9215)\n                    {\n                        _9223 = abs(dy) > _9193;\n                    }\n                    else\n                    {\n                        _9223 = _9215;\n                    }\n                    if (_9223)\n                    {\n                        continue;\n                    }\n                    float4 _9244 = fa_screen_tex.read(uint2(int2(fast::clamp(_9173 + float2(float(dx), float(dy)), float2(0.0), _9165 - float2(1.0)))), 0);\n                    if (_9244.w > 0.5)\n                    {\n                        acc += _9244.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9049 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_9060)\n    {\n        float4 _9292 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _9055), 1.0);\n        float _9297 = dot(_1166.fa_ct_vpw, _9292);\n        uv = float2(0.5);\n        if (_9297 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _9314 = float2(dot(_1166.fa_ct_vpx, _9292), dot(_1166.fa_ct_vpy, _9292)) / float2(_9297);\n            float _9322;\n            if (_1166.fa_ct_a.y > 0.5)\n            {\n                _9322 = (_9314.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9322 = 0.5 - (_9314.y * 0.5);\n            }\n            uv = float2((_9314.x * 0.5) + 0.5, _9322);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_1166.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, fa_screen_tex, fa_shadow_smp, _1166);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _3143)\n{\n    if (_3143.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_3143.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5425 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5428;\n            if (_5425 == 0)\n            {\n                _5428 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5436;\n                if (_5425 == 1)\n                {\n                    _5436 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5444;\n                    if (_5425 == 2)\n                    {\n                        _5444 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5452;\n                        if (_5425 == 3)\n                        {\n                            _5452 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5452 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5425 == 4));\n                        }\n                        _5444 = _5452;\n                    }\n                    _5436 = _5444;\n                }\n                _5428 = _5436;\n            }\n            paint = mix(_5428, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5484 = int(_3143.fa_shadow_cfg.x + 0.5);\n    float _5494 = dot(world - _3143.fa_shadow_eye.xyz, _3143.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5497 = _5484 > 0;\n    bool _5506;\n    if (_5497)\n    {\n        int param = _5484 - 1;\n        _5506 = _5494 <= fa_shadow_split_at(param, _3143);\n    }\n    else\n    {\n        _5506 = _5497;\n    }\n    if (_5506)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5510 = _5484 > 1;\n        bool _5517;\n        if (_5510)\n        {\n            _5517 = _5494 > _3143.fa_shadow_split.x;\n        }\n        else\n        {\n            _5517 = _5510;\n        }\n        if (_5517)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5521 = _5484 > 2;\n        bool _5528;\n        if (_5521)\n        {\n            _5528 = _5494 > _3143.fa_shadow_split.y;\n        }\n        else\n        {\n            _5528 = _5521;\n        }\n        if (_5528)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5532 = _5484 > 3;\n        bool _5539;\n        if (_5532)\n        {\n            _5539 = _5494 > _3143.fa_shadow_split.z;\n        }\n        else\n        {\n            _5539 = _5532;\n        }\n        if (_5539)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1166)\n{\n    if (_1166.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14606 = int(fa_pv_info.x + 0.5);\n    float3 _14610;\n    if (_14606 == 0)\n    {\n        _14610 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14617;\n        if (_14606 == 1)\n        {\n            _14617 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14617 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14606 == 2));\n        }\n        _14610 = _14617;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14610 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _804 = int(g0.w);\n    float2 _818 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _821 = int2(_818);\n    int2 _832 = min((_821 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _837 = _818 - float2(_821);\n    int2 _863 = int2((k - ((k / _804) * _804)) * int(g0.x), ((k / _804) * int(g0.y)) + int(g1.w));\n    float4 _894 = float4(_837.x);\n    return mix(mix(fa_screen_tex.read(uint2((_863 + _821)), 0), fa_screen_tex.read(uint2((_863 + int2(_832.x, _821.y))), 0), _894), mix(fa_screen_tex.read(uint2((_863 + int2(_821.x, _832.y))), 0), fa_screen_tex.read(uint2((_863 + _832)), 0), _894), float4(_837.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _940 = fast::clamp(r, 0.0, g1.y);\n    float _945;\n    if (_940 < g1.x)\n    {\n        _945 = _940 / g1.x;\n    }\n    else\n    {\n        _945 = 1.0 + (((g0.z - 1.0) * log(_940 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _970 = g0.z - 1.0;\n    int _972 = int(fast::clamp(floor(_945), 0.0, _970));\n    float _976;\n    if (_972 == 0)\n    {\n        _976 = 0.0;\n    }\n    else\n    {\n        _976 = g1.x * exp((g1.z * float(_972 - 1)) / _970);\n    }\n    float _1014 = fast::clamp((_940 - _976) / fast::max((g1.x * exp((g1.z * float(_972)) / _970)) - _976, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_972 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _972 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _972;\n    float2 param_7 = s;\n    float4 _1040 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _1043 = _1040.w;\n    float _1047 = fast::max(_1043 - lo.w, 0.0);\n    float _1051;\n    if (_1047 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1055 = -_1047;\n        _1051 = (1.0 - exp(_1055 * _1014)) / (1.0 - exp(_1055));\n    }\n    else\n    {\n        _1051 = _1014;\n    }\n    return float4(mix(lo.xyz, _1040.xyz, float3(_1051)), exp(-mix(lo.w, _1043, _1014)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _11148 = int2(frag) & int2(3);\n    int _11151 = _11148.x;\n    int _11154 = _11148.y;\n    int _11155 = _11154 & 1;\n    int _11168 = _11154 >> 1;\n    return (float((4 * ((2 * ((_11151 & 1) ^ _11155)) + _11155)) + ((2 * ((_11151 >> 1) ^ _11168)) + _11168)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _1166)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _11191 = _1166.fa_retro.z > 0.5;\n    if (_11191)\n    {\n        float3 param = c;\n        float3 _11196 = fa_linear_to_srgb(param);\n        c = _11196;\n    }\n    float _11201 = exp2(_1166.fa_retro.x) - 1.0;\n    float _11206;\n    if (_1166.fa_retro.y > 0.5)\n    {\n        float _11216;\n        if (gl_FragCoord.x >= _1166.fa_stereo_px.x)\n        {\n            _11216 = _1166.fa_stereo_px.x;\n        }\n        else\n        {\n            _11216 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11216, 0.0);\n        _11206 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11206 = 0.5;\n    }\n    c = floor((c * _11201) + float3(_11206)) / float3(_11201);\n    if (_11191)\n    {\n        float3 param_2 = c;\n        float3 _11246 = fa_srgb_to_linear(param_2);\n        c = _11246;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1166 [[buffer(1)]], constant fa_material& _11070 [[buffer(5)]], constant fa_shadows& _3143 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> mask [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16569 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16569 = -_16569;\n    }\n    float2 param = in.fa_uv;\n    float2 _15513 = fa_retro_uv(param, gl_FragCoord, _1166);\n    bool _15520 = _1166.fa_stereo_px.x > 0.0;\n    bool _15528;\n    if (_15520)\n    {\n        _15528 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n    }\n    else\n    {\n        _15528 = _15520;\n    }\n    float4 _15529;\n    if (_15528)\n    {\n        _15529 = _1166.fa_camera_pos_r;\n    }\n    else\n    {\n        _15529 = _1166.fa_camera_pos;\n    }\n    float3 _15541 = fast::normalize(_15529.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1166, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16569, in.fa_world_tangent, _15513, in.fa_vertex_color, _15541, short(gl_FrontFacing) };\n    Surface _15549 = fa_standard_surface(param_2, fa_shadow_smp, _1166, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16600 = _15549.albedo;\n    float _16601 = _15549.alpha;\n    float3 _16602 = _15549.normal;\n    float _16603 = _15549.metallic;\n    float _16604 = _15549.roughness;\n    float _16605 = _15549.occlusion;\n    float3 _16606 = _15549.emission;\n    float _16607 = _15549.clearcoat;\n    float _16608 = _15549.clearcoat_roughness;\n    float3 _16609 = _15549.sheen_color;\n    float _16610 = _15549.sheen_roughness;\n    float _16611 = _15549.anisotropy;\n    float _16612 = _15549.anisotropy_rotation;\n    float _16613 = _15549.specular;\n    float _16614 = _15549.ior;\n    float3 _16615 = _15549.specular_color;\n    float _16616 = _15549.transmission;\n    float _16617 = _15549.thickness;\n    float3 _16618 = _15549.attenuation_color;\n    float _16619 = _15549.attenuation_distance;\n    float _16620 = _15549.hair;\n    float _16621 = _15549.hair_shift;\n    float _16622 = _15549.hair_secondary_shift;\n    float3 _16623 = _15549.hair_secondary_color;\n    float _16624 = _15549.hair_wrap;\n    float2 _16625 = _15549.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16569, in.fa_world_tangent, _15513, in.fa_vertex_color, _15541, short(gl_FrontFacing) };\n    Surface param_4 = _15549;\n    surface(param_3, param_4, mask, mask_smp);\n    _16600 = param_4.albedo;\n    _16601 = param_4.alpha;\n    _16602 = param_4.normal;\n    _16603 = param_4.metallic;\n    _16604 = param_4.roughness;\n    _16605 = param_4.occlusion;\n    _16606 = param_4.emission;\n    _16607 = param_4.clearcoat;\n    _16608 = param_4.clearcoat_roughness;\n    _16609 = param_4.sheen_color;\n    _16610 = param_4.sheen_roughness;\n    _16611 = param_4.anisotropy;\n    _16612 = param_4.anisotropy_rotation;\n    _16613 = param_4.specular;\n    _16614 = param_4.ior;\n    _16615 = param_4.specular_color;\n    _16616 = param_4.transmission;\n    _16617 = param_4.thickness;\n    _16618 = param_4.attenuation_color;\n    _16619 = param_4.attenuation_distance;\n    _16620 = param_4.hair;\n    _16621 = param_4.hair_shift;\n    _16622 = param_4.hair_secondary_shift;\n    _16623 = param_4.hair_secondary_color;\n    _16624 = param_4.hair_wrap;\n    _16625 = param_4.hair_flow;\n    if (_1166.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1166, fa_light_tex, fa_smp, fa_emissive_tex);\n        _16600 = param_6.albedo;\n        _16601 = param_6.alpha;\n        _16602 = param_6.normal;\n        _16603 = param_6.metallic;\n        _16604 = param_6.roughness;\n        _16605 = param_6.occlusion;\n        _16606 = param_6.emission;\n        _16607 = param_6.clearcoat;\n        _16608 = param_6.clearcoat_roughness;\n        _16609 = param_6.sheen_color;\n        _16610 = param_6.sheen_roughness;\n        _16611 = param_6.anisotropy;\n        _16612 = param_6.anisotropy_rotation;\n        _16613 = param_6.specular;\n        _16614 = param_6.ior;\n        _16615 = param_6.specular_color;\n        _16616 = param_6.transmission;\n        _16617 = param_6.thickness;\n        _16618 = param_6.attenuation_color;\n        _16619 = param_6.attenuation_distance;\n        _16620 = param_6.hair;\n        _16621 = param_6.hair_shift;\n        _16622 = param_6.hair_secondary_shift;\n        _16623 = param_6.hair_secondary_color;\n        _16624 = param_6.hair_wrap;\n        _16625 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16569;\n    float3 param_9 = _16600;\n    float3 param_10 = _16602;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1166, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _16600 = param_9;\n    _16602 = param_10;\n    if (_1166.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625 };\n        float3 param_12 = _16569;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1166, fa_light_tex, in.fa_world_pos);\n        _16600 = param_11.albedo;\n        _16601 = param_11.alpha;\n        _16602 = param_11.normal;\n        _16603 = param_11.metallic;\n        _16604 = param_11.roughness;\n        _16605 = param_11.occlusion;\n        _16606 = param_11.emission;\n        _16607 = param_11.clearcoat;\n        _16608 = param_11.clearcoat_roughness;\n        _16609 = param_11.sheen_color;\n        _16610 = param_11.sheen_roughness;\n        _16611 = param_11.anisotropy;\n        _16612 = param_11.anisotropy_rotation;\n        _16613 = param_11.specular;\n        _16614 = param_11.ior;\n        _16615 = param_11.specular_color;\n        _16616 = param_11.transmission;\n        _16617 = param_11.thickness;\n        _16618 = param_11.attenuation_color;\n        _16619 = param_11.attenuation_distance;\n        _16620 = param_11.hair;\n        _16621 = param_11.hair_shift;\n        _16622 = param_11.hair_secondary_shift;\n        _16623 = param_11.hair_secondary_color;\n        _16624 = param_11.hair_wrap;\n        _16625 = param_11.hair_flow;\n    }\n    float param_13 = _16601;\n    float _15600 = fa_alpha_clip(param_13, _11070);\n    _16601 = _15600;\n    fa_lod_dither(gl_FragCoord, _1166);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_1166.fa_emissive.w > 0.5)\n    {\n        result = _16600;\n    }\n    else\n    {\n        float3 _15619 = fast::normalize(_16602);\n        bool _15625 = _1166.fa_pv.y > 0.5;\n        bool _15631;\n        if (_15625)\n        {\n            _15631 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15631 = _15625;\n        }\n        if (_15631)\n        {\n            float3 param_14 = _15619;\n            float3 param_15 = _15541;\n            fa_pv_apply(param_14, param_15, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1166, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15642 = fast::clamp(_16603, 0.0, 1.0);\n        float _15646 = fast::clamp(_16604, 0.0500000007450580596923828125, 1.0);\n        float _15650 = _15646 * _15646;\n        float _15654 = _15650 * _15650;\n        float _15659 = fast::max(dot(_15619, _15541), 9.9999997473787516355514526367188e-05);\n        float _15665 = 1.0 - _15642;\n        float _15666 = fast::clamp(_16616, 0.0, 1.0) * _15665;\n        float3 _15675 = (_16600 * _15665) * (1.0 - _15666);\n        float3 _15682 = mix(float3(0.039999999105930328369140625), _16600, float3(_15642));\n        float3 f0 = _15682;\n        SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _16569, in.fa_world_tangent, _15513, in.fa_vertex_color, _15541, short(gl_FrontFacing) };\n        Surface param_17 = Surface{ _16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625 };\n        float3 param_18 = _15619;\n        float3 param_19 = _15541;\n        float param_20 = _15642;\n        float param_21 = _15646;\n        float3 param_22 = _15682;\n        FaLayers _15698 = fa_layers_setup(param_16, param_17, param_18, param_19, param_20, param_21, param_22);\n        f0 = param_22;\n        float3 param_23 = _15619;\n        float3 lit = (fa_indirect_diffuse(param_23, fa_pv_light, fa_pv_cover, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15675) * _16605;\n        if (_15698.on)\n        {\n            lit *= _15698.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1166.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15796;\n        float _15867;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_24 = ln;\n            int _15739 = fa_cl_light(param_24, fa_shadow_smp, _1166, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_25 = _15739;\n            if (fa_baked_keep(param_25, fa_pv_cover, fa_shadow_smp, _1166, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15753 = (_1166.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15760;\n            if (_15753)\n            {\n                int param_26 = _15739;\n                _15760 = !fa_light_looped(param_26, fa_shadow_smp, _1166, fa_light_tex);\n            }\n            else\n            {\n                _15760 = _15753;\n            }\n            if (_15760)\n            {\n                continue;\n            }\n            float3 sgn = _16569;\n            bool _15769 = _1166.fa_leaf_a.x > 0.0;\n            bool _15776;\n            if (_15769)\n            {\n                int param_27 = _15739;\n                _15776 = fa_light_type(param_27, fa_shadow_smp, _1166, fa_light_tex) < 2.5;\n            }\n            else\n            {\n                _15776 = _15769;\n            }\n            if (_15776)\n            {\n                int param_28 = _15739;\n                float3 param_29 = in.fa_world_pos;\n                float3 param_30 = _16569;\n                sgn = fa_leaf_shadow_normal(param_28, param_29, param_30, fa_shadow_smp, _1166, fa_light_tex);\n            }\n            bool _15795;\n            if (_15698.on)\n            {\n                _15795 = _15698.coat > 0.0;\n            }\n            else\n            {\n                _15795 = _15698.on;\n            }\n            if (_15795)\n            {\n                _15796 = _15698.nc;\n            }\n            else\n            {\n                _15796 = _15619;\n            }\n            bool _15816;\n            if (!_15769)\n            {\n                _15816 = _15698.on && _15698.hair_on;\n            }\n            else\n            {\n                _15816 = _15769;\n            }\n            int param_31 = _15739;\n            float3 param_32 = in.fa_world_pos;\n            float3 param_33 = sgn;\n            float3 param_34 = _15619;\n            float3 param_35 = _15796;\n            bool param_36 = _15816;\n            LightSample _15831 = fa_light_shadowed(param_31, param_32, param_33, param_34, param_35, param_36, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, gl_FragCoord, _1166, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _3143, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            float _15838 = dot(_15619, _15831.direction);\n            float _15839 = fast::max(_15838, 0.0);\n            float _15845 = _15831.attenuation * _15831.shadow;\n            float3 _15850 = fast::normalize(_15831.direction + _15541);\n            float _15855 = fast::max(dot(_15619, _15850), 0.0);\n            float _15860 = fast::max(dot(_15541, _15850), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15698.on)\n                {\n                    _15867 = _15698.f90;\n                }\n                else\n                {\n                    _15867 = 1.0;\n                }\n                int param_37 = _15739;\n                float3 param_38 = in.fa_world_pos;\n                float3 param_39 = _15619;\n                float3 param_40 = _15541;\n                float3 param_41 = _15675;\n                float3 param_42 = f0;\n                float param_43 = _15867;\n                float param_44 = _15646;\n                float param_45 = _15659;\n                float param_46 = _15845;\n                float3 area = fa_area_shade(param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, fa_shadow_smp, _1166, fa_light_tex, fa_light_atlas, fa_env_smp);\n                if (_15698.on)\n                {\n                    FaLayers param_47 = _15698;\n                    float3 param_48 = area;\n                    int param_49 = _15739;\n                    float3 param_50 = _15619;\n                    float3 param_51 = _15541;\n                    float3 param_52 = _15831.direction;\n                    float param_53 = _15659;\n                    float param_54 = _15845;\n                    area = fa_area_layers(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, fa_shadow_smp, _1166, fa_light_tex);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15698.on)\n                {\n                    FaLayers param_55 = _15698;\n                    float3 param_56 = _15675;\n                    float3 param_57 = f0;\n                    float3 param_58 = _15619;\n                    float3 param_59 = _15541;\n                    float3 param_60 = _15831.direction;\n                    float3 param_61 = _15850;\n                    float param_62 = _15839;\n                    float param_63 = _15659;\n                    float param_64 = _15855;\n                    float param_65 = _15860;\n                    float param_66 = _15650;\n                    float param_67 = _15654;\n                    int param_68 = _15739;\n                    lit += (fa_layers_light(param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67) * ((fa_light_rgb(param_68, fa_shadow_smp, _1166, fa_light_tex) * fa_light_tint) * _15845));\n                }\n                else\n                {\n                    float _15971 = ((_15855 * _15855) * (_15654 - 1.0)) + 1.0;\n                    int param_69 = _15739;\n                    lit += (((_15675 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15860, 5.0))) * (((_15654 / ((3.1415927410125732421875 * _15971) * _15971)) * (0.5 / fast::max(mix((2.0 * _15839) * _15659, _15839 + _15659, _15650), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15839))) * (fa_light_rgb(param_69, fa_shadow_smp, _1166, fa_light_tex) * fa_light_tint)) * (_15839 * _15845));\n                }\n            }\n            if (_15769 && (!fa_light_is_area))\n            {\n                float _16039 = fast::clamp(-_15838, 0.0, 1.0);\n                if (_16039 > 0.0)\n                {\n                    int param_70 = _15739;\n                    lit += (((_15675 * _1166.fa_leaf_b.xyz) * (fa_light_rgb(param_70, fa_shadow_smp, _1166, fa_light_tex) * fa_light_tint)) * (((_15845 * _16039) * powr(fast::clamp(dot(_15541, -_15831.direction), 9.9999997473787516355514526367188e-05, 1.0), _1166.fa_leaf_a.y)) * _1166.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1166.fa_gi_px.z > 0.5)\n        {\n            float3 param_71 = in.fa_world_pos;\n            float3 param_72 = _15675;\n            float3 param_73 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _16090 = fa_rt_many(param_71, param_72, param_73, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp, _1166);\n            lit += _16090;\n        }\n        FaLayers param_74 = _15698;\n        float3 param_75 = _15619;\n        float3 param_76 = _15541;\n        float3 param_77 = f0;\n        float param_78 = _15646;\n        float param_79 = _16605;\n        float3 param_80 = _15619;\n        float param_81 = _15646;\n        lit += (fa_layers_ibl(param_74, param_75, param_76, param_77, param_78, param_79, _1166, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_80, param_81, fa_pv_light, fa_pv_cover, _1166, fa_env_smp, fa_probe_atlas));\n        if (_15666 > 0.0)\n        {\n            float _16122;\n            if (_15698.on)\n            {\n                _16122 = _15698.f90;\n            }\n            else\n            {\n                _16122 = 1.0;\n            }\n            float _16130;\n            if (_15698.on)\n            {\n                _16130 = _15698.base_scale;\n            }\n            else\n            {\n                _16130 = 1.0;\n            }\n            Surface param_82 = Surface{ _16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625 };\n            float3 param_83 = _15619;\n            float3 param_84 = _15541;\n            float param_85 = _15646;\n            float3 param_86 = f0;\n            float param_87 = _16122;\n            float param_88 = _16130;\n            float param_89 = _15666;\n            float param_90 = fa_tr_blend;\n            float3 _16154 = fa_transmitted(param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, param_90, fa_screen_tex, fa_shadow_smp, _1166, in.fa_world_pos);\n            fa_tr_blend = param_90;\n            lit += _16154;\n            fa_fog_behind += _16154;\n            fa_fog_behind_k = _15666 * dot(fast::clamp(_16600, float3(0.0), float3(1.0)), float3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    float3 _16171 = result;\n    float3 _16172 = _16171 + _16606;\n    result = _16172;\n    float3 param_91 = _16172;\n    float3 param_92 = in.fa_world_pos;\n    float3 _16178 = fa_shadow_debug(param_91, param_92, fa_vsm_level, fa_vsm_fresh, _3143);\n    result = _16178;\n    float3 param_93 = _16178;\n    result = fa_pv_debug(param_93, fa_pv_cover, fa_pv_info, _1166);\n    bool _16184 = _1166.fa_fog.w > 0.0;\n    bool _16191;\n    if (!_16184)\n    {\n        _16191 = _1166.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _16191 = _16184;\n    }\n    if (_16191)\n    {\n        bool _16207;\n        if (_15520)\n        {\n            _16207 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n        }\n        else\n        {\n            _16207 = _15520;\n        }\n        float4 _16208;\n        if (_16207)\n        {\n            _16208 = _1166.fa_camera_pos_r;\n        }\n        else\n        {\n            _16208 = _1166.fa_camera_pos;\n        }\n        float3 _16218 = in.fa_world_pos - _16208.xyz;\n        float _16224 = dot(_16218, _1166.fa_fog_c.xyz);\n        bool _16228 = _1166.fa_fog_c.w > 0.5;\n        float _16229;\n        if (_16228)\n        {\n            _16229 = _16224;\n        }\n        else\n        {\n            _16229 = length(_16218);\n        }\n        float _16241 = _16229 - _1166.fa_fog_b.x;\n        if (_16241 > 0.0)\n        {\n            float _16250 = _1166.fa_fog.w * _16241;\n            float tau = _16250 * _16250;\n            if (_1166.fa_fog_b.y > 0.0)\n            {\n                float _16266;\n                if (_16228)\n                {\n                    _16266 = in.fa_world_pos.y - (_1166.fa_fog_c.y * _16224);\n                }\n                else\n                {\n                    bool _16286;\n                    if (_15520)\n                    {\n                        _16286 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16286 = _15520;\n                    }\n                    float4 _16287;\n                    if (_16286)\n                    {\n                        _16287 = _1166.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16287 = _1166.fa_camera_pos;\n                    }\n                    _16266 = _16287.y;\n                }\n                float _16306 = mix(_16266, in.fa_world_pos.y, fast::clamp(_1166.fa_fog_b.x / _16229, 0.0, 1.0));\n                float _16310 = in.fa_world_pos.y - _16306;\n                float _16315 = _16306 - _1166.fa_fog_b.z;\n                float _16320 = in.fa_world_pos.y - _1166.fa_fog_b.z;\n                bool _16323 = _16315 <= 0.0;\n                bool _16324 = !_16323;\n                bool _16330;\n                if (_16324)\n                {\n                    _16330 = _1166.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16330 = _16323;\n                }\n                float _16331;\n                if (_16330)\n                {\n                    _16331 = _1166.fa_fog_b.y;\n                }\n                else\n                {\n                    _16331 = _1166.fa_fog_b.y * exp(-fast::min(_1166.fa_fog_b.w * _16315, 80.0));\n                }\n                bool _16358;\n                if (_16324)\n                {\n                    _16358 = _1166.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16358 = _16323;\n                }\n                float _16359;\n                if (_16358)\n                {\n                    _16359 = _1166.fa_fog_b.y * _16315;\n                }\n                else\n                {\n                    _16359 = (_1166.fa_fog_b.y * (1.0 - exp(-fast::min(_1166.fa_fog_b.w * _16315, 80.0)))) / _1166.fa_fog_b.w;\n                }\n                bool _16384 = _16320 <= 0.0;\n                bool _16391;\n                if (!_16384)\n                {\n                    _16391 = _1166.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16391 = _16384;\n                }\n                float _16392;\n                if (_16391)\n                {\n                    _16392 = _1166.fa_fog_b.y * _16320;\n                }\n                else\n                {\n                    _16392 = (_1166.fa_fog_b.y * (1.0 - exp(-fast::min(_1166.fa_fog_b.w * _16320, 80.0)))) / _1166.fa_fog_b.w;\n                }\n                float _16419;\n                if (abs(_16310) < 0.001000000047497451305389404296875)\n                {\n                    _16419 = _16331;\n                }\n                else\n                {\n                    _16419 = (_16392 - _16359) / _16310;\n                }\n                tau += (_16241 * fast::max(_16419, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1166.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_16229 - _1166.fa_retro_b.x) / fast::max(_1166.fa_retro_b.y - _1166.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1166.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16472 = 1.0 - fa_tr_blend;\n        result /= float3(_16472);\n        _16601 *= _16472;\n    }\n    if (_1166.fa_fg0.x > 0.0)\n    {\n        bool _16513;\n        if (_15520)\n        {\n            _16513 = gl_FragCoord.x >= _1166.fa_stereo_px.x;\n        }\n        else\n        {\n            _16513 = _15520;\n        }\n        float4 _16514;\n        if (_16513)\n        {\n            _16514 = _1166.fa_camera_pos_r;\n        }\n        else\n        {\n            _16514 = _1166.fa_camera_pos;\n        }\n        float4 param_94 = _1166.fa_fg0;\n        float4 param_95 = _1166.fa_fg1;\n        float2 param_96 = (gl_FragCoord.xy - _1166.fa_fg_rect.xy) * _1166.fa_fg_rect.zw;\n        float param_97 = length(in.fa_world_pos - _16514.xyz);\n        float4 _16534 = fa_fog_read(param_94, param_95, param_96, param_97, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _16534.w) + (_16534.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1166.fa_retro.x > 0.0)\n    {\n        float3 param_98 = result;\n        float3 _16557 = fa_retro_depth(param_98, gl_FragCoord, _1166);\n        result = _16557;\n    }\n    out.fa_frag_color = float4(result, _16601);\n    return out;\n}\n\n",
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
            "inst_name": "_1166",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3143",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_11070",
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
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int param = int(_389.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _398 = fa_morph_header(fa_anim_header, _389);\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _417)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + int(gl_VertexIndex)) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(fast::max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex)\n{\n    bool _105 = _97.fa_stereo.x > 0.5;\n    bool _115;\n    if (_105)\n    {\n        _115 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97.fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97.fa_view_proj;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _97)\n{\n    bool _134 = _97.fa_retro.x > 0.0;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97.fa_retro.x * _97.fa_retro.y, _97.fa_retro.x) * 0.5;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / float2(_158)) * _154) + float2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _97)\n{\n    float2 _182;\n    if (_97.fa_retro.z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _97);\n    float3 _816 = _623.world_pos;\n    fa_world_pos = _816;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = fa_view_proj_eye(_97, gl_InstanceIndex) * float4(_816, 1.0);\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6, _97);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _97);\n    float inside = 1.0;\n    if (_97.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _829 = clip;\n        inside = _829.w + (_670 * _829.x);\n        _829.x = (0.5 * _829.x) + ((0.5 * _670) * _829.w);\n        clip = _829;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _97 [[buffer(0)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _97, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_1166",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3143",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_11070",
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
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _784 = _596.world_pos;\n    fa_world_pos = _784;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_784, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _801 = clip;\n        inside = _801.w + (_643 * _801.x);\n        _801.x = (0.5 * _801.x) + ((0.5 * _643) * _801.w);\n        clip = _801;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_1166",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3143",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_11070",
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
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _405)\n{\n    int param = int(_405.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _657 = fa_morph_header(fa_anim_header, _405);\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _676)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + int(gl_VertexIndex)) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(fast::max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_405.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_405.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _149 = _113.fa_retro.x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / float2(_173)) * _169) + float2(0.5)) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _197;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1088 = _882.world_pos;\n    fa_world_pos = _1088;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = fa_view_proj_eye(_113, gl_InstanceIndex) * float4(_1088, 1.0);\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6, _113);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _113);\n    float inside = 1.0;\n    if (_113.fa_stereo.x > 0.5)\n    {\n        float _929 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1113 = clip;\n        inside = _1113.w + (_929 * _1113.x);\n        _1113.x = (0.5 * _1113.x) + ((0.5 * _929) * _1113.w);\n        clip = _1113;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_skin& _405 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _966 = int(in.fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _405);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1046;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _113, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_1166",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3143",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_11070",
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _648 = _391.world_pos;\n    float4 _401 = float4(_648, 1.0);\n    fa_world_pos = _648;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_648 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _198)\n{\n    float2 _752;\n    if (_198.fa_retro_b.z > 0.5)\n    {\n        _752 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _752 = uv;\n    }\n    return _752;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _290;\n    if (info.x < 0.0)\n    {\n        _290 = (-1.0) - info.x;\n    }\n    else\n    {\n        _290 = info.x;\n    }\n    int _302 = int(_290);\n    int param = _302 + (level0 >> 1);\n    float4 _309 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _314;\n    if ((level0 & 1) == 0)\n    {\n        _314 = _309.xy;\n    }\n    else\n    {\n        _314 = _309.zw;\n    }\n    float2 _333 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _336 = fract(uv);\n    float2 _351 = fast::min(floor((_336 * _333) * float2(0.0078125)), ceil(_333 * float2(0.0078125)) - float2(1.0));\n    int _367 = (int(_314.x) + (int(_351.y) * int(_314.y))) + int(_351.x);\n    int param_1 = (_302 + 8) + (_367 >> 2);\n    float4 _376 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _379 = _367 & 3;\n    float _383;\n    if (_379 == 0)\n    {\n        _383 = _376.x;\n    }\n    else\n    {\n        float _391;\n        if (_379 == 1)\n        {\n            _391 = _376.y;\n        }\n        else\n        {\n            float _399;\n            if (_379 == 2)\n            {\n                _399 = _376.z;\n            }\n            else\n            {\n                _399 = _376.w;\n            }\n            _391 = _399;\n        }\n        _383 = _391;\n    }\n    float _413 = fast::max(_383 - 1.0, 0.0);\n    float _418 = floor(_413 * 0.000244140625);\n    float _423 = _413 - (_418 * 4096.0);\n    float _428 = floor(_423 * 0.015625);\n    float2 _444 = fast::max(floor(info.yz * exp2(-_418)), float2(1.0));\n    return float4((((float2(_423 - (_428 * 64.0), _428) * 136.0) + float2(4.0)) + fast::clamp((_336 * _444) - (fast::min(floor(_351 * exp2(float(level0) - _418)), ceil(_444 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _444 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _501 = dx * info.yz;\n    float2 _506 = dy * info.yz;\n    float _510 = dot(_501, _501);\n    float _514 = dot(_506, _506);\n    float _536 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _547 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_510, _514), fast::max(_510, _514) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _536);\n    float _550 = floor(_547);\n    weight = _547 - _550;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_550);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_550 + 1.0, _536));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _577 = dx * tap.zw;\n    float2 _582 = dy * tap.zw;\n    float _590 = fast::max(length(_577), length(_582)) * side;\n    float _594;\n    if (_590 > 4.0)\n    {\n        _594 = 4.0 / _590;\n    }\n    else\n    {\n        _594 = 1.0;\n    }\n    return float4(_577 * _594, _582 * _594);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _636 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _642 = fast::min(_636, float2(128.0) - _636);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_642.x, _642.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _736 = fa_linear_to_srgb(param);\n        c = _736;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _744 = fa_srgb_to_linear(param_1);\n            c = _744;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _118;\n    if (bool(i.front_facing))\n    {\n        _118 = i.world_normal;\n    }\n    else\n    {\n        _118 = -i.world_normal;\n    }\n    float3 _142 = fast::normalize(i.world_tangent.xyz - (_118 * dot(_118, i.world_tangent.xyz)));\n    float3 _170 = fast::normalize(((_142 * m.x) + ((cross(_118, _142) * i.world_tangent.w) * m.y)) + (_118 * m.z));\n    float3 _173;\n    if (bool(i.front_facing))\n    {\n        _173 = _170;\n    }\n    else\n    {\n        _173 = -_170;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _198, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _776 = dfdx(i.uv);\n    float2 _780 = dfdy(i.uv);\n    float4 base_t;\n    if (_198.fa_vt[0].z > 0.5)\n    {\n        float4 param = _198.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _776;\n        float2 param_3 = _780;\n        float param_4 = _198.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _776;\n        float2 param_9 = _780;\n        float4 param_10 = param_5;\n        float param_11 = _198.fa_vt[0].w;\n        float4 _822 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _776;\n        float2 param_13 = _780;\n        float4 param_14 = param_6;\n        float param_15 = _198.fa_vt[0].w;\n        float4 _833 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_822.xy, _822.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_833.xy, _833.zw)), float4(param_7));\n        if (_198.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _198.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_198.fa_env_horizon.w));\n    }\n    float param_19 = _198.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _892 = fa_tex_fix(param_21, param_22);\n    float4 _2005 = base_t;\n    _2005.x = _892.x;\n    _2005.y = _892.y;\n    _2005.z = _892.z;\n    base_t = _2005;\n    float4 _907 = (_2005 * _198.fa_base_color) * i.vertex_color;\n    float3 _1937 = i.world_normal;\n    float2 _1960 = float2(0.0);\n    if (_198.fa_maps.z > 0.5)\n    {\n        float2 _929 = dfdx(i.uv);\n        float2 _933 = dfdy(i.uv);\n        float4 normal_t;\n        if (_198.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _198.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _929;\n            float2 param_26 = _933;\n            float param_27 = _198.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _929;\n            float2 param_32 = _933;\n            float4 param_33 = param_28;\n            float param_34 = _198.fa_vt[1].w;\n            float4 _972 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _929;\n            float2 param_36 = _933;\n            float4 param_37 = param_29;\n            float param_38 = _198.fa_vt[1].w;\n            float4 _983 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_972.xy, _972.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_983.xy, _983.zw)), float4(param_30));\n            if (_198.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _198.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_198.fa_env_horizon.w));\n        }\n        float param_42 = _198.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1042 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1042 * 2.0) - float3(1.0);\n        bool _1049 = _198.fa_layers_f.w > 0.5;\n        bool _1056;\n        if (_1049)\n        {\n            _1056 = _198.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1056 = _1049;\n        }\n        if (_1056)\n        {\n            _1960 = m.xy;\n        }\n        else\n        {\n            float3 _1065 = m;\n            float2 _1067 = _1065.xy * _198.fa_maps.x;\n            float3 _2014 = _1065;\n            _2014.x = _1067.x;\n            _2014.y = _1067.y;\n            m = _2014;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2014;\n            _1937 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1081 = dfdx(i.uv);\n    float2 _1085 = dfdy(i.uv);\n    float4 mrt;\n    if (_198.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _198.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1081;\n        float2 param_51 = _1085;\n        float param_52 = _198.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1081;\n        float2 param_57 = _1085;\n        float4 param_58 = param_53;\n        float param_59 = _198.fa_vt[2].w;\n        float4 _1124 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1081;\n        float2 param_61 = _1085;\n        float4 param_62 = param_54;\n        float param_63 = _198.fa_vt[2].w;\n        float4 _1135 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1124.xy, _1124.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1135.xy, _1135.zw)), float4(param_55));\n        if (_198.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _198.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_198.fa_env_horizon.w));\n    }\n    float param_67 = _198.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1193 = fa_tex_fix(param_69, param_70);\n    float4 _2018 = mrt;\n    _2018.x = _1193.x;\n    _2018.y = _1193.y;\n    _2018.z = _1193.z;\n    mrt = _2018;\n    float2 _1219 = dfdx(i.uv);\n    float2 _1223 = dfdy(i.uv);\n    float4 occ_t;\n    if (_198.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _198.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1219;\n        float2 param_74 = _1223;\n        float param_75 = _198.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1219;\n        float2 param_80 = _1223;\n        float4 param_81 = param_76;\n        float param_82 = _198.fa_vt[3].w;\n        float4 _1262 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1219;\n        float2 param_84 = _1223;\n        float4 param_85 = param_77;\n        float param_86 = _198.fa_vt[3].w;\n        float4 _1273 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1262.xy, _1262.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1273.xy, _1273.zw)), float4(param_78));\n        if (_198.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _198.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_198.fa_env_horizon.w));\n    }\n    float param_90 = _198.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1333 = fa_tex_fix(param_92, param_93);\n    float2 _1345 = dfdx(i.uv);\n    float2 _1349 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_198.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _198.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1345;\n        float2 param_97 = _1349;\n        float param_98 = _198.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1345;\n        float2 param_103 = _1349;\n        float4 param_104 = param_99;\n        float param_105 = _198.fa_vt[4].w;\n        float4 _1388 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1345;\n        float2 param_107 = _1349;\n        float4 param_108 = param_100;\n        float param_109 = _198.fa_vt[4].w;\n        float4 _1399 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1388.xy, _1388.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1399.xy, _1399.zw)), float4(param_101));\n        if (_198.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _198.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_198.fa_env_horizon.w));\n    }\n    if (_198.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _198.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1469 = fa_tex_fix(param_115, param_116);\n    float _1942 = _198.fa_layers_a.x;\n    float _1943 = _198.fa_layers_a.y;\n    float _1946 = _198.fa_layers_a.z;\n    float _1945 = _198.fa_layers_b.w;\n    float _1948 = _198.fa_layers_c.x;\n    if (_198.fa_layers_c.z > 0.5)\n    {\n        if (mod(_198.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1942 *= _1333.y;\n            _1943 *= _1333.z;\n            _1945 *= occ_t.w;\n        }\n        if (_198.fa_layers_c.z > 1.5)\n        {\n            _1946 *= mrt.x;\n            _1948 *= mrt.w;\n        }\n    }\n    return Surface{ _907.xyz, _907.w, _1937, fast::clamp(_198.fa_pbr.x * _1193.z, 0.0, 1.0), fast::clamp(_198.fa_pbr.y * _1193.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_198.fa_maps.y * (_1333.x - 1.0)), _198.fa_emissive.xyz + (_198.fa_model_emissive.xyz * _1469), _1942, _1943, _198.fa_layers_b.xyz, _1945, _1946, _198.fa_layers_a.w, _1948, _198.fa_layers_c.y, _198.fa_layers_d.xyz, _198.fa_tr_a.x, _198.fa_tr_a.y, _198.fa_tr_b.xyz, _198.fa_tr_a.z, _198.fa_layers_e.x, _198.fa_layers_e.y, _198.fa_layers_e.z, _198.fa_layers_f.xyz, _198.fa_layers_e.w, _1960 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _678)\n{\n    if (alpha < _678.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _198)\n{\n    float _204;\n    if (gl_FragCoord.x >= _198.fa_stereo_px.x)\n    {\n        _204 = _198.fa_stereo_px.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_204, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _198)\n{\n    if (_198.fa_gi.w != 0.0)\n    {\n        float _232 = fa_dither_noise(gl_FragCoord, _198);\n        bool _235;\n        if (_198.fa_gi.w > 0.0)\n        {\n            _235 = _232 >= _198.fa_gi.w;\n        }\n        else\n        {\n            _235 = _232 < (-_198.fa_gi.w);\n        }\n        if (_235)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _198 [[buffer(1)]], constant fa_material& _678 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], texture2d<float> fa_light_tex [[texture(6)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1808 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1808 = -_1808;\n    }\n    float2 param = in.fa_uv;\n    float2 _1637 = fa_retro_uv(param, gl_FragCoord, _198);\n    bool _1644 = _198.fa_stereo_px.x > 0.0;\n    bool _1652;\n    if (_1644)\n    {\n        _1652 = gl_FragCoord.x >= _198.fa_stereo_px.x;\n    }\n    else\n    {\n        _1652 = _1644;\n    }\n    float4 _1653;\n    if (_1652)\n    {\n        _1653 = _198.fa_camera_pos_r;\n    }\n    else\n    {\n        _1653 = _198.fa_camera_pos;\n    }\n    float3 _1666 = fast::normalize(_1653.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1808, in.fa_world_tangent, _1637, in.fa_vertex_color, _1666, short(gl_FrontFacing) };\n    Surface _1671 = fa_standard_surface(param_1, _198, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _1832 = _1671.normal;\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1808, in.fa_world_tangent, _1637, in.fa_vertex_color, _1666, short(gl_FrontFacing) };\n    Surface param_3 = _1671;\n    surface(param_2, param_3, mask, mask_smp);\n    _1832 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1681 = fa_alpha_clip(param_4, _678);\n    fa_lod_dither(gl_FragCoord, _198);\n    float3 _1687 = fast::normalize(_1832);\n    float3 _1702 = fast::normalize(float3(dot(in.fa_pre_r0, _1687), dot(in.fa_pre_r1, _1687), dot(in.fa_pre_r2, _1687)));\n    float _1714 = _1702.z;\n    float2 e = _1702.xy / float2((abs(_1702.x) + abs(_1702.y)) + abs(_1714));\n    if (_1714 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1757 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1764;\n    if (_1757)\n    {\n        _1764 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1764 = _1757;\n    }\n    if (_1764)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_678",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _414)\n{\n    int param = int(_414.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _414);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _119.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_414.fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _414);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, constant fa_vel_params& _851, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1145 = _870.world_pos;\n    float4 _880 = float4(_1145, 1.0);\n    fa_world_pos = _1145;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = fa_view_proj_eye(_119, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6, _119);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _880).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0);\n        fa_vel_cur = float3((_851.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_851.fa_vel_prev_vp * float4((_1145 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _967).xyz) - (model * _967).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _851 [[buffer(2)]], constant fa_skin& _414 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _119, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, _851, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_678",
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
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1181 = _902.world_pos;\n    float4 _912 = float4(_1181, 1.0);\n    fa_world_pos = _1181;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1181 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_678",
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
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _438)\n{\n    int param = int(_438.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _438);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _450 = int(_438.fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = as_type<float>(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0))\n        {\n            float4 _583 = float4(total);\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _143)\n{\n    return _143.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _143)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex)\n{\n    bool _150 = _143.fa_stereo.x > 0.5;\n    bool _160;\n    if (_150)\n    {\n        _160 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143.fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143.fa_view_proj;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _143)\n{\n    bool _178 = _143.fa_retro.x > 0.0;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143.fa_retro.x * _143.fa_retro.y, _143.fa_retro.x) * 0.5;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / float2(_202)) * _198) + float2(0.5)) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _143)\n{\n    float2 _226;\n    if (_143.fa_retro.z > 0.5)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _668 = int(_438.fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = as_type<float>(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0))\n        {\n            float4 _800 = float4(total);\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_438.fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _438);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _438, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1516) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1329, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now(_143);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _143);\n    float3 _1647 = _1348.world_pos;\n    float4 _1358 = float4(_1647, 1.0);\n    fa_world_pos = _1647;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = fa_view_proj_eye(_143, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6, _143);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _143);\n    fa_pre_depth = -(_143.fa_light_vp * _1358).z;\n    fa_pre_r0 = float3(_143.fa_light_vp[0].x, _143.fa_light_vp[1].x, _143.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143.fa_light_vp[0].y, _143.fa_light_vp[1].y, _143.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143.fa_light_vp[0].z, _143.fa_light_vp[1].z, _143.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0);\n        fa_vel_cur = float3((_1329.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1329.fa_vel_prev_vp * float4((_1647 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1445).xyz) - (model * _1445).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _143 [[buffer(0)]], constant fa_vel_params& _1329 [[buffer(2)]], constant fa_skin& _438 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1525 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _438);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1601;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _143, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1329, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_678",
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
          },
          {
            "slot": 9,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _162)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _162 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _162);\n    float3 _315 = _264.world_pos;\n    out.fa_world_pos = _315;\n    out.fa_world_normal = _264.world_normal;\n    out.fa_world_tangent = _264.world_tangent;\n    out.fa_uv = _264.uv;\n    out.fa_vertex_color = _264.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _162.fa_light_vp * float4(_315, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _215;\n    if (info.x < 0.0)\n    {\n        _215 = (-1.0) - info.x;\n    }\n    else\n    {\n        _215 = info.x;\n    }\n    int _227 = int(_215);\n    int param = _227 + (level0 >> 1);\n    float4 _234 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _239;\n    if ((level0 & 1) == 0)\n    {\n        _239 = _234.xy;\n    }\n    else\n    {\n        _239 = _234.zw;\n    }\n    float2 _258 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _261 = fract(uv);\n    float2 _276 = fast::min(floor((_261 * _258) * float2(0.0078125)), ceil(_258 * float2(0.0078125)) - float2(1.0));\n    int _292 = (int(_239.x) + (int(_276.y) * int(_239.y))) + int(_276.x);\n    int param_1 = (_227 + 8) + (_292 >> 2);\n    float4 _301 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _304 = _292 & 3;\n    float _308;\n    if (_304 == 0)\n    {\n        _308 = _301.x;\n    }\n    else\n    {\n        float _316;\n        if (_304 == 1)\n        {\n            _316 = _301.y;\n        }\n        else\n        {\n            float _324;\n            if (_304 == 2)\n            {\n                _324 = _301.z;\n            }\n            else\n            {\n                _324 = _301.w;\n            }\n            _316 = _324;\n        }\n        _308 = _316;\n    }\n    float _338 = fast::max(_308 - 1.0, 0.0);\n    float _343 = floor(_338 * 0.000244140625);\n    float _348 = _338 - (_343 * 4096.0);\n    float _353 = floor(_348 * 0.015625);\n    float2 _369 = fast::max(floor(info.yz * exp2(-_343)), float2(1.0));\n    return float4((((float2(_348 - (_353 * 64.0), _353) * 136.0) + float2(4.0)) + fast::clamp((_261 * _369) - (fast::min(floor(_276 * exp2(float(level0) - _343)), ceil(_369 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _369 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _426 = dx * info.yz;\n    float2 _431 = dy * info.yz;\n    float _435 = dot(_426, _426);\n    float _439 = dot(_431, _431);\n    float _461 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _472 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_435, _439), fast::max(_435, _439) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _461);\n    float _475 = floor(_472);\n    weight = _472 - _475;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_475);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_475 + 1.0, _461));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _502 = dx * tap.zw;\n    float2 _507 = dy * tap.zw;\n    float _515 = fast::max(length(_502), length(_507)) * side;\n    float _519;\n    if (_515 > 4.0)\n    {\n        _519 = 4.0 / _515;\n    }\n    else\n    {\n        _519 = 1.0;\n    }\n    return float4(_502 * _519, _507 * _519);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _561 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _567 = fast::min(_561, float2(128.0) - _561);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_567.x, _567.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _648 = fa_linear_to_srgb(param);\n        c = _648;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _656 = fa_srgb_to_linear(param_1);\n            c = _656;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _683, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _672 = dfdx(i.uv);\n    float2 _676 = dfdy(i.uv);\n    float4 base_t;\n    if (_683.fa_vt[0].z > 0.5)\n    {\n        float4 param = _683.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _672;\n        float2 param_3 = _676;\n        float param_4 = _683.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _672;\n        float2 param_9 = _676;\n        float4 param_10 = param_5;\n        float param_11 = _683.fa_vt[0].w;\n        float4 _726 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _672;\n        float2 param_13 = _676;\n        float4 param_14 = param_6;\n        float param_15 = _683.fa_vt[0].w;\n        float4 _737 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_726.xy, _726.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_737.xy, _737.zw)), float4(param_7));\n        if (_683.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _683.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_19 = _683.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _796 = fa_tex_fix(param_21, param_22);\n    float4 _1932 = base_t;\n    _1932.x = _796.x;\n    _1932.y = _796.y;\n    _1932.z = _796.z;\n    base_t = _1932;\n    float4 _811 = (_1932 * _683.fa_base_color) * i.vertex_color;\n    float3 _1870 = i.world_normal;\n    float2 _1893 = float2(0.0);\n    if (_683.fa_maps.z > 0.5)\n    {\n        float2 _833 = dfdx(i.uv);\n        float2 _837 = dfdy(i.uv);\n        float4 normal_t;\n        if (_683.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _683.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _833;\n            float2 param_26 = _837;\n            float param_27 = _683.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _833;\n            float2 param_32 = _837;\n            float4 param_33 = param_28;\n            float param_34 = _683.fa_vt[1].w;\n            float4 _876 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _833;\n            float2 param_36 = _837;\n            float4 param_37 = param_29;\n            float param_38 = _683.fa_vt[1].w;\n            float4 _887 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_876.xy, _876.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_887.xy, _887.zw)), float4(param_30));\n            if (_683.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _683.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n        }\n        float param_42 = _683.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _946 = fa_tex_fix(param_44, param_45);\n        float3 m = (_946 * 2.0) - float3(1.0);\n        bool _953 = _683.fa_layers_f.w > 0.5;\n        bool _960;\n        if (_953)\n        {\n            _960 = _683.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _960 = _953;\n        }\n        if (_960)\n        {\n            _1893 = m.xy;\n        }\n        else\n        {\n            float3 _969 = m;\n            float2 _971 = _969.xy * _683.fa_maps.x;\n            float3 _1941 = _969;\n            _1941.x = _971.x;\n            _1941.y = _971.y;\n            m = _1941;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1941;\n            _1870 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _985 = dfdx(i.uv);\n    float2 _989 = dfdy(i.uv);\n    float4 mrt;\n    if (_683.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _683.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _985;\n        float2 param_51 = _989;\n        float param_52 = _683.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _985;\n        float2 param_57 = _989;\n        float4 param_58 = param_53;\n        float param_59 = _683.fa_vt[2].w;\n        float4 _1028 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _985;\n        float2 param_61 = _989;\n        float4 param_62 = param_54;\n        float param_63 = _683.fa_vt[2].w;\n        float4 _1039 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1028.xy, _1028.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1039.xy, _1039.zw)), float4(param_55));\n        if (_683.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _683.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_67 = _683.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1097 = fa_tex_fix(param_69, param_70);\n    float4 _1945 = mrt;\n    _1945.x = _1097.x;\n    _1945.y = _1097.y;\n    _1945.z = _1097.z;\n    mrt = _1945;\n    float2 _1123 = dfdx(i.uv);\n    float2 _1127 = dfdy(i.uv);\n    float4 occ_t;\n    if (_683.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _683.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1123;\n        float2 param_74 = _1127;\n        float param_75 = _683.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1123;\n        float2 param_80 = _1127;\n        float4 param_81 = param_76;\n        float param_82 = _683.fa_vt[3].w;\n        float4 _1166 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1123;\n        float2 param_84 = _1127;\n        float4 param_85 = param_77;\n        float param_86 = _683.fa_vt[3].w;\n        float4 _1177 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1166.xy, _1166.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1177.xy, _1177.zw)), float4(param_78));\n        if (_683.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _683.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_90 = _683.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1237 = fa_tex_fix(param_92, param_93);\n    float2 _1249 = dfdx(i.uv);\n    float2 _1253 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_683.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _683.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1249;\n        float2 param_97 = _1253;\n        float param_98 = _683.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1249;\n        float2 param_103 = _1253;\n        float4 param_104 = param_99;\n        float param_105 = _683.fa_vt[4].w;\n        float4 _1292 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1249;\n        float2 param_107 = _1253;\n        float4 param_108 = param_100;\n        float param_109 = _683.fa_vt[4].w;\n        float4 _1303 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1292.xy, _1292.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1303.xy, _1303.zw)), float4(param_101));\n        if (_683.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _683.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    if (_683.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _683.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1374 = fa_tex_fix(param_115, param_116);\n    float _1875 = _683.fa_layers_a.x;\n    float _1876 = _683.fa_layers_a.y;\n    float _1879 = _683.fa_layers_a.z;\n    float _1878 = _683.fa_layers_b.w;\n    float _1881 = _683.fa_layers_c.x;\n    if (_683.fa_layers_c.z > 0.5)\n    {\n        if (mod(_683.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1875 *= _1237.y;\n            _1876 *= _1237.z;\n            _1878 *= occ_t.w;\n        }\n        if (_683.fa_layers_c.z > 1.5)\n        {\n            _1879 *= mrt.x;\n            _1881 *= mrt.w;\n        }\n    }\n    return Surface{ _811.xyz, _811.w, _1870, fast::clamp(_683.fa_pbr.x * _1097.z, 0.0, 1.0), fast::clamp(_683.fa_pbr.y * _1097.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_683.fa_maps.y * (_1237.x - 1.0)), _683.fa_emissive.xyz + (_683.fa_model_emissive.xyz * _1374), _1875, _1876, _683.fa_layers_b.xyz, _1878, _1879, _683.fa_layers_a.w, _1881, _683.fa_layers_c.y, _683.fa_layers_d.xyz, _683.fa_tr_a.x, _683.fa_tr_a.y, _683.fa_tr_b.xyz, _683.fa_tr_a.z, _683.fa_layers_e.x, _683.fa_layers_e.y, _683.fa_layers_e.z, _683.fa_layers_f.xyz, _683.fa_layers_e.w, _1893 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_hash3(thread float3& p)\n{\n    p = fract(p * 0.103100001811981201171875);\n    p += float3(dot(p, p.zyx + float3(31.31999969482421875)));\n    return fract((p.x + p.y) * p.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_threshold(thread float3& fa_hash_pos)\n{\n    float3 _1533 = dfdx(fa_hash_pos);\n    float3 _1536 = dfdy(fa_hash_pos);\n    float _1541 = log2(fast::max(fast::max(length(_1533), length(_1536)), 9.9999999747524270787835121154785e-07));\n    float _1544 = fract(_1541);\n    float3 _1553 = fa_hash_pos * exp2(-floor(_1541));\n    float3 param = floor(_1553 + float3(0.37000000476837158203125));\n    float _1559 = fa_shadow_hash3(param);\n    float3 param_1 = floor((_1553 * 0.5) + float3(0.37000000476837158203125));\n    float _1568 = fa_shadow_hash3(param_1);\n    float _1570 = mix(_1559, _1568, _1544);\n    float _1577 = fast::clamp(fast::min(_1544, 1.0 - _1544), 9.9999997473787516355514526367188e-05, 0.5);\n    if (_1570 < _1577)\n    {\n        return (_1570 * _1570) / ((2.0 * _1577) * (1.0 - _1577));\n    }\n    float _1595 = 1.0 - _1577;\n    if (_1570 < _1595)\n    {\n        return (_1570 - (0.5 * _1577)) / _1595;\n    }\n    float _1608 = 1.0 - _1570;\n    return 1.0 - ((_1608 * _1608) / ((2.0 * _1577) * _1595));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _683 [[buffer(1)]], constant fa_material& _1696 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], texture2d<float> fa_light_tex [[texture(6)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    float3 _1741 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1741 = -_1741;\n    }\n    bool _1657 = _683.fa_stereo_px.x > 0.0;\n    bool _1667;\n    if (_1657)\n    {\n        _1667 = gl_FragCoord.x >= _683.fa_stereo_px.x;\n    }\n    else\n    {\n        _1667 = _1657;\n    }\n    float4 _1668;\n    if (_1667)\n    {\n        _1668 = _683.fa_camera_pos_r;\n    }\n    else\n    {\n        _1668 = _683.fa_camera_pos;\n    }\n    float3 _1681 = fast::normalize(_1668.xyz - in.fa_world_pos);\n    SurfaceInput param = SurfaceInput{ in.fa_world_pos, _1741, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _1681, short(gl_FrontFacing) };\n    Surface _1686 = fa_standard_surface(param, fa_light_tex, fa_shadow_smp, _683, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float _1764 = _1686.alpha;\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1741, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _1681, short(gl_FrontFacing) };\n    Surface param_2 = _1686;\n    surface(param_1, param_2, mask, mask_smp);\n    _1764 = param_2.alpha;\n    float threshold = _1696.alphaCutoff;\n    float _1700 = fa_shadow_threshold(in.fa_hash_pos);\n    if (_683.fa_layers_c.w > 1.5)\n    {\n        threshold += ((((_1700 * 0.99800002574920654296875) + (-0.499000012874603271484375)) * 2.0) * fast::min(_1696.alphaCutoff, 1.0 - _1696.alphaCutoff));\n    }\n    if (_1764 < threshold)\n    {\n        discard_fragment();\n    }\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_162",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1696",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _268;\n    if (h <= (-3))\n    {\n        _268 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _268 = h;\n    }\n    return _268;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _282)\n{\n    int param = int(_282.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _282, thread uint& gl_VertexIndex)\n{\n    int _292 = fa_morph_header(fa_anim_header, _282);\n    if (_292 < 0)\n    {\n        return;\n    }\n    int param = _292;\n    float4 _301 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _307 = min(int(_301.x), 64);\n    int _311 = int(_301.y);\n    int _316 = max(int(_301.z), 1);\n    int _320 = int(_301.w);\n    int _323 = _320 & 1;\n    int _324 = 1 + _323;\n    int _328 = _324 + ((_320 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _311)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _368;\n    for (int i = 0; i < _307; i++)\n    {\n        int param_1 = (_292 + 1) + (i >> 1);\n        float4 _363 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _368 = _363.xy;\n        }\n        else\n        {\n            _368 = _363.zw;\n        }\n        int _386 = ((int(_368.x) * _311) + int(gl_VertexIndex)) * _328;\n        int param_2 = _386;\n        int param_3 = _316;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _368.y);\n        if (shading)\n        {\n            if (_323 != 0)\n            {\n                int param_4 = _386 + 1;\n                int param_5 = _316;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _368.y);\n            }\n            if ((_320 & 2) != 0)\n            {\n                int param_6 = _386 + _324;\n                int param_7 = _316;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _368.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _445 = tangent;\n    float3 _447 = _445.xyz + dt;\n    tangent.x = _447.x;\n    tangent.y = _447.y;\n    tangent.z = _447.z;\n    bool _461;\n    if (shading)\n    {\n        _461 = int(_282.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _461 = shading;\n    }\n    if (_461)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_320 & 2) != 0)\n        {\n            float4 _477 = tangent;\n            float4 _479 = tangent;\n            float4 _484 = tangent;\n            float3 _486 = _484.xyz * rsqrt(fast::max(dot(_477.xyz, _479.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _486.x;\n            tangent.y = _486.y;\n            tangent.z = _486.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _282, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _282, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _196)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * _196.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _196 [[buffer(0)]], constant fa_skin& _282 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _282, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _601 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _196);\n    float3 _648 = _601.world_pos;\n    out.fa_world_pos = _648;\n    out.fa_world_normal = _601.world_normal;\n    out.fa_world_tangent = _601.world_tangent;\n    out.fa_uv = _601.uv;\n    out.fa_vertex_color = _601.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _196.fa_light_vp * float4(_648, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_196",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_282",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1696",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _268)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_268.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _282 = int(_268.fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = as_type<float>(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            float4 _415 = float4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _181)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _181 [[buffer(0)]], constant fa_skin& _268 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _268);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _543;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _181);\n    float3 _613 = _566.world_pos;\n    out.fa_world_pos = _613;\n    out.fa_world_normal = _566.world_normal;\n    out.fa_world_tangent = _566.world_tangent;\n    out.fa_uv = _566.uv;\n    out.fa_vertex_color = _566.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _181.fa_light_vp * float4(_613, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_181",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_268",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1696",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _264 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _264) & 65535u);\n    return float((weights[i >> 1] >> _264) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _298)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_298.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _312 = int(_298.fa_skin_layout.x);\n    if (_312 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _329 = as_type<float>(weights[i]);\n            int _342 = base + ((int(joints[i]) + ((_329 < 0.0) ? 256 : 0)) * 3);\n            float _345 = abs(_329);\n            int param = _342;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _345);\n            int param_1 = _342 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _345);\n            int param_2 = _342 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _345);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _312)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _396 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_396 == 0.0)\n            {\n                break;\n            }\n            int _407 = base + (param_6 * 3);\n            total += _396;\n            int param_7 = _407;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _396);\n            int param_8 = _407 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _396);\n            int param_9 = _407 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _396);\n        }\n        if ((_312 < 8) && (total > 0.0))\n        {\n            float4 _445 = float4(total);\n            r0 /= _445;\n            r1 /= _445;\n            r2 /= _445;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _101 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_101 >> 16) & 255), float((_101 >> 8) & 255), float(_101 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _531;\n    if (h <= (-3))\n    {\n        _531 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _531 = h;\n    }\n    return _531;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _298)\n{\n    int param = int(_298.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _298, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _551 = fa_morph_header(fa_anim_header, _298);\n    if (_551 < 0)\n    {\n        return;\n    }\n    int param = _551;\n    float4 _560 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _566 = min(int(_560.x), 64);\n    int _570 = int(_560.y);\n    int _575 = max(int(_560.z), 1);\n    int _579 = int(_560.w);\n    int _582 = _579 & 1;\n    int _583 = 1 + _582;\n    int _587 = _583 + ((_579 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _570)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _627;\n    for (int i = 0; i < _566; i++)\n    {\n        int param_1 = (_551 + 1) + (i >> 1);\n        float4 _622 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _627 = _622.xy;\n        }\n        else\n        {\n            _627 = _622.zw;\n        }\n        int _645 = ((int(_627.x) * _570) + int(gl_VertexIndex)) * _587;\n        int param_2 = _645;\n        int param_3 = _575;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _627.y);\n        if (shading)\n        {\n            if (_582 != 0)\n            {\n                int param_4 = _645 + 1;\n                int param_5 = _575;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _627.y);\n            }\n            if ((_579 & 2) != 0)\n            {\n                int param_6 = _645 + _583;\n                int param_7 = _575;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _627.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _704 = tangent;\n    float3 _706 = _704.xyz + dt;\n    tangent.x = _706.x;\n    tangent.y = _706.y;\n    tangent.z = _706.z;\n    bool _720;\n    if (shading)\n    {\n        _720 = int(_298.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _720 = shading;\n    }\n    if (_720)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_579 & 2) != 0)\n        {\n            float4 _736 = tangent;\n            float4 _738 = tangent;\n            float4 _743 = tangent;\n            float3 _745 = _743.xyz * rsqrt(fast::max(dot(_736.xyz, _738.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _745.x;\n            tangent.y = _745.y;\n            tangent.z = _745.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _298, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _298, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _211)\n{\n    float3 _151 = cross(model[1].xyz, model[2].xyz);\n    float _156 = (dot(model[0].xyz, _151) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_151 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _156, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _156), texcoord0 * _211.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _211 [[buffer(0)]], constant fa_skin& _298 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _774 = int(in.fa_inst_m0.w);\n    fa_anim_header = _774;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = _774;\n    float4x4 _834 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _298);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _298, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _834;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData _873 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _211);\n    float3 _920 = _873.world_pos;\n    out.fa_world_pos = _920;\n    out.fa_world_normal = _873.world_normal;\n    out.fa_world_tangent = _873.world_tangent;\n    out.fa_uv = _873.uv;\n    out.fa_vertex_color = _873.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _211.fa_light_vp * float4(_920, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_211",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_298",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1696",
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
      "fsFrom": "shadow"
    }
  }
}
