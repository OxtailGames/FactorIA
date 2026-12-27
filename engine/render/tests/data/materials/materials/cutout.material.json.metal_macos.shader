{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _7021 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847)\n{\n    float2 _10701;\n    if (_847.fa_retro_b.z > 0.5)\n    {\n        _10701 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10701 = uv;\n    }\n    return _10701;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1975 = _847.fa_cl_info.x < 0.0;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = _847.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    bool _1990;\n    if (!_1982)\n    {\n        _1990 = _847.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1990 = _1982;\n    }\n    bool _1997;\n    if (!_1990)\n    {\n        _1997 = _847.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1997 = _1990;\n    }\n    bool _2004;\n    if (!_1997)\n    {\n        _2004 = _847.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2004 = _1997;\n    }\n    if (_2004)\n    {\n        return float4(0.0);\n    }\n    float4 _2014 = float4(world_pos, 1.0);\n    float _2020 = dot(_847.fa_cl_vpw, _2014);\n    if (!(_2020 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2042 = float2(dot(_847.fa_cl_vpx, _2014), dot(_847.fa_cl_vpy, _2014)) / float2(_2020);\n    int _2046 = int(_847.fa_cl_grid.x);\n    int _2050 = int(_847.fa_cl_grid.y);\n    int param = (int(_847.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_847.fa_cl_fwd.xyz, world_pos) + _847.fa_cl_fwd.w, _847.fa_cl_grid.w) / _847.fa_cl_grid.w) * _847.fa_cl_grid.z)), 0, int(_847.fa_cl_info.y) - 1) * _2050) + clamp(int(floor(((_2042.y * 0.5) + 0.5) * _847.fa_cl_grid.y)), 0, _2050 - 1)) * _2046)) + clamp(int(floor(((_2042.x * 0.5) + 0.5) * _847.fa_cl_grid.x)), 0, _2046 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2126 = fa_cluster_texel(param, _847, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2126.x), int(_2126.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9003 = dot(_847.fa_ct_fwd.xyz, world_pos) + _847.fa_ct_fwd.w;\n    float _9006 = fwidth(_9003);\n    bool _9009 = _847.fa_ct_b.y > 0.5;\n    bool _9016;\n    if (!_9009)\n    {\n        _9016 = _847.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9016 = _9009;\n    }\n    if (_9016)\n    {\n        fa_rt_slope = fast::min(1.5 * _9006, 0.100000001490116119384765625 * _9003);\n    }\n    fa_cl_ndir = int(_847.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9031 = fa_cluster_lookup(param, _847, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _9031.x;\n    fa_cl_local = _9031.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10266;\n    if (info.x < 0.0)\n    {\n        _10266 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10266 = info.x;\n    }\n    int _10277 = int(_10266);\n    int param = _10277 + (level0 >> 1);\n    float4 _10284 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _10289;\n    if ((level0 & 1) == 0)\n    {\n        _10289 = _10284.xy;\n    }\n    else\n    {\n        _10289 = _10284.zw;\n    }\n    float2 _10307 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10310 = fract(uv);\n    float2 _10324 = fast::min(floor((_10310 * _10307) * float2(0.0078125)), ceil(_10307 * float2(0.0078125)) - float2(1.0));\n    int _10340 = (int(_10289.x) + (int(_10324.y) * int(_10289.y))) + int(_10324.x);\n    int param_1 = (_10277 + 8) + (_10340 >> 2);\n    float4 _10348 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10351 = _10340 & 3;\n    float _10355;\n    if (_10351 == 0)\n    {\n        _10355 = _10348.x;\n    }\n    else\n    {\n        float _10363;\n        if (_10351 == 1)\n        {\n            _10363 = _10348.y;\n        }\n        else\n        {\n            float _10371;\n            if (_10351 == 2)\n            {\n                _10371 = _10348.z;\n            }\n            else\n            {\n                _10371 = _10348.w;\n            }\n            _10363 = _10371;\n        }\n        _10355 = _10363;\n    }\n    float _10385 = fast::max(_10355 - 1.0, 0.0);\n    float _10390 = floor(_10385 * 0.000244140625);\n    float _10395 = _10385 - (_10390 * 4096.0);\n    float _10399 = floor(_10395 * 0.015625);\n    float2 _10415 = fast::max(floor(info.yz * exp2(-_10390)), float2(1.0));\n    return float4((((float2(_10395 - (_10399 * 64.0), _10399) * 136.0) + float2(4.0)) + fast::clamp((_10310 * _10415) - (fast::min(floor(_10324 * exp2(float(level0) - _10390)), ceil(_10415 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10415 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _10468 = dx * info.yz;\n    float2 _10473 = dy * info.yz;\n    float _10477 = dot(_10468, _10468);\n    float _10481 = dot(_10473, _10473);\n    float _10502 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10511 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10477, _10481), fast::max(_10477, _10481) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10502);\n    float _10514 = floor(_10511);\n    weight = _10511 - _10514;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10514);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10514 + 1.0, _10502));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10541 = dx * tap.zw;\n    float2 _10546 = dy * tap.zw;\n    float _10554 = fast::max(length(_10541), length(_10546)) * side;\n    float _10558;\n    if (_10554 > 4.0)\n    {\n        _10558 = 4.0 / _10554;\n    }\n    else\n    {\n        _10558 = 1.0;\n    }\n    return float4(_10541 * _10558, _10546 * _10558);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10600 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10606 = fast::min(_10600, float2(128.0) - _10600);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10606.x, _10606.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10685 = fa_linear_to_srgb(param);\n        c = _10685;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10693 = fa_srgb_to_linear(param_1);\n            c = _10693;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _769;\n    if (bool(i.front_facing))\n    {\n        _769 = i.world_normal;\n    }\n    else\n    {\n        _769 = -i.world_normal;\n    }\n    float3 _793 = fast::normalize(i.world_tangent.xyz - (_769 * dot(_769, i.world_tangent.xyz)));\n    float3 _820 = fast::normalize(((_793 * m.x) + ((cross(_769, _793) * i.world_tangent.w) * m.y)) + (_769 * m.z));\n    float3 _823;\n    if (bool(i.front_facing))\n    {\n        _823 = _820;\n    }\n    else\n    {\n        _823 = -_820;\n    }\n    return _823;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10830 = dfdx(i.uv);\n    float2 _10834 = dfdy(i.uv);\n    float4 base_t;\n    if (_847.fa_vt[0].z > 0.5)\n    {\n        float4 param = _847.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10830;\n        float2 param_3 = _10834;\n        float param_4 = _847.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10830;\n        float2 param_9 = _10834;\n        float4 param_10 = param_5;\n        float param_11 = _847.fa_vt[0].w;\n        float4 _10874 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10830;\n        float2 param_13 = _10834;\n        float4 param_14 = param_6;\n        float param_15 = _847.fa_vt[0].w;\n        float4 _10885 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10874.xy, _10874.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10885.xy, _10885.zw)), float4(param_7));\n        if (_847.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _847.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_847.fa_env_horizon.w));\n    }\n    float param_19 = _847.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10944 = fa_tex_fix(param_21, param_22);\n    float4 _16235 = base_t;\n    _16235.x = _10944.x;\n    _16235.y = _10944.y;\n    _16235.z = _10944.z;\n    base_t = _16235;\n    float4 _10958 = (_16235 * _847.fa_base_color) * i.vertex_color;\n    float3 _15888 = i.world_normal;\n    float2 _15911 = float2(0.0);\n    if (_847.fa_maps.z > 0.5)\n    {\n        float2 _10978 = dfdx(i.uv);\n        float2 _10982 = dfdy(i.uv);\n        float4 normal_t;\n        if (_847.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _847.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10978;\n            float2 param_26 = _10982;\n            float param_27 = _847.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _10978;\n            float2 param_32 = _10982;\n            float4 param_33 = param_28;\n            float param_34 = _847.fa_vt[1].w;\n            float4 _11021 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10978;\n            float2 param_36 = _10982;\n            float4 param_37 = param_29;\n            float param_38 = _847.fa_vt[1].w;\n            float4 _11032 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11021.xy, _11021.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11032.xy, _11032.zw)), float4(param_30));\n            if (_847.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _847.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_847.fa_env_horizon.w));\n        }\n        float param_42 = _847.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11091 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11091 * 2.0) - float3(1.0);\n        bool _11098 = _847.fa_layers_f.w > 0.5;\n        bool _11105;\n        if (_11098)\n        {\n            _11105 = _847.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11105 = _11098;\n        }\n        if (_11105)\n        {\n            _15911 = m.xy;\n        }\n        else\n        {\n            float3 _11114 = m;\n            float2 _11116 = _11114.xy * _847.fa_maps.x;\n            float3 _16244 = _11114;\n            _16244.x = _11116.x;\n            _16244.y = _11116.y;\n            m = _16244;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _16244;\n            _15888 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11130 = dfdx(i.uv);\n    float2 _11134 = dfdy(i.uv);\n    float4 mrt;\n    if (_847.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _847.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11130;\n        float2 param_51 = _11134;\n        float param_52 = _847.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _11130;\n        float2 param_57 = _11134;\n        float4 param_58 = param_53;\n        float param_59 = _847.fa_vt[2].w;\n        float4 _11173 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11130;\n        float2 param_61 = _11134;\n        float4 param_62 = param_54;\n        float param_63 = _847.fa_vt[2].w;\n        float4 _11184 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11173.xy, _11173.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11184.xy, _11184.zw)), float4(param_55));\n        if (_847.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _847.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_847.fa_env_horizon.w));\n    }\n    float param_67 = _847.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11242 = fa_tex_fix(param_69, param_70);\n    float4 _16248 = mrt;\n    _16248.x = _11242.x;\n    _16248.y = _11242.y;\n    _16248.z = _11242.z;\n    mrt = _16248;\n    float2 _11266 = dfdx(i.uv);\n    float2 _11270 = dfdy(i.uv);\n    float4 occ_t;\n    if (_847.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _847.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11266;\n        float2 param_74 = _11270;\n        float param_75 = _847.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _11266;\n        float2 param_80 = _11270;\n        float4 param_81 = param_76;\n        float param_82 = _847.fa_vt[3].w;\n        float4 _11309 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11266;\n        float2 param_84 = _11270;\n        float4 param_85 = param_77;\n        float param_86 = _847.fa_vt[3].w;\n        float4 _11320 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11309.xy, _11309.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11320.xy, _11320.zw)), float4(param_78));\n        if (_847.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _847.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_847.fa_env_horizon.w));\n    }\n    float param_90 = _847.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11379 = fa_tex_fix(param_92, param_93);\n    float2 _11391 = dfdx(i.uv);\n    float2 _11395 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_847.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _847.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11391;\n        float2 param_97 = _11395;\n        float param_98 = _847.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _11391;\n        float2 param_103 = _11395;\n        float4 param_104 = param_99;\n        float param_105 = _847.fa_vt[4].w;\n        float4 _11434 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11391;\n        float2 param_107 = _11395;\n        float4 param_108 = param_100;\n        float param_109 = _847.fa_vt[4].w;\n        float4 _11445 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11434.xy, _11434.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11445.xy, _11445.zw)), float4(param_101));\n        if (_847.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _847.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_847.fa_env_horizon.w));\n    }\n    float param_113 = _847.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11509 = fa_tex_fix(param_115, param_116);\n    float _15893 = _847.fa_layers_a.x;\n    float _15894 = _847.fa_layers_a.y;\n    float _15897 = _847.fa_layers_a.z;\n    float _15896 = _847.fa_layers_b.w;\n    float _15899 = _847.fa_layers_c.x;\n    if (_847.fa_layers_c.z > 0.5)\n    {\n        if (mod(_847.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _15893 *= _11379.y;\n            _15894 *= _11379.z;\n            _15896 *= occ_t.w;\n        }\n        if (_847.fa_layers_c.z > 1.5)\n        {\n            _15897 *= mrt.x;\n            _15899 *= mrt.w;\n        }\n    }\n    return Surface{ _10958.xyz, _10958.w, _15888, fast::clamp(_847.fa_pbr.x * _11242.z, 0.0, 1.0), fast::clamp(_847.fa_pbr.y * _11242.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_847.fa_maps.y * (_11379.x - 1.0)), _847.fa_emissive.xyz + (_847.fa_model_emissive.xyz * _11509), _15893, _15894, _847.fa_layers_b.xyz, _15896, _15897, _847.fa_layers_a.w, _15899, _847.fa_layers_c.y, _847.fa_layers_d.xyz, _847.fa_tr_a.x, _847.fa_tr_a.y, _847.fa_tr_b.xyz, _847.fa_tr_a.z, _847.fa_layers_e.x, _847.fa_layers_e.y, _847.fa_layers_e.z, _847.fa_layers_f.xyz, _847.fa_layers_e.w, _15911 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2206 = rect.zw - rect.xy;\n    float2 _2210 = _2206 * atlas;\n    float2 _2214 = ddx * _2210;\n    float2 _2218 = ddy * _2210;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2206)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2214, _2214), dot(_2218, _2218)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2251 = _847.fa_counts.y < 0.5;\n    bool _2258;\n    if (!_2251)\n    {\n        _2258 = _847.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2258 = _2251;\n    }\n    if (_2258)\n    {\n        return;\n    }\n    float3 _2264 = dfdx(world_pos);\n    float3 _2267 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2271 = fa_cluster_texel(param, _847, fa_light_tex, fa_shadow_smp);\n    int _2275 = int(_2271.w);\n    if (_2275 < 1)\n    {\n        return;\n    }\n    int _2285 = int(_847.fa_counts.y + 0.5);\n    int param_1 = _2285;\n    float4 _2289 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2292 = _2289.yz;\n    int _2296 = int(_2289.w);\n    int param_2 = _2285 + 1;\n    float4 _2301 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2302 = _2301.x;\n    int _2308 = int(_847.fa_counts.w + 0.5) - 1;\n    int _2312 = int(_2271.z);\n    float3 _2577;\n    for (int k = 0; k < _2275; k++)\n    {\n        int _2325 = _2312 + k;\n        int param_3 = _2296 + (_2325 >> 2);\n        int _2342 = (_2285 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2325 & 3]) * 7);\n        int param_4 = _2342 + 6;\n        float4 _2347 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2347.w + 0.5) >> _2308) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2342;\n        float4 _2362 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2342 + 1;\n        float4 _2367 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2342 + 2;\n        float4 _2372 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2375 = _2362.xyz;\n        float _2380 = dot(_2375, world_pos) + _2362.w;\n        float3 _2382 = _2367.xyz;\n        float _2387 = dot(_2382, world_pos) + _2367.w;\n        float3 _2389 = _2372.xyz;\n        float _2394 = dot(_2389, world_pos) + _2372.w;\n        bool _2399 = abs(_2380) > 0.5;\n        bool _2407;\n        if (!_2399)\n        {\n            _2407 = abs(_2387) > 0.5;\n        }\n        else\n        {\n            _2407 = _2399;\n        }\n        bool _2415;\n        if (!_2407)\n        {\n            _2415 = abs(_2394) > 0.5;\n        }\n        else\n        {\n            _2415 = _2407;\n        }\n        if (_2415)\n        {\n            continue;\n        }\n        float _2430 = fast::clamp(dot(geo_normal, fast::normalize(_2389)) * _2347.z, 0.0, 1.0);\n        if (_2430 <= 0.0)\n        {\n            continue;\n        }\n        float _2450 = (fast::clamp((0.5 - abs(_2394)) * 10.0, 0.0, 1.0) * _2430) * _2347.x;\n        float2 _2458 = float2(_2380 + 0.5, 0.5 - _2387);\n        float2 _2468 = float2(dot(_2375, _2264), dot(_2382, _2264));\n        float2 _2478 = float2(dot(_2375, _2267), dot(_2382, _2267));\n        int param_8 = _2342 + 5;\n        float4 _2483 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2342 + 3;\n        float4 _2488 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2342 + 4;\n        float4 _2493 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2483.xyz;\n        bool _2503 = _2488.z > _2488.x;\n        if (_2503)\n        {\n            float4 param_11 = _2488;\n            float2 param_12 = _2458;\n            float2 param_13 = _2292;\n            float2 param_14 = _2468;\n            float2 param_15 = _2478;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2302 > 0.5) && (_2302 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2529 = fa_dc_to_linear(param_16);\n                float4 _15989 = tx;\n                _15989.x = _2529.x;\n                _15989.y = _2529.y;\n                _15989.z = _2529.z;\n                tx = _15989;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2450 * tex_a) * _2483.w, 0.0, 1.0)));\n        if (_2493.z > _2493.x)\n        {\n            float4 param_17 = _2493;\n            float2 param_18 = _2458;\n            float2 param_19 = _2292;\n            float2 param_20 = _2468;\n            float2 param_21 = _2478;\n            float4 _2573 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2302 > 1.5)\n            {\n                float3 param_22 = _2573.xyz;\n                float3 _2583 = fa_dc_to_srgb(param_22);\n                _2577 = _2583;\n            }\n            else\n            {\n                _2577 = _2573.xyz;\n            }\n            float3 _2592 = (_2577 * 2.0) - float3(1.0);\n            float2 _2597 = _2592.xy * _2347.y;\n            float3 _2619 = (fast::normalize(_2375) * _2597.x) + (fast::normalize(_2382) * _2597.y);\n            float3 _2622 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2622, fast::normalize((_2622 * fast::max(_2592.z, 0.0500000007450580596923828125)) + (_2619 - (_2622 * dot(_2622, _2619)))), float3(fast::clamp(_2450 * (_2503 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11838 = ix < org.x;\n    bool _11847;\n    if (!_11838)\n    {\n        _11847 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11847 = _11838;\n    }\n    bool _11855;\n    if (!_11847)\n    {\n        _11855 = iz < org.y;\n    }\n    else\n    {\n        _11855 = _11847;\n    }\n    bool _11864;\n    if (!_11855)\n    {\n        _11864 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11864 = _11855;\n    }\n    if (_11864)\n    {\n        return 0.0;\n    }\n    int _11874 = ((ix & 31) * 32) + (iz & 31);\n    int _11879 = base + (_11874 >> 2);\n    float4 _11890 = fa_light_tex.read(uint2(int2(_11879 & 1023, _11879 >> 10)), 0);\n    int _11893 = _11874 & 3;\n    float _11897;\n    if (_11893 == 0)\n    {\n        _11897 = _11890.x;\n    }\n    else\n    {\n        float _11905;\n        if (_11893 == 1)\n        {\n            _11905 = _11890.y;\n        }\n        else\n        {\n            float _11913;\n            if (_11893 == 2)\n            {\n                _11913 = _11890.z;\n            }\n            else\n            {\n                _11913 = _11890.w;\n            }\n            _11905 = _11913;\n        }\n        _11897 = _11905;\n    }\n    return float(y < (_11897 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_847.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11943 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11948 = _11943.xz - float2(0.5);\n    float2 _11951 = floor(_11948);\n    float2 _11955 = _11948 - _11951;\n    int _11959 = int(_11951.x);\n    int _11963 = int(_11951.y);\n    int _11967 = int(_847.fa_weather3.x);\n    int2 _11975 = int2(int(_847.fa_weather3.y), int(_847.fa_weather3.z));\n    int param = _11959;\n    int param_1 = _11963;\n    float _11983 = _11943.y;\n    float param_2 = _11983;\n    int param_3 = _11967;\n    int2 param_4 = _11975;\n    int _11991 = _11959 + 1;\n    int param_5 = _11991;\n    int param_6 = _11963;\n    float param_7 = _11983;\n    int param_8 = _11967;\n    int2 param_9 = _11975;\n    int _12005 = _11963 + 1;\n    int param_10 = _11959;\n    int param_11 = _12005;\n    float param_12 = _11983;\n    int param_13 = _11967;\n    int2 param_14 = _11975;\n    int param_15 = _11991;\n    int param_16 = _12005;\n    float param_17 = _11983;\n    int param_18 = _11967;\n    int2 param_19 = _11975;\n    float _12035 = _11955.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _12035), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _12035), _11955.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _847)\n{\n    return _847.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11625 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11635 = _11625 + float3(dot(_11625, _11625.yzx + float3(33.3300018310546875)));\n    return fract((_11635.x + _11635.y) * _11635.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11649 = floor(p);\n    float2 _11652 = fract(p);\n    float2 _11660 = (_11652 * _11652) * (float2(3.0) - (_11652 * 2.0));\n    float2 _11665 = mod(_11649, float2(period));\n    float2 _11672 = mod(_11649 + float2(1.0), float2(period));\n    float2 param = _11665;\n    float2 param_1 = float2(_11672.x, _11665.y);\n    float _11684 = _11660.x;\n    float2 param_2 = float2(_11665.x, _11672.y);\n    float2 param_3 = _11672;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11684), mix(fa_hash21(param_2), fa_hash21(param_3), _11684), _11660.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _847)\n{\n    float _11727 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11727 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11735 = xz * 3.0;\n    float2 _11741 = mod(floor(_11735), float2(3840.0));\n    float2 param = _11741 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11759 = fract(_11735) - float2(0.5);\n    float2 param_1 = _11741 + float2(3.0);\n    float2 param_2 = _11741 + float2(29.0);\n    float2 _11777 = _11759 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11741 + float2(17.0);\n    float _11789 = fract((_847.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11792 = length(_11777);\n    float _11797 = _11792 - (_11789 * 0.3499999940395355224609375);\n    return (_11777 / float2(fast::max(_11792, 9.9999997473787516355514526367188e-05))) * ((sin(_11797 * 70.0) * (((1.0 - _11789) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11797)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11759.x), abs(_11759.y))))) * _11727);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _12051 = fast::clamp(_847.fa_weather.x, 0.0, 1.0);\n    float wet = _12051;\n    float _12055 = fast::clamp(_847.fa_weather.y, 0.0, 1.0);\n    float snow = _12055;\n    float _12059 = fast::clamp(_847.fa_weather.w, 0.0, 1.0);\n    float pud = _12059;\n    if (((_12051 <= 0.0) && (_12055 <= 0.0)) && (_12059 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12077 = 1.0 - fa_shelter(param, _847, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _12079 = wet;\n    float _12080 = _12079 * _12077;\n    wet = _12080;\n    float _12082 = snow;\n    float _12083 = _12082 * _12077;\n    snow = _12083;\n    float _12085 = pud;\n    float _12086 = _12085 * _12077;\n    pud = _12086;\n    if (((_12080 <= 0.0) && (_12083 <= 0.0)) && (_12086 <= 0.0))\n    {\n        return;\n    }\n    float3 _12101 = s.normal;\n    float _12105 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12101).y);\n    float _12108 = s.metallic;\n    float _12110 = 1.0 - fast::clamp(_12108, 0.0, 1.0);\n    float _12114 = 1.0 - _12105;\n    float _12115 = wet * _12114;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12115) * _12110));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12115);\n    float _12138 = (0.300000011920928955078125 * _12115) * _12110;\n    if (_12138 > s.clearcoat)\n    {\n        s.clearcoat = _12138;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12151;\n    if (pud > 0.0)\n    {\n        _12151 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12151 = 0.0;\n    }\n    if (_12151 > 0.0)\n    {\n        float2 _12169 = fa_world_pos.xz + fa_weather_origin(_847);\n        float2 param_1 = _12169 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12169 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12202 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12151) * _12114;\n        if (_12202 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12202));\n            float _12217 = fast::clamp(_847.fa_weather2.x, 0.0, 1.0);\n            if (_12217 > 0.0)\n            {\n                float2 param_5 = _12169;\n                float param_6 = _12217;\n                float param_7 = fa_footprint;\n                float2 _12229 = fa_ripples(param_5, param_6, param_7, _847);\n                n += (float3(_12229.x, 0.0, _12229.y) * _12202);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12202));\n            s.metallic *= (1.0 - _12202);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12202);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12202);\n            s.clearcoat = fast::max(s.clearcoat, _12202);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_847.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12105 * 0.949999988079071044921875));\n    s.metallic *= _12114;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12105);\n    s.clearcoat *= _12114;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _10639)\n{\n    if (alpha < _10639.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847)\n{\n    float _853;\n    if (gl_FragCoord.x >= _847.fa_stereo_px.x)\n    {\n        _853 = _847.fa_stereo_px.x;\n    }\n    else\n    {\n        _853 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_853, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847)\n{\n    if (_847.fa_gi.w != 0.0)\n    {\n        float _881 = fa_dither_noise(gl_FragCoord, _847);\n        bool _884;\n        if (_847.fa_gi.w > 0.0)\n        {\n            _884 = _881 >= _847.fa_gi.w;\n        }\n        else\n        {\n            _884 = _881 < (-_847.fa_gi.w);\n        }\n        if (_884)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _12930 = float(3 << rootLevel);\n    float span = _12930;\n    float3 _12936 = floor(rel / float3(_12930));\n    bool _12939 = any(_12936 < float3(0.0));\n    bool _12947;\n    if (!_12939)\n    {\n        _12947 = any(_12936 >= dims);\n    }\n    else\n    {\n        _12947 = _12939;\n    }\n    if (_12947)\n    {\n        return 0;\n    }\n    int _12967 = int((_12936.x + (dims.x * (_12936.y + (dims.y * _12936.z)))) + 0.5);\n    int param = base + (_12967 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_12967 & 3]);\n    float3 org = _12936 * span;\n    int _12985 = rootLevel + 2;\n    for (int k = 0; (k < _12985) && (code > 0); k++)\n    {\n        float _12998 = span;\n        float _12999 = _12998 * 0.5;\n        span = _12999;\n        float3 _13001 = org;\n        float3 _13006 = step(_13001 + float3(_12999), rel);\n        org = _13001 + (_13006 * _12999);\n        int _13024 = int(((_13006.x + (2.0 * _13006.y)) + (4.0 * _13006.z)) + 0.5);\n        int param_1 = (base + code) + (_13024 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_13024 & 3]);\n    }\n    int _13041;\n    if (code < 0)\n    {\n        _13041 = -code;\n    }\n    else\n    {\n        _13041 = 0;\n    }\n    return _13041;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6127 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6130 = _6127.x;\n    float _6132 = _6127.z;\n    float2 e = float2(_6130, _6132);\n    if (_6127.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6132)) * ((_6130 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6130)) * ((_6132 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13056 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13064 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13072 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _13076 = fast::max(_13056.w, 9.9999997473787516355514526367188e-05);\n    float3 _13084 = (fa_world_pos - _13056.xyz) / float3(_13076);\n    int _13091 = region + int(_13072.x + 0.5);\n    int param_3 = _13091;\n    float3 param_4 = _13084;\n    float3 param_5 = _13064.xyz;\n    int param_6 = int(_13064.w + 0.5);\n    int _13105 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_13105 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13119 = _13084 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13123 = _13091 + _13105;\n    int param_7 = _13123;\n    float4 _13125 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _13129 = _13125.x < 0.0;\n    int _13132;\n    if (_13129)\n    {\n        _13132 = min(int(_13125.y + 0.5), 8);\n    }\n    else\n    {\n        _13132 = 1;\n    }\n    float _13146 = 0.3257350027561187744140625 * n.y;\n    float _13150 = 0.3257350027561187744140625 * n.z;\n    float _13154 = 0.3257350027561187744140625 * n.x;\n    float _13161 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13168 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13177 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13184 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13197 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13207 = 8 + int(_13072.w);\n    int _13219;\n    float _13375;\n    float _13388;\n    float _13402;\n    for (int i = 0; i < _13132; i++)\n    {\n        if (_13129)\n        {\n            int param_8 = (_13123 + 1) + (i / 4);\n            _13219 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _13219 = _13105;\n        }\n        float4 brick = _13125;\n        if (_13129)\n        {\n            int param_9 = _13091 + _13219;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _13252 = int(brick.x + 0.5);\n        int _13255 = _13252 & 15;\n        float _13259 = float(1 << _13255);\n        bool _13262 = !_13129;\n        bool _13268;\n        if (_13262)\n        {\n            _13268 = (_13252 & 16) != 0;\n        }\n        else\n        {\n            _13268 = _13262;\n        }\n        bool _13272 = (_13252 & 32) != 0;\n        float3 spot = _13084;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13129)\n        {\n            float3 _13281 = spot;\n            float3 _13290 = fast::clamp(_13281, brick.yzw, brick.yzw + float3(3.0 * _13259));\n            float _13297 = 1.0 - (length(_13281 - _13290) / _13259);\n            within = _13297;\n            spot = _13290;\n            if (!(_13297 > 0.0))\n            {\n                continue;\n            }\n            float _13307 = 1.0 - within;\n            pull = within / fast::max(_13307 * _13307, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13076 * _13259;\n            info.x = float(_13255);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13334 = (spot - brick.yzw) / float3(_13259);\n        float3 _13337 = floor(_13334);\n        float3 _13338 = fast::clamp(_13337, float3(0.0), float3(2.0));\n        float3 _13343 = fast::clamp(_13334 - _13338, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13207; k++)\n        {\n            float _13361 = float(k & 1);\n            float _13365 = float((k >> 1) & 1);\n            float _13369 = float((k >> 2) & 1);\n            if (_13361 > 0.5)\n            {\n                _13375 = _13343.x;\n            }\n            else\n            {\n                _13375 = 1.0 - _13343.x;\n            }\n            if (_13365 > 0.5)\n            {\n                _13388 = _13343.y;\n            }\n            else\n            {\n                _13388 = 1.0 - _13343.y;\n            }\n            if (_13369 > 0.5)\n            {\n                _13402 = _13343.z;\n            }\n            else\n            {\n                _13402 = 1.0 - _13343.z;\n            }\n            float w = (_13375 * _13388) * _13402;\n            float3 _13416 = _13338 + float3(_13361, _13365, _13369);\n            int _13429 = int(((_13416.x + (4.0 * _13416.y)) + (16.0 * _13416.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13091 + _13219) + 1) + (_13429 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _13449 = int(blocks[_13429 & 3]);\n            if (_13449 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13449 < 0))\n            {\n                continue;\n            }\n            float2 _13476 = float2(float(_13449 % 102) * 10.0, 1024.0 + (float(_13449 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13272)\n            {\n                float2 param_11 = _13476 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13499 = ((_13119 - (brick.yzw + (_13416 * _13259))) * _13076) - moved;\n            float _13502 = length(_13499);\n            if (_13502 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13511 = _13499 / float3(_13502);\n                float _13518 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13511, n)) * 0.5);\n                w *= (_13518 * _13518);\n                if (!_13268)\n                {\n                    float3 param_12 = _13511;\n                    float2 param_13 = (_13476 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13539 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _13546 = fast::min(_13502 / _13072.y, 1.0);\n                    float _13549 = _13539.x;\n                    if (_13546 > _13549)\n                    {\n                        float _13562 = fast::max(_13539.y - (_13549 * _13549), 0.0);\n                        float _13567 = _13546 - _13549;\n                        float _13576 = _13562 / fast::max(_13562 + (_13567 * _13567), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13576 * _13576) * _13576);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13476 + float2(0.5, 10.5);\n            float4 _13596 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13476 + float2(1.5, 10.5);\n            float4 _13601 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13476 + float2(2.5, 10.5);\n            float4 _13606 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13476 + float2(3.5, 10.5);\n            float4 _13611 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13476 + float2(4.5, 10.5);\n            float4 _13616 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13476 + float2(5.5, 10.5);\n            float4 _13621 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13476 + float2(6.5, 10.5);\n            here += ((((((((((_13596.xyz * 0.2820948064327239990234375) + (float3(_13596.w, _13601.xy) * _13146)) + (float3(_13601.zw, _13606.x) * _13150)) + (_13606.yzw * _13154)) + (_13611.xyz * _13161)) + (float3(_13611.w, _13616.xy) * _13168)) + (float3(_13616.zw, _13621.x) * _13177)) + (_13621.yzw * _13184)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13197)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13712 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13712 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13712 / total));\n        weights += _13712;\n        if (_13262 || (_13712 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13337, float3(1.0)), 2.0);\n        }\n        if (_13129 && (_13712 > strongest))\n        {\n            strongest = _13712;\n            spacing = _13076 * _13259;\n            info.x = float(_13255);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13072.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _13786 = !moving;\n    bool _13793;\n    if (_13786)\n    {\n        _13793 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13793 = _13786;\n    }\n    if (_13793)\n    {\n        return;\n    }\n    float4 _13798 = slot;\n    float _13800 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13798;\n    spacing = _13800;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _13809 = left * layer.w;\n    bool _13812 = !(left > 0.001000000047497451305389404296875);\n    bool _13819;\n    if (!_13812)\n    {\n        _13819 = !(_13809 > 0.0);\n    }\n    else\n    {\n        _13819 = _13812;\n    }\n    if (_13819)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13809);\n    left -= _13809;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _13837 = int(_847.fa_pv.x + 0.5);\n    int _13842 = int(_847.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13842) && (i < 8); i++)\n    {\n        int param = _13837;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13884 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _13884;\n        if (!(_13884.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13842 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6947 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6955 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6958 = int(_6947);\n    int _6961 = int(_6955);\n    float _6971 = _6955 - float(_6961);\n    int _7025 = (_6958 * 9) + _6961;\n    int _7045 = ((_6958 + 1) * 9) + _6961;\n    return mix(mix(_7021[_7025], _7021[_7025 + 1], _6971), mix(_7021[_7045], _7021[_7045 + 1], _6971), _6947 - float(_6958));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _15797 = false;\n    float _15798 = 1.0;\n    float _15799 = 1.0;\n    float _15800 = 1.0;\n    float _15801 = 0.0;\n    float _15802 = 0.0;\n    float _15803 = 0.0;\n    float _15804 = 0.0;\n    float _15806 = 1.0;\n    bool _15807 = false;\n    float3 _15808 = float3(0.0);\n    float _15809 = 1.0;\n    float _15810 = 1.0;\n    float _15811 = 1.0;\n    float _15812 = 0.0;\n    float _15813 = 0.0;\n    float3 _15814 = float3(1.0, 0.0, 0.0);\n    float3 _15815 = float3(0.0, 0.0, 1.0);\n    float _15816 = 1.0;\n    float _15817 = 1.0;\n    bool _15818 = false;\n    float _15819 = 0.0;\n    float3 _15820 = float3(1.0, 0.0, 0.0);\n    float _15821 = 0.0;\n    float _15822 = 0.0;\n    float3 _15823 = float3(1.0);\n    float _15824 = 0.0;\n    float _7104 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7108 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7113 = (_7104 != 1.0) || (_7108 != 1.5);\n    bool _7121;\n    if (!_7113)\n    {\n        _7121 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7121 = _7113;\n    }\n    if (_7121)\n    {\n        float _7129 = (_7108 - 1.0) / (_7108 + 1.0);\n        f0 = mix(fast::min(float3(_7129 * _7129) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7104, s.albedo, float3(metallic));\n        _15798 = mix(_7104, 1.0, metallic);\n        _15797 = true;\n    }\n    float _7156 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7156 > 0.0)\n    {\n        float _7164 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _15801 = _7156;\n        _15802 = _7164;\n        float _7171 = _7164 * _7164;\n        _15803 = _7171;\n        _15804 = _7171 * _7171;\n        float _7183 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _15806 = _7183;\n        _15799 = 1.0 - (_7156 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7183, 0.0, 1.0), 5.0))));\n        _15797 = true;\n    }\n    float3 _7202 = fast::max(s.sheen_color, float3(0.0));\n    float _7211 = fast::max(_7202.x, fast::max(_7202.y, _7202.z));\n    if (_7211 > 0.0)\n    {\n        float _7219 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _15807 = true;\n        _15808 = _7202;\n        _15809 = _7219;\n        _15810 = _7219 * _7219;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7219;\n        float _7236 = fa_sheen_albedo(param, param_1);\n        _15812 = _7236;\n        _15811 = 1.0 - fast::min(_7211 * _7236, 1.0);\n        _15797 = true;\n    }\n    _15800 = _15799 * _15811;\n    float _7255 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7255 != 0.0)\n    {\n        float3 _7270 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7270;\n        if (dot(_7270, _7270) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7286 = t;\n        float3 _7287 = fast::normalize(_7286);\n        t = _7287;\n        float3 _7312 = fast::normalize((_7287 * cos(s.anisotropy_rotation)) + ((cross(n, _7287) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _15814 = _7312;\n        _15815 = cross(n, _7312);\n        float _7322 = roughness * roughness;\n        float _7328 = mix(_7322, 1.0, _7255 * _7255);\n        bool _7330 = _7255 > 0.0;\n        _15816 = _7330 ? _7328 : _7322;\n        _15817 = _7330 ? _7322 : _7328;\n        _15813 = _7255;\n        _15797 = true;\n    }\n    float _7347 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7347 > 0.0)\n    {\n        float3 _7362 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7362;\n        if (dot(_7362, _7362) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7377 = t_1;\n        float3 _7378 = fast::normalize(_7377);\n        t_1 = _7378;\n        float3 _7387 = cross(n, _7378) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _15820 = fast::normalize((t_1 * s.hair_flow.x) + (_7387 * s.hair_flow.y));\n        }\n        else\n        {\n            _15820 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7387 * sin(s.anisotropy_rotation)));\n        }\n        _15818 = true;\n        _15819 = _7347;\n        _15821 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _15822 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _15823 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _15824 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7347;\n        _15797 = true;\n    }\n    return FaLayers{ short(_15797), _15798, _15799, _15800, _15801, _15802, _15803, _15804, i.world_normal, _15806, short(_15807), _15808, _15809, _15810, _15811, _15812, _15813, _15814, _15815, _15816, _15817, short(_15818), _15819, _15820, _15821, _15822, _15823, _15824 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _847, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_847.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6107 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6107;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _847)\n{\n    return 1.0 + (3.0 * fast::clamp(_847.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _847, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6759 = (1.0 - _847.fa_rpa_tile.w) - _847.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6764 = _847.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6759 > 0.0005000000237487256526947021484375)\n    {\n        if (_6764)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _847.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _847, fa_env_smp, fa_probe_atlas) * _6759;\n            }\n        }\n        else\n        {\n            amb = _847.fa_ambient.xyz * _6759;\n        }\n    }\n    bool _6814 = _847.fa_rpa_tile.w > 0.0;\n    if (_6814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _847.fa_rpa_tile.xy;\n            float param_4 = _847.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _847, fa_env_smp, fa_probe_atlas) * _847.fa_rpa_tile.w);\n        }\n    }\n    bool _6845 = _847.fa_rpb_tile.w > 0.0;\n    if (_6845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _847.fa_rpb_tile.xy;\n            float param_7 = _847.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _847, fa_env_smp, fa_probe_atlas) * _847.fa_rpb_tile.w);\n        }\n    }\n    if ((_6764 || _6814) || _6845)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_847);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12317 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _12322 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _12327 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _12332 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _12335 = _12332.z < 0.5;\n    bool _12343;\n    if (!_12335)\n    {\n        _12343 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12343 = _12335;\n    }\n    if (_12343)\n    {\n        return float3(0.0);\n    }\n    float _12350 = fast::max(_12317.w, 9.9999997473787516355514526367188e-05);\n    float3 _12353 = _12322.xyz;\n    float3 _12357 = _12317.xyz;\n    float3 _12361 = (fa_world_pos - _12357) / float3(_12350);\n    float3 _12370 = fast::min(_12361 + float3(0.5), (_12353 - float3(0.5)) - _12361);\n    float _12379 = fast::min(_12370.x, fast::min(_12370.y, _12370.z));\n    if (!(_12379 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12394 = _12353 - float3(1.0);\n    float3 _12395 = fast::clamp(_12361, float3(0.0), _12394);\n    float3 _12403 = fast::min(floor(_12395), fast::max(_12353 - float3(2.0), float3(0.0)));\n    float3 _12407 = _12395 - _12403;\n    float3 _12418 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12350));\n    int _12423 = int(_12327.y + 0.5);\n    float _12428 = 0.3257350027561187744140625 * n.y;\n    float _12432 = 0.3257350027561187744140625 * n.z;\n    float _12436 = 0.3257350027561187744140625 * n.x;\n    float _12443 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12450 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12459 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12466 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12479 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12486 = 8 + int(_12332.w);\n    float _12513;\n    float _12526;\n    float _12540;\n    for (int k = 0; k < _12486; k++)\n    {\n        float _12499 = float(k & 1);\n        float _12503 = float((k >> 1) & 1);\n        float _12507 = float((k >> 2) & 1);\n        if (_12499 > 0.5)\n        {\n            _12513 = _12407.x;\n        }\n        else\n        {\n            _12513 = 1.0 - _12407.x;\n        }\n        if (_12503 > 0.5)\n        {\n            _12526 = _12407.y;\n        }\n        else\n        {\n            _12526 = 1.0 - _12407.y;\n        }\n        if (_12507 > 0.5)\n        {\n            _12540 = _12407.z;\n        }\n        else\n        {\n            _12540 = 1.0 - _12407.z;\n        }\n        float _12550 = (_12513 * _12526) * _12540;\n        if (!(_12550 > 0.0))\n        {\n            continue;\n        }\n        float3 _12563 = fast::min(_12403 + float3(_12499, _12503, _12507), _12394);\n        int _12583 = int(((_12327.x + _12563.x) + (_12322.x * (_12563.y + (_12322.y * _12563.z)))) + 0.5);\n        float2 _12597 = float2(float(_12583 % _12423) * 10.0, 1024.0 + (float(_12583 / _12423) * 11.0));\n        float2 param_4 = _12597 + float2(9.5, 10.5);\n        float4 _12605 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12608 = _12605.y < 0.5;\n        bool _12617;\n        if (!_12608)\n        {\n            _12617 = _12605.x > _12332.y;\n        }\n        else\n        {\n            _12617 = _12608;\n        }\n        if (_12617)\n        {\n            continue;\n        }\n        float3 _12629 = _12418 - (_12357 + (_12563 * _12350));\n        float _12632 = length(_12629);\n        float3 _12638 = _12629 / float3(fast::max(_12632, 9.9999997473787516355514526367188e-05));\n        float _12648 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12638, n) + 1.0) * 0.5);\n        float w = _12550 * (_12648 * _12648);\n        float3 param_5 = _12638;\n        float2 param_6 = (_12597 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12667 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12674 = _12632 / fast::max(_12327.z, 9.9999997473787516355514526367188e-05);\n        float _12677 = _12667.x;\n        if (_12674 > _12677)\n        {\n            float _12690 = fast::max(_12667.y - (_12677 * _12677), 0.0);\n            float _12695 = _12674 - _12677;\n            float _12704 = _12690 / fast::max(_12690 + (_12695 * _12695), 9.9999999600419720025001879548654e-13);\n            w *= ((_12704 * _12704) * _12704);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12597 + float2(0.5, 10.5);\n        float2 param_8 = _12597 + float2(1.5, 10.5);\n        float2 param_9 = _12597 + float2(2.5, 10.5);\n        float2 param_10 = _12597 + float2(3.5, 10.5);\n        float2 param_11 = _12597 + float2(4.5, 10.5);\n        float2 param_12 = _12597 + float2(5.5, 10.5);\n        float2 param_13 = _12597 + float2(6.5, 10.5);\n        float2 param_14 = _12597 + float2(7.5, 10.5);\n        float2 param_15 = _12597 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12428)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12432)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12436)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12443)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12450)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12459)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12466)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12479)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12379 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12827;\n    if (_847.fa_gi.z > 0.5)\n    {\n        _12827 = _12332.x;\n    }\n    else\n    {\n        _12827 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12327.w * _12827);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _12847 = _847.fa_stereo_px.x > 0.0;\n    bool _12855;\n    if (_12847)\n    {\n        _12855 = gl_FragCoord.x >= _847.fa_stereo_px.x;\n    }\n    else\n    {\n        _12855 = _12847;\n    }\n    float4 _12856;\n    if (_12855)\n    {\n        _12856 = _847.fa_camera_pos_r;\n    }\n    else\n    {\n        _12856 = _847.fa_camera_pos;\n    }\n    float3 _12868 = fast::normalize(_12856.xyz - fa_world_pos);\n    int _12873 = int(_847.fa_gi.x + 0.5);\n    int _12878 = int(_847.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12878) && (k < 8); k++)\n    {\n        int param = _12873 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12868;\n        float3 _12903 = fa_gi_grid(param, param_1, param_2, param_3, _847, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12908 = param_3 * left;\n        acc += (_12903 * _12908);\n        left -= _12908;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14221 = 1.0 - fa_pv_cover;\n    float left = _14221;\n    if ((_847.fa_gi.y > 0.5) && (_14221 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14236 = fa_gi_light(param, param_1, param_2, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14236;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _847, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_847.fa_gi_px.x > 0.5)\n    {\n        float4 _14277 = float4(fa_world_pos, 1.0);\n        float2 _14296 = float2(dot(_847.fa_ct_vpx, _14277), dot(_847.fa_ct_vpy, _14277)) / float2(fast::max(dot(_847.fa_ct_vpw, _14277), 9.9999997473787516355514526367188e-05));\n        float _14305;\n        if (_847.fa_ct_a.y > 0.5)\n        {\n            _14305 = (_14296.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14305 = 0.5 - (_14296.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14296.x * 0.5) + 0.5, _14305) * _847.fa_ct_a.zw), int2(0), int2(_847.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_847.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _847.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _847, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_847.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_847.fa_cl_info.x) + int(_847.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _847, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _847)\n{\n    return li * ((_847.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8933;\n    if (fa_lm.z > 0.5)\n    {\n        _8933 = 0.0;\n    }\n    else\n    {\n        _8933 = (1.0 - fast::clamp(_847.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8949 = _847.fa_gi_px.y > 0.5;\n    if ((_8933 >= 1.0) && (!_8949))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _847) + 3;\n    float4 _8964 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8979;\n    if (_8949)\n    {\n        _8979 = (int(_8964.y + 0.5) & (int(_847.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8979 = _8949;\n    }\n    if (_8979)\n    {\n        return 0.0;\n    }\n    bool _8984 = _8933 < 1.0;\n    bool _8990;\n    if (_8984)\n    {\n        _8990 = _8964.w > 0.5;\n    }\n    else\n    {\n        _8990 = _8984;\n    }\n    return _8990 ? _8933 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _847) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _847) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _847);\n    float3 _9252 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _9258;\n    if (fa_light_type(param_2, _847, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _9258 = fast::normalize(_9252);\n    }\n    else\n    {\n        _9258 = fast::normalize(_9252 - world_pos);\n    }\n    float3 _9273;\n    if (dot(gn, _9258) < 0.0)\n    {\n        _9273 = -gn;\n    }\n    else\n    {\n        _9273 = gn;\n    }\n    return _9273;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1208 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1221 = (c - (ru * hx)) - p;\n        float3 _1227 = ru * (2.0 * hx);\n        float _1233 = fast::max(dot(_1227, _1227), 9.9999999392252902907785028219223e-09);\n        float _1237 = dot(_1221, _1227);\n        float t = fast::clamp((-_1237) / _1233, 0.0, 1.0);\n        if (_1208)\n        {\n            float _1252 = dot(r, _1227);\n            float _1258 = _1233 - (_1252 * _1252);\n            if (abs(_1258) > (9.9999997473787516355514526367188e-06 * _1233))\n            {\n                t = fast::clamp(((dot(r, _1221) * _1252) - _1237) / _1258, 0.0, 1.0);\n            }\n        }\n        return (p + _1221) + (_1227 * t);\n    }\n    float3 q = p;\n    float _1290 = dot(r, axis);\n    bool _1298;\n    if (_1208)\n    {\n        _1298 = abs(_1290) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1298 = _1208;\n    }\n    if (_1298)\n    {\n        float _1308 = dot(c - p, axis) / _1290;\n        if (_1308 > 0.0)\n        {\n            q = p + (r * _1308);\n        }\n    }\n    float3 _1321 = q - c;\n    float2 xy = float2(dot(_1321, ru), dot(_1321, uu));\n    if (shape > 0.5)\n    {\n        float _1336 = length(xy);\n        if (_1336 > hx)\n        {\n            xy *= (hx / _1336);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _901 = abs(d);\n    float _903 = _901.x;\n    float _905 = _901.y;\n    bool _906 = _903 >= _905;\n    bool _914;\n    if (_906)\n    {\n        _914 = _903 >= _901.z;\n    }\n    else\n    {\n        _914 = _906;\n    }\n    int _915;\n    if (_914)\n    {\n        _915 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _928;\n        if (_905 >= _901.z)\n        {\n            _928 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _928 = (d.z > 0.0) ? 4 : 5;\n        }\n        _915 = _928;\n    }\n    return _915;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1127 = dot(d, right);\n    float _1131 = dot(d, up);\n    float _1142;\n    if (((_1127 * _1127) + (_1131 * _1131)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1142 = precise::atan2(_1131, _1127) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1142 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1142 - floor(_1142)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1374 = fa_light_base(param, _847);\n    bool _1378 = _847.fa_ambient.w > 4.5;\n    int param_1 = _1374;\n    float4 _1382 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1374 + 1;\n    float4 _1387 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1390 = _1387.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1400 = _1378 && (_1390 > 2.5);\n    fa_light_is_area = _1400;\n    bool _1402 = _1390 < 0.5;\n    float3 l;\n    if (_1402)\n    {\n        l = fast::normalize(_1382.xyz);\n        if (_1378)\n        {\n            int param_3 = _1374 + 6;\n            float4 _1416 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1416.z > 0.5)\n            {\n                int param_4 = _1374 + 4;\n                float4 _1426 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1374 + 5;\n                float4 _1431 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1416.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1426.xyz) * _1426.w, (-dot(world_pos, _1431.xyz)) * _1431.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1461 = _1382.xyz;\n        float3 _1463 = _1461 - world_pos;\n        float3 to_light = _1463;\n        float _1466 = length(_1463);\n        float reach = _1466;\n        bool front = true;\n        if (_1400)\n        {\n            int param_8 = _1374 + 7;\n            reach = fast::max(_1466 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1374 + 4;\n            float4 _1490 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1374 + 5;\n            float4 _1495 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1374 + 6;\n            float4 _1500 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1501 = _1500.w;\n            int param_12 = _1374 + 2;\n            float3 _1508 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1510 = _1501 > 1.5;\n            bool _1518;\n            if (!_1510)\n            {\n                _1518 = dot(_1508, to_light) < 0.0;\n            }\n            else\n            {\n                _1518 = _1510;\n            }\n            front = _1518;\n            float3 r = float3(0.0);\n            bool _1523 = _847.fa_stereo_px.x > 0.0;\n            bool _1531;\n            if (_1523)\n            {\n                _1531 = gl_FragCoord.x >= _847.fa_stereo_px.x;\n            }\n            else\n            {\n                _1531 = _1523;\n            }\n            float4 _1532;\n            if (_1531)\n            {\n                _1532 = _847.fa_camera_pos_r;\n            }\n            else\n            {\n                _1532 = _847.fa_camera_pos;\n            }\n            float3 _1545 = _1532.xyz - world_pos;\n            bool _1549 = dot(n, n) > 0.5;\n            bool _1557;\n            if (_1549)\n            {\n                _1557 = dot(_1545, _1545) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1557 = _1549;\n            }\n            if (_1557)\n            {\n                r = reflect(-fast::normalize(_1545), fast::normalize(n));\n            }\n            float3 param_13 = _1461;\n            float3 param_14 = _1508;\n            float3 param_15 = _1490.xyz;\n            float3 param_16 = _1495.xyz;\n            float param_17 = _1490.w;\n            float param_18 = _1495.w;\n            float param_19 = _1501;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1593 = length(to_light);\n        dist = _1593;\n        l = to_light / float3(fast::max(_1593, 9.9999997473787516355514526367188e-05));\n        float _1607 = reach / fast::max(_1382.w, 0.001000000047497451305389404296875);\n        float _1613 = fast::clamp(1.0 - (_1607 * _1607), 0.0, 1.0);\n        float _1615;\n        if (front)\n        {\n            _1615 = _1613 * _1613;\n        }\n        else\n        {\n            _1615 = 0.0;\n        }\n        atten = _1615;\n        bool _1626 = _1390 < 2.5;\n        if ((_1390 > 1.5) && _1626)\n        {\n            int param_22 = _1374 + 2;\n            float4 _1634 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1644 = _1634.w;\n            int param_23 = _1374 + 3;\n            float4 _1649 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1650 = _1649.x;\n            float cos_inner = _1650;\n            if (_1650 > 1.5)\n            {\n                cos_inner = mix(_1644, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1644, cos_inner, dot(-l, fast::normalize(_1634.xyz)));\n        }\n        if (_1378 && (_1390 < 1.5))\n        {\n            int param_24 = _1374 + 6;\n            float4 _1674 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1674.z > 0.5)\n            {\n                float3 _1682 = -to_light;\n                int param_25 = _1374 + 4;\n                int param_26 = _1374 + 5;\n                float3 _1696 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1700 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1709 = float3(dot(_1682, _1696), dot(_1682, _1700), dot(_1682, cross(_1696, _1700)));\n                float3 param_27 = _1709;\n                int _1713 = fa_cube_face(param_27);\n                int param_28 = _1713;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1740 = float2(dot(_1709, cross(param_29, param_30)), dot(_1709, param_30)) / float2(fast::max(dot(_1709, param_29), 9.9999997473787516355514526367188e-05));\n                int _1744 = _1713 / 3;\n                float2 param_31 = _1674.xy + (float2(float(_1713 - (_1744 * 3)), float(_1744)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1740.x), 0.5 - (0.5 * _1740.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1374 + 7;\n            float4 _1774 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1774.z > 0.5)\n            {\n                int param_34 = _1374 + 2;\n                int param_35 = _1374 + 4;\n                int param_36 = _1374 + 5;\n                float2 param_37 = _1774.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1378 && _1626)\n            {\n                int param_42 = _1374 + 6;\n                float4 _1821 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1374 + 7;\n                float4 _1826 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1829 = _1821.z > 0.5;\n                bool _1836;\n                if (!_1829)\n                {\n                    _1836 = _1826.z > 0.5;\n                }\n                else\n                {\n                    _1836 = _1829;\n                }\n                if (_1836)\n                {\n                    int param_44 = _1374 + 2;\n                    float4 _1843 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1847 = fast::normalize(_1843.xyz);\n                    int param_45 = _1374 + 4;\n                    float4 _1852 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1374 + 5;\n                    float4 _1857 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1829)\n                    {\n                        float3 _1865 = -to_light;\n                        float _1872 = _1843.w;\n                        float _1888 = 0.5 / fast::max(dot(_1865, _1847) * (sqrt(fast::max(1.0 - (_1872 * _1872), 0.0)) / fast::max(_1872, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1821.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1865, _1852.xyz) * _1888), 0.5 - (dot(_1865, _1857.xyz) * _1888));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1826.z > 0.5)\n                    {\n                        float2 param_49 = _1826.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1847;\n                        float3 param_52 = _1852.xyz;\n                        float3 param_53 = _1857.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _15785 = _1387.xyz * atten;\n    if (_1378)\n    {\n        _15785 *= fa_light_tint;\n    }\n    int _1957;\n    if (_1402)\n    {\n        _1957 = 0;\n    }\n    else\n    {\n        _1957 = ((_1390 > 1.5) && (_1390 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _15785, atten, 1.0, dist, _1957 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2709)\n{\n    float _2697;\n    if (i == 0)\n    {\n        _2697 = _2709.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2715;\n        if (i == 1)\n        {\n            _2715 = _2709.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2723;\n            if (i == 2)\n            {\n                _2723 = _2709.fa_shadow_split.z;\n            }\n            else\n            {\n                _2723 = _2709.fa_shadow_split.w;\n            }\n            _2715 = _2723;\n        }\n        _2697 = _2715;\n    }\n    return _2697;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709)\n{\n    int param = (int(_2709.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3165 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2709);\n    int _3168 = entry & 3;\n    float _3171;\n    if (_3168 == 0)\n    {\n        _3171 = _3165.x;\n    }\n    else\n    {\n        float _3179;\n        if (_3168 == 1)\n        {\n            _3179 = _3165.y;\n        }\n        else\n        {\n            float _3187;\n            if (_3168 == 2)\n            {\n                _3187 = _3165.z;\n            }\n            else\n            {\n                _3187 = _3165.w;\n            }\n            _3179 = _3187;\n        }\n        _3171 = _3179;\n    }\n    return _3171;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2709)\n{\n    float _3214 = 0.125 * exp2(float(level0));\n    float _3220 = exp2(float(got - level0));\n    float _3243 = _3214 * _3220;\n    return float4(_2709.fa_vsm_win[got].xy + (floor((page + floor(((_2709.fa_vsm_win[level0].xy - _2709.fa_vsm_win[got].xy) / float2(_3214)) + float2(0.5))) / float2(_3220)) * _3243), _3243, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709)\n{\n    float _3262 = 0.125 * exp2(float(level0));\n    float2 _3271 = floor((at - _2709.fa_vsm_win[level0].xy) / float2(_3262));\n    float _3273 = _3271.x;\n    bool _3274 = _3273 < 0.0;\n    bool _3281;\n    if (!_3274)\n    {\n        _3281 = _3271.y < 0.0;\n    }\n    else\n    {\n        _3281 = _3274;\n    }\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _3273 >= 64.0;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    bool _3295;\n    if (!_3288)\n    {\n        _3295 = _3271.y >= 64.0;\n    }\n    else\n    {\n        _3295 = _3288;\n    }\n    if (_3295)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3311 = (int2(_2709.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3271)) & int2(63);\n    int param = level0;\n    int param_1 = (_3311.y * 64) + _3311.x;\n    float _3323 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2709);\n    if (_3323 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3335 = (int(_3323 + 0.5) >> 14) & 15;\n    if (_3335 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3335;\n        float2 param_4 = _3271;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2709).xyz, _3323);\n    }\n    return float4(_2709.fa_vsm_win[level0].xy + (_3271 * _3262), _3262, _3323);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2709)\n{\n    int _3372 = int(found.w + 0.5);\n    int _3380 = (_3372 & 16383) - 1;\n    int _3386 = int(_2709.fa_vsm_az.w + 0.5);\n    float _3390 = found.z * 0.0078125;\n    float _3395;\n    if (_2709.fa_shadow_bias.y > 0.0)\n    {\n        _3395 = _2709.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3395 = found.z * 0.01171875;\n    }\n    float _3408 = _3395 * b.z;\n    int _3434 = _3380 / _3386;\n    float2 _3445 = float2(float(_3380 - (_3434 * _3386)), float(_3434)) * 136.0;\n    uv = ((_3445 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3408)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2709.fa_vsm_atlas.xy;\n    rect = float4((_3445 + float2(0.5)) / _2709.fa_vsm_atlas.xy, (_3445 + float2(135.5)) / _2709.fa_vsm_atlas.xy);\n    float _3479 = fast::max(_2709.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3484;\n    if (_2709.fa_shadow_bias.x > 0.0)\n    {\n        _3484 = _2709.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3484 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3408)) - _2709.fa_vsm_ax.w) * _2709.fa_vsm_ay.w, 0.0, 1.0) - ((_3484 * (1.0 + (0.5 * b.w))) / _3479), _3390, _3479, ((_3390 * fast::min(b.w, 3.0)) * 0.5) / _3479);\n    fa_vsm_fresh = float(_3372 >> 18);\n    return (_3372 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2709)\n{\n    float _3012 = fast::max(_2709.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3017 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3023 = sqrt(1.0 - (_3017 * _3017));\n    float _3031 = fast::min(_3023 / fast::max(_3017, 0.20000000298023223876953125), 4.0);\n    float _3036;\n    if (_2709.fa_shadow_bias.y > 0.0)\n    {\n        _3036 = _2709.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3036 = 1.5 * _2709.fa_shadow_info[ci].x;\n    }\n    float4 _3061 = _2709.fa_shadow_mat[ci] * float4(world + (n * (_3036 * _3023)), 1.0);\n    rect = _2709.fa_shadow_rect[ci];\n    uv = _3061.xy;\n    z = float4(0.0);\n    float _3069 = _3061.x;\n    bool _3072 = _3069 < rect.x;\n    bool _3081;\n    if (!_3072)\n    {\n        _3081 = _3069 > rect.z;\n    }\n    else\n    {\n        _3081 = _3072;\n    }\n    bool _3090;\n    if (!_3081)\n    {\n        _3090 = _3061.y < rect.y;\n    }\n    else\n    {\n        _3090 = _3081;\n    }\n    bool _3099;\n    if (!_3090)\n    {\n        _3099 = _3061.y > rect.w;\n    }\n    else\n    {\n        _3099 = _3090;\n    }\n    bool _3106;\n    if (!_3099)\n    {\n        _3106 = _3061.z > 1.0;\n    }\n    else\n    {\n        _3106 = _3099;\n    }\n    if (_3106)\n    {\n        return false;\n    }\n    float _3115;\n    if (_2709.fa_shadow_bias.x > 0.0)\n    {\n        _3115 = _2709.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3115 = 1.5 * _2709.fa_shadow_info[ci].x;\n    }\n    z = float4(_3061.z - ((_3115 * (1.0 + (0.5 * _3031))) / _3012), _2709.fa_shadow_info[ci].x, _3012, ((_2709.fa_shadow_info[ci].x * fast::min(_3031, 3.0)) * 0.5) / _3012);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2756 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2760;\n    if (conv.x < 0.5)\n    {\n        _2760 = _2756;\n    }\n    else\n    {\n        _2760 = (conv.y * conv.z) / (conv.z - (_2756 * (conv.z - conv.y)));\n    }\n    return _2760;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847)\n{\n    float _2661;\n    if (gl_FragCoord.x >= _847.fa_stereo_px.x)\n    {\n        _2661 = _847.fa_stereo_px.x;\n    }\n    else\n    {\n        _2661 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2661, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, sampler fa_shadow_smp, constant fa_shadows& _2709, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2806 = fa_shadow_noise(gl_FragCoord, _847) * 6.283185482025146484375;\n    float2 _2812 = float2(cos(_2806), sin(_2806));\n    float2 dir = _2812;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2821;\n        if (k < 0.0)\n        {\n            _2821 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2821 = k;\n        }\n        float _2843 = fast::clamp((_2821 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2861 = sqrt((float(i) + 0.5) * 0.0625) * _2843;\n            float2 param_3 = uv + (dir * (_2709.fa_shadow_bias.zw * _2861));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2875 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2875 < (zr - (_2861 * plane)))\n            {\n                sum += _2875;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2903 = sum / cnt;\n        float _2913;\n        if (k < 0.0)\n        {\n            _2913 = (-k) / fast::max(_2903, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2913 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2903, 0.0) * unit) * _2913) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2812;\n    }\n    float lit = 0.0;\n    int _2947 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2947; i_1++)\n    {\n        float _2966 = sqrt((float(i_1) + 0.5) / float(_2947)) * radius;\n        float2 param_7 = uv + (dir * (_2709.fa_shadow_bias.zw * _2966));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2966 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2947);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709, texture2d<float> fa_shadow_tex)\n{\n    if (_847.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4468 = int(_2709.fa_shadow_cfg.x + 0.5);\n    if (_4468 < 1)\n    {\n        return 1.0;\n    }\n    bool _4477 = _2709.fa_shadow_lcfg.y > 0.5;\n    float _4487 = dot(world - _2709.fa_shadow_eye.xyz, _2709.fa_shadow_fwd.xyz);\n    float _4490;\n    if (_4477)\n    {\n        _4490 = _2709.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4468 - 1;\n        _4490 = fa_shadow_split_at(param, _2709);\n    }\n    if (_4487 > _4490)\n    {\n        return 1.0;\n    }\n    int _4512 = int(_2709.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4477)\n    {\n        int _4529 = int(_2709.fa_vsm_sel.w + 0.5);\n        float _4544 = log2(fast::max(((_2709.fa_vsm_sel.x * _4487) + _2709.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2709.fa_vsm_sel.z;\n        int _4549 = clamp(int(floor(_4544)), 0, _4529);\n        own = _4549;\n        if (((_2709.fa_shadow_cfg.y > 0.0) && (_4544 > 0.0)) && (_4549 < _4529))\n        {\n            t = fast::clamp((fract(_4544) - (1.0 - _2709.fa_shadow_cfg.y)) / _2709.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4574 = (_4512 == 2) && (own < _4529);\n        wide = _4574;\n        int _4576;\n        if (_4574)\n        {\n            _4576 = min((own + 2), _4529);\n        }\n        else\n        {\n            _4576 = own;\n        }\n        m = _4576;\n        end = _4529 + 1;\n        tries = _4529 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4592 = _4468 > 1;\n        bool _4599;\n        if (_4592)\n        {\n            _4599 = _4487 > _2709.fa_shadow_split.x;\n        }\n        else\n        {\n            _4599 = _4592;\n        }\n        if (_4599)\n        {\n            m = 1;\n        }\n        bool _4603 = _4468 > 2;\n        bool _4610;\n        if (_4603)\n        {\n            _4610 = _4487 > _2709.fa_shadow_split.y;\n        }\n        else\n        {\n            _4610 = _4603;\n        }\n        if (_4610)\n        {\n            m = 2;\n        }\n        bool _4614 = _4468 > 3;\n        bool _4621;\n        if (_4614)\n        {\n            _4621 = _4487 > _2709.fa_shadow_split.z;\n        }\n        else\n        {\n            _4621 = _4614;\n        }\n        if (_4621)\n        {\n            m = 3;\n        }\n        int _4625 = min(_4468, 4);\n        end = _4625;\n        tries = _4625;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4477)\n    {\n        pa = float4(dot(world, _2709.fa_vsm_ax.xyz), dot(world, _2709.fa_vsm_ay.xyz), dot(n, _2709.fa_vsm_ax.xyz), dot(n, _2709.fa_vsm_ay.xyz));\n        float _4661 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4667 = sqrt(1.0 - (_4661 * _4661));\n        pb = float4(dot(world, _2709.fa_vsm_az.xyz), dot(n, _2709.fa_vsm_az.xyz), _4667, fast::min(_4667 / fast::max(_4661, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4760;\n    int _4831;\n    float _4859;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4477)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4714 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2709);\n            float _4716 = _4714.w;\n            bool _4717 = _4716 >= 0.0;\n            has = _4717;\n            none = (_4716 > (-1.5)) && (!_4717);\n            if (_4717)\n            {\n                float4 param_3 = _4714;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4737 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2709);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4737;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4753 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2709);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4753;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4760 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4760 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4512;\n            float param_25 = _2709.fa_shadow_cfg.w;\n            float param_26 = _4760;\n            float _4802 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _847, fa_shadow_smp, _2709, fa_shadow_tex);\n            v = _4802;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4831 = end;\n            }\n            else\n            {\n                _4831 = m + 1;\n            }\n            m = _4831;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4477)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2709.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4859 = fa_shadow_split_at(param_27, _2709);\n                }\n                else\n                {\n                    _4859 = _2709.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4878 = _2709.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2709) - _4859, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4487 - (fa_shadow_split_at(param_29, _2709) - _4878)) / _4878, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4477)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4477)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4927 = fast::max(_2709.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2709.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4487 - (_2709.fa_shadow_split.x - _4927)) / _4927, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4948;\n        if ((found + 1) < _4468)\n        {\n            _4948 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4948 = 1.0;\n        }\n        s = mix(s, _4948, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5122 = _847.fa_ct_b.y > 0.5;\n    bool _5128;\n    if (_5122)\n    {\n        _5128 = _847.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5128 = _5122;\n    }\n    if (_5128)\n    {\n        float _5142 = dot(_847.fa_ct_fwd.xyz, fa_world_pos) + _847.fa_ct_fwd.w;\n        float4 _5150 = float4(fa_world_pos, 1.0);\n        float _5156 = dot(_847.fa_ct_vpw, _5150);\n        if (_5156 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5175 = float2(dot(_847.fa_ct_vpx, _5150), dot(_847.fa_ct_vpy, _5150)) / float2(_5156);\n            float _5180 = (_5175.x * 0.5) + 0.5;\n            float _5184;\n            if (_847.fa_ct_a.y > 0.5)\n            {\n                _5184 = (_5175.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5184 = 0.5 - (_5175.y * 0.5);\n            }\n            bool _5200 = _5180 >= 0.0;\n            bool _5206;\n            if (_5200)\n            {\n                _5206 = _5180 < 1.0;\n            }\n            else\n            {\n                _5206 = _5200;\n            }\n            bool _5212;\n            if (_5206)\n            {\n                _5212 = _5184 >= 0.0;\n            }\n            else\n            {\n                _5212 = _5206;\n            }\n            bool _5218;\n            if (_5212)\n            {\n                _5218 = _5184 < 1.0;\n            }\n            else\n            {\n                _5218 = _5212;\n            }\n            if (_5218)\n            {\n                float4 _5242 = fa_screen_tex.read(uint2(clamp(int2(float2(_5180, _5184) * _847.fa_ct_a.zw), int2(0), int2(_847.fa_ct_a.zw) - int2(1))), 0);\n                bool _5245 = _5242.w > 0.5;\n                bool _5261;\n                if (_5245)\n                {\n                    _5261 = abs(_5142 - _5242.x) <= (((0.00200000009499490261077880859375 * _5142) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5261 = _5245;\n                }\n                if (_5261)\n                {\n                    rt_hit = true;\n                    rt_vis = _5242.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5270 = _847.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5270)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5283 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, _2709, fa_shadow_tex);\n        sun = _5283;\n    }\n    if (rt_hit)\n    {\n        float _5288;\n        if (_5270)\n        {\n            _5288 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5288 = rt_vis;\n        }\n        return _5288;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5306 = clamp(p, int2(0), size - int2(1));\n    float4 _5313 = fa_screen_tex.read(uint2(_5306), 0);\n    bool _5316 = _5313.w > 0.5;\n    bool _5326;\n    if (_5316)\n    {\n        _5326 = abs(d - _5313.x) <= tol;\n    }\n    else\n    {\n        _5326 = _5316;\n    }\n    if (_5326)\n    {\n        best = fast::min(best, mod(floor(_5313.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5306;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3543 = int(face.y + 0.5);\n    int _3554 = 32 >> _3543;\n    int _3557 = 32 >> ((want < _3543) ? _3543 : want);\n    int n = _3557;\n    float2 _3569 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3581 = int2(fast::clamp(floor(_3569 * float(_3557)), float2(0.0), float2(float(_3557 - 1))));\n    int2 page = _3581;\n    int _3599 = (((((_3554 * _3554) - (_3557 * _3557)) * 4) / 3) + (_3581.y * _3557)) + _3581.x;\n    int param = int(face.x + 0.5) + (_3599 >> 2);\n    float4 _3609 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3612 = _3599 & 3;\n    float _3616;\n    if (_3612 == 0)\n    {\n        _3616 = _3609.x;\n    }\n    else\n    {\n        float _3624;\n        if (_3612 == 1)\n        {\n            _3624 = _3609.y;\n        }\n        else\n        {\n            float _3632;\n            if (_3612 == 2)\n            {\n                _3632 = _3609.z;\n            }\n            else\n            {\n                _3632 = _3609.w;\n            }\n            _3624 = _3632;\n        }\n        _3616 = _3624;\n    }\n    if (_3616 < 0.5)\n    {\n        return -1;\n    }\n    int _3651 = int(_3616 + 0.5);\n    int _3655 = (_3651 >> 14) & 15;\n    int _3657 = 32 >> _3655;\n    n = _3657;\n    float _3660 = float(_3657);\n    page = int2(fast::clamp(floor(_3569 * _3660), float2(0.0), float2(float(_3657 - 1))));\n    int _3672 = (_3651 & 16383) - 1;\n    int _3677 = int(_2709.fa_vsm_az.w + 0.5);\n    float _3688 = ((2.0 * face.z) * q.z) / (_3660 * 128.0);\n    float _3693;\n    if (biases.y > 0.0)\n    {\n        _3693 = biases.y;\n    }\n    else\n    {\n        _3693 = 1.5 * _3688;\n    }\n    float3 _3707 = q + (dq * _3693);\n    float _3715 = _3707.z;\n    int _3735 = _3672 / _3677;\n    float2 _3745 = float2(float(_3672 - (_3735 * _3677)), float(_3735)) * 136.0;\n    uv = ((_3745 + float2(4.0)) + fast::clamp(((((_3707.xy / float2((2.0 * face.z) * fast::max(_3715, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2709.fa_vsm_atlas.xy;\n    rect = float4((_3745 + float2(0.5)) / _2709.fa_vsm_atlas.xy, (_3745 + float2(135.5)) / _2709.fa_vsm_atlas.xy);\n    float _3775;\n    if (biases.x > 0.0)\n    {\n        _3775 = biases.x;\n    }\n    else\n    {\n        _3775 = 1.5 * _3688;\n    }\n    z = float4(_3715 - (_3775 * (1.0 + (0.5 * biases.z))), _3688, (_3688 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3651 >> 18);\n    return _3655;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709, texture2d<float> fa_shadow_tex)\n{\n    bool _3809 = _847.fa_pbr.z < 0.5;\n    bool _3816;\n    if (!_3809)\n    {\n        _3816 = _2709.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3816 = _3809;\n    }\n    if (_3816)\n    {\n        return 1.0;\n    }\n    int param = (int(_2709.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3829 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3830 = _3829.x;\n    if (_3830 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3839 = int(_3830 + 0.5);\n    int param_1 = _3839;\n    float4 _3843 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3839 + 1;\n    float4 _3848 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3851 = _3843.y;\n    if (_3851 > 0.0)\n    {\n        float _3868 = 1.0 - smoothstep(0.75 * _3851, _3851, length(world - _2709.fa_shadow_eye.xyz));\n        fade = _3868;\n        if (_3868 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3876 = _3843.x;\n    bool _3877 = _3876 > 2.5;\n    int face = 0;\n    bool _3881 = _3876 > 3.5;\n    bool _3893;\n    if (!_3881)\n    {\n        bool _3886 = !_3877;\n        bool _3892;\n        if (_3886)\n        {\n            _3892 = _3876 > 1.5;\n        }\n        else\n        {\n            _3892 = _3886;\n        }\n        _3893 = _3892;\n    }\n    else\n    {\n        _3893 = _3881;\n    }\n    if (_3893)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3907 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3913 = sqrt(1.0 - (_3907 * _3907));\n    int _3918 = int(_3843.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3877)\n    {\n        int param_4 = _3839 + 2;\n        float4 _3937 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3839 + 3) + face;\n        float4 _3944 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3944.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3955 = world - lpos;\n        float3 axis;\n        if (_3881)\n        {\n            int param_6 = face;\n            float3 param_7 = _3955;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3913;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3839 + 4;\n            float3 _3985 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3839 + 5;\n            float3 _3991 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3839 + 6;\n            float3 _3997 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3955, _3985), dot(_3955, _3991), dot(_3955, _3997));\n            float3 _4017 = float3(dot(n, _3985), dot(n, _3991), dot(n, _3997));\n            axis = _4017;\n            dq = _4017 * _3913;\n        }\n        planes = _3937.xy;\n        bool _4027 = q.z < _3937.x;\n        bool _4036;\n        if (!_4027)\n        {\n            _4036 = q.z > planes.y;\n        }\n        else\n        {\n            _4036 = _4027;\n        }\n        bool _4049;\n        if (!_4036)\n        {\n            _4049 = abs(q.x) > (_3937.w * q.z);\n        }\n        else\n        {\n            _4049 = _4036;\n        }\n        bool _4062;\n        if (!_4049)\n        {\n            _4062 = abs(q.y) > (_3937.w * q.z);\n        }\n        else\n        {\n            _4062 = _4049;\n        }\n        if (_4062)\n        {\n            return 1.0;\n        }\n        float _4069 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3848.xy, fast::min(sqrt(1.0 - (_4069 * _4069)) / fast::max(abs(dot(n, _3955)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3944.xy, _3937.w, 0.0);\n        int _4142 = clamp(int(floor(log2(fast::max(fast::max((_2709.fa_vsm_sel.x * dot(world - _2709.fa_shadow_eye.xyz, _2709.fa_shadow_fwd.xyz)) + _2709.fa_vsm_sel.y, 0.0) / fast::max(_3937.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3848.z)), int(_3944.z + 0.5), 5);\n        own = _4142;\n        bool _4147 = (_3918 == 2) && (_4142 < 5);\n        wide = _4147;\n        tries = _4147 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4156 = (_3839 + 2) + (face * 6);\n        int param_15 = _4156;\n        int param_16 = _4156 + 1;\n        int param_17 = _4156 + 3;\n        float4 _4170 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4156 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4156 + 5;\n        float4 _4179 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4191 = _4179.x * fast::max(dot(_4170, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4208 = fast::clamp(dot(n, _4170.xyz), -1.0, 1.0);\n        float _4227 = fast::min(sqrt(1.0 - (_4208 * _4208)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4170, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4230 = _3848.y;\n        float _4232;\n        if (_4230 > 0.0)\n        {\n            _4232 = _4230;\n        }\n        else\n        {\n            _4232 = 1.5 * _4191;\n        }\n        float4 _4252 = float4(world + (n * (_4232 * _3913)), 1.0);\n        float _4256 = dot(_4170, _4252);\n        if (_4256 < _4179.y)\n        {\n            return 1.0;\n        }\n        float2 _4273 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4252), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4252)) / float2(_4256);\n        uv = _4273;\n        bool _4278 = _4273.x < rect.x;\n        bool _4287;\n        if (!_4278)\n        {\n            _4287 = uv.x > rect.z;\n        }\n        else\n        {\n            _4287 = _4278;\n        }\n        bool _4296;\n        if (!_4287)\n        {\n            _4296 = uv.y < rect.y;\n        }\n        else\n        {\n            _4296 = _4287;\n        }\n        bool _4305;\n        if (!_4296)\n        {\n            _4305 = uv.y > rect.w;\n        }\n        else\n        {\n            _4305 = _4296;\n        }\n        if (_4305)\n        {\n            return 1.0;\n        }\n        float _4311 = _3848.x;\n        float _4313;\n        if (_4311 > 0.0)\n        {\n            _4313 = _4311;\n        }\n        else\n        {\n            _4313 = 1.5 * _4191;\n        }\n        z = float4(_4256 - (_4313 * (1.0 + (0.5 * _4227))), _4191, (_4191 * fast::min(_4227, 3.0)) * 0.5, 0.0);\n        planes = _4179.yz;\n    }\n    float s = -1.0;\n    int _4353;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4385;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3877)\n        {\n            if (wide)\n            {\n                _4353 = min((own + 2), 5);\n            }\n            else\n            {\n                _4353 = own;\n            }\n            int param_20 = _4353;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4374 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2709);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4374;\n            if (_4374 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4385 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4385 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3918;\n        float param_37 = _3843.w;\n        float param_38 = _4385;\n        float _4428 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _847, fa_shadow_smp, _2709, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4428 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4428;\n        if (_3877)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4448;\n    if (s < 0.0)\n    {\n        _4448 = 1.0;\n    }\n    else\n    {\n        _4448 = mix(1.0, s, fade);\n    }\n    return _4448;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5690 = _847.fa_ct_b.w > 0.5;\n    bool _5696;\n    if (_5690)\n    {\n        _5696 = _847.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5696 = _5690;\n    }\n    bool _5702;\n    if (_5696)\n    {\n        _5702 = _2709.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5702 = _5696;\n    }\n    if (_5702)\n    {\n        int param = (int(_2709.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5714 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5715 = _5714.z;\n        if (_5715 > 0.5)\n        {\n            traced = true;\n            float _5728 = dot(_847.fa_ct_fwd.xyz, world) + _847.fa_ct_fwd.w;\n            float _5734 = ((0.00200000009499490261077880859375 * _5728) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5740 = float4(world, 1.0);\n            float _5745 = dot(_847.fa_ct_vpw, _5740);\n            if (_5745 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5762 = float2(dot(_847.fa_ct_vpx, _5740), dot(_847.fa_ct_vpy, _5740)) / float2(_5745);\n                float _5767 = (_5762.x * 0.5) + 0.5;\n                float _5771;\n                if (_847.fa_ct_a.y > 0.5)\n                {\n                    _5771 = (_5762.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5771 = 0.5 - (_5762.y * 0.5);\n                }\n                bool _5787 = _5767 >= 0.0;\n                bool _5793;\n                if (_5787)\n                {\n                    _5793 = _5767 < 1.0;\n                }\n                else\n                {\n                    _5793 = _5787;\n                }\n                bool _5799;\n                if (_5793)\n                {\n                    _5799 = _5771 >= 0.0;\n                }\n                else\n                {\n                    _5799 = _5793;\n                }\n                bool _5805;\n                if (_5799)\n                {\n                    _5805 = _5771 < 1.0;\n                }\n                else\n                {\n                    _5805 = _5799;\n                }\n                if (_5805)\n                {\n                    int2 _5812 = int2(_847.fa_ct_a.zw);\n                    int2 _5823 = clamp(int2(float2(_5767, _5771) * _847.fa_ct_a.zw), int2(0), _5812 - int2(1));\n                    float _5827;\n                    if (_5715 < 1.5)\n                    {\n                        _5827 = 1.0;\n                    }\n                    else\n                    {\n                        _5827 = (_5715 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5842 = fa_screen_tex.read(uint2(_5823), 0);\n                    bool _5845 = _5842.w > 0.5;\n                    bool _5855;\n                    if (_5845)\n                    {\n                        _5855 = abs(_5728 - _5842.x) <= _5734;\n                    }\n                    else\n                    {\n                        _5855 = _5845;\n                    }\n                    if (_5855)\n                    {\n                        best = mod(floor(_5842.z / _5827), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5823;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5823 + int2(-1);\n                        int2 param_2 = _5812;\n                        float param_3 = _5728;\n                        float param_4 = _5734;\n                        float param_5 = _5827;\n                        float param_6 = best;\n                        float _5880 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5880;\n                        int2 param_7 = _5823 + int2(0, -1);\n                        int2 param_8 = _5812;\n                        float param_9 = _5728;\n                        float param_10 = _5734;\n                        float param_11 = _5827;\n                        float param_12 = _5880;\n                        float _5894 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5894;\n                        int2 param_13 = _5823 + int2(1, -1);\n                        int2 param_14 = _5812;\n                        float param_15 = _5728;\n                        float param_16 = _5734;\n                        float param_17 = _5827;\n                        float param_18 = _5894;\n                        float _5908 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5908;\n                        int2 param_19 = _5823 + int2(-1, 0);\n                        int2 param_20 = _5812;\n                        float param_21 = _5728;\n                        float param_22 = _5734;\n                        float param_23 = _5827;\n                        float param_24 = _5908;\n                        float _5922 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5922;\n                        int2 param_25 = _5823 + int2(1, 0);\n                        int2 param_26 = _5812;\n                        float param_27 = _5728;\n                        float param_28 = _5734;\n                        float param_29 = _5827;\n                        float param_30 = _5922;\n                        float _5936 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5936;\n                        int2 param_31 = _5823 + int2(-1, 1);\n                        int2 param_32 = _5812;\n                        float param_33 = _5728;\n                        float param_34 = _5734;\n                        float param_35 = _5827;\n                        float param_36 = _5936;\n                        float _5950 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5950;\n                        int2 param_37 = _5823 + int2(0, 1);\n                        int2 param_38 = _5812;\n                        float param_39 = _5728;\n                        float param_40 = _5734;\n                        float param_41 = _5827;\n                        float param_42 = _5950;\n                        float _5964 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5964;\n                        int2 param_43 = _5823 + int2(1);\n                        int2 param_44 = _5812;\n                        float param_45 = _5728;\n                        float param_46 = _5734;\n                        float param_47 = _5827;\n                        float param_48 = _5964;\n                        float _5978 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5978;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5981 = !traced;\n    bool _5988;\n    if (!_5981)\n    {\n        _5988 = _847.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5988 = _5981;\n    }\n    if (_5988)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _6001 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, _2709, fa_shadow_tex);\n        m = _6001;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2709, texture2d<float> fa_screen_tex)\n{\n    bool _8132 = _847.fa_ct_a.x < 0.5;\n    bool _8139;\n    if (!_8132)\n    {\n        _8139 = _2709.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8139 = _8132;\n    }\n    if (_8139)\n    {\n        return 1.0;\n    }\n    int param = (int(_2709.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8152 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _8153 = _8152.y;\n    float len = _8153;\n    if (_8153 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8163 = _847.fa_stereo_px.x > 0.0;\n    bool _8171;\n    if (_8163)\n    {\n        _8171 = gl_FragCoord.x >= _847.fa_stereo_px.x;\n    }\n    else\n    {\n        _8171 = _8163;\n    }\n    float4 _8172;\n    if (_8171)\n    {\n        _8172 = _847.fa_camera_pos_r;\n    }\n    else\n    {\n        _8172 = _847.fa_camera_pos;\n    }\n    float _8183 = length(world - _8172.xyz);\n    float _8192 = 1.0 - smoothstep(0.5 * _847.fa_ct_b.x, _847.fa_ct_b.x, _8183);\n    if (_8192 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8198 = len;\n    float _8201 = fast::min(_8198, 0.89999997615814208984375 * dist);\n    len = _8201;\n    float _8206 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8183);\n    float _8211 = _8206 + (0.5 * _8201);\n    float3 _8217 = world + (gn * _8206);\n    float _8219 = fa_shadow_noise(gl_FragCoord, _847);\n    float occ = 0.0;\n    float _8280;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8234 = (float(k) + _8219) * 0.083333335816860198974609375;\n        float3 _8242 = _8217 + (l * (_8234 * len));\n        float4 _8248 = float4(_8242, 1.0);\n        float _8253 = dot(_847.fa_ct_vpw, _8248);\n        if (_8253 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8271 = float2(dot(_847.fa_ct_vpx, _8248), dot(_847.fa_ct_vpy, _8248)) / float2(_8253);\n        float _8275 = _8271.x * 0.5;\n        float _8276 = _8275 + 0.5;\n        if (_847.fa_ct_a.y > 0.5)\n        {\n            _8280 = (_8271.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8280 = 0.5 - (_8271.y * 0.5);\n        }\n        bool _8296 = _8276 < 0.0;\n        bool _8303;\n        if (!_8296)\n        {\n            _8303 = _8276 >= 1.0;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        bool _8310;\n        if (!_8303)\n        {\n            _8310 = _8280 < 0.0;\n        }\n        else\n        {\n            _8310 = _8303;\n        }\n        bool _8317;\n        if (!_8310)\n        {\n            _8317 = _8280 >= 1.0;\n        }\n        else\n        {\n            _8317 = _8310;\n        }\n        if (_8317)\n        {\n            break;\n        }\n        float4 _8341 = fa_screen_tex.read(uint2(clamp(int2(float2(_8276, _8280) * _847.fa_ct_a.zw), int2(0), int2(_847.fa_ct_a.zw) - int2(1))), 0);\n        if (_8341.w < 0.5)\n        {\n            continue;\n        }\n        float _8359 = (dot(_847.fa_ct_fwd.xyz, _8242) + _847.fa_ct_fwd.w) - _8341.x;\n        if ((_8359 > _8206) && (_8359 < _8211))\n        {\n            occ = fast::max(occ, (1.0 - (_8234 * _8234)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8276, 0.5 - _8275), fast::min(_8280, 1.0 - _8280))));\n        }\n    }\n    return 1.0 - (occ * _8192);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _2709, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _9057 = fa_baked_keep(param, fa_pv_cover, _847, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_9057 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _847, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9083 = fa_light_sample_n(param_2, param_3, param_4, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _15868 = _9083.color;\n    float _15869 = _9083.attenuation;\n    float _15870 = _9083.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9087 = shadow_always || fa_light_is_area;\n    bool _9094;\n    if (!_9087)\n    {\n        _9094 = _2709.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9094 = _9087;\n    }\n    bool _9103;\n    if (!_9094)\n    {\n        _9103 = dot(seen, _9083.direction) > 0.0;\n    }\n    else\n    {\n        _9103 = _9094;\n    }\n    bool _9112;\n    if (!_9103)\n    {\n        _9112 = dot(coat, _9083.direction) > 0.0;\n    }\n    else\n    {\n        _9112 = _9103;\n    }\n    bool _9119;\n    if (_9112)\n    {\n        _9119 = _9083.type == 0;\n    }\n    else\n    {\n        _9119 = _9112;\n    }\n    if (_9119 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9083.direction;\n        float _9130 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, _2709, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _15870 = _9130;\n        _15868 = (_15868 * _9130) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9147;\n        if (_9112)\n        {\n            _9147 = _9083.type != 0;\n        }\n        else\n        {\n            _9147 = _9112;\n        }\n        bool _9153;\n        if (_9147)\n        {\n            _9153 = _15869 > 0.0;\n        }\n        else\n        {\n            _9153 = _9147;\n        }\n        if (_9153)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _847);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9083.direction;\n            float _9172 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, _2709, fa_shadow_tex, fa_screen_tex);\n            _15870 = _9172;\n            _15868 = (_15868 * _9172) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9191;\n    if (_9112)\n    {\n        _9191 = _847.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9191 = _9112;\n    }\n    bool _9197;\n    if (_9191)\n    {\n        _9197 = _15869 > 0.0;\n    }\n    else\n    {\n        _9197 = _9191;\n    }\n    if (_9197)\n    {\n        float _9204;\n        if (_9083.type == 0)\n        {\n            _9204 = 1000000000.0;\n        }\n        else\n        {\n            _9204 = _9083._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9083.direction;\n        float param_18 = _9204;\n        float _9222 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, _2709, fa_screen_tex);\n        _15870 *= _9222;\n        _15868 *= _9222;\n    }\n    float _9235 = _15869;\n    float _9236 = _9235 * _9057;\n    _15869 = _9236;\n    float3 _9240 = _15868;\n    float3 _9241 = _9240 * _9057;\n    _15868 = _9241;\n    return LightSample{ _9083.direction, _9241, _9236, _15870, _9083._distance, _9083.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9312 = v - (n * dot(v, n));\n    float3 t = _9312;\n    float _9316 = dot(_9312, _9312);\n    float l2 = _9316;\n    if (_9316 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9326;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9326 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9326 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9326;\n        l2 = dot(_9326, _9326);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9713;\n    if ((j == 0) || (j == 7))\n    {\n        _9713 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9723;\n        if ((j == 3) || (j == 4))\n        {\n            _9723 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9723 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9713 = _9723;\n    }\n    float _9744;\n    if ((j == 1) || (j == 2))\n    {\n        _9744 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9753;\n        if ((j == 5) || (j == 6))\n        {\n            _9753 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9753 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9744 = _9753;\n    }\n    return (pc + (ex * _9713)) + (ey * _9744);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9361 = dot(a, a);\n    float _9365 = dot(b, b);\n    if ((_9361 < 1.0000000195414813782625560981111e-24) || (_9365 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9379 = a * rsqrt(_9361);\n    float3 _9384 = b * rsqrt(_9365);\n    float _9388 = dot(_9379, _9384);\n    float _9391 = abs(_9388);\n    float g = (((((((((((0.0416471660137176513671875 * _9391) - 0.1924748718738555908203125) * _9391) + 0.4179156124591827392578125) * _9391) - 0.616057217121124267578125) * _9391) + 0.777722418308258056640625) * _9391) - 0.999542415142059326171875) * _9391) + 1.570791721343994140625;\n    if (_9388 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9388 * _9388), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9379, _9384) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9448 = a.z > 0.0;\n    bool _9452 = b.z > 0.0;\n    if (_9448 && _9452)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9448 != _9452)\n        {\n            float3 _9487 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9487.z = 0.0;\n            if (_9448)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9487;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9487;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9487;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9487;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9536 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9562 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9588 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9614 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9536;\n    float3 param_1 = _9562;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9562;\n    float3 param_7 = _9588;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9588;\n    float3 param_13 = _9614;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9614;\n    float3 param_19 = _9536;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9782 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9800;\n    for (int k = 0; k < (2 * _9782); k++)\n    {\n        bool _9797 = k >= _9782;\n        if (_9797)\n        {\n            _9800 = k - _9782;\n        }\n        else\n        {\n            _9800 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9782 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9846 = 2 * _9800;\n            int param_4 = _9846 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9846 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9846 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9797));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9894 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9797)\n        {\n            float2 _16201 = sum;\n            _16201.y = _16201.y + _9894;\n            sum = _16201;\n        }\n        else\n        {\n            float2 _16204 = sum;\n            _16204.x = _16204.x + _9894;\n            sum = _16204;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9918 = fa_light_base(param, _847);\n    int param_1 = _9918;\n    int param_2 = _9918 + 1;\n    int param_3 = _9918 + 2;\n    int param_4 = _9918 + 4;\n    float4 _9940 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9918 + 5;\n    float4 _9945 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9918 + 6;\n    float4 _9950 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9951 = _9950.w;\n    float3 _9956 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9958 = _9951 < 1.5;\n    bool _9965;\n    if (_9958)\n    {\n        _9965 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9956) >= 0.0;\n    }\n    else\n    {\n        _9965 = _9958;\n    }\n    if (_9965)\n    {\n        return float3(0.0);\n    }\n    bool _9974 = (_9951 > 0.5) && _9958;\n    float _9978 = _9974 ? 1.0539000034332275390625 : 1.0;\n    float3 _9981 = _9940.xyz;\n    float _9983 = _9940.w;\n    float3 _9989 = _9945.xyz;\n    float _9991 = _9945.w;\n    float3 up = _9989 * (_9991 * _9978);\n    float _9997;\n    if (_9974)\n    {\n        _9997 = (3.1415927410125732421875 * _9983) * _9983;\n    }\n    else\n    {\n        _9997 = (4.0 * _9983) * _9991;\n    }\n    if (_9951 > 1.5)\n    {\n        float3 _10023 = cross(_9981, -_9956);\n        float3 perp = _10023;\n        float _10027 = dot(_10023, _10023);\n        float3 _10030;\n        if (_10027 > 1.0000000133514319600180897396058e-10)\n        {\n            _10030 = perp * rsqrt(_10027);\n        }\n        else\n        {\n            _10030 = _9989;\n        }\n        perp = _10030;\n        up = _10030 * _9991;\n    }\n    float _10051 = fast::max(_9997, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10061 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10061;\n    float3 param_10 = n;\n    float3 param_11 = _9956;\n    float3 param_12 = _10061;\n    float3 param_13 = n;\n    float3 param_14 = _9981 * (_9983 * _9978);\n    float3 param_15 = _10061;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10092 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10092;\n    float2 param_21 = _10092 + float2(64.0, 0.0);\n    float4 _10102 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9951;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10114 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10114.x) + (((f0 * _10102.x) + ((float3(f90) - f0) * _10102.y)) * _10114.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9956, _9956)) + _10051) / _10051) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _847) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7743 = 1.0 / alpha;\n    return ((2.0 + _7743) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7743)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7778 = fast::max(dot(L.nc, l), 0.0);\n    float _7784 = fast::max(dot(L.nc, h), 0.0);\n    float _7793 = ((_7784 * _7784) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7793) * _7793)) * (0.5 / fast::max(mix((2.0 * _7778) * L.coat_ndv, _7778 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7778)) * _7778;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _847, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10151;\n    if (bool(L.sheen_on))\n    {\n        _10151 = L.sheen_scale;\n    }\n    else\n    {\n        _10151 = 1.0;\n    }\n    float3 result = base * (L.keep * _10151);\n    float3 _10164 = fast::normalize(l + v);\n    int param = li;\n    float3 _10175 = fa_light_rgb(param, _847, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10184 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10164), 0.0);\n        float param_3 = _10184;\n        float param_4 = ndv;\n        result += ((L.sheen * _10175) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10184)) * _10184) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10164;\n        float param_8 = fast::max(dot(v, _10164), 0.0);\n        result += (_10175 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7646 = tdh / at;\n    float _7650 = bdh / ab;\n    float _7662 = ((_7646 * _7646) + (_7650 * _7650)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7662) * _7662);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7846 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7850 = fast::max(_7846 * 0.25, 1.0);\n    float _7872 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7876 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7872) * powr(sqrt(fast::max(1.0 - (_7872 * _7872), 0.0)), _7846)) * (_7846 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7876) * powr(sqrt(fast::max(1.0 - (_7876 * _7876), 0.0)), _7850)) * (_7850 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7923 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7936 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8002 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8002) * _8002);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7936 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7923);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7936;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7936 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7923, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7923));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5348 = clamp(p, int2(0), size - int2(1));\n    float4 _5355 = fa_screen_tex.read(uint2(_5348), 0);\n    float _5361 = abs(d - _5355.x);\n    if ((_5355.w > 0.5) && (_5361 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5361;\n        fa_rt_many_px = _5348;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _847, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5378 = float4(world, 1.0);\n    float2 _5397 = float2(dot(_847.fa_ct_vpx, _5378), dot(_847.fa_ct_vpy, _5378)) / float2(fast::max(dot(_847.fa_ct_vpw, _5378), 9.9999997473787516355514526367188e-05));\n    float _5406;\n    if (_847.fa_ct_a.y > 0.5)\n    {\n        _5406 = (_5397.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5406 = 0.5 - (_5397.y * 0.5);\n    }\n    int2 _5424 = int2(_847.fa_ct_a.zw);\n    int2 _5435 = clamp(int2(float2((_5397.x * 0.5) + 0.5, _5406) * _847.fa_ct_a.zw), int2(0), _5424 - int2(1));\n    float _5444 = dot(_847.fa_ct_fwd.xyz, world) + _847.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5435;\n    int2 param_1 = _5424;\n    float param_2 = _5444;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5444)))\n    {\n        int2 param_3 = _5435 + int2(-1, 0);\n        int2 param_4 = _5424;\n        float param_5 = _5444;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _5435 + int2(1, 0);\n        int2 param_7 = _5424;\n        float param_8 = _5444;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _5435 + int2(0, -1);\n        int2 param_10 = _5424;\n        float param_11 = _5444;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _5435 + int2(0, 1);\n        int2 param_13 = _5424;\n        float param_14 = _5444;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _5435 + int2(-1);\n        int2 param_16 = _5424;\n        float param_17 = _5444;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _5435 + int2(1, -1);\n        int2 param_19 = _5424;\n        float param_20 = _5444;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _5435 + int2(-1, 1);\n        int2 param_22 = _5424;\n        float param_23 = _5444;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _5435 + int2(1);\n        int2 param_25 = _5424;\n        float param_26 = _5444;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5435 + int2(-2, 0);\n        int2 param_28 = _5424;\n        float param_29 = _5444;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _5435 + int2(2, 0);\n        int2 param_31 = _5424;\n        float param_32 = _5444;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _5435 + int2(0, -2);\n        int2 param_34 = _5424;\n        float param_35 = _5444;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _5435 + int2(0, 2);\n        int2 param_37 = _5424;\n        float param_38 = _5444;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _5435 + int2(-2);\n        int2 param_40 = _5424;\n        float param_41 = _5444;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _5435 + int2(2, -2);\n        int2 param_43 = _5424;\n        float param_44 = _5444;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _5435 + int2(-2, 2);\n        int2 param_46 = _5424;\n        float param_47 = _5444;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _5435 + int2(2);\n        int2 param_49 = _5424;\n        float param_50 = _5444;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _5435 + int2(-3, 0);\n        int2 param_52 = _5424;\n        float param_53 = _5444;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _5435 + int2(3, 0);\n        int2 param_55 = _5424;\n        float param_56 = _5444;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _5435 + int2(0, -3);\n        int2 param_58 = _5424;\n        float param_59 = _5444;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _5435 + int2(0, 3);\n        int2 param_61 = _5424;\n        float param_62 = _5444;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _5658 = _5424.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _5658, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_5658, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6911 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6914 = _6911.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6914 * _6914, exp2((-9.27999973297119140625) * ndv)) * _6914) + _6911.y)) + _6911.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6346 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6353 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6360 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6366 = dot(bx.xyz, d);\n    float _6370 = dot(by.xyz, d);\n    float _6374 = dot(bz.xyz, d);\n    float _6380;\n    if (_6366 > 9.9999999747524270787835121154785e-07)\n    {\n        _6380 = (1.0 - _6346) / _6366;\n    }\n    else\n    {\n        float _6394;\n        if (_6366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6394 = ((-1.0) - _6346) / _6366;\n        }\n        else\n        {\n            _6394 = 1000000015047466219876688855040.0;\n        }\n        _6380 = _6394;\n    }\n    float tx = _6380;\n    float _6411;\n    if (_6370 > 9.9999999747524270787835121154785e-07)\n    {\n        _6411 = (1.0 - _6353) / _6370;\n    }\n    else\n    {\n        float _6424;\n        if (_6370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6424 = ((-1.0) - _6353) / _6370;\n        }\n        else\n        {\n            _6424 = 1000000015047466219876688855040.0;\n        }\n        _6411 = _6424;\n    }\n    float ty = _6411;\n    float _6440;\n    if (_6374 > 9.9999999747524270787835121154785e-07)\n    {\n        _6440 = (1.0 - _6360) / _6374;\n    }\n    else\n    {\n        float _6453;\n        if (_6374 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6453 = ((-1.0) - _6360) / _6374;\n        }\n        else\n        {\n            _6453 = 1000000015047466219876688855040.0;\n        }\n        _6440 = _6453;\n    }\n    float _6465 = tx;\n    float _6468 = (_6465 > 0.0) ? _6465 : 1000000015047466219876688855040.0;\n    tx = _6468;\n    float _6469 = ty;\n    float _6472 = (_6469 > 0.0) ? _6469 : 1000000015047466219876688855040.0;\n    ty = _6472;\n    float _6482 = fast::min(_6468, fast::min(_6472, (_6440 > 0.0) ? _6440 : 1000000015047466219876688855040.0));\n    if (_6482 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6498 = (fa_world_pos + (d * _6482)) - posw.xyz;\n    float3 _6503;\n    if (dot(_6498, _6498) > 1.0000000133514319600180897396058e-10)\n    {\n        _6503 = fast::normalize(_6498);\n    }\n    else\n    {\n        _6503 = d;\n    }\n    return _6503;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6179;\n    if (lv == 0)\n    {\n        _6179 = 0.0;\n    }\n    else\n    {\n        _6179 = res + 2.0;\n    }\n    float _6189;\n    if (lv == 0)\n    {\n        _6189 = 0.0;\n    }\n    else\n    {\n        _6189 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6179, _6189)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6235;\n    if (res > 64.5)\n    {\n        _6235 = 5.0;\n    }\n    else\n    {\n        _6235 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6250 = fast::clamp(rough, 0.0, 1.0) * (_6235 - 1.0);\n    int _6257 = int(fast::min(floor(_6250), _6235 - 2.0));\n    float _6262 = _6250 - float(_6257);\n    float3 param = d;\n    float2 _6266 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6257;\n    float2 param_4 = _6266;\n    float3 _6276 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6262 < 0.00200000009499490261077880859375)\n    {\n        return _6276;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6257 + 1;\n    float2 param_8 = _6266;\n    return mix(_6276, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6262));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _847, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6529 = (1.0 - _847.fa_rpa_tile.w) - _847.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6533 = _6529 > 0.0005000000237487256526947021484375;\n    bool _6539;\n    if (_6533)\n    {\n        _6539 = _847.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6539 = _6533;\n    }\n    if (_6539)\n    {\n        float _6545 = rough * rough;\n        float _6574 = 0.60000002384185791015625 * _6545;\n        outc = mix(mix(_847.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_847.fa_env_horizon.xyz, _847.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6545)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6574, 0.0500000007450580596923828125 + _6574, d.y))), ((_847.fa_env_sky.xyz + _847.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6545 * 0.60000002384185791015625)) * _6529;\n    }\n    float4 _6638;\n    float4 _6659;\n    float4 _6673;\n    float4 _6687;\n    float4 _6701;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _847.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6529;\n        bool _6628;\n        if (_6533)\n        {\n            _6628 = _847.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6628 = _6533;\n        }\n        bool run = _6628;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6638 = _847.fa_rpa_tile;\n            }\n            else\n            {\n                _6638 = _847.fa_rpb_tile;\n            }\n            origin = _6638.xy;\n            res = _6638.z;\n            wgt = _6638.w;\n            run = _6638.w > 0.0;\n            if (t == 1)\n            {\n                _6659 = _847.fa_rpa_pos;\n            }\n            else\n            {\n                _6659 = _847.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6673 = _847.fa_rpa_bx;\n            }\n            else\n            {\n                _6673 = _847.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6687 = _847.fa_rpa_by;\n            }\n            else\n            {\n                _6687 = _847.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6701 = _847.fa_rpa_bz;\n            }\n            else\n            {\n                _6701 = _847.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6659;\n                float4 param_2 = _6673;\n                float4 param_3 = _6687;\n                float4 param_4 = _6701;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_847);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _847, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7466 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7466, _7466) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7466), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7494;\n            if (L.aniso >= 0.0)\n            {\n                _7494 = L.b;\n            }\n            else\n            {\n                _7494 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7494, v), _7494), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7525 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7525.x) + (float3(L.f90) * _7525.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7595 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7595.x) + _7595.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _847, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _847, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14118 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14118 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _847, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14118);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _847)\n{\n    return fast::max(floor(_847.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _847)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _847).y;\n    }\n    return float2(_847.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _847, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8462 = fa_xm_size(param, _847);\n    int param_1 = k;\n    float2 _8466 = fa_xm_origin(param_1, _847);\n    float2 _8472 = (uv * _8462) - float2(0.5);\n    float2 _8475 = fract(_8472);\n    float2 _8478 = floor(_8472);\n    float2 param_2 = _8462;\n    float2 param_3 = _8466;\n    float2 param_4 = _8478;\n    float2 param_5 = _8462;\n    float2 param_6 = _8466;\n    float2 param_7 = _8478 + float2(1.0, 0.0);\n    float2 param_8 = _8462;\n    float2 param_9 = _8466;\n    float2 param_10 = _8478 + float2(0.0, 1.0);\n    float2 param_11 = _8462;\n    float2 param_12 = _8466;\n    float2 param_13 = _8478 + float2(1.0);\n    float3 _8520 = float3(_8475.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8520), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8520), float3(_8475.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _847, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8539 = fast::max(_847.fa_tr_b.w - 1.0, 0.0);\n    float _8543 = fast::clamp(lod, 0.0, _8539);\n    int _8547 = int(floor(_8543));\n    int param = _8547;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _847, fa_shadow_smp, fa_screen_tex);\n    float _8557 = float(_8547);\n    float _8558 = _8543 - _8557;\n    bool _8560 = _8558 > 0.001000000047497451305389404296875;\n    bool _8567;\n    if (_8560)\n    {\n        _8567 = _8557 < _8539;\n    }\n    else\n    {\n        _8567 = _8560;\n    }\n    if (_8567)\n    {\n        int param_2 = _8547 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _847, fa_shadow_smp, fa_screen_tex), float3(_8558));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _847, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8593 = fa_env_brdf(param, param_1);\n    float3 _8617 = ((float3(1.0) - fast::clamp((f0 * _8593.x) + (float3(f90) * _8593.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8617;\n    float _8623 = fast::max(s.thickness, 0.0);\n    bool _8628 = _8623 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8628)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8623);\n    }\n    bool _8653 = _847.fa_tr_a.w > 1.5;\n    bool _8659;\n    if (_8653)\n    {\n        _8659 = _847.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8659 = _8653;\n    }\n    bool _8666;\n    if (!_8659)\n    {\n        _8666 = _847.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8666 = _8659;\n    }\n    if (_8666)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8681 = float4(fa_world_pos, 1.0);\n    float _8686 = dot(_847.fa_ct_vpw, _8681);\n    float2 uv0 = float2(0.5);\n    if (_8686 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8704 = float2(dot(_847.fa_ct_vpx, _8681), dot(_847.fa_ct_vpy, _8681)) / float2(_8686);\n        float _8712;\n        if (_847.fa_ct_a.y > 0.5)\n        {\n            _8712 = (_8704.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8712 = 0.5 - (_8704.y * 0.5);\n        }\n        uv0 = float2((_8704.x * 0.5) + 0.5, _8712);\n    }\n    if (_847.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8733 = fa_xm_size(param_2, _847);\n        float2 _8741 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8733);\n        if (fa_screen_tex.read(uint2(int2(_8741)), 0).w > 0.5)\n        {\n            int _8761 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8783 = abs(dx) > _8761;\n                    bool _8791;\n                    if (!_8783)\n                    {\n                        _8791 = abs(dy) > _8761;\n                    }\n                    else\n                    {\n                        _8791 = _8783;\n                    }\n                    if (_8791)\n                    {\n                        continue;\n                    }\n                    float4 _8812 = fa_screen_tex.read(uint2(int2(fast::clamp(_8741 + float2(float(dx), float(dy)), float2(0.0), _8733 - float2(1.0)))), 0);\n                    if (_8812.w > 0.5)\n                    {\n                        acc += _8812.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8617 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8628)\n    {\n        float4 _8860 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8623), 1.0);\n        float _8865 = dot(_847.fa_ct_vpw, _8860);\n        uv = float2(0.5);\n        if (_8865 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8882 = float2(dot(_847.fa_ct_vpx, _8860), dot(_847.fa_ct_vpy, _8860)) / float2(_8865);\n            float _8890;\n            if (_847.fa_ct_a.y > 0.5)\n            {\n                _8890 = (_8882.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8890 = 0.5 - (_8882.y * 0.5);\n            }\n            uv = float2((_8882.x * 0.5) + 0.5, _8890);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_847.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _847, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2709)\n{\n    if (_2709.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2709.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4992 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4995;\n            if (_4992 == 0)\n            {\n                _4995 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5003;\n                if (_4992 == 1)\n                {\n                    _5003 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5011;\n                    if (_4992 == 2)\n                    {\n                        _5011 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5019;\n                        if (_4992 == 3)\n                        {\n                            _5019 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5019 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4992 == 4));\n                        }\n                        _5011 = _5019;\n                    }\n                    _5003 = _5011;\n                }\n                _4995 = _5003;\n            }\n            paint = mix(_4995, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5051 = int(_2709.fa_shadow_cfg.x + 0.5);\n    float _5061 = dot(world - _2709.fa_shadow_eye.xyz, _2709.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5064 = _5051 > 0;\n    bool _5073;\n    if (_5064)\n    {\n        int param = _5051 - 1;\n        _5073 = _5061 <= fa_shadow_split_at(param, _2709);\n    }\n    else\n    {\n        _5073 = _5064;\n    }\n    if (_5073)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5077 = _5051 > 1;\n        bool _5084;\n        if (_5077)\n        {\n            _5084 = _5061 > _2709.fa_shadow_split.x;\n        }\n        else\n        {\n            _5084 = _5077;\n        }\n        if (_5084)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5088 = _5051 > 2;\n        bool _5095;\n        if (_5088)\n        {\n            _5095 = _5061 > _2709.fa_shadow_split.y;\n        }\n        else\n        {\n            _5095 = _5088;\n        }\n        if (_5095)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5099 = _5051 > 3;\n        bool _5106;\n        if (_5099)\n        {\n            _5106 = _5061 > _2709.fa_shadow_split.z;\n        }\n        else\n        {\n            _5106 = _5099;\n        }\n        if (_5106)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _847)\n{\n    if (_847.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14170 = int(fa_pv_info.x + 0.5);\n    float3 _14174;\n    if (_14170 == 0)\n    {\n        _14174 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14181;\n        if (_14170 == 1)\n        {\n            _14181 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14181 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14170 == 2));\n        }\n        _14174 = _14181;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14174 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10717 = int2(frag) & int2(3);\n    int _10720 = _10717.x;\n    int _10723 = _10717.y;\n    int _10724 = _10723 & 1;\n    int _10737 = _10723 >> 1;\n    return (float((4 * ((2 * ((_10720 & 1) ^ _10724)) + _10724)) + ((2 * ((_10720 >> 1) ^ _10737)) + _10737)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _847)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10760 = _847.fa_retro.z > 0.5;\n    if (_10760)\n    {\n        float3 param = c;\n        float3 _10765 = fa_linear_to_srgb(param);\n        c = _10765;\n    }\n    float _10770 = exp2(_847.fa_retro.x) - 1.0;\n    float _10775;\n    if (_847.fa_retro.y > 0.5)\n    {\n        float _10785;\n        if (gl_FragCoord.x >= _847.fa_stereo_px.x)\n        {\n            _10785 = _847.fa_stereo_px.x;\n        }\n        else\n        {\n            _10785 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10785, 0.0);\n        _10775 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10775 = 0.5;\n    }\n    c = floor((c * _10770) + float3(_10775)) / float3(_10770);\n    if (_10760)\n    {\n        float3 param_2 = c;\n        float3 _10815 = fa_srgb_to_linear(param_2);\n        c = _10815;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _847 [[buffer(1)]], constant fa_material& _10639 [[buffer(5)]], constant fa_shadows& _2709 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> mask [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _15389 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _15389 = -_15389;\n    }\n    float2 param = in.fa_uv;\n    float2 _14423 = fa_retro_uv(param, gl_FragCoord, _847);\n    bool _14430 = _847.fa_stereo_px.x > 0.0;\n    bool _14438;\n    if (_14430)\n    {\n        _14438 = gl_FragCoord.x >= _847.fa_stereo_px.x;\n    }\n    else\n    {\n        _14438 = _14430;\n    }\n    float4 _14439;\n    if (_14438)\n    {\n        _14439 = _847.fa_camera_pos_r;\n    }\n    else\n    {\n        _14439 = _847.fa_camera_pos;\n    }\n    float3 _14451 = fast::normalize(_14439.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _847, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _15389, in.fa_world_tangent, _14423, in.fa_vertex_color, _14451, short(gl_FrontFacing) };\n    Surface _14459 = fa_standard_surface(param_2, _847, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _15420 = _14459.albedo;\n    float _15421 = _14459.alpha;\n    float3 _15422 = _14459.normal;\n    float _15423 = _14459.metallic;\n    float _15424 = _14459.roughness;\n    float _15425 = _14459.occlusion;\n    float3 _15426 = _14459.emission;\n    float _15427 = _14459.clearcoat;\n    float _15428 = _14459.clearcoat_roughness;\n    float3 _15429 = _14459.sheen_color;\n    float _15430 = _14459.sheen_roughness;\n    float _15431 = _14459.anisotropy;\n    float _15432 = _14459.anisotropy_rotation;\n    float _15433 = _14459.specular;\n    float _15434 = _14459.ior;\n    float3 _15435 = _14459.specular_color;\n    float _15436 = _14459.transmission;\n    float _15437 = _14459.thickness;\n    float3 _15438 = _14459.attenuation_color;\n    float _15439 = _14459.attenuation_distance;\n    float _15440 = _14459.hair;\n    float _15441 = _14459.hair_shift;\n    float _15442 = _14459.hair_secondary_shift;\n    float3 _15443 = _14459.hair_secondary_color;\n    float _15444 = _14459.hair_wrap;\n    float2 _15445 = _14459.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _15389, in.fa_world_tangent, _14423, in.fa_vertex_color, _14451, short(gl_FrontFacing) };\n    Surface param_4 = _14459;\n    surface(param_3, param_4, mask, mask_smp);\n    _15420 = param_4.albedo;\n    _15421 = param_4.alpha;\n    _15422 = param_4.normal;\n    _15423 = param_4.metallic;\n    _15424 = param_4.roughness;\n    _15425 = param_4.occlusion;\n    _15426 = param_4.emission;\n    _15427 = param_4.clearcoat;\n    _15428 = param_4.clearcoat_roughness;\n    _15429 = param_4.sheen_color;\n    _15430 = param_4.sheen_roughness;\n    _15431 = param_4.anisotropy;\n    _15432 = param_4.anisotropy_rotation;\n    _15433 = param_4.specular;\n    _15434 = param_4.ior;\n    _15435 = param_4.specular_color;\n    _15436 = param_4.transmission;\n    _15437 = param_4.thickness;\n    _15438 = param_4.attenuation_color;\n    _15439 = param_4.attenuation_distance;\n    _15440 = param_4.hair;\n    _15441 = param_4.hair_shift;\n    _15442 = param_4.hair_secondary_shift;\n    _15443 = param_4.hair_secondary_color;\n    _15444 = param_4.hair_wrap;\n    _15445 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _15389;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _847, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _15420 = param_7;\n    _15422 = param_8;\n    if (_847.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445 };\n        float3 param_10 = _15389;\n        fa_apply_weather(param_9, param_10, fa_footprint, _847, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _15420 = param_9.albedo;\n        _15421 = param_9.alpha;\n        _15422 = param_9.normal;\n        _15423 = param_9.metallic;\n        _15424 = param_9.roughness;\n        _15425 = param_9.occlusion;\n        _15426 = param_9.emission;\n        _15427 = param_9.clearcoat;\n        _15428 = param_9.clearcoat_roughness;\n        _15429 = param_9.sheen_color;\n        _15430 = param_9.sheen_roughness;\n        _15431 = param_9.anisotropy;\n        _15432 = param_9.anisotropy_rotation;\n        _15433 = param_9.specular;\n        _15434 = param_9.ior;\n        _15435 = param_9.specular_color;\n        _15436 = param_9.transmission;\n        _15437 = param_9.thickness;\n        _15438 = param_9.attenuation_color;\n        _15439 = param_9.attenuation_distance;\n        _15440 = param_9.hair;\n        _15441 = param_9.hair_shift;\n        _15442 = param_9.hair_secondary_shift;\n        _15443 = param_9.hair_secondary_color;\n        _15444 = param_9.hair_wrap;\n        _15445 = param_9.hair_flow;\n    }\n    float param_11 = _15421;\n    float _14498 = fa_alpha_clip(param_11, _10639);\n    _15421 = _14498;\n    fa_lod_dither(gl_FragCoord, _847);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_847.fa_emissive.w > 0.5)\n    {\n        result = _15420;\n    }\n    else\n    {\n        float3 _14517 = fast::normalize(_15422);\n        bool _14523 = _847.fa_pv.y > 0.5;\n        bool _14529;\n        if (_14523)\n        {\n            _14529 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _14529 = _14523;\n        }\n        if (_14529)\n        {\n            float3 param_12 = _14517;\n            float3 param_13 = _14451;\n            fa_pv_apply(param_12, param_13, fa_pv_light, fa_pv_cover, fa_pv_info, _847, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _14540 = fast::clamp(_15423, 0.0, 1.0);\n        float _14544 = fast::clamp(_15424, 0.0500000007450580596923828125, 1.0);\n        float _14548 = _14544 * _14544;\n        float _14552 = _14548 * _14548;\n        float _14557 = fast::max(dot(_14517, _14451), 9.9999997473787516355514526367188e-05);\n        float _14563 = 1.0 - _14540;\n        float _14564 = fast::clamp(_15436, 0.0, 1.0) * _14563;\n        float3 _14573 = (_15420 * _14563) * (1.0 - _14564);\n        float3 _14580 = mix(float3(0.039999999105930328369140625), _15420, float3(_14540));\n        float3 f0 = _14580;\n        SurfaceInput param_14 = SurfaceInput{ in.fa_world_pos, _15389, in.fa_world_tangent, _14423, in.fa_vertex_color, _14451, short(gl_FrontFacing) };\n        Surface param_15 = Surface{ _15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445 };\n        float3 param_16 = _14517;\n        float3 param_17 = _14451;\n        float param_18 = _14540;\n        float param_19 = _14544;\n        float3 param_20 = _14580;\n        FaLayers _14596 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        float3 param_21 = _14517;\n        float3 lit = (fa_indirect_diffuse(param_21, fa_pv_light, fa_pv_cover, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _14573) * _15425;\n        if (_14596.on)\n        {\n            lit *= _14596.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_847.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _14694;\n        float _14765;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_22 = ln;\n            int _14637 = fa_cl_light(param_22, _847, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_23 = _14637;\n            if (fa_baked_keep(param_23, fa_pv_cover, _847, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _14651 = (_847.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _14658;\n            if (_14651)\n            {\n                int param_24 = _14637;\n                _14658 = !fa_light_looped(param_24, _847, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _14658 = _14651;\n            }\n            if (_14658)\n            {\n                continue;\n            }\n            float3 sgn = _15389;\n            bool _14667 = _847.fa_leaf_a.x > 0.0;\n            bool _14674;\n            if (_14667)\n            {\n                int param_25 = _14637;\n                _14674 = fa_light_type(param_25, _847, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _14674 = _14667;\n            }\n            if (_14674)\n            {\n                int param_26 = _14637;\n                float3 param_27 = in.fa_world_pos;\n                float3 param_28 = _15389;\n                sgn = fa_leaf_shadow_normal(param_26, param_27, param_28, _847, fa_light_tex, fa_shadow_smp);\n            }\n            bool _14693;\n            if (_14596.on)\n            {\n                _14693 = _14596.coat > 0.0;\n            }\n            else\n            {\n                _14693 = _14596.on;\n            }\n            if (_14693)\n            {\n                _14694 = _14596.nc;\n            }\n            else\n            {\n                _14694 = _14517;\n            }\n            bool _14714;\n            if (!_14667)\n            {\n                _14714 = _14596.on && _14596.hair_on;\n            }\n            else\n            {\n                _14714 = _14667;\n            }\n            int param_29 = _14637;\n            float3 param_30 = in.fa_world_pos;\n            float3 param_31 = sgn;\n            float3 param_32 = _14517;\n            float3 param_33 = _14694;\n            bool param_34 = _14714;\n            LightSample _14729 = fa_light_shadowed(param_29, param_30, param_31, param_32, param_33, param_34, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, gl_FragCoord, _847, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _2709, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _14736 = dot(_14517, _14729.direction);\n            float _14737 = fast::max(_14736, 0.0);\n            float _14743 = _14729.attenuation * _14729.shadow;\n            float3 _14748 = fast::normalize(_14729.direction + _14451);\n            float _14753 = fast::max(dot(_14517, _14748), 0.0);\n            float _14758 = fast::max(dot(_14451, _14748), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_14596.on)\n                {\n                    _14765 = _14596.f90;\n                }\n                else\n                {\n                    _14765 = 1.0;\n                }\n                int param_35 = _14637;\n                float3 param_36 = in.fa_world_pos;\n                float3 param_37 = _14517;\n                float3 param_38 = _14451;\n                float3 param_39 = _14573;\n                float3 param_40 = f0;\n                float param_41 = _14765;\n                float param_42 = _14544;\n                float param_43 = _14557;\n                float param_44 = _14743;\n                float3 area = fa_area_shade(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, _847, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_14596.on)\n                {\n                    FaLayers param_45 = _14596;\n                    float3 param_46 = area;\n                    int param_47 = _14637;\n                    float3 param_48 = _14517;\n                    float3 param_49 = _14451;\n                    float3 param_50 = _14729.direction;\n                    float param_51 = _14557;\n                    float param_52 = _14743;\n                    area = fa_area_layers(param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, _847, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14596.on)\n                {\n                    FaLayers param_53 = _14596;\n                    float3 param_54 = _14573;\n                    float3 param_55 = f0;\n                    float3 param_56 = _14517;\n                    float3 param_57 = _14451;\n                    float3 param_58 = _14729.direction;\n                    float3 param_59 = _14748;\n                    float param_60 = _14737;\n                    float param_61 = _14557;\n                    float param_62 = _14753;\n                    float param_63 = _14758;\n                    float param_64 = _14548;\n                    float param_65 = _14552;\n                    int param_66 = _14637;\n                    lit += (fa_layers_light(param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65) * ((fa_light_rgb(param_66, _847, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _14743));\n                }\n                else\n                {\n                    float _14869 = ((_14753 * _14753) * (_14552 - 1.0)) + 1.0;\n                    int param_67 = _14637;\n                    lit += (((_14573 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _14758, 5.0))) * (((_14552 / ((3.1415927410125732421875 * _14869) * _14869)) * (0.5 / fast::max(mix((2.0 * _14737) * _14557, _14737 + _14557, _14548), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _14737))) * (fa_light_rgb(param_67, _847, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_14737 * _14743));\n                }\n            }\n            if (_14667 && (!fa_light_is_area))\n            {\n                float _14937 = fast::clamp(-_14736, 0.0, 1.0);\n                if (_14937 > 0.0)\n                {\n                    int param_68 = _14637;\n                    lit += (((_14573 * _847.fa_leaf_b.xyz) * (fa_light_rgb(param_68, _847, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_14743 * _14937) * powr(fast::clamp(dot(_14451, -_14729.direction), 9.9999997473787516355514526367188e-05, 1.0), _847.fa_leaf_a.y)) * _847.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_847.fa_gi_px.z > 0.5)\n        {\n            float3 param_69 = in.fa_world_pos;\n            float3 param_70 = _14573;\n            float3 param_71 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _14989 = fa_rt_many(param_69, param_70, param_71, fa_rt_many_px, fa_rt_many_err, _847, fa_shadow_smp, fa_screen_tex);\n            lit += _14989;\n        }\n        FaLayers param_72 = _14596;\n        float3 param_73 = _14517;\n        float3 param_74 = _14451;\n        float3 param_75 = f0;\n        float param_76 = _14544;\n        float param_77 = _15425;\n        float3 param_78 = _14517;\n        float param_79 = _14544;\n        lit += (fa_layers_ibl(param_72, param_73, param_74, param_75, param_76, param_77, _847, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_78, param_79, fa_pv_light, fa_pv_cover, _847, fa_env_smp, fa_probe_atlas));\n        if (_14564 > 0.0)\n        {\n            float _15020;\n            if (_14596.on)\n            {\n                _15020 = _14596.f90;\n            }\n            else\n            {\n                _15020 = 1.0;\n            }\n            float _15028;\n            if (_14596.on)\n            {\n                _15028 = _14596.base_scale;\n            }\n            else\n            {\n                _15028 = 1.0;\n            }\n            Surface param_80 = Surface{ _15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445 };\n            float3 param_81 = _14517;\n            float3 param_82 = _14451;\n            float param_83 = _14544;\n            float3 param_84 = f0;\n            float param_85 = _15020;\n            float param_86 = _15028;\n            float param_87 = _14564;\n            float param_88 = fa_tr_blend;\n            float3 _15052 = fa_transmitted(param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, _847, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_88;\n            lit += _15052;\n        }\n        result = lit;\n    }\n    float3 _15059 = result;\n    float3 _15060 = _15059 + _15426;\n    result = _15060;\n    float3 param_89 = _15060;\n    float3 param_90 = in.fa_world_pos;\n    float3 _15066 = fa_shadow_debug(param_89, param_90, fa_vsm_level, fa_vsm_fresh, _2709);\n    result = _15066;\n    float3 param_91 = _15066;\n    result = fa_pv_debug(param_91, fa_pv_cover, fa_pv_info, _847);\n    bool _15072 = _847.fa_fog.w > 0.0;\n    bool _15079;\n    if (!_15072)\n    {\n        _15079 = _847.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _15079 = _15072;\n    }\n    if (_15079)\n    {\n        bool _15095;\n        if (_14430)\n        {\n            _15095 = gl_FragCoord.x >= _847.fa_stereo_px.x;\n        }\n        else\n        {\n            _15095 = _14430;\n        }\n        float4 _15096;\n        if (_15095)\n        {\n            _15096 = _847.fa_camera_pos_r;\n        }\n        else\n        {\n            _15096 = _847.fa_camera_pos;\n        }\n        float3 _15106 = in.fa_world_pos - _15096.xyz;\n        float _15112 = dot(_15106, _847.fa_fog_c.xyz);\n        bool _15116 = _847.fa_fog_c.w > 0.5;\n        float _15117;\n        if (_15116)\n        {\n            _15117 = _15112;\n        }\n        else\n        {\n            _15117 = length(_15106);\n        }\n        float _15129 = _15117 - _847.fa_fog_b.x;\n        if (_15129 > 0.0)\n        {\n            float _15138 = _847.fa_fog.w * _15129;\n            float tau = _15138 * _15138;\n            if (_847.fa_fog_b.y > 0.0)\n            {\n                float _15154;\n                if (_15116)\n                {\n                    _15154 = in.fa_world_pos.y - (_847.fa_fog_c.y * _15112);\n                }\n                else\n                {\n                    bool _15174;\n                    if (_14430)\n                    {\n                        _15174 = gl_FragCoord.x >= _847.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15174 = _14430;\n                    }\n                    float4 _15175;\n                    if (_15174)\n                    {\n                        _15175 = _847.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15175 = _847.fa_camera_pos;\n                    }\n                    _15154 = _15175.y;\n                }\n                float _15194 = mix(_15154, in.fa_world_pos.y, fast::clamp(_847.fa_fog_b.x / _15117, 0.0, 1.0));\n                float _15198 = in.fa_world_pos.y - _15194;\n                float _15203 = _15194 - _847.fa_fog_b.z;\n                float _15208 = in.fa_world_pos.y - _847.fa_fog_b.z;\n                bool _15211 = _15203 <= 0.0;\n                bool _15212 = !_15211;\n                bool _15218;\n                if (_15212)\n                {\n                    _15218 = _847.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15218 = _15211;\n                }\n                float _15219;\n                if (_15218)\n                {\n                    _15219 = _847.fa_fog_b.y;\n                }\n                else\n                {\n                    _15219 = _847.fa_fog_b.y * exp(-fast::min(_847.fa_fog_b.w * _15203, 80.0));\n                }\n                bool _15246;\n                if (_15212)\n                {\n                    _15246 = _847.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15246 = _15211;\n                }\n                float _15247;\n                if (_15246)\n                {\n                    _15247 = _847.fa_fog_b.y * _15203;\n                }\n                else\n                {\n                    _15247 = (_847.fa_fog_b.y * (1.0 - exp(-fast::min(_847.fa_fog_b.w * _15203, 80.0)))) / _847.fa_fog_b.w;\n                }\n                bool _15272 = _15208 <= 0.0;\n                bool _15279;\n                if (!_15272)\n                {\n                    _15279 = _847.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15279 = _15272;\n                }\n                float _15280;\n                if (_15279)\n                {\n                    _15280 = _847.fa_fog_b.y * _15208;\n                }\n                else\n                {\n                    _15280 = (_847.fa_fog_b.y * (1.0 - exp(-fast::min(_847.fa_fog_b.w * _15208, 80.0)))) / _847.fa_fog_b.w;\n                }\n                float _15307;\n                if (abs(_15198) < 0.001000000047497451305389404296875)\n                {\n                    _15307 = _15219;\n                }\n                else\n                {\n                    _15307 = (_15280 - _15247) / _15198;\n                }\n                tau += (_15129 * fast::max(_15307, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_847.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_15117 - _847.fa_retro_b.x) / fast::max(_847.fa_retro_b.y - _847.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _847.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _15360 = 1.0 - fa_tr_blend;\n        result /= float3(_15360);\n        _15421 *= _15360;\n    }\n    if (_847.fa_retro.x > 0.0)\n    {\n        float3 param_92 = result;\n        float3 _15377 = fa_retro_depth(param_92, gl_FragCoord, _847);\n        result = _15377;\n    }\n    out.fa_frag_color = float4(result, _15421);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _364)\n{\n    int _367 = int(_364.fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    int _377 = fa_morph_header(fa_anim_header, _364);\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _396)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + int(gl_VertexIndex)) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(fast::max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _178;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float3 _795 = _602.world_pos;\n    fa_world_pos = _795;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(_795, 1.0);\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6, _93);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _649 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _808 = clip;\n        inside = _808.w + (_649 * _808.x);\n        _808.x = (0.5 * _808.x) + ((0.5 * _649) * _808.w);\n        clip = _808;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _364 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _401)\n{\n    int _626 = int(_401.fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _636 = fa_morph_header(fa_anim_header, _401);\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _655)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + int(gl_VertexIndex)) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(fast::max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_401.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _414 = int(_401.fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = as_type<float>(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0))\n        {\n            float4 _547 = float4(total);\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _193;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float3 _1064 = _861.world_pos;\n    fa_world_pos = _1064;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(_1064, 1.0);\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6, _109);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _908 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1089 = clip;\n        inside = _1089.w + (_908 * _1089.x);\n        _1089.x = (0.5 * _1089.x) + ((0.5 * _908) * _1089.w);\n        clip = _1089;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _401 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _401);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1022;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _196)\n{\n    float2 _750;\n    if (_196.fa_retro_b.z > 0.5)\n    {\n        _750 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _750 = uv;\n    }\n    return _750;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _288;\n    if (info.x < 0.0)\n    {\n        _288 = (-1.0) - info.x;\n    }\n    else\n    {\n        _288 = info.x;\n    }\n    int _300 = int(_288);\n    int param = _300 + (level0 >> 1);\n    float4 _307 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _312;\n    if ((level0 & 1) == 0)\n    {\n        _312 = _307.xy;\n    }\n    else\n    {\n        _312 = _307.zw;\n    }\n    float2 _331 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _334 = fract(uv);\n    float2 _349 = fast::min(floor((_334 * _331) * float2(0.0078125)), ceil(_331 * float2(0.0078125)) - float2(1.0));\n    int _365 = (int(_312.x) + (int(_349.y) * int(_312.y))) + int(_349.x);\n    int param_1 = (_300 + 8) + (_365 >> 2);\n    float4 _374 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _377 = _365 & 3;\n    float _381;\n    if (_377 == 0)\n    {\n        _381 = _374.x;\n    }\n    else\n    {\n        float _389;\n        if (_377 == 1)\n        {\n            _389 = _374.y;\n        }\n        else\n        {\n            float _397;\n            if (_377 == 2)\n            {\n                _397 = _374.z;\n            }\n            else\n            {\n                _397 = _374.w;\n            }\n            _389 = _397;\n        }\n        _381 = _389;\n    }\n    float _411 = fast::max(_381 - 1.0, 0.0);\n    float _416 = floor(_411 * 0.000244140625);\n    float _421 = _411 - (_416 * 4096.0);\n    float _426 = floor(_421 * 0.015625);\n    float2 _442 = fast::max(floor(info.yz * exp2(-_416)), float2(1.0));\n    return float4((((float2(_421 - (_426 * 64.0), _426) * 136.0) + float2(4.0)) + fast::clamp((_334 * _442) - (fast::min(floor(_349 * exp2(float(level0) - _416)), ceil(_442 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _442 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _499 = dx * info.yz;\n    float2 _504 = dy * info.yz;\n    float _508 = dot(_499, _499);\n    float _512 = dot(_504, _504);\n    float _534 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _545 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_508, _512), fast::max(_508, _512) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _534);\n    float _548 = floor(_545);\n    weight = _545 - _548;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_548);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_548 + 1.0, _534));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _575 = dx * tap.zw;\n    float2 _580 = dy * tap.zw;\n    float _588 = fast::max(length(_575), length(_580)) * side;\n    float _592;\n    if (_588 > 4.0)\n    {\n        _592 = 4.0 / _588;\n    }\n    else\n    {\n        _592 = 1.0;\n    }\n    return float4(_575 * _592, _580 * _592);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _634 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _640 = fast::min(_634, float2(128.0) - _634);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_640.x, _640.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _734 = fa_linear_to_srgb(param);\n        c = _734;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _742 = fa_srgb_to_linear(param_1);\n            c = _742;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _116;\n    if (bool(i.front_facing))\n    {\n        _116 = i.world_normal;\n    }\n    else\n    {\n        _116 = -i.world_normal;\n    }\n    float3 _140 = fast::normalize(i.world_tangent.xyz - (_116 * dot(_116, i.world_tangent.xyz)));\n    float3 _168 = fast::normalize(((_140 * m.x) + ((cross(_116, _140) * i.world_tangent.w) * m.y)) + (_116 * m.z));\n    float3 _171;\n    if (bool(i.front_facing))\n    {\n        _171 = _168;\n    }\n    else\n    {\n        _171 = -_168;\n    }\n    return _171;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _196, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _774 = dfdx(i.uv);\n    float2 _778 = dfdy(i.uv);\n    float4 base_t;\n    if (_196.fa_vt[0].z > 0.5)\n    {\n        float4 param = _196.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _774;\n        float2 param_3 = _778;\n        float param_4 = _196.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _774;\n        float2 param_9 = _778;\n        float4 param_10 = param_5;\n        float param_11 = _196.fa_vt[0].w;\n        float4 _820 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _774;\n        float2 param_13 = _778;\n        float4 param_14 = param_6;\n        float param_15 = _196.fa_vt[0].w;\n        float4 _831 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_820.xy, _820.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_831.xy, _831.zw)), float4(param_7));\n        if (_196.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _196.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_196.fa_env_horizon.w));\n    }\n    float param_19 = _196.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _890 = fa_tex_fix(param_21, param_22);\n    float4 _1997 = base_t;\n    _1997.x = _890.x;\n    _1997.y = _890.y;\n    _1997.z = _890.z;\n    base_t = _1997;\n    float4 _905 = (_1997 * _196.fa_base_color) * i.vertex_color;\n    float3 _1929 = i.world_normal;\n    float2 _1952 = float2(0.0);\n    if (_196.fa_maps.z > 0.5)\n    {\n        float2 _927 = dfdx(i.uv);\n        float2 _931 = dfdy(i.uv);\n        float4 normal_t;\n        if (_196.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _196.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _927;\n            float2 param_26 = _931;\n            float param_27 = _196.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _927;\n            float2 param_32 = _931;\n            float4 param_33 = param_28;\n            float param_34 = _196.fa_vt[1].w;\n            float4 _970 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _927;\n            float2 param_36 = _931;\n            float4 param_37 = param_29;\n            float param_38 = _196.fa_vt[1].w;\n            float4 _981 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_970.xy, _970.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_981.xy, _981.zw)), float4(param_30));\n            if (_196.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _196.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_196.fa_env_horizon.w));\n        }\n        float param_42 = _196.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1040 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1040 * 2.0) - float3(1.0);\n        bool _1047 = _196.fa_layers_f.w > 0.5;\n        bool _1054;\n        if (_1047)\n        {\n            _1054 = _196.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1054 = _1047;\n        }\n        if (_1054)\n        {\n            _1952 = m.xy;\n        }\n        else\n        {\n            float3 _1063 = m;\n            float2 _1065 = _1063.xy * _196.fa_maps.x;\n            float3 _2006 = _1063;\n            _2006.x = _1065.x;\n            _2006.y = _1065.y;\n            m = _2006;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2006;\n            _1929 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1079 = dfdx(i.uv);\n    float2 _1083 = dfdy(i.uv);\n    float4 mrt;\n    if (_196.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _196.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1079;\n        float2 param_51 = _1083;\n        float param_52 = _196.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1079;\n        float2 param_57 = _1083;\n        float4 param_58 = param_53;\n        float param_59 = _196.fa_vt[2].w;\n        float4 _1122 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1079;\n        float2 param_61 = _1083;\n        float4 param_62 = param_54;\n        float param_63 = _196.fa_vt[2].w;\n        float4 _1133 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1122.xy, _1122.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1133.xy, _1133.zw)), float4(param_55));\n        if (_196.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _196.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_196.fa_env_horizon.w));\n    }\n    float param_67 = _196.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1191 = fa_tex_fix(param_69, param_70);\n    float4 _2010 = mrt;\n    _2010.x = _1191.x;\n    _2010.y = _1191.y;\n    _2010.z = _1191.z;\n    mrt = _2010;\n    float2 _1217 = dfdx(i.uv);\n    float2 _1221 = dfdy(i.uv);\n    float4 occ_t;\n    if (_196.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _196.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1217;\n        float2 param_74 = _1221;\n        float param_75 = _196.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1217;\n        float2 param_80 = _1221;\n        float4 param_81 = param_76;\n        float param_82 = _196.fa_vt[3].w;\n        float4 _1260 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1217;\n        float2 param_84 = _1221;\n        float4 param_85 = param_77;\n        float param_86 = _196.fa_vt[3].w;\n        float4 _1271 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1260.xy, _1260.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1271.xy, _1271.zw)), float4(param_78));\n        if (_196.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _196.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_196.fa_env_horizon.w));\n    }\n    float param_90 = _196.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1331 = fa_tex_fix(param_92, param_93);\n    float2 _1343 = dfdx(i.uv);\n    float2 _1347 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_196.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _196.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1343;\n        float2 param_97 = _1347;\n        float param_98 = _196.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1343;\n        float2 param_103 = _1347;\n        float4 param_104 = param_99;\n        float param_105 = _196.fa_vt[4].w;\n        float4 _1386 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1343;\n        float2 param_107 = _1347;\n        float4 param_108 = param_100;\n        float param_109 = _196.fa_vt[4].w;\n        float4 _1397 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1386.xy, _1386.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1397.xy, _1397.zw)), float4(param_101));\n        if (_196.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _196.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_196.fa_env_horizon.w));\n    }\n    float param_113 = _196.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1461 = fa_tex_fix(param_115, param_116);\n    float _1934 = _196.fa_layers_a.x;\n    float _1935 = _196.fa_layers_a.y;\n    float _1938 = _196.fa_layers_a.z;\n    float _1937 = _196.fa_layers_b.w;\n    float _1940 = _196.fa_layers_c.x;\n    if (_196.fa_layers_c.z > 0.5)\n    {\n        if (mod(_196.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1934 *= _1331.y;\n            _1935 *= _1331.z;\n            _1937 *= occ_t.w;\n        }\n        if (_196.fa_layers_c.z > 1.5)\n        {\n            _1938 *= mrt.x;\n            _1940 *= mrt.w;\n        }\n    }\n    return Surface{ _905.xyz, _905.w, _1929, fast::clamp(_196.fa_pbr.x * _1191.z, 0.0, 1.0), fast::clamp(_196.fa_pbr.y * _1191.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_196.fa_maps.y * (_1331.x - 1.0)), _196.fa_emissive.xyz + (_196.fa_model_emissive.xyz * _1461), _1934, _1935, _196.fa_layers_b.xyz, _1937, _1938, _196.fa_layers_a.w, _1940, _196.fa_layers_c.y, _196.fa_layers_d.xyz, _196.fa_tr_a.x, _196.fa_tr_a.y, _196.fa_tr_b.xyz, _196.fa_tr_a.z, _196.fa_layers_e.x, _196.fa_layers_e.y, _196.fa_layers_e.z, _196.fa_layers_f.xyz, _196.fa_layers_e.w, _1952 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _676)\n{\n    if (alpha < _676.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _196)\n{\n    float _202;\n    if (gl_FragCoord.x >= _196.fa_stereo_px.x)\n    {\n        _202 = _196.fa_stereo_px.x;\n    }\n    else\n    {\n        _202 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_202, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _196)\n{\n    if (_196.fa_gi.w != 0.0)\n    {\n        float _230 = fa_dither_noise(gl_FragCoord, _196);\n        bool _233;\n        if (_196.fa_gi.w > 0.0)\n        {\n            _233 = _230 >= _196.fa_gi.w;\n        }\n        else\n        {\n            _233 = _230 < (-_196.fa_gi.w);\n        }\n        if (_233)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _196 [[buffer(1)]], constant fa_material& _676 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], texture2d<float> fa_light_tex [[texture(6)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1800 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1800 = -_1800;\n    }\n    float2 param = in.fa_uv;\n    float2 _1629 = fa_retro_uv(param, gl_FragCoord, _196);\n    bool _1636 = _196.fa_stereo_px.x > 0.0;\n    bool _1644;\n    if (_1636)\n    {\n        _1644 = gl_FragCoord.x >= _196.fa_stereo_px.x;\n    }\n    else\n    {\n        _1644 = _1636;\n    }\n    float4 _1645;\n    if (_1644)\n    {\n        _1645 = _196.fa_camera_pos_r;\n    }\n    else\n    {\n        _1645 = _196.fa_camera_pos;\n    }\n    float3 _1658 = fast::normalize(_1645.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1800, in.fa_world_tangent, _1629, in.fa_vertex_color, _1658, short(gl_FrontFacing) };\n    Surface _1663 = fa_standard_surface(param_1, _196, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _1824 = _1663.normal;\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1800, in.fa_world_tangent, _1629, in.fa_vertex_color, _1658, short(gl_FrontFacing) };\n    Surface param_3 = _1663;\n    surface(param_2, param_3, mask, mask_smp);\n    _1824 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1673 = fa_alpha_clip(param_4, _676);\n    fa_lod_dither(gl_FragCoord, _196);\n    float3 _1679 = fast::normalize(_1824);\n    float3 _1694 = fast::normalize(float3(dot(in.fa_pre_r0, _1679), dot(in.fa_pre_r1, _1679), dot(in.fa_pre_r2, _1679)));\n    float _1706 = _1694.z;\n    float2 e = _1694.xy / float2((abs(_1694.x) + abs(_1694.y)) + abs(_1706));\n    if (_1706 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1749 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1756;\n    if (_1749)\n    {\n        _1756 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1756 = _1749;\n    }\n    if (_1756)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int _392 = int(_389.fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _402 = fa_morph_header(fa_anim_header, _389);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(fast::max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _115.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _151 = _115.fa_retro.x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / float2(_175)) * _171) + float2(0.5)) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _199;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _631)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + int(gl_VertexIndex)) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _679.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _715 = int(_389.fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _389);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, constant fa_vel_params& _824, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1118 = _843.world_pos;\n    float4 _853 = float4(_1118, 1.0);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = fa_view_proj_eye(_115, gl_InstanceIndex) * _853;\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6, _115);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _115);\n    fa_pre_depth = -(_115.fa_light_vp * _853).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0);\n        fa_vel_cur = float3((_824.fa_vel_vp * _853).xyw);\n        fa_vel_prev = float3((_824.fa_vel_prev_vp * float4((_1118 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _940).xyz) - (model * _940).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _824 [[buffer(2)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _115, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, _824, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _434)\n{\n    int _875 = int(_434.fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _885 = fa_morph_header(fa_anim_header, _434);\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _904)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + int(gl_VertexIndex)) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(fast::max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _446 = int(_434.fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = as_type<float>(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0))\n        {\n            float4 _579 = float4(total);\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _139)\n{\n    return _139.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _139)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex)\n{\n    bool _146 = _139.fa_stereo.x > 0.5;\n    bool _156;\n    if (_146)\n    {\n        _156 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139.fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139.fa_view_proj;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _139)\n{\n    bool _174 = _139.fa_retro.x > 0.0;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139.fa_retro.x * _139.fa_retro.y, _139.fa_retro.x) * 0.5;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / float2(_198)) * _194) + float2(0.5)) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _139)\n{\n    float2 _222;\n    if (_139.fa_retro.z > 0.5)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _664 = int(_434.fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = as_type<float>(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0))\n        {\n            float4 _796 = float4(total);\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1114)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + int(gl_VertexIndex)) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1162.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1198 = int(_434.fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _434);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _434, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1489) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1302, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now(_139);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _139);\n    float3 _1617 = _1321.world_pos;\n    float4 _1331 = float4(_1617, 1.0);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = fa_view_proj_eye(_139, gl_InstanceIndex) * _1331;\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6, _139);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _139);\n    fa_pre_depth = -(_139.fa_light_vp * _1331).z;\n    fa_pre_r0 = float3(_139.fa_light_vp[0].x, _139.fa_light_vp[1].x, _139.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139.fa_light_vp[0].y, _139.fa_light_vp[1].y, _139.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139.fa_light_vp[0].z, _139.fa_light_vp[1].z, _139.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0);\n        fa_vel_cur = float3((_1302.fa_vel_vp * _1331).xyw);\n        fa_vel_prev = float3((_1302.fa_vel_prev_vp * float4((_1617 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1418).xyz) - (model * _1418).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _139 [[buffer(0)]], constant fa_vel_params& _1302 [[buffer(2)]], constant fa_skin& _434 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _434);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1571;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _139, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1302, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _213;\n    if (info.x < 0.0)\n    {\n        _213 = (-1.0) - info.x;\n    }\n    else\n    {\n        _213 = info.x;\n    }\n    int _225 = int(_213);\n    int param = _225 + (level0 >> 1);\n    float4 _232 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _237;\n    if ((level0 & 1) == 0)\n    {\n        _237 = _232.xy;\n    }\n    else\n    {\n        _237 = _232.zw;\n    }\n    float2 _256 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _259 = fract(uv);\n    float2 _274 = fast::min(floor((_259 * _256) * float2(0.0078125)), ceil(_256 * float2(0.0078125)) - float2(1.0));\n    int _290 = (int(_237.x) + (int(_274.y) * int(_237.y))) + int(_274.x);\n    int param_1 = (_225 + 8) + (_290 >> 2);\n    float4 _299 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _302 = _290 & 3;\n    float _306;\n    if (_302 == 0)\n    {\n        _306 = _299.x;\n    }\n    else\n    {\n        float _314;\n        if (_302 == 1)\n        {\n            _314 = _299.y;\n        }\n        else\n        {\n            float _322;\n            if (_302 == 2)\n            {\n                _322 = _299.z;\n            }\n            else\n            {\n                _322 = _299.w;\n            }\n            _314 = _322;\n        }\n        _306 = _314;\n    }\n    float _336 = fast::max(_306 - 1.0, 0.0);\n    float _341 = floor(_336 * 0.000244140625);\n    float _346 = _336 - (_341 * 4096.0);\n    float _351 = floor(_346 * 0.015625);\n    float2 _367 = fast::max(floor(info.yz * exp2(-_341)), float2(1.0));\n    return float4((((float2(_346 - (_351 * 64.0), _351) * 136.0) + float2(4.0)) + fast::clamp((_259 * _367) - (fast::min(floor(_274 * exp2(float(level0) - _341)), ceil(_367 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _367 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _424 = dx * info.yz;\n    float2 _429 = dy * info.yz;\n    float _433 = dot(_424, _424);\n    float _437 = dot(_429, _429);\n    float _459 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _470 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_433, _437), fast::max(_433, _437) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _459);\n    float _473 = floor(_470);\n    weight = _470 - _473;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_473);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_473 + 1.0, _459));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _500 = dx * tap.zw;\n    float2 _505 = dy * tap.zw;\n    float _513 = fast::max(length(_500), length(_505)) * side;\n    float _517;\n    if (_513 > 4.0)\n    {\n        _517 = 4.0 / _513;\n    }\n    else\n    {\n        _517 = 1.0;\n    }\n    return float4(_500 * _517, _505 * _517);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _559 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _565 = fast::min(_559, float2(128.0) - _559);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_565.x, _565.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _646 = fa_linear_to_srgb(param);\n        c = _646;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _654 = fa_srgb_to_linear(param_1);\n            c = _654;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _108;\n    if (bool(i.front_facing))\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = fast::normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = fast::normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (bool(i.front_facing))\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _681, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _670 = dfdx(i.uv);\n    float2 _674 = dfdy(i.uv);\n    float4 base_t;\n    if (_681.fa_vt[0].z > 0.5)\n    {\n        float4 param = _681.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _670;\n        float2 param_3 = _674;\n        float param_4 = _681.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _670;\n        float2 param_9 = _674;\n        float4 param_10 = param_5;\n        float param_11 = _681.fa_vt[0].w;\n        float4 _724 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _670;\n        float2 param_13 = _674;\n        float4 param_14 = param_6;\n        float param_15 = _681.fa_vt[0].w;\n        float4 _735 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_724.xy, _724.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_735.xy, _735.zw)), float4(param_7));\n        if (_681.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _681.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_681.fa_env_horizon.w));\n    }\n    float param_19 = _681.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _794 = fa_tex_fix(param_21, param_22);\n    float4 _1923 = base_t;\n    _1923.x = _794.x;\n    _1923.y = _794.y;\n    _1923.z = _794.z;\n    base_t = _1923;\n    float4 _809 = (_1923 * _681.fa_base_color) * i.vertex_color;\n    float3 _1861 = i.world_normal;\n    float2 _1884 = float2(0.0);\n    if (_681.fa_maps.z > 0.5)\n    {\n        float2 _831 = dfdx(i.uv);\n        float2 _835 = dfdy(i.uv);\n        float4 normal_t;\n        if (_681.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _681.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _831;\n            float2 param_26 = _835;\n            float param_27 = _681.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _831;\n            float2 param_32 = _835;\n            float4 param_33 = param_28;\n            float param_34 = _681.fa_vt[1].w;\n            float4 _874 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _831;\n            float2 param_36 = _835;\n            float4 param_37 = param_29;\n            float param_38 = _681.fa_vt[1].w;\n            float4 _885 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_874.xy, _874.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_885.xy, _885.zw)), float4(param_30));\n            if (_681.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _681.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_681.fa_env_horizon.w));\n        }\n        float param_42 = _681.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _944 = fa_tex_fix(param_44, param_45);\n        float3 m = (_944 * 2.0) - float3(1.0);\n        bool _951 = _681.fa_layers_f.w > 0.5;\n        bool _958;\n        if (_951)\n        {\n            _958 = _681.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _958 = _951;\n        }\n        if (_958)\n        {\n            _1884 = m.xy;\n        }\n        else\n        {\n            float3 _967 = m;\n            float2 _969 = _967.xy * _681.fa_maps.x;\n            float3 _1932 = _967;\n            _1932.x = _969.x;\n            _1932.y = _969.y;\n            m = _1932;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1932;\n            _1861 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _983 = dfdx(i.uv);\n    float2 _987 = dfdy(i.uv);\n    float4 mrt;\n    if (_681.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _681.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _983;\n        float2 param_51 = _987;\n        float param_52 = _681.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _983;\n        float2 param_57 = _987;\n        float4 param_58 = param_53;\n        float param_59 = _681.fa_vt[2].w;\n        float4 _1026 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _983;\n        float2 param_61 = _987;\n        float4 param_62 = param_54;\n        float param_63 = _681.fa_vt[2].w;\n        float4 _1037 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1026.xy, _1026.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1037.xy, _1037.zw)), float4(param_55));\n        if (_681.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _681.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_681.fa_env_horizon.w));\n    }\n    float param_67 = _681.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1095 = fa_tex_fix(param_69, param_70);\n    float4 _1936 = mrt;\n    _1936.x = _1095.x;\n    _1936.y = _1095.y;\n    _1936.z = _1095.z;\n    mrt = _1936;\n    float2 _1121 = dfdx(i.uv);\n    float2 _1125 = dfdy(i.uv);\n    float4 occ_t;\n    if (_681.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _681.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1121;\n        float2 param_74 = _1125;\n        float param_75 = _681.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1121;\n        float2 param_80 = _1125;\n        float4 param_81 = param_76;\n        float param_82 = _681.fa_vt[3].w;\n        float4 _1164 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1121;\n        float2 param_84 = _1125;\n        float4 param_85 = param_77;\n        float param_86 = _681.fa_vt[3].w;\n        float4 _1175 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1164.xy, _1164.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1175.xy, _1175.zw)), float4(param_78));\n        if (_681.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _681.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_681.fa_env_horizon.w));\n    }\n    float param_90 = _681.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1235 = fa_tex_fix(param_92, param_93);\n    float2 _1247 = dfdx(i.uv);\n    float2 _1251 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_681.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _681.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1247;\n        float2 param_97 = _1251;\n        float param_98 = _681.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1247;\n        float2 param_103 = _1251;\n        float4 param_104 = param_99;\n        float param_105 = _681.fa_vt[4].w;\n        float4 _1290 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1247;\n        float2 param_107 = _1251;\n        float4 param_108 = param_100;\n        float param_109 = _681.fa_vt[4].w;\n        float4 _1301 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1290.xy, _1290.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1301.xy, _1301.zw)), float4(param_101));\n        if (_681.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _681.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_681.fa_env_horizon.w));\n    }\n    float param_113 = _681.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1365 = fa_tex_fix(param_115, param_116);\n    float _1866 = _681.fa_layers_a.x;\n    float _1867 = _681.fa_layers_a.y;\n    float _1870 = _681.fa_layers_a.z;\n    float _1869 = _681.fa_layers_b.w;\n    float _1872 = _681.fa_layers_c.x;\n    if (_681.fa_layers_c.z > 0.5)\n    {\n        if (mod(_681.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1866 *= _1235.y;\n            _1867 *= _1235.z;\n            _1869 *= occ_t.w;\n        }\n        if (_681.fa_layers_c.z > 1.5)\n        {\n            _1870 *= mrt.x;\n            _1872 *= mrt.w;\n        }\n    }\n    return Surface{ _809.xyz, _809.w, _1861, fast::clamp(_681.fa_pbr.x * _1095.z, 0.0, 1.0), fast::clamp(_681.fa_pbr.y * _1095.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_681.fa_maps.y * (_1235.x - 1.0)), _681.fa_emissive.xyz + (_681.fa_model_emissive.xyz * _1365), _1866, _1867, _681.fa_layers_b.xyz, _1869, _1870, _681.fa_layers_a.w, _1872, _681.fa_layers_c.y, _681.fa_layers_d.xyz, _681.fa_tr_a.x, _681.fa_tr_a.y, _681.fa_tr_b.xyz, _681.fa_tr_a.z, _681.fa_layers_e.x, _681.fa_layers_e.y, _681.fa_layers_e.z, _681.fa_layers_f.xyz, _681.fa_layers_e.w, _1884 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_hash3(thread float3& p)\n{\n    p = fract(p * 0.103100001811981201171875);\n    p += float3(dot(p, p.zyx + float3(31.31999969482421875)));\n    return fract((p.x + p.y) * p.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_threshold(thread float3& fa_hash_pos)\n{\n    float3 _1524 = dfdx(fa_hash_pos);\n    float3 _1527 = dfdy(fa_hash_pos);\n    float _1532 = log2(fast::max(fast::max(length(_1524), length(_1527)), 9.9999999747524270787835121154785e-07));\n    float _1535 = fract(_1532);\n    float3 _1544 = fa_hash_pos * exp2(-floor(_1532));\n    float3 param = floor(_1544 + float3(0.37000000476837158203125));\n    float _1550 = fa_shadow_hash3(param);\n    float3 param_1 = floor((_1544 * 0.5) + float3(0.37000000476837158203125));\n    float _1559 = fa_shadow_hash3(param_1);\n    float _1561 = mix(_1550, _1559, _1535);\n    float _1568 = fast::clamp(fast::min(_1535, 1.0 - _1535), 9.9999997473787516355514526367188e-05, 0.5);\n    if (_1561 < _1568)\n    {\n        return (_1561 * _1561) / ((2.0 * _1568) * (1.0 - _1568));\n    }\n    float _1586 = 1.0 - _1568;\n    if (_1561 < _1586)\n    {\n        return (_1561 - (0.5 * _1568)) / _1586;\n    }\n    float _1599 = 1.0 - _1561;\n    return 1.0 - ((_1599 * _1599) / ((2.0 * _1568) * _1586));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _681 [[buffer(1)]], constant fa_material& _1687 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], texture2d<float> fa_light_tex [[texture(6)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    float3 _1732 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1732 = -_1732;\n    }\n    bool _1648 = _681.fa_stereo_px.x > 0.0;\n    bool _1658;\n    if (_1648)\n    {\n        _1658 = gl_FragCoord.x >= _681.fa_stereo_px.x;\n    }\n    else\n    {\n        _1658 = _1648;\n    }\n    float4 _1659;\n    if (_1658)\n    {\n        _1659 = _681.fa_camera_pos_r;\n    }\n    else\n    {\n        _1659 = _681.fa_camera_pos;\n    }\n    float3 _1672 = fast::normalize(_1659.xyz - in.fa_world_pos);\n    SurfaceInput param = SurfaceInput{ in.fa_world_pos, _1732, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _1672, short(gl_FrontFacing) };\n    Surface _1677 = fa_standard_surface(param, fa_light_tex, fa_shadow_smp, _681, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float _1755 = _1677.alpha;\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1732, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _1672, short(gl_FrontFacing) };\n    Surface param_2 = _1677;\n    surface(param_1, param_2, mask, mask_smp);\n    _1755 = param_2.alpha;\n    float threshold = _1687.alphaCutoff;\n    float _1691 = fa_shadow_threshold(in.fa_hash_pos);\n    if (_681.fa_layers_c.w > 1.5)\n    {\n        threshold += ((((_1691 * 0.99800002574920654296875) + (-0.499000012874603271484375)) * 2.0) * fast::min(_1687.alphaCutoff, 1.0 - _1687.alphaCutoff));\n    }\n    if (_1755 < threshold)\n    {\n        discard_fragment();\n    }\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _257)\n{\n    int _261 = int(_257.fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    int _271 = fa_morph_header(fa_anim_header, _257);\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _290)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + int(gl_VertexIndex)) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(fast::max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _192)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _192 [[buffer(0)]], constant fa_skin& _257 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _192);\n    float3 _627 = _580.world_pos;\n    out.fa_world_pos = _627;\n    out.fa_world_normal = _580.world_normal;\n    out.fa_world_tangent = _580.world_tangent;\n    out.fa_uv = _580.uv;\n    out.fa_vertex_color = _580.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _192.fa_light_vp * float4(_627, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_192",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_294.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _308 = int(_294.fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = as_type<float>(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            float4 _441 = float4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _294)\n{\n    int _520 = int(_294.fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _530 = fa_morph_header(fa_anim_header, _294);\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _549)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + int(gl_VertexIndex)) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(fast::max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _207)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _207 [[buffer(0)]], constant fa_skin& _294 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _294);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _810;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _207);\n    float3 _896 = _849.world_pos;\n    out.fa_world_pos = _896;\n    out.fa_world_normal = _849.world_normal;\n    out.fa_world_tangent = _849.world_tangent;\n    out.fa_uv = _849.uv;\n    out.fa_vertex_color = _849.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _207.fa_light_vp * float4(_896, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_207",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_294",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
