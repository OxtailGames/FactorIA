{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_479, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5 * _484.x) + ((0.5 * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6524 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _785, thread float4& gl_FragCoord)\n{\n    float2 _8244;\n    if (_785.fa_retro_b.z > 0.5)\n    {\n        _8244 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8244 = uv;\n    }\n    return _8244;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1722 = _785.fa_cl_info.x < 0.0;\n    bool _1729;\n    if (!_1722)\n    {\n        _1729 = _785.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1729 = _1722;\n    }\n    bool _1737;\n    if (!_1729)\n    {\n        _1737 = _785.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1737 = _1729;\n    }\n    bool _1744;\n    if (!_1737)\n    {\n        _1744 = _785.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1744 = _1737;\n    }\n    bool _1751;\n    if (!_1744)\n    {\n        _1751 = _785.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1751 = _1744;\n    }\n    if (_1751)\n    {\n        return float4(0.0);\n    }\n    float4 _1761 = float4(world_pos, 1.0);\n    float _1767 = dot(_785.fa_cl_vpw, _1761);\n    if (!(_1767 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1789 = float2(dot(_785.fa_cl_vpx, _1761), dot(_785.fa_cl_vpy, _1761)) / float2(_1767);\n    int _1793 = int(_785.fa_cl_grid.x);\n    int _1797 = int(_785.fa_cl_grid.y);\n    int param = (int(_785.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_785.fa_cl_fwd.xyz, world_pos) + _785.fa_cl_fwd.w, _785.fa_cl_grid.w) / _785.fa_cl_grid.w) * _785.fa_cl_grid.z)), 0, int(_785.fa_cl_info.y) - 1) * _1797) + clamp(int(floor(((_1789.y * 0.5) + 0.5) * _785.fa_cl_grid.y)), 0, _1797 - 1)) * _1793)) + clamp(int(floor(((_1789.x * 0.5) + 0.5) * _785.fa_cl_grid.x)), 0, _1793 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1873 = fa_cluster_texel(param, _785, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1873.x), int(_1873.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7545 = dot(_785.fa_ct_fwd.xyz, world_pos) + _785.fa_ct_fwd.w;\n    float _7548 = fwidth(_7545);\n    bool _7551 = _785.fa_ct_b.y > 0.5;\n    bool _7558;\n    if (!_7551)\n    {\n        _7558 = _785.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7558 = _7551;\n    }\n    if (_7558)\n    {\n        fa_rt_slope = fast::min(1.5 * _7548, 0.100000001490116119384765625 * _7545);\n    }\n    fa_cl_ndir = int(_785.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7573 = fa_cluster_lookup(param, _785, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7573.x;\n    fa_cl_local = _7573.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7813;\n    if (info.x < 0.0)\n    {\n        _7813 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7813 = info.x;\n    }\n    int _7824 = int(_7813);\n    int param = _7824 + (level0 >> 1);\n    float4 _7831 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _7836;\n    if ((level0 & 1) == 0)\n    {\n        _7836 = _7831.xy;\n    }\n    else\n    {\n        _7836 = _7831.zw;\n    }\n    float2 _7855 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _7858 = fract(uv);\n    float2 _7872 = fast::min(floor((_7858 * _7855) * float2(0.0078125)), ceil(_7855 * float2(0.0078125)) - float2(1.0));\n    int _7888 = (int(_7836.x) + (int(_7872.y) * int(_7836.y))) + int(_7872.x);\n    int param_1 = (_7824 + 8) + (_7888 >> 2);\n    float4 _7896 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _7899 = _7888 & 3;\n    float _7903;\n    if (_7899 == 0)\n    {\n        _7903 = _7896.x;\n    }\n    else\n    {\n        float _7911;\n        if (_7899 == 1)\n        {\n            _7911 = _7896.y;\n        }\n        else\n        {\n            float _7919;\n            if (_7899 == 2)\n            {\n                _7919 = _7896.z;\n            }\n            else\n            {\n                _7919 = _7896.w;\n            }\n            _7911 = _7919;\n        }\n        _7903 = _7911;\n    }\n    float _7933 = fast::max(_7903 - 1.0, 0.0);\n    float _7938 = floor(_7933 * 0.000244140625);\n    float _7943 = _7933 - (_7938 * 4096.0);\n    float _7947 = floor(_7943 * 0.015625);\n    int _7957 = int(_7938);\n    float2 _7968 = float2(max((int2(info.yz + float2(0.5)) >> int2(_7957)), int2(1)));\n    return float4((((float2(_7943 - (_7947 * 64.0), _7947) * 136.0) + float2(4.0)) + fast::clamp((_7858 * _7968) - (fast::min(float2(int2(_7872 + float2(0.5)) >> int2(max((_7957 - level0), 0))), ceil(_7968 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _7968 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _8024 = dx * info.yz;\n    float2 _8029 = dy * info.yz;\n    float _8033 = dot(_8024, _8024);\n    float _8037 = dot(_8029, _8029);\n    float _8058 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8067 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_8033, _8037), fast::max(_8033, _8037) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _8058);\n    float _8070 = floor(_8067);\n    weight = _8067 - _8070;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8070);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_8070 + 1.0, _8058));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _8097 = dx * tap.zw;\n    float2 _8102 = dy * tap.zw;\n    float _8110 = fast::max(length(_8097), length(_8102)) * side;\n    float _8114;\n    if (_8110 > 4.0)\n    {\n        _8114 = 4.0 / _8110;\n    }\n    else\n    {\n        _8114 = 1.0;\n    }\n    return float4(_8097 * _8114, _8102 * _8114);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _8156 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _8162 = fast::min(_8156, float2(128.0) - _8156);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_8162.x, _8162.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8228 = fa_linear_to_srgb(param);\n        c = _8228;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8236 = fa_srgb_to_linear(param_1);\n            c = _8236;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _592;\n    if (bool(i.front_facing))\n    {\n        _592 = i.world_normal;\n    }\n    else\n    {\n        _592 = -i.world_normal;\n    }\n    float3 _616 = fast::normalize(i.world_tangent.xyz - (_592 * dot(_592, i.world_tangent.xyz)));\n    float3 _643 = fast::normalize(((_616 * m.x) + ((cross(_592, _616) * i.world_tangent.w) * m.y)) + (_592 * m.z));\n    float3 _646;\n    if (bool(i.front_facing))\n    {\n        _646 = _643;\n    }\n    else\n    {\n        _646 = -_643;\n    }\n    return _646;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _8373 = dfdx(i.uv);\n    float2 _8377 = dfdy(i.uv);\n    float4 base_t;\n    if (_785.fa_vt[0].z > 0.5)\n    {\n        float4 param = _785.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8373;\n        float2 param_3 = _8377;\n        float param_4 = _785.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _8373;\n        float2 param_9 = _8377;\n        float4 param_10 = param_5;\n        float param_11 = _785.fa_vt[0].w;\n        float4 _8417 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8373;\n        float2 param_13 = _8377;\n        float4 param_14 = param_6;\n        float param_15 = _785.fa_vt[0].w;\n        float4 _8428 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_8417.xy, _8417.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_8428.xy, _8428.zw)), float4(param_7));\n        if (_785.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _785.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_785.fa_env_horizon.w));\n    }\n    float param_19 = _785.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8487 = fa_tex_fix(param_21, param_22);\n    float4 _13945 = base_t;\n    _13945.x = _8487.x;\n    _13945.y = _8487.y;\n    _13945.z = _8487.z;\n    base_t = _13945;\n    float4 _8501 = (_13945 * _785.fa_base_color) * i.vertex_color;\n    float3 _13636 = i.world_normal;\n    float2 _13659 = float2(0.0);\n    if (_785.fa_maps.z > 0.5)\n    {\n        float2 _8521 = dfdx(i.uv);\n        float2 _8525 = dfdy(i.uv);\n        float4 normal_t;\n        if (_785.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _785.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8521;\n            float2 param_26 = _8525;\n            float param_27 = _785.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _8521;\n            float2 param_32 = _8525;\n            float4 param_33 = param_28;\n            float param_34 = _785.fa_vt[1].w;\n            float4 _8564 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8521;\n            float2 param_36 = _8525;\n            float4 param_37 = param_29;\n            float param_38 = _785.fa_vt[1].w;\n            float4 _8575 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_8564.xy, _8564.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_8575.xy, _8575.zw)), float4(param_30));\n            if (_785.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _785.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_785.fa_env_horizon.w));\n        }\n        float param_42 = _785.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8634 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8634 * 2.0) - float3(1.0);\n        bool _8641 = _785.fa_layers_f.w > 0.5;\n        bool _8648;\n        if (_8641)\n        {\n            _8648 = _785.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8648 = _8641;\n        }\n        if (_8648)\n        {\n            _13659 = m.xy;\n        }\n        else\n        {\n            float3 _8657 = m;\n            float2 _8659 = _8657.xy * _785.fa_maps.x;\n            float3 _13954 = _8657;\n            _13954.x = _8659.x;\n            _13954.y = _8659.y;\n            m = _13954;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _13954;\n            _13636 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8673 = dfdx(i.uv);\n    float2 _8677 = dfdy(i.uv);\n    float4 mrt;\n    if (_785.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _785.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8673;\n        float2 param_51 = _8677;\n        float param_52 = _785.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _8673;\n        float2 param_57 = _8677;\n        float4 param_58 = param_53;\n        float param_59 = _785.fa_vt[2].w;\n        float4 _8716 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8673;\n        float2 param_61 = _8677;\n        float4 param_62 = param_54;\n        float param_63 = _785.fa_vt[2].w;\n        float4 _8727 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_8716.xy, _8716.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_8727.xy, _8727.zw)), float4(param_55));\n        if (_785.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _785.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_785.fa_env_horizon.w));\n    }\n    float param_67 = _785.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8785 = fa_tex_fix(param_69, param_70);\n    float4 _13958 = mrt;\n    _13958.x = _8785.x;\n    _13958.y = _8785.y;\n    _13958.z = _8785.z;\n    mrt = _13958;\n    float2 _8809 = dfdx(i.uv);\n    float2 _8813 = dfdy(i.uv);\n    float4 occ_t;\n    if (_785.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _785.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8809;\n        float2 param_74 = _8813;\n        float param_75 = _785.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _8809;\n        float2 param_80 = _8813;\n        float4 param_81 = param_76;\n        float param_82 = _785.fa_vt[3].w;\n        float4 _8852 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8809;\n        float2 param_84 = _8813;\n        float4 param_85 = param_77;\n        float param_86 = _785.fa_vt[3].w;\n        float4 _8863 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_8852.xy, _8852.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_8863.xy, _8863.zw)), float4(param_78));\n        if (_785.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _785.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_785.fa_env_horizon.w));\n    }\n    float param_90 = _785.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8922 = fa_tex_fix(param_92, param_93);\n    float2 _8934 = dfdx(i.uv);\n    float2 _8938 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_785.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _785.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8934;\n        float2 param_97 = _8938;\n        float param_98 = _785.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _8934;\n        float2 param_103 = _8938;\n        float4 param_104 = param_99;\n        float param_105 = _785.fa_vt[4].w;\n        float4 _8977 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8934;\n        float2 param_107 = _8938;\n        float4 param_108 = param_100;\n        float param_109 = _785.fa_vt[4].w;\n        float4 _8988 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_8977.xy, _8977.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_8988.xy, _8988.zw)), float4(param_101));\n        if (_785.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _785.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_785.fa_env_horizon.w));\n    }\n    if (_785.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _785.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9058 = fa_tex_fix(param_115, param_116);\n    float _13641 = _785.fa_layers_a.x;\n    float _13642 = _785.fa_layers_a.y;\n    float _13645 = _785.fa_layers_a.z;\n    float _13644 = _785.fa_layers_b.w;\n    float _13647 = _785.fa_layers_c.x;\n    if (_785.fa_layers_c.z > 0.5)\n    {\n        if (mod(_785.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13641 *= _8922.y;\n            _13642 *= _8922.z;\n            _13644 *= occ_t.w;\n        }\n        if (_785.fa_layers_c.z > 1.5)\n        {\n            _13645 *= mrt.x;\n            _13647 *= mrt.w;\n        }\n    }\n    return Surface{ _8501.xyz, _8501.w, _13636, fast::clamp(_785.fa_pbr.x * _8785.z, 0.0, 1.0), fast::clamp(_785.fa_pbr.y * _8785.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_785.fa_maps.y * (_8922.x - 1.0)), _785.fa_emissive.xyz + (_785.fa_model_emissive.xyz * _9058), _13641, _13642, _785.fa_layers_b.xyz, _13644, _13645, _785.fa_layers_a.w, _13647, _785.fa_layers_c.y, _785.fa_layers_d.xyz, _785.fa_tr_a.x, _785.fa_tr_a.y, _785.fa_tr_b.xyz, _785.fa_tr_a.z, _785.fa_layers_e.x, _785.fa_layers_e.y, _785.fa_layers_e.z, _785.fa_layers_f.xyz, _785.fa_layers_e.w, _13659 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _11920 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _11925;\n    if ((level0 & 1) == 0)\n    {\n        _11925 = _11920.xy;\n    }\n    else\n    {\n        _11925 = _11920.zw;\n    }\n    float2 _11944 = float2(max((int2(g0.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _11958 = fast::min(floor((uv * _11944) * float2(0.0078125)), ceil(_11944 * float2(0.0078125)) - float2(1.0));\n    int _11974 = (int(_11925.x) + (int(_11958.y) * int(_11925.y))) + int(_11958.x);\n    int param_1 = (base_levels + 8) + (_11974 >> 2);\n    float4 _11982 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _11985 = _11974 & 3;\n    float _11989;\n    if (_11985 == 0)\n    {\n        _11989 = _11982.x;\n    }\n    else\n    {\n        float _11997;\n        if (_11985 == 1)\n        {\n            _11997 = _11982.y;\n        }\n        else\n        {\n            float _12005;\n            if (_11985 == 2)\n            {\n                _12005 = _11982.z;\n            }\n            else\n            {\n                _12005 = _11982.w;\n            }\n            _11997 = _12005;\n        }\n        _11989 = _11997;\n    }\n    float _12019 = fast::max(_11989 - 1.0, 0.0);\n    float _12023 = floor(_12019 * 0.000244140625);\n    float _12028 = _12019 - (_12023 * 4096.0);\n    float _12032 = floor(_12028 * 0.015625);\n    int _12042 = int(_12023);\n    float2 _12053 = float2(max((int2(g0.yz + float2(0.5)) >> int2(_12042)), int2(1)));\n    return float4(((float2(_12028 - (_12032 * 64.0), _12032) * 136.0) + float2(4.0)) + fast::clamp((uv * _12053) - (fast::min(float2(int2(_11958 + float2(0.5)) >> int2(max((_12042 - level0), 0))), ceil(_12053 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _12053);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _12103 = int(_785.fa_retro_b.w + 0.5);\n    int param = _12103 - 1;\n    float4 _12108 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = _12103;\n    float4 _12113 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _12103 + 1;\n    float4 _12118 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = _12103 + 2;\n    float4 _12123 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    int param_4 = _12103 + 3;\n    float4 _12128 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _12103 + 4;\n    float4 _12133 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    float4 _12139 = float4(world, 1.0);\n    float _12146 = dot(_12113, _12139);\n    float3 _12153 = dfdx(world);\n    float3 _12156 = dfdy(world);\n    float2 _12161 = _12128.xy;\n    float2 _12164 = (float3(dot(_12108, _12139), _12146, dot(_12118, _12139)).xz * _12161) + float2(0.5);\n    bool _12168 = any(_12164 < float2(0.0));\n    bool _12175;\n    if (!_12168)\n    {\n        _12175 = any(_12164 > float2(1.0));\n    }\n    else\n    {\n        _12175 = _12168;\n    }\n    if (_12175)\n    {\n        return;\n    }\n    float3 _12181 = _12108.xyz;\n    float3 _12185 = _12118.xyz;\n    float2 _12193 = _12123.yz;\n    float2 _12194 = (float2(dot(_12181, _12153), dot(_12185, _12153)) * _12161) * _12193;\n    float2 _12210 = (float2(dot(_12181, _12156), dot(_12185, _12156)) * _12161) * _12193;\n    float _12214 = dot(_12194, _12194);\n    float _12218 = dot(_12210, _12210);\n    float4 param_6 = _12123;\n    int param_7 = int(_12123.x + 0.5);\n    float2 param_8 = _12164;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_12214, _12218), fast::max(_12214, _12218) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _12128.z - 1.0));\n    float4 _12251 = fa_ground_page(param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp);\n    float2 _12256 = _12251.xy - float2(0.5);\n    float2 _12259 = floor(_12256);\n    int2 _12260 = int2(_12259);\n    float2 _12271 = _12256 - _12259;\n    float4 _12278 = fa_emissive_tex.read(uint2(_12260), 0);\n    float4 _12286 = fa_emissive_tex.read(uint2((_12260 + int2(1, 0))), 0);\n    float4 _12294 = fa_emissive_tex.read(uint2((_12260 + int2(0, 1))), 0);\n    float4 _12302 = fa_emissive_tex.read(uint2((_12260 + int2(1))), 0);\n    int2 _12309 = _12260 + int2(int(_12123.w + 0.5), 0);\n    float4 _12311 = fa_emissive_tex.read(uint2(_12309), 0);\n    float4 _12321 = fa_emissive_tex.read(uint2((_12309 + int2(1, 0))), 0);\n    float4 _12331 = fa_emissive_tex.read(uint2((_12309 + int2(0, 1))), 0);\n    float4 _12341 = fa_emissive_tex.read(uint2((_12309 + int2(1))), 0);\n    float _12352 = ((_12278.w * 65280.0) + (_12311.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12361 = ((_12286.w * 65280.0) + (_12321.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12370 = ((_12294.w * 65280.0) + (_12331.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12379 = ((_12302.w * 65280.0) + (_12341.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12386 = _12271.x;\n    float _12394 = _12271.y;\n    float _12397 = _12133.y;\n    float _12412 = 1.0 - smoothstep(0.0, _785.fa_leaf_b.w, (_12146 - (_12133.x + (mix(mix(_12352, _12361, _12386), mix(_12370, _12379, _12386), _12394) * _12397))) * _12133.z);\n    if (_12412 <= 0.0)\n    {\n        return;\n    }\n    float4 _12423 = float4(_12386);\n    float4 _12433 = float4(_12394);\n    float4 _12434 = mix(mix(_12278, _12286, _12423), mix(_12294, _12302, _12423), _12433);\n    float4 _12451 = mix(mix(_12311, _12321, _12423), mix(_12331, _12341, _12423), _12433);\n    float2 _12461 = float2(1.0) / fast::max(_12161 * _12251.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _12499 = (_12451.xy * 2.0) - float2(1.0);\n    float3 _12519 = (fast::normalize(float3(-((mix(_12361 - _12352, _12379 - _12370, _12394) * _12397) / _12461.x), 1.0, -((mix(_12370 - _12352, _12379 - _12361, _12386) * _12397) / _12461.y))) * sqrt(fast::max(1.0 - dot(_12499, _12499), 0.0))) + float3(_12499.x, 0.0, _12499.y);\n    float3 _12544;\n    if (_12128.w > 0.5)\n    {\n        float3 param_10 = _12434.xyz;\n        float param_11 = 1.0;\n        float3 _12551 = fa_tex_fix(param_10, param_11);\n        _12544 = _12551;\n    }\n    else\n    {\n        _12544 = _12434.xyz;\n    }\n    float3 _12557 = float3(_12412);\n    s.albedo = mix(s.albedo, _12544, _12557);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_12181 * _12519.x) + (_12113.xyz * _12519.y)) + (_12185 * _12519.z)), _12557));\n    s.roughness = mix(s.roughness, _12451.z, _12412);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1953 = rect.zw - rect.xy;\n    float2 _1957 = _1953 * atlas;\n    float2 _1961 = ddx * _1957;\n    float2 _1965 = ddy * _1957;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1953)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1961, _1961), dot(_1965, _1965)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1998 = _785.fa_counts.y < 0.5;\n    bool _2005;\n    if (!_1998)\n    {\n        _2005 = _785.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    if (_2005)\n    {\n        return;\n    }\n    float3 _2011 = dfdx(world_pos);\n    float3 _2014 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2018 = fa_cluster_texel(param, _785, fa_light_tex, fa_shadow_smp);\n    int _2022 = int(_2018.w);\n    if (_2022 < 1)\n    {\n        return;\n    }\n    int _2032 = int(_785.fa_counts.y + 0.5);\n    int param_1 = _2032;\n    float4 _2036 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2039 = _2036.yz;\n    int _2043 = int(_2036.w);\n    int param_2 = _2032 + 1;\n    float4 _2048 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2049 = _2048.x;\n    int _2055 = int(_785.fa_counts.w + 0.5) - 1;\n    int _2059 = int(_2018.z);\n    float3 _2324;\n    for (int k = 0; k < _2022; k++)\n    {\n        int _2072 = _2059 + k;\n        int param_3 = _2043 + (_2072 >> 2);\n        int _2089 = (_2032 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2072 & 3]) * 7);\n        int param_4 = _2089 + 6;\n        float4 _2094 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2094.w + 0.5) >> _2055) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2089;\n        float4 _2109 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2089 + 1;\n        float4 _2114 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2089 + 2;\n        float4 _2119 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2122 = _2109.xyz;\n        float _2127 = dot(_2122, world_pos) + _2109.w;\n        float3 _2129 = _2114.xyz;\n        float _2134 = dot(_2129, world_pos) + _2114.w;\n        float3 _2136 = _2119.xyz;\n        float _2141 = dot(_2136, world_pos) + _2119.w;\n        bool _2146 = abs(_2127) > 0.5;\n        bool _2154;\n        if (!_2146)\n        {\n            _2154 = abs(_2134) > 0.5;\n        }\n        else\n        {\n            _2154 = _2146;\n        }\n        bool _2162;\n        if (!_2154)\n        {\n            _2162 = abs(_2141) > 0.5;\n        }\n        else\n        {\n            _2162 = _2154;\n        }\n        if (_2162)\n        {\n            continue;\n        }\n        float _2177 = fast::clamp(dot(geo_normal, fast::normalize(_2136)) * _2094.z, 0.0, 1.0);\n        if (_2177 <= 0.0)\n        {\n            continue;\n        }\n        float _2197 = (fast::clamp((0.5 - abs(_2141)) * 10.0, 0.0, 1.0) * _2177) * _2094.x;\n        float2 _2205 = float2(_2127 + 0.5, 0.5 - _2134);\n        float2 _2215 = float2(dot(_2122, _2011), dot(_2129, _2011));\n        float2 _2225 = float2(dot(_2122, _2014), dot(_2129, _2014));\n        int param_8 = _2089 + 5;\n        float4 _2230 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2089 + 3;\n        float4 _2235 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2089 + 4;\n        float4 _2240 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2230.xyz;\n        bool _2250 = _2235.z > _2235.x;\n        if (_2250)\n        {\n            float4 param_11 = _2235;\n            float2 param_12 = _2205;\n            float2 param_13 = _2039;\n            float2 param_14 = _2215;\n            float2 param_15 = _2225;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2049 > 0.5) && (_2049 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2276 = fa_dc_to_linear(param_16);\n                float4 _13737 = tx;\n                _13737.x = _2276.x;\n                _13737.y = _2276.y;\n                _13737.z = _2276.z;\n                tx = _13737;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2197 * tex_a) * _2230.w, 0.0, 1.0)));\n        if (_2240.z > _2240.x)\n        {\n            float4 param_17 = _2240;\n            float2 param_18 = _2205;\n            float2 param_19 = _2039;\n            float2 param_20 = _2215;\n            float2 param_21 = _2225;\n            float4 _2320 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2049 > 1.5)\n            {\n                float3 param_22 = _2320.xyz;\n                float3 _2330 = fa_dc_to_srgb(param_22);\n                _2324 = _2330;\n            }\n            else\n            {\n                _2324 = _2320.xyz;\n            }\n            float3 _2339 = (_2324 * 2.0) - float3(1.0);\n            float2 _2344 = _2339.xy * _2094.y;\n            float3 _2366 = (fast::normalize(_2122) * _2344.x) + (fast::normalize(_2129) * _2344.y);\n            float3 _2369 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2369, fast::normalize((_2369 * fast::max(_2339.z, 0.0500000007450580596923828125)) + (_2366 - (_2369 * dot(_2369, _2366)))), float3(fast::clamp(_2197 * (_2250 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _9389 = ix < org.x;\n    bool _9398;\n    if (!_9389)\n    {\n        _9398 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9398 = _9389;\n    }\n    bool _9406;\n    if (!_9398)\n    {\n        _9406 = iz < org.y;\n    }\n    else\n    {\n        _9406 = _9398;\n    }\n    bool _9415;\n    if (!_9406)\n    {\n        _9415 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9415 = _9406;\n    }\n    if (_9415)\n    {\n        return 0.0;\n    }\n    int _9425 = ((ix & 31) * 32) + (iz & 31);\n    int _9430 = base + (_9425 >> 2);\n    float4 _9441 = fa_light_tex.read(uint2(int2(_9430 & 1023, _9430 >> 10)), 0);\n    int _9444 = _9425 & 3;\n    float _9448;\n    if (_9444 == 0)\n    {\n        _9448 = _9441.x;\n    }\n    else\n    {\n        float _9456;\n        if (_9444 == 1)\n        {\n            _9456 = _9441.y;\n        }\n        else\n        {\n            float _9464;\n            if (_9444 == 2)\n            {\n                _9464 = _9441.z;\n            }\n            else\n            {\n                _9464 = _9441.w;\n            }\n            _9456 = _9464;\n        }\n        _9448 = _9456;\n    }\n    return float(y < (_9448 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_785.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9494 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9499 = _9494.xz - float2(0.5);\n    float2 _9502 = floor(_9499);\n    float2 _9506 = _9499 - _9502;\n    int _9510 = int(_9502.x);\n    int _9514 = int(_9502.y);\n    int _9518 = int(_785.fa_weather3.x);\n    int2 _9526 = int2(int(_785.fa_weather3.y), int(_785.fa_weather3.z));\n    int param = _9510;\n    int param_1 = _9514;\n    float _9534 = _9494.y;\n    float param_2 = _9534;\n    int param_3 = _9518;\n    int2 param_4 = _9526;\n    int _9542 = _9510 + 1;\n    int param_5 = _9542;\n    int param_6 = _9514;\n    float param_7 = _9534;\n    int param_8 = _9518;\n    int2 param_9 = _9526;\n    int _9556 = _9514 + 1;\n    int param_10 = _9510;\n    int param_11 = _9556;\n    float param_12 = _9534;\n    int param_13 = _9518;\n    int2 param_14 = _9526;\n    int param_15 = _9542;\n    int param_16 = _9556;\n    float param_17 = _9534;\n    int param_18 = _9518;\n    int2 param_19 = _9526;\n    float _9586 = _9506.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9586), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9586), _9506.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _785)\n{\n    return _785.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _9176 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _9186 = _9176 + float3(dot(_9176, _9176.yzx + float3(33.3300018310546875)));\n    return fract((_9186.x + _9186.y) * _9186.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _9200 = floor(p);\n    float2 _9203 = fract(p);\n    float2 _9211 = (_9203 * _9203) * (float2(3.0) - (_9203 * 2.0));\n    float2 _9216 = mod(_9200, float2(period));\n    float2 _9223 = mod(_9200 + float2(1.0), float2(period));\n    float2 param = _9216;\n    float2 param_1 = float2(_9223.x, _9216.y);\n    float _9235 = _9211.x;\n    float2 param_2 = float2(_9216.x, _9223.y);\n    float2 param_3 = _9223;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9235), mix(fa_hash21(param_2), fa_hash21(param_3), _9235), _9211.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _785)\n{\n    float _9278 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9278 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _9286 = xz * 3.0;\n    float2 _9292 = mod(floor(_9286), float2(3840.0));\n    float2 param = _9292 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9310 = fract(_9286) - float2(0.5);\n    float2 param_1 = _9292 + float2(3.0);\n    float2 param_2 = _9292 + float2(29.0);\n    float2 _9328 = _9310 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _9292 + float2(17.0);\n    float _9340 = fract((_785.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9343 = length(_9328);\n    float _9348 = _9343 - (_9340 * 0.3499999940395355224609375);\n    return (_9328 / float2(fast::max(_9343, 9.9999997473787516355514526367188e-05))) * ((sin(_9348 * 70.0) * (((1.0 - _9340) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9348)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9310.x), abs(_9310.y))))) * _9278);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9602 = fast::clamp(_785.fa_weather.x, 0.0, 1.0);\n    float wet = _9602;\n    float _9606 = fast::clamp(_785.fa_weather.y, 0.0, 1.0);\n    float snow = _9606;\n    float _9610 = fast::clamp(_785.fa_weather.w, 0.0, 1.0);\n    float pud = _9610;\n    if (((_9602 <= 0.0) && (_9606 <= 0.0)) && (_9610 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9628 = 1.0 - fa_shelter(param, _785, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9630 = wet;\n    float _9631 = _9630 * _9628;\n    wet = _9631;\n    float _9633 = snow;\n    float _9634 = _9633 * _9628;\n    snow = _9634;\n    float _9636 = pud;\n    float _9637 = _9636 * _9628;\n    pud = _9637;\n    if (((_9631 <= 0.0) && (_9634 <= 0.0)) && (_9637 <= 0.0))\n    {\n        return;\n    }\n    float3 _9652 = s.normal;\n    float _9656 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9652).y);\n    float _9659 = s.metallic;\n    float _9661 = 1.0 - fast::clamp(_9659, 0.0, 1.0);\n    float _9665 = 1.0 - _9656;\n    float _9666 = wet * _9665;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9666) * _9661));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9666);\n    float _9689 = (0.300000011920928955078125 * _9666) * _9661;\n    if (_9689 > s.clearcoat)\n    {\n        s.clearcoat = _9689;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9702;\n    if (pud > 0.0)\n    {\n        _9702 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9702 = 0.0;\n    }\n    if (_9702 > 0.0)\n    {\n        float2 _9720 = fa_world_pos.xz + fa_weather_origin(_785);\n        float2 param_1 = _9720 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9720 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9754 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9702) * _9665;\n        if (_9754 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9754));\n            float _9769 = fast::clamp(_785.fa_weather2.x, 0.0, 1.0);\n            if (_9769 > 0.0)\n            {\n                float2 param_5 = _9720;\n                float param_6 = _9769;\n                float param_7 = fa_footprint;\n                float2 _9781 = fa_ripples(param_5, param_6, param_7, _785);\n                n += (float3(_9781.x, 0.0, _9781.y) * _9754);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9754));\n            s.metallic *= (1.0 - _9754);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9754);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9754);\n            s.clearcoat = fast::max(s.clearcoat, _9754);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_785.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9656 * 0.949999988079071044921875));\n    s.metallic *= _9665;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9656);\n    s.clearcoat *= _9665;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10485 = float(3 << rootLevel);\n    float span = _10485;\n    float3 _10491 = floor(rel / float3(_10485));\n    bool _10494 = any(_10491 < float3(0.0));\n    bool _10502;\n    if (!_10494)\n    {\n        _10502 = any(_10491 >= dims);\n    }\n    else\n    {\n        _10502 = _10494;\n    }\n    if (_10502)\n    {\n        return 0;\n    }\n    int _10522 = int((_10491.x + (dims.x * (_10491.y + (dims.y * _10491.z)))) + 0.5);\n    int param = base + (_10522 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_10522 & 3]);\n    float3 org = _10491 * span;\n    int _10540 = rootLevel + 2;\n    for (int k = 0; (k < _10540) && (code > 0); k++)\n    {\n        float _10553 = span;\n        float _10554 = _10553 * 0.5;\n        span = _10554;\n        float3 _10556 = org;\n        float3 _10561 = step(_10556 + float3(_10554), rel);\n        org = _10556 + (_10561 * _10554);\n        int _10579 = int(((_10561.x + (2.0 * _10561.y)) + (4.0 * _10561.z)) + 0.5);\n        int param_1 = (base + code) + (_10579 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_10579 & 3]);\n    }\n    int _10596;\n    if (code < 0)\n    {\n        _10596 = -code;\n    }\n    else\n    {\n        _10596 = 0;\n    }\n    return _10596;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5629 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5632 = _5629.x;\n    float _5634 = _5629.z;\n    float2 e = float2(_5632, _5634);\n    if (_5629.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5634)) * ((_5632 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5632)) * ((_5634 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _10611 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _10619 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _10627 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _10631 = fast::max(_10611.w, 9.9999997473787516355514526367188e-05);\n    float3 _10639 = (fa_world_pos - _10611.xyz) / float3(_10631);\n    int _10646 = region + int(_10627.x + 0.5);\n    int param_3 = _10646;\n    float3 param_4 = _10639;\n    float3 param_5 = _10619.xyz;\n    int param_6 = int(_10619.w + 0.5);\n    int _10660 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_10660 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _10674 = _10639 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _10678 = _10646 + _10660;\n    int param_7 = _10678;\n    float4 _10680 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _10684 = _10680.x < 0.0;\n    int _10687;\n    if (_10684)\n    {\n        _10687 = min(int(_10680.y + 0.5), 8);\n    }\n    else\n    {\n        _10687 = 1;\n    }\n    float _10701 = 0.3257350027561187744140625 * n.y;\n    float _10705 = 0.3257350027561187744140625 * n.z;\n    float _10709 = 0.3257350027561187744140625 * n.x;\n    float _10716 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10723 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10732 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10739 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10752 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10762 = 8 + int(_10627.w);\n    int _10774;\n    float _10930;\n    float _10943;\n    float _10957;\n    for (int i = 0; i < _10687; i++)\n    {\n        if (_10684)\n        {\n            int param_8 = (_10678 + 1) + (i / 4);\n            _10774 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _10774 = _10660;\n        }\n        float4 brick = _10680;\n        if (_10684)\n        {\n            int param_9 = _10646 + _10774;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _10807 = int(brick.x + 0.5);\n        int _10810 = _10807 & 15;\n        float _10814 = float(1 << _10810);\n        bool _10817 = !_10684;\n        bool _10823;\n        if (_10817)\n        {\n            _10823 = (_10807 & 16) != 0;\n        }\n        else\n        {\n            _10823 = _10817;\n        }\n        bool _10827 = (_10807 & 32) != 0;\n        float3 spot = _10639;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_10684)\n        {\n            float3 _10836 = spot;\n            float3 _10845 = fast::clamp(_10836, brick.yzw, brick.yzw + float3(3.0 * _10814));\n            float _10852 = 1.0 - (length(_10836 - _10845) / _10814);\n            within = _10852;\n            spot = _10845;\n            if (!(_10852 > 0.0))\n            {\n                continue;\n            }\n            float _10862 = 1.0 - within;\n            pull = within / fast::max(_10862 * _10862, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _10631 * _10814;\n            info.x = float(_10810);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _10889 = (spot - brick.yzw) / float3(_10814);\n        float3 _10892 = floor(_10889);\n        float3 _10893 = fast::clamp(_10892, float3(0.0), float3(2.0));\n        float3 _10898 = fast::clamp(_10889 - _10893, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _10762; k++)\n        {\n            float _10916 = float(k & 1);\n            float _10920 = float((k >> 1) & 1);\n            float _10924 = float((k >> 2) & 1);\n            if (_10916 > 0.5)\n            {\n                _10930 = _10898.x;\n            }\n            else\n            {\n                _10930 = 1.0 - _10898.x;\n            }\n            if (_10920 > 0.5)\n            {\n                _10943 = _10898.y;\n            }\n            else\n            {\n                _10943 = 1.0 - _10898.y;\n            }\n            if (_10924 > 0.5)\n            {\n                _10957 = _10898.z;\n            }\n            else\n            {\n                _10957 = 1.0 - _10898.z;\n            }\n            float w = (_10930 * _10943) * _10957;\n            float3 _10971 = _10893 + float3(_10916, _10920, _10924);\n            int _10984 = int(((_10971.x + (4.0 * _10971.y)) + (16.0 * _10971.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10646 + _10774) + 1) + (_10984 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _11004 = int(blocks[_10984 & 3]);\n            if (_11004 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_11004 < 0))\n            {\n                continue;\n            }\n            float2 _11031 = float2(float(_11004 % 102) * 10.0, 1024.0 + (float(_11004 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_10827)\n            {\n                float2 param_11 = _11031 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _11054 = ((_10674 - (brick.yzw + (_10971 * _10814))) * _10631) - moved;\n            float _11057 = length(_11054);\n            if (_11057 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _11066 = _11054 / float3(_11057);\n                float _11073 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_11066, n)) * 0.5);\n                w *= (_11073 * _11073);\n                if (!_10823)\n                {\n                    float3 param_12 = _11066;\n                    float2 param_13 = (_11031 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _11094 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _11101 = fast::min(_11057 / _10627.y, 1.0);\n                    float _11104 = _11094.x;\n                    if (_11101 > _11104)\n                    {\n                        float _11117 = fast::max(_11094.y - (_11104 * _11104), 0.0);\n                        float _11122 = _11101 - _11104;\n                        float _11131 = _11117 / fast::max(_11117 + (_11122 * _11122), 9.9999999600419720025001879548654e-13);\n                        w *= ((_11131 * _11131) * _11131);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _11031 + float2(0.5, 10.5);\n            float4 _11151 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _11031 + float2(1.5, 10.5);\n            float4 _11156 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _11031 + float2(2.5, 10.5);\n            float4 _11161 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _11031 + float2(3.5, 10.5);\n            float4 _11166 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _11031 + float2(4.5, 10.5);\n            float4 _11171 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _11031 + float2(5.5, 10.5);\n            float4 _11176 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _11031 + float2(6.5, 10.5);\n            here += ((((((((((_11151.xyz * 0.2820948064327239990234375) + (float3(_11151.w, _11156.xy) * _10701)) + (float3(_11156.zw, _11161.x) * _10705)) + (_11161.yzw * _10709)) + (_11166.xyz * _10716)) + (float3(_11166.w, _11171.xy) * _10723)) + (float3(_11171.zw, _11176.x) * _10732)) + (_11176.yzw * _10739)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _10752)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _11267 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_11267 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_11267 / total));\n        weights += _11267;\n        if (_10817 || (_11267 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10892, float3(1.0)), 2.0);\n        }\n        if (_10684 && (_11267 > strongest))\n        {\n            strongest = _11267;\n            spacing = _10631 * _10814;\n            info.x = float(_10810);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _10627.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _11341 = !moving;\n    bool _11348;\n    if (_11341)\n    {\n        _11348 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11348 = _11341;\n    }\n    if (_11348)\n    {\n        return;\n    }\n    float4 _11353 = slot;\n    float _11355 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11353;\n    spacing = _11355;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _11364 = left * layer.w;\n    bool _11367 = !(left > 0.001000000047497451305389404296875);\n    bool _11374;\n    if (!_11367)\n    {\n        _11374 = !(_11364 > 0.0);\n    }\n    else\n    {\n        _11374 = _11367;\n    }\n    if (_11374)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11364);\n    left -= _11364;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _11392 = int(_785.fa_pv.x + 0.5);\n    int _11397 = int(_785.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11397) && (i < 8); i++)\n    {\n        int param = _11392;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11439 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _11439;\n        if (!(_11439.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11397 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _785, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_785.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5609 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5609;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _785)\n{\n    return 1.0 + (3.0 * fast::clamp(_785.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _785, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6261 = (1.0 - _785.fa_rpa_tile.w) - _785.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6266 = _785.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6261 > 0.0005000000237487256526947021484375)\n    {\n        if (_6266)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _785.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _785, fa_env_smp, fa_probe_atlas) * _6261;\n            }\n        }\n        else\n        {\n            amb = _785.fa_ambient.xyz * _6261;\n        }\n    }\n    bool _6316 = _785.fa_rpa_tile.w > 0.0;\n    if (_6316)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _785.fa_rpa_tile.xy;\n            float param_4 = _785.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _785, fa_env_smp, fa_probe_atlas) * _785.fa_rpa_tile.w);\n        }\n    }\n    bool _6347 = _785.fa_rpb_tile.w > 0.0;\n    if (_6347)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _785.fa_rpb_tile.xy;\n            float param_7 = _785.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _785, fa_env_smp, fa_probe_atlas) * _785.fa_rpb_tile.w);\n        }\n    }\n    if ((_6266 || _6316) || _6347)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_785);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9870 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9875 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9880 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9885 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9888 = _9885.z < 0.5;\n    bool _9896;\n    if (!_9888)\n    {\n        _9896 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9896 = _9888;\n    }\n    if (_9896)\n    {\n        return float3(0.0);\n    }\n    float _9903 = fast::max(_9870.w, 9.9999997473787516355514526367188e-05);\n    float3 _9906 = _9875.xyz;\n    float3 _9910 = _9870.xyz;\n    float3 _9914 = (fa_world_pos - _9910) / float3(_9903);\n    float3 _9923 = fast::min(_9914 + float3(0.5), (_9906 - float3(0.5)) - _9914);\n    float _9932 = fast::min(_9923.x, fast::min(_9923.y, _9923.z));\n    if (!(_9932 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9947 = _9906 - float3(1.0);\n    float3 _9948 = fast::clamp(_9914, float3(0.0), _9947);\n    float3 _9956 = fast::min(floor(_9948), fast::max(_9906 - float3(2.0), float3(0.0)));\n    float3 _9960 = _9948 - _9956;\n    float3 _9971 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9903));\n    int _9976 = int(_9880.y + 0.5);\n    float _9981 = 0.3257350027561187744140625 * n.y;\n    float _9985 = 0.3257350027561187744140625 * n.z;\n    float _9989 = 0.3257350027561187744140625 * n.x;\n    float _9996 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10003 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10012 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10019 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10032 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _10039 = 8 + int(_9885.w);\n    float _10066;\n    float _10079;\n    float _10093;\n    for (int k = 0; k < _10039; k++)\n    {\n        float _10052 = float(k & 1);\n        float _10056 = float((k >> 1) & 1);\n        float _10060 = float((k >> 2) & 1);\n        if (_10052 > 0.5)\n        {\n            _10066 = _9960.x;\n        }\n        else\n        {\n            _10066 = 1.0 - _9960.x;\n        }\n        if (_10056 > 0.5)\n        {\n            _10079 = _9960.y;\n        }\n        else\n        {\n            _10079 = 1.0 - _9960.y;\n        }\n        if (_10060 > 0.5)\n        {\n            _10093 = _9960.z;\n        }\n        else\n        {\n            _10093 = 1.0 - _9960.z;\n        }\n        float _10103 = (_10066 * _10079) * _10093;\n        if (!(_10103 > 0.0))\n        {\n            continue;\n        }\n        float3 _10116 = fast::min(_9956 + float3(_10052, _10056, _10060), _9947);\n        int _10136 = int(((_9880.x + _10116.x) + (_9875.x * (_10116.y + (_9875.y * _10116.z)))) + 0.5);\n        float2 _10150 = float2(float(_10136 % _9976) * 10.0, 1024.0 + (float(_10136 / _9976) * 11.0));\n        float2 param_4 = _10150 + float2(9.5, 10.5);\n        float4 _10158 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _10161 = _10158.y < 0.5;\n        bool _10170;\n        if (!_10161)\n        {\n            _10170 = _10158.x > _9885.y;\n        }\n        else\n        {\n            _10170 = _10161;\n        }\n        if (_10170)\n        {\n            continue;\n        }\n        float3 _10182 = _9971 - (_9910 + (_10116 * _9903));\n        float _10185 = length(_10182);\n        float3 _10191 = _10182 / float3(fast::max(_10185, 9.9999997473787516355514526367188e-05));\n        float _10201 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_10191, n) + 1.0) * 0.5);\n        float w = _10103 * (_10201 * _10201);\n        float3 param_5 = _10191;\n        float2 param_6 = (_10150 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _10220 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _10227 = _10185 / fast::max(_9880.z, 9.9999997473787516355514526367188e-05);\n        float _10230 = _10220.x;\n        if (_10227 > _10230)\n        {\n            float _10243 = fast::max(_10220.y - (_10230 * _10230), 0.0);\n            float _10248 = _10227 - _10230;\n            float _10257 = _10243 / fast::max(_10243 + (_10248 * _10248), 9.9999999600419720025001879548654e-13);\n            w *= ((_10257 * _10257) * _10257);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _10150 + float2(0.5, 10.5);\n        float2 param_8 = _10150 + float2(1.5, 10.5);\n        float2 param_9 = _10150 + float2(2.5, 10.5);\n        float2 param_10 = _10150 + float2(3.5, 10.5);\n        float2 param_11 = _10150 + float2(4.5, 10.5);\n        float2 param_12 = _10150 + float2(5.5, 10.5);\n        float2 param_13 = _10150 + float2(6.5, 10.5);\n        float2 param_14 = _10150 + float2(7.5, 10.5);\n        float2 param_15 = _10150 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9981)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9985)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9989)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9996)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _10003)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _10012)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _10019)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _10032)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9932 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10382;\n    if (_785.fa_gi.z > 0.5)\n    {\n        _10382 = _9885.x;\n    }\n    else\n    {\n        _10382 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9880.w * _10382);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _10402 = _785.fa_stereo_px.x > 0.0;\n    bool _10410;\n    if (_10402)\n    {\n        _10410 = gl_FragCoord.x >= _785.fa_stereo_px.x;\n    }\n    else\n    {\n        _10410 = _10402;\n    }\n    float4 _10411;\n    if (_10410)\n    {\n        _10411 = _785.fa_camera_pos_r;\n    }\n    else\n    {\n        _10411 = _785.fa_camera_pos;\n    }\n    float3 _10423 = fast::normalize(_10411.xyz - fa_world_pos);\n    int _10428 = int(_785.fa_gi.x + 0.5);\n    int _10433 = int(_785.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10433) && (k < 8); k++)\n    {\n        int param = _10428 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10423;\n        float3 _10458 = fa_gi_grid(param, param_1, param_2, param_3, _785, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10463 = param_3 * left;\n        acc += (_10458 * _10463);\n        left -= _10463;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _11739 = 1.0 - fa_pv_cover;\n    float left = _11739;\n    if ((_785.fa_gi.y > 0.5) && (_11739 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _11754 = fa_gi_light(param, param_1, param_2, _785, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _11754;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _785, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_785.fa_gi_px.x > 0.5)\n    {\n        float4 _11795 = float4(fa_world_pos, 1.0);\n        float2 _11814 = float2(dot(_785.fa_ct_vpx, _11795), dot(_785.fa_ct_vpy, _11795)) / float2(fast::max(dot(_785.fa_ct_vpw, _11795), 9.9999997473787516355514526367188e-05));\n        float _11823;\n        if (_785.fa_ct_a.y > 0.5)\n        {\n            _11823 = (_11814.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11823 = 0.5 - (_11814.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_11814.x * 0.5) + 0.5, _11823) * _785.fa_ct_a.zw), int2(0), int2(_785.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_785.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _785.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _785, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_785.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _785, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6449 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6457 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6460 = int(_6449);\n    int _6463 = int(_6457);\n    float _6473 = _6457 - float(_6463);\n    int _6528 = (_6460 * 9) + _6463;\n    int _6548 = ((_6460 + 1) * 9) + _6463;\n    return mix(mix(_6524[_6528], _6524[_6528 + 1], _6473), mix(_6524[_6548], _6524[_6548 + 1], _6473), _6449 - float(_6460));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13460 = false;\n    float _13461 = 1.0;\n    float _13462 = 1.0;\n    float _13463 = 1.0;\n    float _13464 = 0.0;\n    float _13465 = 0.0;\n    float _13466 = 0.0;\n    float _13467 = 0.0;\n    float _13469 = 1.0;\n    bool _13470 = false;\n    float3 _13471 = float3(0.0);\n    float _13472 = 1.0;\n    float _13473 = 1.0;\n    float _13474 = 1.0;\n    float _13475 = 0.0;\n    float _13476 = 0.0;\n    float3 _13477 = float3(1.0, 0.0, 0.0);\n    float3 _13478 = float3(0.0, 0.0, 1.0);\n    float _13479 = 1.0;\n    float _13480 = 1.0;\n    bool _13481 = false;\n    float _13482 = 0.0;\n    float3 _13483 = float3(1.0, 0.0, 0.0);\n    float _13484 = 0.0;\n    float _13485 = 0.0;\n    float3 _13486 = float3(1.0);\n    float _13487 = 0.0;\n    float _6607 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6611 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6616 = (_6607 != 1.0) || (_6611 != 1.5);\n    bool _6624;\n    if (!_6616)\n    {\n        _6624 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6624 = _6616;\n    }\n    if (_6624)\n    {\n        float _6632 = (_6611 - 1.0) / (_6611 + 1.0);\n        f0 = mix(fast::min(float3(_6632 * _6632) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6607, s.albedo, float3(metallic));\n        _13461 = mix(_6607, 1.0, metallic);\n        _13460 = true;\n    }\n    float _6659 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6659 > 0.0)\n    {\n        float _6667 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13464 = _6659;\n        _13465 = _6667;\n        float _6674 = _6667 * _6667;\n        _13466 = _6674;\n        _13467 = _6674 * _6674;\n        float _6686 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13469 = _6686;\n        _13462 = 1.0 - (_6659 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6686, 0.0, 1.0), 5.0))));\n        _13460 = true;\n    }\n    float3 _6705 = fast::max(s.sheen_color, float3(0.0));\n    float _6714 = fast::max(_6705.x, fast::max(_6705.y, _6705.z));\n    if (_6714 > 0.0)\n    {\n        float _6722 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13470 = true;\n        _13471 = _6705;\n        _13472 = _6722;\n        _13473 = _6722 * _6722;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6722;\n        float _6739 = fa_sheen_albedo(param, param_1);\n        _13475 = _6739;\n        _13474 = 1.0 - fast::min(_6714 * _6739, 1.0);\n        _13460 = true;\n    }\n    _13463 = _13462 * _13474;\n    float _6758 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6758 != 0.0)\n    {\n        float3 _6773 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6773;\n        if (dot(_6773, _6773) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6789 = t;\n        float3 _6790 = fast::normalize(_6789);\n        t = _6790;\n        float3 _6815 = fast::normalize((_6790 * cos(s.anisotropy_rotation)) + ((cross(n, _6790) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13477 = _6815;\n        _13478 = cross(n, _6815);\n        float _6825 = roughness * roughness;\n        float _6831 = mix(_6825, 1.0, _6758 * _6758);\n        bool _6833 = _6758 > 0.0;\n        _13479 = _6833 ? _6831 : _6825;\n        _13480 = _6833 ? _6825 : _6831;\n        _13476 = _6758;\n        _13460 = true;\n    }\n    float _6850 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6850 > 0.0)\n    {\n        float3 _6865 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6865;\n        if (dot(_6865, _6865) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6880 = t_1;\n        float3 _6881 = fast::normalize(_6880);\n        t_1 = _6881;\n        float3 _6890 = cross(n, _6881) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13483 = fast::normalize((t_1 * s.hair_flow.x) + (_6890 * s.hair_flow.y));\n        }\n        else\n        {\n            _13483 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6890 * sin(s.anisotropy_rotation)));\n        }\n        _13481 = true;\n        _13482 = _6850;\n        _13484 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13485 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13486 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13487 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6850;\n        _13460 = true;\n    }\n    return FaLayers{ short(_13460), _13461, _13462, _13463, _13464, _13465, _13466, _13467, i.world_normal, _13469, short(_13470), _13471, _13472, _13473, _13474, _13475, _13476, _13477, _13478, _13479, _13480, short(_13481), _13482, _13483, _13484, _13485, _13486, _13487 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6413 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6416 = _6413.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6416 * _6416, exp2((-9.27999973297119140625) * ndv)) * _6416) + _6413.y)) + _6413.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5848 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5855 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5862 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5868 = dot(bx.xyz, d);\n    float _5872 = dot(by.xyz, d);\n    float _5876 = dot(bz.xyz, d);\n    float _5882;\n    if (_5868 > 9.9999999747524270787835121154785e-07)\n    {\n        _5882 = (1.0 - _5848) / _5868;\n    }\n    else\n    {\n        float _5896;\n        if (_5868 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5896 = ((-1.0) - _5848) / _5868;\n        }\n        else\n        {\n            _5896 = 1000000015047466219876688855040.0;\n        }\n        _5882 = _5896;\n    }\n    float tx = _5882;\n    float _5913;\n    if (_5872 > 9.9999999747524270787835121154785e-07)\n    {\n        _5913 = (1.0 - _5855) / _5872;\n    }\n    else\n    {\n        float _5926;\n        if (_5872 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5926 = ((-1.0) - _5855) / _5872;\n        }\n        else\n        {\n            _5926 = 1000000015047466219876688855040.0;\n        }\n        _5913 = _5926;\n    }\n    float ty = _5913;\n    float _5942;\n    if (_5876 > 9.9999999747524270787835121154785e-07)\n    {\n        _5942 = (1.0 - _5862) / _5876;\n    }\n    else\n    {\n        float _5955;\n        if (_5876 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5955 = ((-1.0) - _5862) / _5876;\n        }\n        else\n        {\n            _5955 = 1000000015047466219876688855040.0;\n        }\n        _5942 = _5955;\n    }\n    float _5967 = tx;\n    float _5970 = (_5967 > 0.0) ? _5967 : 1000000015047466219876688855040.0;\n    tx = _5970;\n    float _5971 = ty;\n    float _5974 = (_5971 > 0.0) ? _5971 : 1000000015047466219876688855040.0;\n    ty = _5974;\n    float _5984 = fast::min(_5970, fast::min(_5974, (_5942 > 0.0) ? _5942 : 1000000015047466219876688855040.0));\n    if (_5984 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6000 = (fa_world_pos + (d * _5984)) - posw.xyz;\n    float3 _6005;\n    if (dot(_6000, _6000) > 1.0000000133514319600180897396058e-10)\n    {\n        _6005 = fast::normalize(_6000);\n    }\n    else\n    {\n        _6005 = d;\n    }\n    return _6005;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5681;\n    if (lv == 0)\n    {\n        _5681 = 0.0;\n    }\n    else\n    {\n        _5681 = res + 2.0;\n    }\n    float _5691;\n    if (lv == 0)\n    {\n        _5691 = 0.0;\n    }\n    else\n    {\n        _5691 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5681, _5691)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5737;\n    if (res > 64.5)\n    {\n        _5737 = 5.0;\n    }\n    else\n    {\n        _5737 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5752 = fast::clamp(rough, 0.0, 1.0) * (_5737 - 1.0);\n    int _5759 = int(fast::min(floor(_5752), _5737 - 2.0));\n    float _5764 = _5752 - float(_5759);\n    float3 param = d;\n    float2 _5768 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5759;\n    float2 param_4 = _5768;\n    float3 _5778 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5764 < 0.00200000009499490261077880859375)\n    {\n        return _5778;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5759 + 1;\n    float2 param_8 = _5768;\n    return mix(_5778, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5764));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _785, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6031 = (1.0 - _785.fa_rpa_tile.w) - _785.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6035 = _6031 > 0.0005000000237487256526947021484375;\n    bool _6041;\n    if (_6035)\n    {\n        _6041 = _785.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6041 = _6035;\n    }\n    if (_6041)\n    {\n        float _6047 = rough * rough;\n        float _6076 = 0.60000002384185791015625 * _6047;\n        outc = mix(mix(_785.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_785.fa_env_horizon.xyz, _785.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6047)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6076, 0.0500000007450580596923828125 + _6076, d.y))), ((_785.fa_env_sky.xyz + _785.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6047 * 0.60000002384185791015625)) * _6031;\n    }\n    float4 _6140;\n    float4 _6161;\n    float4 _6175;\n    float4 _6189;\n    float4 _6203;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _785.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6031;\n        bool _6130;\n        if (_6035)\n        {\n            _6130 = _785.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6130 = _6035;\n        }\n        bool run = _6130;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6140 = _785.fa_rpa_tile;\n            }\n            else\n            {\n                _6140 = _785.fa_rpb_tile;\n            }\n            origin = _6140.xy;\n            res = _6140.z;\n            wgt = _6140.w;\n            run = _6140.w > 0.0;\n            if (t == 1)\n            {\n                _6161 = _785.fa_rpa_pos;\n            }\n            else\n            {\n                _6161 = _785.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6175 = _785.fa_rpa_bx;\n            }\n            else\n            {\n                _6175 = _785.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6189 = _785.fa_rpa_by;\n            }\n            else\n            {\n                _6189 = _785.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6203 = _785.fa_rpa_bz;\n            }\n            else\n            {\n                _6203 = _785.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6161;\n                float4 param_2 = _6175;\n                float4 param_3 = _6189;\n                float4 param_4 = _6203;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_785);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _785, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6969 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6969, _6969) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6969), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _6997;\n            if (L.aniso >= 0.0)\n            {\n                _6997 = L.b;\n            }\n            else\n            {\n                _6997 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_6997, v), _6997), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7028 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7028.x) + (float3(L.f90) * _7028.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7098 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7098.x) + _7098.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _785, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _785, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _7149 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _7153 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _7164 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7164;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7149;\n    float param_5 = _7153;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_7149));\n    FaLayers _7181 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7181;\n    float3 param_8 = _7164;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7153;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _785, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _785, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _785, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_785.fa_cl_info.x) + int(_785.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _785, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _785)\n{\n    return li * ((_785.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7475;\n    if (fa_lm.z > 0.5)\n    {\n        _7475 = 0.0;\n    }\n    else\n    {\n        _7475 = (1.0 - fast::clamp(_785.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7491 = _785.fa_gi_px.y > 0.5;\n    if ((_7475 >= 1.0) && (!_7491))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _785) + 3;\n    float4 _7506 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _7521;\n    if (_7491)\n    {\n        _7521 = (int(_7506.y + 0.5) & (int(_785.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7521 = _7491;\n    }\n    if (_7521)\n    {\n        return 0.0;\n    }\n    bool _7526 = _7475 < 1.0;\n    bool _7532;\n    if (_7526)\n    {\n        _7532 = _7506.w > 0.5;\n    }\n    else\n    {\n        _7532 = _7526;\n    }\n    return _7532 ? _7475 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _785) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _952 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _965 = (c - (ru * hx)) - p;\n        float3 _971 = ru * (2.0 * hx);\n        float _977 = fast::max(dot(_971, _971), 9.9999999392252902907785028219223e-09);\n        float _981 = dot(_965, _971);\n        float t = fast::clamp((-_981) / _977, 0.0, 1.0);\n        if (_952)\n        {\n            float _996 = dot(r, _971);\n            float _1002 = _977 - (_996 * _996);\n            if (abs(_1002) > (9.9999997473787516355514526367188e-06 * _977))\n            {\n                t = fast::clamp(((dot(r, _965) * _996) - _981) / _1002, 0.0, 1.0);\n            }\n        }\n        return (p + _965) + (_971 * t);\n    }\n    float3 q = p;\n    float _1034 = dot(r, axis);\n    bool _1042;\n    if (_952)\n    {\n        _1042 = abs(_1034) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1042 = _952;\n    }\n    if (_1042)\n    {\n        float _1052 = dot(c - p, axis) / _1034;\n        if (_1052 > 0.0)\n        {\n            q = p + (r * _1052);\n        }\n    }\n    float3 _1065 = q - c;\n    float2 xy = float2(dot(_1065, ru), dot(_1065, uu));\n    if (shape > 0.5)\n    {\n        float _1080 = length(xy);\n        if (_1080 > hx)\n        {\n            xy *= (hx / _1080);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _658 = abs(d);\n    float _660 = _658.x;\n    float _662 = _658.y;\n    bool _663 = _660 >= _662;\n    bool _671;\n    if (_663)\n    {\n        _671 = _660 >= _658.z;\n    }\n    else\n    {\n        _671 = _663;\n    }\n    int _672;\n    if (_671)\n    {\n        _672 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_662 >= _658.z)\n        {\n            _685 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0) ? 4 : 5;\n        }\n        _672 = _685;\n    }\n    return _672;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _871 = dot(d, right);\n    float _875 = dot(d, up);\n    float _886;\n    if (((_871 * _871) + (_875 * _875)) > 1.0000000133514319600180897396058e-10)\n    {\n        _886 = precise::atan2(_875, _871) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _886 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_886 - floor(_886)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1118 = fa_light_base(param, _785);\n    bool _1122 = _785.fa_ambient.w > 4.5;\n    int param_1 = _1118;\n    float4 _1126 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1118 + 1;\n    float4 _1131 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1134 = _1131.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1144 = _1122 && (_1134 > 2.5);\n    fa_light_is_area = _1144;\n    bool _1146 = _1134 < 0.5;\n    float3 l;\n    if (_1146)\n    {\n        l = fast::normalize(_1126.xyz);\n        if (_1122)\n        {\n            int param_3 = _1118 + 6;\n            float4 _1160 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1160.z > 0.5)\n            {\n                int param_4 = _1118 + 4;\n                float4 _1170 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1118 + 5;\n                float4 _1175 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1160.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1170.xyz) * _1170.w, (-dot(world_pos, _1175.xyz)) * _1175.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1205 = _1126.xyz;\n        float3 _1207 = _1205 - world_pos;\n        float3 to_light = _1207;\n        float _1210 = length(_1207);\n        float reach = _1210;\n        bool front = true;\n        if (_1144)\n        {\n            int param_8 = _1118 + 7;\n            reach = fast::max(_1210 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1118 + 4;\n            float4 _1234 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1118 + 5;\n            float4 _1239 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1118 + 6;\n            float4 _1244 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1245 = _1244.w;\n            int param_12 = _1118 + 2;\n            float3 _1252 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1254 = _1245 > 1.5;\n            bool _1262;\n            if (!_1254)\n            {\n                _1262 = dot(_1252, to_light) < 0.0;\n            }\n            else\n            {\n                _1262 = _1254;\n            }\n            front = _1262;\n            float3 r = float3(0.0);\n            bool _1268 = _785.fa_stereo_px.x > 0.0;\n            bool _1279;\n            if (_1268)\n            {\n                _1279 = gl_FragCoord.x >= _785.fa_stereo_px.x;\n            }\n            else\n            {\n                _1279 = _1268;\n            }\n            float4 _1280;\n            if (_1279)\n            {\n                _1280 = _785.fa_camera_pos_r;\n            }\n            else\n            {\n                _1280 = _785.fa_camera_pos;\n            }\n            float3 _1293 = _1280.xyz - world_pos;\n            bool _1297 = dot(n, n) > 0.5;\n            bool _1305;\n            if (_1297)\n            {\n                _1305 = dot(_1293, _1293) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1305 = _1297;\n            }\n            if (_1305)\n            {\n                r = reflect(-fast::normalize(_1293), fast::normalize(n));\n            }\n            float3 param_13 = _1205;\n            float3 param_14 = _1252;\n            float3 param_15 = _1234.xyz;\n            float3 param_16 = _1239.xyz;\n            float param_17 = _1234.w;\n            float param_18 = _1239.w;\n            float param_19 = _1245;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1341 = length(to_light);\n        dist = _1341;\n        l = to_light / float3(fast::max(_1341, 9.9999997473787516355514526367188e-05));\n        float _1355 = reach / fast::max(_1126.w, 0.001000000047497451305389404296875);\n        float _1361 = fast::clamp(1.0 - (_1355 * _1355), 0.0, 1.0);\n        float _1363;\n        if (front)\n        {\n            _1363 = _1361 * _1361;\n        }\n        else\n        {\n            _1363 = 0.0;\n        }\n        atten = _1363;\n        bool _1374 = _1134 < 2.5;\n        if ((_1134 > 1.5) && _1374)\n        {\n            int param_22 = _1118 + 2;\n            float4 _1382 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1392 = _1382.w;\n            int param_23 = _1118 + 3;\n            float4 _1397 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1398 = _1397.x;\n            float cos_inner = _1398;\n            if (_1398 > 1.5)\n            {\n                cos_inner = mix(_1392, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1392, cos_inner, dot(-l, fast::normalize(_1382.xyz)));\n        }\n        if (_1122 && (_1134 < 1.5))\n        {\n            int param_24 = _1118 + 6;\n            float4 _1422 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1422.z > 0.5)\n            {\n                float3 _1430 = -to_light;\n                int param_25 = _1118 + 4;\n                int param_26 = _1118 + 5;\n                float3 _1444 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1448 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1457 = float3(dot(_1430, _1444), dot(_1430, _1448), dot(_1430, cross(_1444, _1448)));\n                float3 param_27 = _1457;\n                int _1461 = fa_cube_face(param_27);\n                int param_28 = _1461;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1488 = float2(dot(_1457, cross(param_29, param_30)), dot(_1457, param_30)) / float2(fast::max(dot(_1457, param_29), 9.9999997473787516355514526367188e-05));\n                int _1492 = _1461 / 3;\n                float2 param_31 = _1422.xy + (float2(float(_1461 - (_1492 * 3)), float(_1492)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1488.x), 0.5 - (0.5 * _1488.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1118 + 7;\n            float4 _1522 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1522.z > 0.5)\n            {\n                int param_34 = _1118 + 2;\n                int param_35 = _1118 + 4;\n                int param_36 = _1118 + 5;\n                float2 param_37 = _1522.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1122 && _1374)\n            {\n                int param_42 = _1118 + 6;\n                float4 _1569 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1118 + 7;\n                float4 _1574 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1577 = _1569.z > 0.5;\n                bool _1584;\n                if (!_1577)\n                {\n                    _1584 = _1574.z > 0.5;\n                }\n                else\n                {\n                    _1584 = _1577;\n                }\n                if (_1584)\n                {\n                    int param_44 = _1118 + 2;\n                    float4 _1591 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1595 = fast::normalize(_1591.xyz);\n                    int param_45 = _1118 + 4;\n                    float4 _1600 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1118 + 5;\n                    float4 _1605 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1577)\n                    {\n                        float3 _1613 = -to_light;\n                        float _1620 = _1591.w;\n                        float _1636 = 0.5 / fast::max(dot(_1613, _1595) * (sqrt(fast::max(1.0 - (_1620 * _1620), 0.0)) / fast::max(_1620, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1569.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1613, _1600.xyz) * _1636), 0.5 - (dot(_1613, _1605.xyz) * _1636));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1574.z > 0.5)\n                    {\n                        float2 param_49 = _1574.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1595;\n                        float3 param_52 = _1600.xyz;\n                        float3 param_53 = _1605.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13448 = _1131.xyz * atten;\n    if (_1122)\n    {\n        _13448 *= fa_light_tint;\n    }\n    int _1704;\n    if (_1146)\n    {\n        _1704 = 0;\n    }\n    else\n    {\n        _1704 = ((_1134 > 1.5) && (_1134 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13448, atten, 1.0, dist, _1704 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2460)\n{\n    float _2448;\n    if (i == 0)\n    {\n        _2448 = _2460.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2466;\n        if (i == 1)\n        {\n            _2466 = _2460.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2474;\n            if (i == 2)\n            {\n                _2474 = _2460.fa_shadow_split.z;\n            }\n            else\n            {\n                _2474 = _2460.fa_shadow_split.w;\n            }\n            _2466 = _2474;\n        }\n        _2448 = _2466;\n    }\n    return _2448;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2460)\n{\n    int param = (int(_2460.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2460)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2917 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2460);\n    int _2920 = entry & 3;\n    float _2923;\n    if (_2920 == 0)\n    {\n        _2923 = _2917.x;\n    }\n    else\n    {\n        float _2931;\n        if (_2920 == 1)\n        {\n            _2931 = _2917.y;\n        }\n        else\n        {\n            float _2939;\n            if (_2920 == 2)\n            {\n                _2939 = _2917.z;\n            }\n            else\n            {\n                _2939 = _2917.w;\n            }\n            _2931 = _2939;\n        }\n        _2923 = _2931;\n    }\n    return _2923;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2460)\n{\n    float _2966 = 0.125 * exp2(float(level0));\n    float _2972 = exp2(float(got - level0));\n    float _2995 = _2966 * _2972;\n    return float4(_2460.fa_vsm_win[got].xy + (floor((page + floor(((_2460.fa_vsm_win[level0].xy - _2460.fa_vsm_win[got].xy) / float2(_2966)) + float2(0.5))) / float2(_2972)) * _2995), _2995, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2460)\n{\n    float _3014 = 0.125 * exp2(float(level0));\n    float2 _3023 = floor((at - _2460.fa_vsm_win[level0].xy) / float2(_3014));\n    float _3025 = _3023.x;\n    bool _3026 = _3025 < 0.0;\n    bool _3033;\n    if (!_3026)\n    {\n        _3033 = _3023.y < 0.0;\n    }\n    else\n    {\n        _3033 = _3026;\n    }\n    bool _3040;\n    if (!_3033)\n    {\n        _3040 = _3025 >= 64.0;\n    }\n    else\n    {\n        _3040 = _3033;\n    }\n    bool _3047;\n    if (!_3040)\n    {\n        _3047 = _3023.y >= 64.0;\n    }\n    else\n    {\n        _3047 = _3040;\n    }\n    if (_3047)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3063 = (int2(_2460.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3023)) & int2(63);\n    int param = level0;\n    int param_1 = (_3063.y * 64) + _3063.x;\n    float _3075 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2460);\n    if (_3075 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3087 = (int(_3075 + 0.5) >> 14) & 15;\n    if (_3087 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3087;\n        float2 param_4 = _3023;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2460).xyz, _3075);\n    }\n    return float4(_2460.fa_vsm_win[level0].xy + (_3023 * _3014), _3014, _3075);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2460)\n{\n    int _3124 = int(found.w + 0.5);\n    int _3132 = (_3124 & 16383) - 1;\n    int _3138 = int(_2460.fa_vsm_az.w + 0.5);\n    float _3142 = found.z * 0.0078125;\n    float _3147;\n    if (_2460.fa_shadow_bias.y > 0.0)\n    {\n        _3147 = _2460.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3147 = found.z * 0.01171875;\n    }\n    float _3160 = _3147 * b.z;\n    int _3186 = _3132 / _3138;\n    float2 _3197 = float2(float(_3132 - (_3186 * _3138)), float(_3186)) * 136.0;\n    uv = ((_3197 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3160)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2460.fa_vsm_atlas.xy;\n    rect = float4((_3197 + float2(0.5)) / _2460.fa_vsm_atlas.xy, (_3197 + float2(135.5)) / _2460.fa_vsm_atlas.xy);\n    float _3231 = fast::max(_2460.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3236;\n    if (_2460.fa_shadow_bias.x > 0.0)\n    {\n        _3236 = _2460.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3236 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3160)) - _2460.fa_vsm_ax.w) * _2460.fa_vsm_ay.w, 0.0, 1.0) - ((_3236 * (1.0 + (0.5 * b.w))) / _3231), _3142, _3231, ((_3142 * fast::min(b.w, 3.0)) * 0.5) / _3231);\n    fa_vsm_fresh = float(_3124 >> 18);\n    return (_3124 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2460)\n{\n    float _2764 = fast::max(_2460.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2769 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2775 = sqrt(1.0 - (_2769 * _2769));\n    float _2783 = fast::min(_2775 / fast::max(_2769, 0.20000000298023223876953125), 4.0);\n    float _2788;\n    if (_2460.fa_shadow_bias.y > 0.0)\n    {\n        _2788 = _2460.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2788 = 1.5 * _2460.fa_shadow_info[ci].x;\n    }\n    float4 _2813 = _2460.fa_shadow_mat[ci] * float4(world + (n * (_2788 * _2775)), 1.0);\n    rect = _2460.fa_shadow_rect[ci];\n    uv = _2813.xy;\n    z = float4(0.0);\n    float _2821 = _2813.x;\n    bool _2824 = _2821 < rect.x;\n    bool _2833;\n    if (!_2824)\n    {\n        _2833 = _2821 > rect.z;\n    }\n    else\n    {\n        _2833 = _2824;\n    }\n    bool _2842;\n    if (!_2833)\n    {\n        _2842 = _2813.y < rect.y;\n    }\n    else\n    {\n        _2842 = _2833;\n    }\n    bool _2851;\n    if (!_2842)\n    {\n        _2851 = _2813.y > rect.w;\n    }\n    else\n    {\n        _2851 = _2842;\n    }\n    bool _2858;\n    if (!_2851)\n    {\n        _2858 = _2813.z > 1.0;\n    }\n    else\n    {\n        _2858 = _2851;\n    }\n    if (_2858)\n    {\n        return false;\n    }\n    float _2867;\n    if (_2460.fa_shadow_bias.x > 0.0)\n    {\n        _2867 = _2460.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2867 = 1.5 * _2460.fa_shadow_info[ci].x;\n    }\n    z = float4(_2813.z - ((_2867 * (1.0 + (0.5 * _2783))) / _2764), _2460.fa_shadow_info[ci].x, _2764, ((_2460.fa_shadow_info[ci].x * fast::min(_2783, 3.0)) * 0.5) / _2764);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2507 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2511;\n    if (conv.x < 0.5)\n    {\n        _2511 = _2507;\n    }\n    else\n    {\n        _2511 = (conv.y * conv.z) / (conv.z - (_2507 * (conv.z - conv.y)));\n    }\n    return _2511;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _785, thread float4& gl_FragCoord)\n{\n    float _2409;\n    if (gl_FragCoord.x >= _785.fa_stereo_px.x)\n    {\n        _2409 = _785.fa_stereo_px.x;\n    }\n    else\n    {\n        _2409 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2409, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _785, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2557 = fa_shadow_noise(_785, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2563 = float2(cos(_2557), sin(_2557));\n    float2 dir = _2563;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2572;\n        if (k < 0.0)\n        {\n            _2572 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        float _2595 = fast::clamp((_2572 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2613 = sqrt((float(i) + 0.5) * 0.0625) * _2595;\n            float2 param_3 = uv + (dir * (_2460.fa_shadow_bias.zw * _2613));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2627 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2627 < (zr - (_2613 * plane)))\n            {\n                sum += _2627;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2655 = sum / cnt;\n        float _2665;\n        if (k < 0.0)\n        {\n            _2665 = (-k) / fast::max(_2655, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2665 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2655, 0.0) * unit) * _2665) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2563;\n    }\n    float lit = 0.0;\n    int _2699 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2699; i_1++)\n    {\n        float _2718 = sqrt((float(i_1) + 0.5) / float(_2699)) * radius;\n        float2 param_7 = uv + (dir * (_2460.fa_shadow_bias.zw * _2718));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2718 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2699);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_shadow_tex)\n{\n    if (_785.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4220 = int(_2460.fa_shadow_cfg.x + 0.5);\n    if (_4220 < 1)\n    {\n        return 1.0;\n    }\n    bool _4229 = _2460.fa_shadow_lcfg.y > 0.5;\n    float _4239 = dot(world - _2460.fa_shadow_eye.xyz, _2460.fa_shadow_fwd.xyz);\n    float _4242;\n    if (_4229)\n    {\n        _4242 = _2460.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4220 - 1;\n        _4242 = fa_shadow_split_at(param, _2460);\n    }\n    if (_4239 > _4242)\n    {\n        return 1.0;\n    }\n    int _4264 = int(_2460.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4229)\n    {\n        int _4281 = int(_2460.fa_vsm_sel.w + 0.5);\n        float _4296 = log2(fast::max(((_2460.fa_vsm_sel.x * _4239) + _2460.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2460.fa_vsm_sel.z;\n        int _4301 = clamp(int(floor(_4296)), 0, _4281);\n        own = _4301;\n        if (((_2460.fa_shadow_cfg.y > 0.0) && (_4296 > 0.0)) && (_4301 < _4281))\n        {\n            t = fast::clamp((fract(_4296) - (1.0 - _2460.fa_shadow_cfg.y)) / _2460.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4326 = (_4264 == 2) && (own < _4281);\n        wide = _4326;\n        int _4328;\n        if (_4326)\n        {\n            _4328 = min((own + 2), _4281);\n        }\n        else\n        {\n            _4328 = own;\n        }\n        m = _4328;\n        end = _4281 + 1;\n        tries = _4281 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4344 = _4220 > 1;\n        bool _4351;\n        if (_4344)\n        {\n            _4351 = _4239 > _2460.fa_shadow_split.x;\n        }\n        else\n        {\n            _4351 = _4344;\n        }\n        if (_4351)\n        {\n            m = 1;\n        }\n        bool _4355 = _4220 > 2;\n        bool _4362;\n        if (_4355)\n        {\n            _4362 = _4239 > _2460.fa_shadow_split.y;\n        }\n        else\n        {\n            _4362 = _4355;\n        }\n        if (_4362)\n        {\n            m = 2;\n        }\n        bool _4366 = _4220 > 3;\n        bool _4373;\n        if (_4366)\n        {\n            _4373 = _4239 > _2460.fa_shadow_split.z;\n        }\n        else\n        {\n            _4373 = _4366;\n        }\n        if (_4373)\n        {\n            m = 3;\n        }\n        int _4377 = min(_4220, 4);\n        end = _4377;\n        tries = _4377;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4229)\n    {\n        pa = float4(dot(world, _2460.fa_vsm_ax.xyz), dot(world, _2460.fa_vsm_ay.xyz), dot(n, _2460.fa_vsm_ax.xyz), dot(n, _2460.fa_vsm_ay.xyz));\n        float _4413 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4419 = sqrt(1.0 - (_4413 * _4413));\n        pb = float4(dot(world, _2460.fa_vsm_az.xyz), dot(n, _2460.fa_vsm_az.xyz), _4419, fast::min(_4419 / fast::max(_4413, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4512;\n    int _4583;\n    float _4611;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4229)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4466 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2460);\n            float _4468 = _4466.w;\n            bool _4469 = _4468 >= 0.0;\n            has = _4469;\n            none = (_4468 > (-1.5)) && (!_4469);\n            if (_4469)\n            {\n                float4 param_3 = _4466;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4489 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2460);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4489;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4505 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2460);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4505;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4512 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4512 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4264;\n            float param_25 = _2460.fa_shadow_cfg.w;\n            float param_26 = _4512;\n            float _4554 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _785, fa_shadow_smp, gl_FragCoord, _2460, fa_shadow_tex);\n            v = _4554;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4583 = end;\n            }\n            else\n            {\n                _4583 = m + 1;\n            }\n            m = _4583;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4229)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2460.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4611 = fa_shadow_split_at(param_27, _2460);\n                }\n                else\n                {\n                    _4611 = _2460.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4630 = _2460.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2460) - _4611, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4239 - (fa_shadow_split_at(param_29, _2460) - _4630)) / _4630, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4229)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4229)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4679 = fast::max(_2460.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2460.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4239 - (_2460.fa_shadow_split.x - _4679)) / _4679, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4700;\n        if ((found + 1) < _4220)\n        {\n            _4700 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4700 = 1.0;\n        }\n        s = mix(s, _4700, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _4890 = _785.fa_ct_b.y > 0.5;\n    bool _4896;\n    if (_4890)\n    {\n        _4896 = _785.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4896 = _4890;\n    }\n    if (_4896)\n    {\n        float _4910 = dot(_785.fa_ct_fwd.xyz, fa_world_pos) + _785.fa_ct_fwd.w;\n        float4 _4918 = float4(fa_world_pos, 1.0);\n        float _4924 = dot(_785.fa_ct_vpw, _4918);\n        if (_4924 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4943 = float2(dot(_785.fa_ct_vpx, _4918), dot(_785.fa_ct_vpy, _4918)) / float2(_4924);\n            float _4948 = (_4943.x * 0.5) + 0.5;\n            float _4952;\n            if (_785.fa_ct_a.y > 0.5)\n            {\n                _4952 = (_4943.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4952 = 0.5 - (_4943.y * 0.5);\n            }\n            bool _4968 = _4948 >= 0.0;\n            bool _4974;\n            if (_4968)\n            {\n                _4974 = _4948 < 1.0;\n            }\n            else\n            {\n                _4974 = _4968;\n            }\n            bool _4980;\n            if (_4974)\n            {\n                _4980 = _4952 >= 0.0;\n            }\n            else\n            {\n                _4980 = _4974;\n            }\n            bool _4986;\n            if (_4980)\n            {\n                _4986 = _4952 < 1.0;\n            }\n            else\n            {\n                _4986 = _4980;\n            }\n            if (_4986)\n            {\n                int2 _5002 = clamp(int2(float2(_4948, _4952) * _785.fa_ct_a.zw), int2(0), int2(_785.fa_ct_a.zw) - int2(1));\n                float4 _5010 = fa_screen_tex.read(uint2(_5002), 0);\n                bool _5013 = _5010.w > 0.5;\n                bool _5029;\n                if (_5013)\n                {\n                    _5029 = abs(_4910 - _5010.x) <= (((0.00200000009499490261077880859375 * _4910) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5029 = _5013;\n                }\n                if (_5029)\n                {\n                    rt_hit = true;\n                    rt_vis = _5010.y;\n                    if (_785.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5049 = fa_screen_tex.read(uint2((_5002 + int2(int(_785.fa_ct_a.z), 0))), 0);\n                        float _5050 = _5049.x;\n                        if (_5050 < 16777214.0)\n                        {\n                            float param = _5050;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5063 = _785.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5063)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5076 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _785, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2460, fa_shadow_tex);\n        sun = _5076;\n    }\n    if (rt_hit)\n    {\n        float _5081;\n        if (_5063)\n        {\n            _5081 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5081 = rt_vis;\n        }\n        return _5081;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5099 = clamp(p, int2(0), size - int2(1));\n    float4 _5106 = fa_screen_tex.read(uint2(_5099), 0);\n    bool _5109 = _5106.w > 0.5;\n    bool _5119;\n    if (_5109)\n    {\n        _5119 = abs(d - _5106.x) <= tol;\n    }\n    else\n    {\n        _5119 = _5109;\n    }\n    if (_5119)\n    {\n        best = fast::min(best, mod(floor(_5106.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5099;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2460)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3295 = int(face.y + 0.5);\n    int _3306 = 32 >> _3295;\n    int _3309 = 32 >> ((want < _3295) ? _3295 : want);\n    int n = _3309;\n    float2 _3321 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3333 = int2(fast::clamp(floor(_3321 * float(_3309)), float2(0.0), float2(float(_3309 - 1))));\n    int2 page = _3333;\n    int _3351 = (((((_3306 * _3306) - (_3309 * _3309)) * 4) / 3) + (_3333.y * _3309)) + _3333.x;\n    int param = int(face.x + 0.5) + (_3351 >> 2);\n    float4 _3361 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3364 = _3351 & 3;\n    float _3368;\n    if (_3364 == 0)\n    {\n        _3368 = _3361.x;\n    }\n    else\n    {\n        float _3376;\n        if (_3364 == 1)\n        {\n            _3376 = _3361.y;\n        }\n        else\n        {\n            float _3384;\n            if (_3364 == 2)\n            {\n                _3384 = _3361.z;\n            }\n            else\n            {\n                _3384 = _3361.w;\n            }\n            _3376 = _3384;\n        }\n        _3368 = _3376;\n    }\n    if (_3368 < 0.5)\n    {\n        return -1;\n    }\n    int _3403 = int(_3368 + 0.5);\n    int _3407 = (_3403 >> 14) & 15;\n    int _3409 = 32 >> _3407;\n    n = _3409;\n    float _3412 = float(_3409);\n    page = int2(fast::clamp(floor(_3321 * _3412), float2(0.0), float2(float(_3409 - 1))));\n    int _3424 = (_3403 & 16383) - 1;\n    int _3429 = int(_2460.fa_vsm_az.w + 0.5);\n    float _3440 = ((2.0 * face.z) * q.z) / (_3412 * 128.0);\n    float _3445;\n    if (biases.y > 0.0)\n    {\n        _3445 = biases.y;\n    }\n    else\n    {\n        _3445 = 1.5 * _3440;\n    }\n    float3 _3459 = q + (dq * _3445);\n    float _3467 = _3459.z;\n    int _3487 = _3424 / _3429;\n    float2 _3497 = float2(float(_3424 - (_3487 * _3429)), float(_3487)) * 136.0;\n    uv = ((_3497 + float2(4.0)) + fast::clamp(((((_3459.xy / float2((2.0 * face.z) * fast::max(_3467, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2460.fa_vsm_atlas.xy;\n    rect = float4((_3497 + float2(0.5)) / _2460.fa_vsm_atlas.xy, (_3497 + float2(135.5)) / _2460.fa_vsm_atlas.xy);\n    float _3527;\n    if (biases.x > 0.0)\n    {\n        _3527 = biases.x;\n    }\n    else\n    {\n        _3527 = 1.5 * _3440;\n    }\n    z = float4(_3467 - (_3527 * (1.0 + (0.5 * biases.z))), _3440, (_3440 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3403 >> 18);\n    return _3407;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_shadow_tex)\n{\n    bool _3561 = _785.fa_pbr.z < 0.5;\n    bool _3568;\n    if (!_3561)\n    {\n        _3568 = _2460.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3568 = _3561;\n    }\n    if (_3568)\n    {\n        return 1.0;\n    }\n    int param = (int(_2460.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3581 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3582 = _3581.x;\n    if (_3582 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3591 = int(_3582 + 0.5);\n    int param_1 = _3591;\n    float4 _3595 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3591 + 1;\n    float4 _3600 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3603 = _3595.y;\n    if (_3603 > 0.0)\n    {\n        float _3620 = 1.0 - smoothstep(0.75 * _3603, _3603, length(world - _2460.fa_shadow_eye.xyz));\n        fade = _3620;\n        if (_3620 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3628 = _3595.x;\n    bool _3629 = _3628 > 2.5;\n    int face = 0;\n    bool _3633 = _3628 > 3.5;\n    bool _3645;\n    if (!_3633)\n    {\n        bool _3638 = !_3629;\n        bool _3644;\n        if (_3638)\n        {\n            _3644 = _3628 > 1.5;\n        }\n        else\n        {\n            _3644 = _3638;\n        }\n        _3645 = _3644;\n    }\n    else\n    {\n        _3645 = _3633;\n    }\n    if (_3645)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3659 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3665 = sqrt(1.0 - (_3659 * _3659));\n    int _3670 = int(_3595.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3629)\n    {\n        int param_4 = _3591 + 2;\n        float4 _3689 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3591 + 3) + face;\n        float4 _3696 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3696.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3707 = world - lpos;\n        float3 axis;\n        if (_3633)\n        {\n            int param_6 = face;\n            float3 param_7 = _3707;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3665;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3591 + 4;\n            float3 _3737 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3591 + 5;\n            float3 _3743 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3591 + 6;\n            float3 _3749 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3707, _3737), dot(_3707, _3743), dot(_3707, _3749));\n            float3 _3769 = float3(dot(n, _3737), dot(n, _3743), dot(n, _3749));\n            axis = _3769;\n            dq = _3769 * _3665;\n        }\n        planes = _3689.xy;\n        bool _3779 = q.z < _3689.x;\n        bool _3788;\n        if (!_3779)\n        {\n            _3788 = q.z > planes.y;\n        }\n        else\n        {\n            _3788 = _3779;\n        }\n        bool _3801;\n        if (!_3788)\n        {\n            _3801 = abs(q.x) > (_3689.w * q.z);\n        }\n        else\n        {\n            _3801 = _3788;\n        }\n        bool _3814;\n        if (!_3801)\n        {\n            _3814 = abs(q.y) > (_3689.w * q.z);\n        }\n        else\n        {\n            _3814 = _3801;\n        }\n        if (_3814)\n        {\n            return 1.0;\n        }\n        float _3821 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3600.xy, fast::min(sqrt(1.0 - (_3821 * _3821)) / fast::max(abs(dot(n, _3707)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3696.xy, _3689.w, 0.0);\n        int _3894 = clamp(int(floor(log2(fast::max(fast::max((_2460.fa_vsm_sel.x * dot(world - _2460.fa_shadow_eye.xyz, _2460.fa_shadow_fwd.xyz)) + _2460.fa_vsm_sel.y, 0.0) / fast::max(_3689.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3600.z)), int(_3696.z + 0.5), 5);\n        own = _3894;\n        bool _3899 = (_3670 == 2) && (_3894 < 5);\n        wide = _3899;\n        tries = _3899 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3908 = (_3591 + 2) + (face * 6);\n        int param_15 = _3908;\n        int param_16 = _3908 + 1;\n        int param_17 = _3908 + 3;\n        float4 _3922 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3908 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3908 + 5;\n        float4 _3931 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3943 = _3931.x * fast::max(dot(_3922, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3960 = fast::clamp(dot(n, _3922.xyz), -1.0, 1.0);\n        float _3979 = fast::min(sqrt(1.0 - (_3960 * _3960)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3922, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3982 = _3600.y;\n        float _3984;\n        if (_3982 > 0.0)\n        {\n            _3984 = _3982;\n        }\n        else\n        {\n            _3984 = 1.5 * _3943;\n        }\n        float4 _4004 = float4(world + (n * (_3984 * _3665)), 1.0);\n        float _4008 = dot(_3922, _4004);\n        if (_4008 < _3931.y)\n        {\n            return 1.0;\n        }\n        float2 _4025 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4004), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4004)) / float2(_4008);\n        uv = _4025;\n        bool _4030 = _4025.x < rect.x;\n        bool _4039;\n        if (!_4030)\n        {\n            _4039 = uv.x > rect.z;\n        }\n        else\n        {\n            _4039 = _4030;\n        }\n        bool _4048;\n        if (!_4039)\n        {\n            _4048 = uv.y < rect.y;\n        }\n        else\n        {\n            _4048 = _4039;\n        }\n        bool _4057;\n        if (!_4048)\n        {\n            _4057 = uv.y > rect.w;\n        }\n        else\n        {\n            _4057 = _4048;\n        }\n        if (_4057)\n        {\n            return 1.0;\n        }\n        float _4063 = _3600.x;\n        float _4065;\n        if (_4063 > 0.0)\n        {\n            _4065 = _4063;\n        }\n        else\n        {\n            _4065 = 1.5 * _3943;\n        }\n        z = float4(_4008 - (_4065 * (1.0 + (0.5 * _3979))), _3943, (_3943 * fast::min(_3979, 3.0)) * 0.5, 0.0);\n        planes = _3931.yz;\n    }\n    float s = -1.0;\n    int _4105;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4137;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3629)\n        {\n            if (wide)\n            {\n                _4105 = min((own + 2), 5);\n            }\n            else\n            {\n                _4105 = own;\n            }\n            int param_20 = _4105;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4126 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2460);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4126;\n            if (_4126 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4137 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4137 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3670;\n        float param_37 = _3595.w;\n        float param_38 = _4137;\n        float _4180 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _785, fa_shadow_smp, gl_FragCoord, _2460, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4180 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4180;\n        if (_3629)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4200;\n    if (s < 0.0)\n    {\n        _4200 = 1.0;\n    }\n    else\n    {\n        _4200 = mix(1.0, s, fade);\n    }\n    return _4200;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5139 = _785.fa_ct_b.w > 0.5;\n    bool _5145;\n    if (_5139)\n    {\n        _5145 = _785.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5145 = _5139;\n    }\n    bool _5151;\n    if (_5145)\n    {\n        _5151 = _2460.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5151 = _5145;\n    }\n    if (_5151)\n    {\n        int param = (int(_2460.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5163 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5164 = _5163.z;\n        if (_5164 > 0.5)\n        {\n            traced = true;\n            float _5177 = dot(_785.fa_ct_fwd.xyz, world) + _785.fa_ct_fwd.w;\n            float _5183 = ((0.00200000009499490261077880859375 * _5177) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5189 = float4(world, 1.0);\n            float _5194 = dot(_785.fa_ct_vpw, _5189);\n            if (_5194 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5211 = float2(dot(_785.fa_ct_vpx, _5189), dot(_785.fa_ct_vpy, _5189)) / float2(_5194);\n                float _5216 = (_5211.x * 0.5) + 0.5;\n                float _5220;\n                if (_785.fa_ct_a.y > 0.5)\n                {\n                    _5220 = (_5211.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5220 = 0.5 - (_5211.y * 0.5);\n                }\n                bool _5236 = _5216 >= 0.0;\n                bool _5242;\n                if (_5236)\n                {\n                    _5242 = _5216 < 1.0;\n                }\n                else\n                {\n                    _5242 = _5236;\n                }\n                bool _5248;\n                if (_5242)\n                {\n                    _5248 = _5220 >= 0.0;\n                }\n                else\n                {\n                    _5248 = _5242;\n                }\n                bool _5254;\n                if (_5248)\n                {\n                    _5254 = _5220 < 1.0;\n                }\n                else\n                {\n                    _5254 = _5248;\n                }\n                if (_5254)\n                {\n                    int2 _5261 = int2(_785.fa_ct_a.zw);\n                    int2 _5272 = clamp(int2(float2(_5216, _5220) * _785.fa_ct_a.zw), int2(0), _5261 - int2(1));\n                    bool _5275 = _5164 < 1.5;\n                    float _5276;\n                    if (_5275)\n                    {\n                        _5276 = 1.0;\n                    }\n                    else\n                    {\n                        _5276 = (_5164 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5290 = fa_screen_tex.read(uint2(_5272), 0);\n                    bool _5293 = _5290.w > 0.5;\n                    bool _5303;\n                    if (_5293)\n                    {\n                        _5303 = abs(_5177 - _5290.x) <= _5183;\n                    }\n                    else\n                    {\n                        _5303 = _5293;\n                    }\n                    if (_5303)\n                    {\n                        best = mod(floor(_5290.z / _5276), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5272;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5272 + int2(-1);\n                        int2 param_2 = _5261;\n                        float param_3 = _5177;\n                        float param_4 = _5183;\n                        float param_5 = _5276;\n                        float param_6 = best;\n                        float _5328 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5328;\n                        int2 param_7 = _5272 + int2(0, -1);\n                        int2 param_8 = _5261;\n                        float param_9 = _5177;\n                        float param_10 = _5183;\n                        float param_11 = _5276;\n                        float param_12 = _5328;\n                        float _5343 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5343;\n                        int2 param_13 = _5272 + int2(1, -1);\n                        int2 param_14 = _5261;\n                        float param_15 = _5177;\n                        float param_16 = _5183;\n                        float param_17 = _5276;\n                        float param_18 = _5343;\n                        float _5358 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5358;\n                        int2 param_19 = _5272 + int2(-1, 0);\n                        int2 param_20 = _5261;\n                        float param_21 = _5177;\n                        float param_22 = _5183;\n                        float param_23 = _5276;\n                        float param_24 = _5358;\n                        float _5373 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5373;\n                        int2 param_25 = _5272 + int2(1, 0);\n                        int2 param_26 = _5261;\n                        float param_27 = _5177;\n                        float param_28 = _5183;\n                        float param_29 = _5276;\n                        float param_30 = _5373;\n                        float _5388 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5388;\n                        int2 param_31 = _5272 + int2(-1, 1);\n                        int2 param_32 = _5261;\n                        float param_33 = _5177;\n                        float param_34 = _5183;\n                        float param_35 = _5276;\n                        float param_36 = _5388;\n                        float _5403 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5403;\n                        int2 param_37 = _5272 + int2(0, 1);\n                        int2 param_38 = _5261;\n                        float param_39 = _5177;\n                        float param_40 = _5183;\n                        float param_41 = _5276;\n                        float param_42 = _5403;\n                        float _5418 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5418;\n                        int2 param_43 = _5272 + int2(1);\n                        int2 param_44 = _5261;\n                        float param_45 = _5177;\n                        float param_46 = _5183;\n                        float param_47 = _5276;\n                        float param_48 = _5418;\n                        float _5433 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5433;\n                    }\n                    if ((_785.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5452 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5261.x, 0))), 0);\n                        float _5456;\n                        if (_5275)\n                        {\n                            _5456 = _5452.y;\n                        }\n                        else\n                        {\n                            float _5464;\n                            if (_5164 < 2.5)\n                            {\n                                _5464 = _5452.z;\n                            }\n                            else\n                            {\n                                _5464 = _5452.w;\n                            }\n                            _5456 = _5464;\n                        }\n                        if (_5456 < 16777214.0)\n                        {\n                            float param_49 = _5456;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5483 = !traced;\n    bool _5490;\n    if (!_5483)\n    {\n        _5490 = _785.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5490 = _5483;\n    }\n    if (_5490)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5503 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _785, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2460, fa_shadow_tex);\n        m = _5503;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_screen_tex)\n{\n    bool _7202 = _785.fa_ct_a.x < 0.5;\n    bool _7209;\n    if (!_7202)\n    {\n        _7209 = _2460.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7209 = _7202;\n    }\n    if (_7209)\n    {\n        return 1.0;\n    }\n    int param = (int(_2460.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7222 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7223 = _7222.y;\n    float len = _7223;\n    if (_7223 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7233 = _785.fa_stereo_px.x > 0.0;\n    bool _7241;\n    if (_7233)\n    {\n        _7241 = gl_FragCoord.x >= _785.fa_stereo_px.x;\n    }\n    else\n    {\n        _7241 = _7233;\n    }\n    float4 _7242;\n    if (_7241)\n    {\n        _7242 = _785.fa_camera_pos_r;\n    }\n    else\n    {\n        _7242 = _785.fa_camera_pos;\n    }\n    float _7253 = length(world - _7242.xyz);\n    float _7262 = 1.0 - smoothstep(0.5 * _785.fa_ct_b.x, _785.fa_ct_b.x, _7253);\n    if (_7262 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7268 = len;\n    float _7271 = fast::min(_7268, 0.89999997615814208984375 * dist);\n    len = _7271;\n    float _7276 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7253);\n    float _7281 = _7276 + (0.5 * _7271);\n    float3 _7287 = world + (gn * _7276);\n    float _7289 = fa_shadow_noise(_785, gl_FragCoord);\n    float occ = 0.0;\n    float _7350;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7304 = (float(k) + _7289) * 0.083333335816860198974609375;\n        float3 _7312 = _7287 + (l * (_7304 * len));\n        float4 _7318 = float4(_7312, 1.0);\n        float _7323 = dot(_785.fa_ct_vpw, _7318);\n        if (_7323 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7341 = float2(dot(_785.fa_ct_vpx, _7318), dot(_785.fa_ct_vpy, _7318)) / float2(_7323);\n        float _7345 = _7341.x * 0.5;\n        float _7346 = _7345 + 0.5;\n        if (_785.fa_ct_a.y > 0.5)\n        {\n            _7350 = (_7341.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7350 = 0.5 - (_7341.y * 0.5);\n        }\n        bool _7366 = _7346 < 0.0;\n        bool _7373;\n        if (!_7366)\n        {\n            _7373 = _7346 >= 1.0;\n        }\n        else\n        {\n            _7373 = _7366;\n        }\n        bool _7380;\n        if (!_7373)\n        {\n            _7380 = _7350 < 0.0;\n        }\n        else\n        {\n            _7380 = _7373;\n        }\n        bool _7387;\n        if (!_7380)\n        {\n            _7387 = _7350 >= 1.0;\n        }\n        else\n        {\n            _7387 = _7380;\n        }\n        if (_7387)\n        {\n            break;\n        }\n        float4 _7411 = fa_screen_tex.read(uint2(clamp(int2(float2(_7346, _7350) * _785.fa_ct_a.zw), int2(0), int2(_785.fa_ct_a.zw) - int2(1))), 0);\n        if (_7411.w < 0.5)\n        {\n            continue;\n        }\n        float _7429 = (dot(_785.fa_ct_fwd.xyz, _7312) + _785.fa_ct_fwd.w) - _7411.x;\n        if ((_7429 > _7276) && (_7429 < _7281))\n        {\n            occ = fast::max(occ, (1.0 - (_7304 * _7304)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7346, 0.5 - _7345), fast::min(_7350, 1.0 - _7350))));\n        }\n    }\n    return 1.0 - (occ * _7262);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _785, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2460, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7599 = fa_baked_keep(param, fa_pv_cover, _785, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7599 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _785, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7625 = fa_light_sample_n(param_2, param_3, param_4, _785, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _13616 = _7625.color;\n    float _13617 = _7625.attenuation;\n    float _13618 = _7625.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _7629 = shadow_always || fa_light_is_area;\n    bool _7636;\n    if (!_7629)\n    {\n        _7636 = _2460.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _7636 = _7629;\n    }\n    bool _7645;\n    if (!_7636)\n    {\n        _7645 = dot(seen, _7625.direction) > 0.0;\n    }\n    else\n    {\n        _7645 = _7636;\n    }\n    bool _7654;\n    if (!_7645)\n    {\n        _7654 = dot(coat, _7625.direction) > 0.0;\n    }\n    else\n    {\n        _7654 = _7645;\n    }\n    bool _7661;\n    if (_7654)\n    {\n        _7661 = _7625.type == 0;\n    }\n    else\n    {\n        _7661 = _7654;\n    }\n    if (_7661 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7625.direction;\n        float _7672 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _785, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2460, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13618 = _7672;\n        _13616 = (_13616 * _7672) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7689;\n        if (_7654)\n        {\n            _7689 = _7625.type != 0;\n        }\n        else\n        {\n            _7689 = _7654;\n        }\n        bool _7695;\n        if (_7689)\n        {\n            _7695 = _13617 > 0.0;\n        }\n        else\n        {\n            _7695 = _7689;\n        }\n        if (_7695)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _785);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7625.direction;\n            float _7714 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _785, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2460, fa_shadow_tex, fa_screen_tex);\n            _13618 = _7714;\n            _13616 = (_13616 * _7714) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7733;\n    if (_7654)\n    {\n        _7733 = _785.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _7733 = _7654;\n    }\n    bool _7739;\n    if (_7733)\n    {\n        _7739 = _13617 > 0.0;\n    }\n    else\n    {\n        _7739 = _7733;\n    }\n    if (_7739)\n    {\n        float _7746;\n        if (_7625.type == 0)\n        {\n            _7746 = 1000000000.0;\n        }\n        else\n        {\n            _7746 = _7625._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7625.direction;\n        float param_18 = _7746;\n        float _7764 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _785, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2460, fa_screen_tex);\n        _13618 *= _7764;\n        _13616 *= _7764;\n    }\n    float _7777 = _13617;\n    float _7778 = _7777 * _7599;\n    _13617 = _7778;\n    float3 _7782 = _13616;\n    float3 _7783 = _7782 * _7599;\n    _13616 = _7783;\n    return LightSample{ _7625.direction, _7783, _7778, _13618, _7625._distance, _7625.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2460)\n{\n    if (_2460.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2460.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4744 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4747;\n            if (_4744 == 0)\n            {\n                _4747 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4755;\n                if (_4744 == 1)\n                {\n                    _4755 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4763;\n                    if (_4744 == 2)\n                    {\n                        _4763 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4771;\n                        if (_4744 == 3)\n                        {\n                            _4771 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4771 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4744 == 4));\n                        }\n                        _4763 = _4771;\n                    }\n                    _4755 = _4763;\n                }\n                _4747 = _4755;\n            }\n            paint = mix(_4747, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4803 = int(_2460.fa_shadow_cfg.x + 0.5);\n    float _4813 = dot(world - _2460.fa_shadow_eye.xyz, _2460.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4816 = _4803 > 0;\n    bool _4825;\n    if (_4816)\n    {\n        int param = _4803 - 1;\n        _4825 = _4813 <= fa_shadow_split_at(param, _2460);\n    }\n    else\n    {\n        _4825 = _4816;\n    }\n    if (_4825)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4829 = _4803 > 1;\n        bool _4836;\n        if (_4829)\n        {\n            _4836 = _4813 > _2460.fa_shadow_split.x;\n        }\n        else\n        {\n            _4836 = _4829;\n        }\n        if (_4836)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4840 = _4803 > 2;\n        bool _4847;\n        if (_4840)\n        {\n            _4847 = _4813 > _2460.fa_shadow_split.y;\n        }\n        else\n        {\n            _4847 = _4840;\n        }\n        if (_4847)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4851 = _4803 > 3;\n        bool _4858;\n        if (_4851)\n        {\n            _4858 = _4813 > _2460.fa_shadow_split.z;\n        }\n        else\n        {\n            _4858 = _4851;\n        }\n        if (_4858)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _785)\n{\n    if (_785.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _11688 = int(fa_pv_info.x + 0.5);\n    float3 _11692;\n    if (_11688 == 0)\n    {\n        _11692 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _11699;\n        if (_11688 == 1)\n        {\n            _11699 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _11699 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_11688 == 2));\n        }\n        _11692 = _11699;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _11692 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8260 = int2(frag) & int2(3);\n    int _8263 = _8260.x;\n    int _8266 = _8260.y;\n    int _8267 = _8266 & 1;\n    int _8280 = _8266 >> 1;\n    return (float((4 * ((2 * ((_8263 & 1) ^ _8267)) + _8267)) + ((2 * ((_8263 >> 1) ^ _8280)) + _8280)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _785, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8303 = _785.fa_retro.z > 0.5;\n    if (_8303)\n    {\n        float3 param = c;\n        float3 _8308 = fa_linear_to_srgb(param);\n        c = _8308;\n    }\n    float _8313 = exp2(_785.fa_retro.x) - 1.0;\n    float _8318;\n    if (_785.fa_retro.y > 0.5)\n    {\n        float _8328;\n        if (gl_FragCoord.x >= _785.fa_stereo_px.x)\n        {\n            _8328 = _785.fa_stereo_px.x;\n        }\n        else\n        {\n            _8328 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8328, 0.0);\n        _8318 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8318 = 0.5;\n    }\n    c = floor((c * _8313) + float3(_8318)) / float3(_8313);\n    if (_8303)\n    {\n        float3 param_2 = c;\n        float3 _8358 = fa_srgb_to_linear(param_2);\n        c = _8358;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _785 [[buffer(1)]], constant fa_shadows& _2460 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13124 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13124 = -_13124;\n    }\n    float2 param = in.fa_uv;\n    float2 _12604 = fa_retro_uv(param, _785, gl_FragCoord);\n    bool _12611 = _785.fa_stereo_px.x > 0.0;\n    bool _12619;\n    if (_12611)\n    {\n        _12619 = gl_FragCoord.x >= _785.fa_stereo_px.x;\n    }\n    else\n    {\n        _12619 = _12611;\n    }\n    float4 _12620;\n    if (_12619)\n    {\n        _12620 = _785.fa_camera_pos_r;\n    }\n    else\n    {\n        _12620 = _785.fa_camera_pos;\n    }\n    float3 _12632 = fast::normalize(_12620.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _785, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13124, in.fa_world_tangent, _12604, in.fa_vertex_color, _12632, short(gl_FrontFacing) };\n    Surface _12640 = fa_standard_surface(param_2, _785, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13163 = _12640.albedo;\n    float _13164 = _12640.alpha;\n    float3 _13165 = _12640.normal;\n    float _13166 = _12640.metallic;\n    float _13167 = _12640.roughness;\n    float _13168 = _12640.occlusion;\n    float3 _13169 = _12640.emission;\n    float _13170 = _12640.clearcoat;\n    float _13171 = _12640.clearcoat_roughness;\n    float3 _13172 = _12640.sheen_color;\n    float _13173 = _12640.sheen_roughness;\n    float _13174 = _12640.anisotropy;\n    float _13175 = _12640.anisotropy_rotation;\n    float _13176 = _12640.specular;\n    float _13177 = _12640.ior;\n    float3 _13178 = _12640.specular_color;\n    float _13179 = _12640.transmission;\n    float _13180 = _12640.thickness;\n    float3 _13181 = _12640.attenuation_color;\n    float _13182 = _12640.attenuation_distance;\n    float _13183 = _12640.hair;\n    float _13184 = _12640.hair_shift;\n    float _13185 = _12640.hair_secondary_shift;\n    float3 _13186 = _12640.hair_secondary_color;\n    float _13187 = _12640.hair_wrap;\n    float2 _13188 = _12640.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13124, in.fa_world_tangent, _12604, in.fa_vertex_color, _12632, short(gl_FrontFacing) };\n    Surface param_4 = _12640;\n    surface(param_3, param_4);\n    _13163 = param_4.albedo;\n    _13164 = param_4.alpha;\n    _13165 = param_4.normal;\n    _13166 = param_4.metallic;\n    _13167 = param_4.roughness;\n    _13168 = param_4.occlusion;\n    _13169 = param_4.emission;\n    _13170 = param_4.clearcoat;\n    _13171 = param_4.clearcoat_roughness;\n    _13172 = param_4.sheen_color;\n    _13173 = param_4.sheen_roughness;\n    _13174 = param_4.anisotropy;\n    _13175 = param_4.anisotropy_rotation;\n    _13176 = param_4.specular;\n    _13177 = param_4.ior;\n    _13178 = param_4.specular_color;\n    _13179 = param_4.transmission;\n    _13180 = param_4.thickness;\n    _13181 = param_4.attenuation_color;\n    _13182 = param_4.attenuation_distance;\n    _13183 = param_4.hair;\n    _13184 = param_4.hair_shift;\n    _13185 = param_4.hair_secondary_shift;\n    _13186 = param_4.hair_secondary_color;\n    _13187 = param_4.hair_wrap;\n    _13188 = param_4.hair_flow;\n    if (_785.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n        fa_ground_blend(param_5, param_6, _785, fa_light_tex, fa_shadow_smp, fa_smp, fa_emissive_tex);\n        _13163 = param_6.albedo;\n        _13164 = param_6.alpha;\n        _13165 = param_6.normal;\n        _13166 = param_6.metallic;\n        _13167 = param_6.roughness;\n        _13168 = param_6.occlusion;\n        _13169 = param_6.emission;\n        _13170 = param_6.clearcoat;\n        _13171 = param_6.clearcoat_roughness;\n        _13172 = param_6.sheen_color;\n        _13173 = param_6.sheen_roughness;\n        _13174 = param_6.anisotropy;\n        _13175 = param_6.anisotropy_rotation;\n        _13176 = param_6.specular;\n        _13177 = param_6.ior;\n        _13178 = param_6.specular_color;\n        _13179 = param_6.transmission;\n        _13180 = param_6.thickness;\n        _13181 = param_6.attenuation_color;\n        _13182 = param_6.attenuation_distance;\n        _13183 = param_6.hair;\n        _13184 = param_6.hair_shift;\n        _13185 = param_6.hair_secondary_shift;\n        _13186 = param_6.hair_secondary_color;\n        _13187 = param_6.hair_wrap;\n        _13188 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _13124;\n    float3 param_9 = _13163;\n    float3 param_10 = _13165;\n    fa_apply_decals(param_7, param_8, param_9, param_10, _785, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13163 = param_9;\n    _13165 = param_10;\n    if (_785.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n        float3 param_12 = _13124;\n        fa_apply_weather(param_11, param_12, fa_footprint, _785, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13163 = param_11.albedo;\n        _13164 = param_11.alpha;\n        _13165 = param_11.normal;\n        _13166 = param_11.metallic;\n        _13167 = param_11.roughness;\n        _13168 = param_11.occlusion;\n        _13169 = param_11.emission;\n        _13170 = param_11.clearcoat;\n        _13171 = param_11.clearcoat_roughness;\n        _13172 = param_11.sheen_color;\n        _13173 = param_11.sheen_roughness;\n        _13174 = param_11.anisotropy;\n        _13175 = param_11.anisotropy_rotation;\n        _13176 = param_11.specular;\n        _13177 = param_11.ior;\n        _13178 = param_11.specular_color;\n        _13179 = param_11.transmission;\n        _13180 = param_11.thickness;\n        _13181 = param_11.attenuation_color;\n        _13182 = param_11.attenuation_distance;\n        _13183 = param_11.hair;\n        _13184 = param_11.hair_shift;\n        _13185 = param_11.hair_secondary_shift;\n        _13186 = param_11.hair_secondary_color;\n        _13187 = param_11.hair_wrap;\n        _13188 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_785.fa_emissive.w > 0.5)\n    {\n        result = _13163;\n    }\n    else\n    {\n        float3 _12703 = _13165;\n        float3 _12704 = fast::normalize(_12703);\n        bool _12710 = _785.fa_pv.y > 0.5;\n        bool _12716;\n        if (_12710)\n        {\n            _12716 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12716 = _12710;\n        }\n        if (_12716)\n        {\n            float3 param_13 = _12704;\n            float3 param_14 = _12632;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, _785, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        _13165 = _12704;\n        float3 param_15 = _12704;\n        SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _13124, in.fa_world_tangent, _12604, in.fa_vertex_color, _12632, short(gl_FrontFacing) };\n        Surface param_17 = Surface{ _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n        float3 param_18 = fa_indirect_diffuse(param_15, fa_pv_light, fa_pv_cover, _785, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_16, param_17, param_18, _785, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _12739 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _12739; ln++)\n        {\n            int param_19 = ln;\n            int _12752 = fa_cl_light(param_19, _785, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _12752;\n            if (fa_baked_keep(param_20, fa_pv_cover, _785, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _12752;\n            float3 param_22 = in.fa_world_pos;\n            float3 param_23 = _13124;\n            float3 param_24 = _13124;\n            float3 param_25 = _13124;\n            bool param_26 = true;\n            LightSample _12773 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _785, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2460, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_27 = SurfaceInput{ in.fa_world_pos, _13124, in.fa_world_tangent, _12604, in.fa_vertex_color, _12632, short(gl_FrontFacing) };\n            Surface param_28 = Surface{ _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n            LightSample param_29 = _12773;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _12788 = result;\n    float3 _12789 = _12788 + _13169;\n    result = _12789;\n    float3 param_30 = _12789;\n    float3 param_31 = in.fa_world_pos;\n    float3 _12795 = fa_shadow_debug(param_30, param_31, fa_vsm_level, fa_vsm_fresh, _2460);\n    result = _12795;\n    float3 param_32 = _12795;\n    result = fa_pv_debug(param_32, fa_pv_cover, fa_pv_info, _785);\n    bool _12801 = _785.fa_fog.w > 0.0;\n    bool _12808;\n    if (!_12801)\n    {\n        _12808 = _785.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12808 = _12801;\n    }\n    if (_12808)\n    {\n        bool _12824;\n        if (_12611)\n        {\n            _12824 = gl_FragCoord.x >= _785.fa_stereo_px.x;\n        }\n        else\n        {\n            _12824 = _12611;\n        }\n        float4 _12825;\n        if (_12824)\n        {\n            _12825 = _785.fa_camera_pos_r;\n        }\n        else\n        {\n            _12825 = _785.fa_camera_pos;\n        }\n        float3 _12835 = in.fa_world_pos - _12825.xyz;\n        float _12841 = dot(_12835, _785.fa_fog_c.xyz);\n        bool _12845 = _785.fa_fog_c.w > 0.5;\n        float _12846;\n        if (_12845)\n        {\n            _12846 = _12841;\n        }\n        else\n        {\n            _12846 = length(_12835);\n        }\n        float _12858 = _12846 - _785.fa_fog_b.x;\n        if (_12858 > 0.0)\n        {\n            float _12867 = _785.fa_fog.w * _12858;\n            float tau = _12867 * _12867;\n            if (_785.fa_fog_b.y > 0.0)\n            {\n                float _12883;\n                if (_12845)\n                {\n                    _12883 = in.fa_world_pos.y - (_785.fa_fog_c.y * _12841);\n                }\n                else\n                {\n                    bool _12903;\n                    if (_12611)\n                    {\n                        _12903 = gl_FragCoord.x >= _785.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12903 = _12611;\n                    }\n                    float4 _12904;\n                    if (_12903)\n                    {\n                        _12904 = _785.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12904 = _785.fa_camera_pos;\n                    }\n                    _12883 = _12904.y;\n                }\n                float _12923 = mix(_12883, in.fa_world_pos.y, fast::clamp(_785.fa_fog_b.x / _12846, 0.0, 1.0));\n                float _12927 = in.fa_world_pos.y - _12923;\n                float _12932 = _12923 - _785.fa_fog_b.z;\n                float _12937 = in.fa_world_pos.y - _785.fa_fog_b.z;\n                bool _12940 = _12932 <= 0.0;\n                bool _12941 = !_12940;\n                bool _12947;\n                if (_12941)\n                {\n                    _12947 = _785.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12947 = _12940;\n                }\n                float _12948;\n                if (_12947)\n                {\n                    _12948 = _785.fa_fog_b.y;\n                }\n                else\n                {\n                    _12948 = _785.fa_fog_b.y * exp(-fast::min(_785.fa_fog_b.w * _12932, 80.0));\n                }\n                bool _12975;\n                if (_12941)\n                {\n                    _12975 = _785.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12975 = _12940;\n                }\n                float _12976;\n                if (_12975)\n                {\n                    _12976 = _785.fa_fog_b.y * _12932;\n                }\n                else\n                {\n                    _12976 = (_785.fa_fog_b.y * (1.0 - exp(-fast::min(_785.fa_fog_b.w * _12932, 80.0)))) / _785.fa_fog_b.w;\n                }\n                bool _13001 = _12937 <= 0.0;\n                bool _13008;\n                if (!_13001)\n                {\n                    _13008 = _785.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13008 = _13001;\n                }\n                float _13009;\n                if (_13008)\n                {\n                    _13009 = _785.fa_fog_b.y * _12937;\n                }\n                else\n                {\n                    _13009 = (_785.fa_fog_b.y * (1.0 - exp(-fast::min(_785.fa_fog_b.w * _12937, 80.0)))) / _785.fa_fog_b.w;\n                }\n                float _13036;\n                if (abs(_12927) < 0.001000000047497451305389404296875)\n                {\n                    _13036 = _12948;\n                }\n                else\n                {\n                    _13036 = (_13009 - _12976) / _12927;\n                }\n                tau += (_12858 * fast::max(_13036, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_785.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12846 - _785.fa_retro_b.x) / fast::max(_785.fa_retro_b.y - _785.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _785.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _13084 = fa_tr_blend;\n    float _13088 = fast::max(_13084, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _13088;\n    if (_13088 > 0.0)\n    {\n        float _13094 = 1.0 - fa_tr_blend;\n        result /= float3(_13094);\n        _13164 *= _13094;\n    }\n    if (_785.fa_retro.x > 0.0)\n    {\n        float3 param_33 = result;\n        float3 _13111 = fa_retro_depth(param_33, _785, gl_FragCoord);\n        result = _13111;\n    }\n    out.fa_frag_color = float4(result, _13164);\n    return out;\n}\n\n",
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
            "inst_name": "_785",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int param = int(_389.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _398 = fa_morph_header(fa_anim_header, _389);\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _417)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + int(gl_VertexIndex)) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(fast::max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex)\n{\n    bool _105 = _97.fa_stereo.x > 0.5;\n    bool _115;\n    if (_105)\n    {\n        _115 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97.fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97.fa_view_proj;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _97)\n{\n    bool _134 = _97.fa_retro.x > 0.0;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97.fa_retro.x * _97.fa_retro.y, _97.fa_retro.x) * 0.5;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / float2(_158)) * _154) + float2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _97)\n{\n    float2 _182;\n    if (_97.fa_retro.z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _97);\n    float3 _811 = _623.world_pos;\n    fa_world_pos = _811;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = fa_view_proj_eye(_97, gl_InstanceIndex) * float4(_811, 1.0);\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6, _97);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _97);\n    float inside = 1.0;\n    if (_97.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _824 = clip;\n        inside = _824.w + (_670 * _824.x);\n        _824.x = (0.5 * _824.x) + ((0.5 * _670) * _824.w);\n        clip = _824;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _97 [[buffer(0)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _97, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_785",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _779 = _596.world_pos;\n    fa_world_pos = _779;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_779, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _796 = clip;\n        inside = _796.w + (_643 * _796.x);\n        _796.x = (0.5 * _796.x) + ((0.5 * _643) * _796.w);\n        clip = _796;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_785",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _405)\n{\n    int param = int(_405.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _657 = fa_morph_header(fa_anim_header, _405);\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _676)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + int(gl_VertexIndex)) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(fast::max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_405.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_405.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _149 = _113.fa_retro.x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / float2(_173)) * _169) + float2(0.5)) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _197;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1083 = _882.world_pos;\n    fa_world_pos = _1083;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = fa_view_proj_eye(_113, gl_InstanceIndex) * float4(_1083, 1.0);\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6, _113);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _113);\n    float inside = 1.0;\n    if (_113.fa_stereo.x > 0.5)\n    {\n        float _929 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1108 = clip;\n        inside = _1108.w + (_929 * _1108.x);\n        _1108.x = (0.5 * _1108.x) + ((0.5 * _929) * _1108.w);\n        clip = _1108;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_skin& _405 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _966 = int(in.fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _405);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1046;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _113, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_785",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_639 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _663, thread float4& gl_FragCoord)\n{\n    float2 _669;\n    if (_663.fa_retro_b.z > 0.5)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _201;\n    if (info.x < 0.0)\n    {\n        _201 = (-1.0) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level0 >> 1);\n    float4 _220 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _225;\n    if ((level0 & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _246 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _249 = fract(uv);\n    float2 _264 = fast::min(floor((_249 * _246) * float2(0.0078125)), ceil(_246 * float2(0.0078125)) - float2(1.0));\n    int _280 = (int(_225.x) + (int(_264.y) * int(_225.y))) + int(_264.x);\n    int param_1 = (_213 + 8) + (_280 >> 2);\n    float4 _289 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _293 = _280 & 3;\n    float _297;\n    if (_293 == 0)\n    {\n        _297 = _289.x;\n    }\n    else\n    {\n        float _305;\n        if (_293 == 1)\n        {\n            _305 = _289.y;\n        }\n        else\n        {\n            float _313;\n            if (_293 == 2)\n            {\n                _313 = _289.z;\n            }\n            else\n            {\n                _313 = _289.w;\n            }\n            _305 = _313;\n        }\n        _297 = _305;\n    }\n    float _327 = fast::max(_297 - 1.0, 0.0);\n    float _332 = floor(_327 * 0.000244140625);\n    float _337 = _327 - (_332 * 4096.0);\n    float _342 = floor(_337 * 0.015625);\n    int _352 = int(_332);\n    float2 _363 = float2(max((int2(info.yz + float2(0.5)) >> int2(_352)), int2(1)));\n    return float4((((float2(_337 - (_342 * 64.0), _342) * 136.0) + float2(4.0)) + fast::clamp((_249 * _363) - (fast::min(float2(int2(_264 + float2(0.5)) >> int2(max((_352 - level0), 0))), ceil(_363 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _363 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _423 = dx * info.yz;\n    float2 _428 = dy * info.yz;\n    float _432 = dot(_423, _423);\n    float _436 = dot(_428, _428);\n    float _458 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _468 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_432, _436), fast::max(_432, _436) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _458);\n    float _471 = floor(_468);\n    weight = _468 - _471;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_471);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_471 + 1.0, _458));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _498 = dx * tap.zw;\n    float2 _503 = dy * tap.zw;\n    float _511 = fast::max(length(_498), length(_503)) * side;\n    float _515;\n    if (_511 > 4.0)\n    {\n        _515 = 4.0 / _511;\n    }\n    else\n    {\n        _515 = 1.0;\n    }\n    return float4(_498 * _515, _503 * _515);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _557 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _563 = fast::min(_557, float2(128.0) - _557);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_563.x, _563.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _109;\n    if (bool(i.front_facing))\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = fast::normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = fast::normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (bool(i.front_facing))\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _663, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _696 = dfdx(i.uv);\n    float2 _700 = dfdy(i.uv);\n    float4 base_t;\n    if (_663.fa_vt[0].z > 0.5)\n    {\n        float4 param = _663.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _696;\n        float2 param_3 = _700;\n        float param_4 = _663.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _696;\n        float2 param_9 = _700;\n        float4 param_10 = param_5;\n        float param_11 = _663.fa_vt[0].w;\n        float4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _696;\n        float2 param_13 = _700;\n        float4 param_14 = param_6;\n        float param_15 = _663.fa_vt[0].w;\n        float4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_742.xy, _742.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_753.xy, _753.zw)), float4(param_7));\n        if (_663.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _663.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_19 = _663.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _812 = fa_tex_fix(param_21, param_22);\n    float4 _1969 = base_t;\n    _1969.x = _812.x;\n    _1969.y = _812.y;\n    _1969.z = _812.z;\n    base_t = _1969;\n    float4 _827 = (_1969 * _663.fa_base_color) * i.vertex_color;\n    float3 _1901 = i.world_normal;\n    float2 _1924 = float2(0.0);\n    if (_663.fa_maps.z > 0.5)\n    {\n        float2 _849 = dfdx(i.uv);\n        float2 _853 = dfdy(i.uv);\n        float4 normal_t;\n        if (_663.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _663.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _849;\n            float2 param_26 = _853;\n            float param_27 = _663.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _849;\n            float2 param_32 = _853;\n            float4 param_33 = param_28;\n            float param_34 = _663.fa_vt[1].w;\n            float4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _849;\n            float2 param_36 = _853;\n            float4 param_37 = param_29;\n            float param_38 = _663.fa_vt[1].w;\n            float4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_892.xy, _892.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_903.xy, _903.zw)), float4(param_30));\n            if (_663.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _663.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n        }\n        float param_42 = _663.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _962 = fa_tex_fix(param_44, param_45);\n        float3 m = (_962 * 2.0) - float3(1.0);\n        bool _969 = _663.fa_layers_f.w > 0.5;\n        bool _976;\n        if (_969)\n        {\n            _976 = _663.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1924 = m.xy;\n        }\n        else\n        {\n            float3 _985 = m;\n            float2 _987 = _985.xy * _663.fa_maps.x;\n            float3 _1978 = _985;\n            _1978.x = _987.x;\n            _1978.y = _987.y;\n            m = _1978;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1978;\n            _1901 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1001 = dfdx(i.uv);\n    float2 _1005 = dfdy(i.uv);\n    float4 mrt;\n    if (_663.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _663.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1001;\n        float2 param_51 = _1005;\n        float param_52 = _663.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1001;\n        float2 param_57 = _1005;\n        float4 param_58 = param_53;\n        float param_59 = _663.fa_vt[2].w;\n        float4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1001;\n        float2 param_61 = _1005;\n        float4 param_62 = param_54;\n        float param_63 = _663.fa_vt[2].w;\n        float4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1044.xy, _1044.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1055.xy, _1055.zw)), float4(param_55));\n        if (_663.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _663.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_67 = _663.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1113 = fa_tex_fix(param_69, param_70);\n    float4 _1982 = mrt;\n    _1982.x = _1113.x;\n    _1982.y = _1113.y;\n    _1982.z = _1113.z;\n    mrt = _1982;\n    float2 _1139 = dfdx(i.uv);\n    float2 _1143 = dfdy(i.uv);\n    float4 occ_t;\n    if (_663.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _663.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1139;\n        float2 param_74 = _1143;\n        float param_75 = _663.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1139;\n        float2 param_80 = _1143;\n        float4 param_81 = param_76;\n        float param_82 = _663.fa_vt[3].w;\n        float4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1139;\n        float2 param_84 = _1143;\n        float4 param_85 = param_77;\n        float param_86 = _663.fa_vt[3].w;\n        float4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1182.xy, _1182.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1193.xy, _1193.zw)), float4(param_78));\n        if (_663.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _663.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_90 = _663.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1253 = fa_tex_fix(param_92, param_93);\n    float2 _1265 = dfdx(i.uv);\n    float2 _1269 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_663.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _663.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1265;\n        float2 param_97 = _1269;\n        float param_98 = _663.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1265;\n        float2 param_103 = _1269;\n        float4 param_104 = param_99;\n        float param_105 = _663.fa_vt[4].w;\n        float4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1265;\n        float2 param_107 = _1269;\n        float4 param_108 = param_100;\n        float param_109 = _663.fa_vt[4].w;\n        float4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1308.xy, _1308.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1319.xy, _1319.zw)), float4(param_101));\n        if (_663.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _663.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    if (_663.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _663.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1389 = fa_tex_fix(param_115, param_116);\n    float _1906 = _663.fa_layers_a.x;\n    float _1907 = _663.fa_layers_a.y;\n    float _1910 = _663.fa_layers_a.z;\n    float _1909 = _663.fa_layers_b.w;\n    float _1912 = _663.fa_layers_c.x;\n    if (_663.fa_layers_c.z > 0.5)\n    {\n        if (mod(_663.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1906 *= _1253.y;\n            _1907 *= _1253.z;\n            _1909 *= occ_t.w;\n        }\n        if (_663.fa_layers_c.z > 1.5)\n        {\n            _1910 *= mrt.x;\n            _1912 *= mrt.w;\n        }\n    }\n    return Surface{ _827.xyz, _827.w, _1901, fast::clamp(_663.fa_pbr.x * _1113.z, 0.0, 1.0), fast::clamp(_663.fa_pbr.y * _1113.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_663.fa_maps.y * (_1253.x - 1.0)), _663.fa_emissive.xyz + (_663.fa_model_emissive.xyz * _1389), _1906, _1907, _663.fa_layers_b.xyz, _1909, _1910, _663.fa_layers_a.w, _1912, _663.fa_layers_c.y, _663.fa_layers_d.xyz, _663.fa_tr_a.x, _663.fa_tr_a.y, _663.fa_tr_b.xyz, _663.fa_tr_a.z, _663.fa_layers_e.x, _663.fa_layers_e.y, _663.fa_layers_e.z, _663.fa_layers_f.xyz, _663.fa_layers_e.w, _1924 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _663 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1772 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1772 = -_1772;\n    }\n    float2 param = in.fa_uv;\n    float2 _1557 = fa_retro_uv(param, _663, gl_FragCoord);\n    bool _1565 = _663.fa_stereo_px.x > 0.0;\n    bool _1573;\n    if (_1565)\n    {\n        _1573 = gl_FragCoord.x >= _663.fa_stereo_px.x;\n    }\n    else\n    {\n        _1573 = _1565;\n    }\n    float4 _1574;\n    if (_1573)\n    {\n        _1574 = _663.fa_camera_pos_r;\n    }\n    else\n    {\n        _1574 = _663.fa_camera_pos;\n    }\n    float3 _1587 = fast::normalize(_1574.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1772, in.fa_world_tangent, _1557, in.fa_vertex_color, _1587, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1772, in.fa_world_tangent, _1557, in.fa_vertex_color, _1587, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _663, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1602 = fast::normalize(param_3.normal);\n    float3 _1617 = fast::normalize(float3(dot(in.fa_pre_r0, _1602), dot(in.fa_pre_r1, _1602), dot(in.fa_pre_r2, _1602)));\n    float _1629 = _1617.z;\n    float2 e = _1617.xy / float2((abs(_1617.x) + abs(_1617.y)) + abs(_1629));\n    if (_1629 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1672 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1679;\n    if (_1672)\n    {\n        _1679 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    if (_1679)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_663",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _414)\n{\n    int param = int(_414.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _414);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _119.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_414.fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _414);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, constant fa_vel_params& _851, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1140 = _870.world_pos;\n    float4 _880 = float4(_1140, 1.0);\n    fa_world_pos = _1140;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = fa_view_proj_eye(_119, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6, _119);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _880).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0);\n        fa_vel_cur = float3((_851.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_851.fa_vel_prev_vp * float4((_1140 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _967).xyz) - (model * _967).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _851 [[buffer(2)]], constant fa_skin& _414 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _119, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, _851, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1176 = _902.world_pos;\n    float4 _912 = float4(_1176, 1.0);\n    fa_world_pos = _1176;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1176 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_663",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _438)\n{\n    int param = int(_438.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _438);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _450 = int(_438.fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = as_type<float>(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0))\n        {\n            float4 _583 = float4(total);\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _143)\n{\n    return _143.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _143)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex)\n{\n    bool _150 = _143.fa_stereo.x > 0.5;\n    bool _160;\n    if (_150)\n    {\n        _160 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143.fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143.fa_view_proj;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _143)\n{\n    bool _178 = _143.fa_retro.x > 0.0;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143.fa_retro.x * _143.fa_retro.y, _143.fa_retro.x) * 0.5;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / float2(_202)) * _198) + float2(0.5)) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _143)\n{\n    float2 _226;\n    if (_143.fa_retro.z > 0.5)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _668 = int(_438.fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = as_type<float>(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0))\n        {\n            float4 _800 = float4(total);\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_438.fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _438);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _438, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1516) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1329, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now(_143);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _143);\n    float3 _1642 = _1348.world_pos;\n    float4 _1358 = float4(_1642, 1.0);\n    fa_world_pos = _1642;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = fa_view_proj_eye(_143, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6, _143);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _143);\n    fa_pre_depth = -(_143.fa_light_vp * _1358).z;\n    fa_pre_r0 = float3(_143.fa_light_vp[0].x, _143.fa_light_vp[1].x, _143.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143.fa_light_vp[0].y, _143.fa_light_vp[1].y, _143.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143.fa_light_vp[0].z, _143.fa_light_vp[1].z, _143.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0);\n        fa_vel_cur = float3((_1329.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1329.fa_vel_prev_vp * float4((_1642 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1445).xyz) - (model * _1445).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _143 [[buffer(0)]], constant fa_vel_params& _1329 [[buffer(2)]], constant fa_skin& _438 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1525 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _438);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1601;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _143, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1329, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
