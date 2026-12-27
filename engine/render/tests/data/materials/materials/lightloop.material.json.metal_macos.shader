{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "metal_macos",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float skyAmount;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n};\n\nconstant spvUnsafeArray<float, 63> _6066 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _683, thread float4& gl_FragCoord)\n{\n    float2 _7948;\n    if (_683.fa_retro_b.z > 0.5)\n    {\n        _7948 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7948 = uv;\n    }\n    return _7948;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1625 = _683.fa_cl_info.x < 0.0;\n    bool _1632;\n    if (!_1625)\n    {\n        _1632 = _683.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1632 = _1625;\n    }\n    bool _1640;\n    if (!_1632)\n    {\n        _1640 = _683.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1640 = _1632;\n    }\n    bool _1647;\n    if (!_1640)\n    {\n        _1647 = _683.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1647 = _1640;\n    }\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _683.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return float4(0.0);\n    }\n    float4 _1664 = float4(world_pos, 1.0);\n    float _1670 = dot(_683.fa_cl_vpw, _1664);\n    if (!(_1670 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1692 = float2(dot(_683.fa_cl_vpx, _1664), dot(_683.fa_cl_vpy, _1664)) / float2(_1670);\n    int _1696 = int(_683.fa_cl_grid.x);\n    int _1700 = int(_683.fa_cl_grid.y);\n    int param = (int(_683.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_683.fa_cl_fwd.xyz, world_pos) + _683.fa_cl_fwd.w, _683.fa_cl_grid.w) / _683.fa_cl_grid.w) * _683.fa_cl_grid.z)), 0, int(_683.fa_cl_info.y) - 1) * _1700) + clamp(int(floor(((_1692.y * 0.5) + 0.5) * _683.fa_cl_grid.y)), 0, _1700 - 1)) * _1696)) + clamp(int(floor(((_1692.x * 0.5) + 0.5) * _683.fa_cl_grid.x)), 0, _1696 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1776 = fa_cluster_texel(param, _683, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1776.x), int(_1776.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7094 = dot(_683.fa_ct_fwd.xyz, world_pos) + _683.fa_ct_fwd.w;\n    float _7097 = fwidth(_7094);\n    bool _7100 = _683.fa_ct_b.y > 0.5;\n    bool _7107;\n    if (!_7100)\n    {\n        _7107 = _683.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7107 = _7100;\n    }\n    if (_7107)\n    {\n        fa_rt_slope = fast::min(1.5 * _7097, 0.100000001490116119384765625 * _7094);\n    }\n    fa_cl_ndir = int(_683.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7122 = fa_cluster_lookup(param, _683, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7122.x;\n    fa_cl_local = _7122.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7526;\n    if (info.x < 0.0)\n    {\n        _7526 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7526 = info.x;\n    }\n    int _7537 = int(_7526);\n    int param = _7537 + (level0 >> 1);\n    float4 _7544 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _7549;\n    if ((level0 & 1) == 0)\n    {\n        _7549 = _7544.xy;\n    }\n    else\n    {\n        _7549 = _7544.zw;\n    }\n    float2 _7567 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _7570 = fract(uv);\n    float2 _7584 = fast::min(floor((_7570 * _7567) * float2(0.0078125)), ceil(_7567 * float2(0.0078125)) - float2(1.0));\n    int _7600 = (int(_7549.x) + (int(_7584.y) * int(_7549.y))) + int(_7584.x);\n    int param_1 = (_7537 + 8) + (_7600 >> 2);\n    float4 _7608 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _7611 = _7600 & 3;\n    float _7615;\n    if (_7611 == 0)\n    {\n        _7615 = _7608.x;\n    }\n    else\n    {\n        float _7623;\n        if (_7611 == 1)\n        {\n            _7623 = _7608.y;\n        }\n        else\n        {\n            float _7631;\n            if (_7611 == 2)\n            {\n                _7631 = _7608.z;\n            }\n            else\n            {\n                _7631 = _7608.w;\n            }\n            _7623 = _7631;\n        }\n        _7615 = _7623;\n    }\n    float _7645 = fast::max(_7615 - 1.0, 0.0);\n    float _7650 = floor(_7645 * 0.000244140625);\n    float _7655 = _7645 - (_7650 * 4096.0);\n    float _7659 = floor(_7655 * 0.015625);\n    float2 _7675 = fast::max(floor(info.yz * exp2(-_7650)), float2(1.0));\n    return float4((((float2(_7655 - (_7659 * 64.0), _7659) * 136.0) + float2(4.0)) + fast::clamp((_7570 * _7675) - (fast::min(floor(_7584 * exp2(float(level0) - _7650)), ceil(_7675 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _7675 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _7728 = dx * info.yz;\n    float2 _7733 = dy * info.yz;\n    float _7737 = dot(_7728, _7728);\n    float _7741 = dot(_7733, _7733);\n    float _7762 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7771 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_7737, _7741), fast::max(_7737, _7741) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _7762);\n    float _7774 = floor(_7771);\n    weight = _7771 - _7774;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7774);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_7774 + 1.0, _7762));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _7801 = dx * tap.zw;\n    float2 _7806 = dy * tap.zw;\n    float _7814 = fast::max(length(_7801), length(_7806)) * side;\n    float _7818;\n    if (_7814 > 4.0)\n    {\n        _7818 = 4.0 / _7814;\n    }\n    else\n    {\n        _7818 = 1.0;\n    }\n    return float4(_7801 * _7818, _7806 * _7818);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _7860 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _7866 = fast::min(_7860, float2(128.0) - _7860);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_7866.x, _7866.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _7932 = fa_linear_to_srgb(param);\n        c = _7932;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _7940 = fa_srgb_to_linear(param_1);\n            c = _7940;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _487;\n    if (bool(i.front_facing))\n    {\n        _487 = i.world_normal;\n    }\n    else\n    {\n        _487 = -i.world_normal;\n    }\n    float3 _511 = fast::normalize(i.world_tangent.xyz - (_487 * dot(_487, i.world_tangent.xyz)));\n    float3 _539 = fast::normalize(((_511 * m.x) + ((cross(_487, _511) * i.world_tangent.w) * m.y)) + (_487 * m.z));\n    float3 _542;\n    if (bool(i.front_facing))\n    {\n        _542 = _539;\n    }\n    else\n    {\n        _542 = -_539;\n    }\n    return _542;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _8077 = dfdx(i.uv);\n    float2 _8081 = dfdy(i.uv);\n    float4 base_t;\n    if (_683.fa_vt[0].z > 0.5)\n    {\n        float4 param = _683.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8077;\n        float2 param_3 = _8081;\n        float param_4 = _683.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _8077;\n        float2 param_9 = _8081;\n        float4 param_10 = param_5;\n        float param_11 = _683.fa_vt[0].w;\n        float4 _8121 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8077;\n        float2 param_13 = _8081;\n        float4 param_14 = param_6;\n        float param_15 = _683.fa_vt[0].w;\n        float4 _8132 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_8121.xy, _8121.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_8132.xy, _8132.zw)), float4(param_7));\n        if (_683.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _683.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_19 = _683.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8191 = fa_tex_fix(param_21, param_22);\n    float4 _10768 = base_t;\n    _10768.x = _8191.x;\n    _10768.y = _8191.y;\n    _10768.z = _8191.z;\n    base_t = _10768;\n    float4 _8205 = (_10768 * _683.fa_base_color) * i.vertex_color;\n    float3 _10463 = i.world_normal;\n    float2 _10486 = float2(0.0);\n    if (_683.fa_maps.z > 0.5)\n    {\n        float2 _8225 = dfdx(i.uv);\n        float2 _8229 = dfdy(i.uv);\n        float4 normal_t;\n        if (_683.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _683.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8225;\n            float2 param_26 = _8229;\n            float param_27 = _683.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _8225;\n            float2 param_32 = _8229;\n            float4 param_33 = param_28;\n            float param_34 = _683.fa_vt[1].w;\n            float4 _8268 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8225;\n            float2 param_36 = _8229;\n            float4 param_37 = param_29;\n            float param_38 = _683.fa_vt[1].w;\n            float4 _8279 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_8268.xy, _8268.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_8279.xy, _8279.zw)), float4(param_30));\n            if (_683.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _683.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n        }\n        float param_42 = _683.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8338 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8338 * 2.0) - float3(1.0);\n        bool _8345 = _683.fa_layers_f.w > 0.5;\n        bool _8352;\n        if (_8345)\n        {\n            _8352 = _683.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8352 = _8345;\n        }\n        if (_8352)\n        {\n            _10486 = m.xy;\n        }\n        else\n        {\n            float3 _8361 = m;\n            float2 _8363 = _8361.xy * _683.fa_maps.x;\n            float3 _10777 = _8361;\n            _10777.x = _8363.x;\n            _10777.y = _8363.y;\n            m = _10777;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _10777;\n            _10463 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8377 = dfdx(i.uv);\n    float2 _8381 = dfdy(i.uv);\n    float4 mrt;\n    if (_683.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _683.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8377;\n        float2 param_51 = _8381;\n        float param_52 = _683.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _8377;\n        float2 param_57 = _8381;\n        float4 param_58 = param_53;\n        float param_59 = _683.fa_vt[2].w;\n        float4 _8420 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8377;\n        float2 param_61 = _8381;\n        float4 param_62 = param_54;\n        float param_63 = _683.fa_vt[2].w;\n        float4 _8431 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_8420.xy, _8420.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_8431.xy, _8431.zw)), float4(param_55));\n        if (_683.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _683.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_67 = _683.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8489 = fa_tex_fix(param_69, param_70);\n    float4 _10781 = mrt;\n    _10781.x = _8489.x;\n    _10781.y = _8489.y;\n    _10781.z = _8489.z;\n    mrt = _10781;\n    float2 _8513 = dfdx(i.uv);\n    float2 _8517 = dfdy(i.uv);\n    float4 occ_t;\n    if (_683.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _683.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8513;\n        float2 param_74 = _8517;\n        float param_75 = _683.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _8513;\n        float2 param_80 = _8517;\n        float4 param_81 = param_76;\n        float param_82 = _683.fa_vt[3].w;\n        float4 _8556 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8513;\n        float2 param_84 = _8517;\n        float4 param_85 = param_77;\n        float param_86 = _683.fa_vt[3].w;\n        float4 _8567 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_8556.xy, _8556.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_8567.xy, _8567.zw)), float4(param_78));\n        if (_683.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _683.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_90 = _683.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8626 = fa_tex_fix(param_92, param_93);\n    float2 _8638 = dfdx(i.uv);\n    float2 _8642 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_683.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _683.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8638;\n        float2 param_97 = _8642;\n        float param_98 = _683.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _8638;\n        float2 param_103 = _8642;\n        float4 param_104 = param_99;\n        float param_105 = _683.fa_vt[4].w;\n        float4 _8681 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8638;\n        float2 param_107 = _8642;\n        float4 param_108 = param_100;\n        float param_109 = _683.fa_vt[4].w;\n        float4 _8692 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_8681.xy, _8681.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_8692.xy, _8692.zw)), float4(param_101));\n        if (_683.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _683.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_683.fa_env_horizon.w));\n    }\n    float param_113 = _683.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8756 = fa_tex_fix(param_115, param_116);\n    float _10468 = _683.fa_layers_a.x;\n    float _10469 = _683.fa_layers_a.y;\n    float _10472 = _683.fa_layers_a.z;\n    float _10471 = _683.fa_layers_b.w;\n    float _10474 = _683.fa_layers_c.x;\n    if (_683.fa_layers_c.z > 0.5)\n    {\n        if (mod(_683.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _10468 *= _8626.y;\n            _10469 *= _8626.z;\n            _10471 *= occ_t.w;\n        }\n        if (_683.fa_layers_c.z > 1.5)\n        {\n            _10472 *= mrt.x;\n            _10474 *= mrt.w;\n        }\n    }\n    return Surface{ _8205.xyz, _8205.w, _10463, fast::clamp(_683.fa_pbr.x * _8489.z, 0.0, 1.0), fast::clamp(_683.fa_pbr.y * _8489.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_683.fa_maps.y * (_8626.x - 1.0)), _683.fa_emissive.xyz + (_683.fa_model_emissive.xyz * _8756), _10468, _10469, _683.fa_layers_b.xyz, _10471, _10472, _683.fa_layers_a.w, _10474, _683.fa_layers_c.y, _683.fa_layers_d.xyz, _683.fa_tr_a.x, _683.fa_tr_a.y, _683.fa_tr_b.xyz, _683.fa_tr_a.z, _683.fa_layers_e.x, _683.fa_layers_e.y, _683.fa_layers_e.z, _683.fa_layers_f.xyz, _683.fa_layers_e.w, _10486 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1856 = rect.zw - rect.xy;\n    float2 _1860 = _1856 * atlas;\n    float2 _1864 = ddx * _1860;\n    float2 _1868 = ddy * _1860;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1856)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1864, _1864), dot(_1868, _1868)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1901 = _683.fa_counts.y < 0.5;\n    bool _1908;\n    if (!_1901)\n    {\n        _1908 = _683.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1908 = _1901;\n    }\n    if (_1908)\n    {\n        return;\n    }\n    float3 _1914 = dfdx(world_pos);\n    float3 _1917 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1921 = fa_cluster_texel(param, _683, fa_light_tex, fa_shadow_smp);\n    int _1925 = int(_1921.w);\n    if (_1925 < 1)\n    {\n        return;\n    }\n    int _1935 = int(_683.fa_counts.y + 0.5);\n    int param_1 = _1935;\n    float4 _1939 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1942 = _1939.yz;\n    int _1946 = int(_1939.w);\n    int param_2 = _1935 + 1;\n    float4 _1951 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1952 = _1951.x;\n    int _1958 = int(_683.fa_counts.w + 0.5) - 1;\n    int _1962 = int(_1921.z);\n    float3 _2227;\n    for (int k = 0; k < _1925; k++)\n    {\n        int _1975 = _1962 + k;\n        int param_3 = _1946 + (_1975 >> 2);\n        int _1992 = (_1935 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1975 & 3]) * 7);\n        int param_4 = _1992 + 6;\n        float4 _1997 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1997.w + 0.5) >> _1958) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1992;\n        float4 _2012 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1992 + 1;\n        float4 _2017 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1992 + 2;\n        float4 _2022 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2025 = _2012.xyz;\n        float _2030 = dot(_2025, world_pos) + _2012.w;\n        float3 _2032 = _2017.xyz;\n        float _2037 = dot(_2032, world_pos) + _2017.w;\n        float3 _2039 = _2022.xyz;\n        float _2044 = dot(_2039, world_pos) + _2022.w;\n        bool _2049 = abs(_2030) > 0.5;\n        bool _2057;\n        if (!_2049)\n        {\n            _2057 = abs(_2037) > 0.5;\n        }\n        else\n        {\n            _2057 = _2049;\n        }\n        bool _2065;\n        if (!_2057)\n        {\n            _2065 = abs(_2044) > 0.5;\n        }\n        else\n        {\n            _2065 = _2057;\n        }\n        if (_2065)\n        {\n            continue;\n        }\n        float _2080 = fast::clamp(dot(geo_normal, fast::normalize(_2039)) * _1997.z, 0.0, 1.0);\n        if (_2080 <= 0.0)\n        {\n            continue;\n        }\n        float _2100 = (fast::clamp((0.5 - abs(_2044)) * 10.0, 0.0, 1.0) * _2080) * _1997.x;\n        float2 _2108 = float2(_2030 + 0.5, 0.5 - _2037);\n        float2 _2118 = float2(dot(_2025, _1914), dot(_2032, _1914));\n        float2 _2128 = float2(dot(_2025, _1917), dot(_2032, _1917));\n        int param_8 = _1992 + 5;\n        float4 _2133 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1992 + 3;\n        float4 _2138 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1992 + 4;\n        float4 _2143 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2133.xyz;\n        bool _2153 = _2138.z > _2138.x;\n        if (_2153)\n        {\n            float4 param_11 = _2138;\n            float2 param_12 = _2108;\n            float2 param_13 = _1942;\n            float2 param_14 = _2118;\n            float2 param_15 = _2128;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1952 > 0.5) && (_1952 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2179 = fa_dc_to_linear(param_16);\n                float4 _10564 = tx;\n                _10564.x = _2179.x;\n                _10564.y = _2179.y;\n                _10564.z = _2179.z;\n                tx = _10564;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2100 * tex_a) * _2133.w, 0.0, 1.0)));\n        if (_2143.z > _2143.x)\n        {\n            float4 param_17 = _2143;\n            float2 param_18 = _2108;\n            float2 param_19 = _1942;\n            float2 param_20 = _2118;\n            float2 param_21 = _2128;\n            float4 _2223 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1952 > 1.5)\n            {\n                float3 param_22 = _2223.xyz;\n                float3 _2233 = fa_dc_to_srgb(param_22);\n                _2227 = _2233;\n            }\n            else\n            {\n                _2227 = _2223.xyz;\n            }\n            float3 _2242 = (_2227 * 2.0) - float3(1.0);\n            float2 _2247 = _2242.xy * _1997.y;\n            float3 _2269 = (fast::normalize(_2025) * _2247.x) + (fast::normalize(_2032) * _2247.y);\n            float3 _2272 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2272, fast::normalize((_2272 * fast::max(_2242.z, 0.0500000007450580596923828125)) + (_2269 - (_2272 * dot(_2272, _2269)))), float3(fast::clamp(_2100 * (_2153 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _9087 = ix < org.x;\n    bool _9096;\n    if (!_9087)\n    {\n        _9096 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9096 = _9087;\n    }\n    bool _9104;\n    if (!_9096)\n    {\n        _9104 = iz < org.y;\n    }\n    else\n    {\n        _9104 = _9096;\n    }\n    bool _9113;\n    if (!_9104)\n    {\n        _9113 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9113 = _9104;\n    }\n    if (_9113)\n    {\n        return 0.0;\n    }\n    int _9123 = ((ix & 31) * 32) + (iz & 31);\n    int _9128 = base + (_9123 >> 2);\n    float4 _9139 = fa_light_tex.read(uint2(int2(_9128 & 1023, _9128 >> 10)), 0);\n    int _9142 = _9123 & 3;\n    float _9146;\n    if (_9142 == 0)\n    {\n        _9146 = _9139.x;\n    }\n    else\n    {\n        float _9154;\n        if (_9142 == 1)\n        {\n            _9154 = _9139.y;\n        }\n        else\n        {\n            float _9162;\n            if (_9142 == 2)\n            {\n                _9162 = _9139.z;\n            }\n            else\n            {\n                _9162 = _9139.w;\n            }\n            _9154 = _9162;\n        }\n        _9146 = _9154;\n    }\n    return float(y < (_9146 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_683.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9192 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9197 = _9192.xz - float2(0.5);\n    float2 _9200 = floor(_9197);\n    float2 _9204 = _9197 - _9200;\n    int _9208 = int(_9200.x);\n    int _9212 = int(_9200.y);\n    int _9216 = int(_683.fa_weather3.x);\n    int2 _9224 = int2(int(_683.fa_weather3.y), int(_683.fa_weather3.z));\n    int param = _9208;\n    int param_1 = _9212;\n    float _9232 = _9192.y;\n    float param_2 = _9232;\n    int param_3 = _9216;\n    int2 param_4 = _9224;\n    int _9240 = _9208 + 1;\n    int param_5 = _9240;\n    int param_6 = _9212;\n    float param_7 = _9232;\n    int param_8 = _9216;\n    int2 param_9 = _9224;\n    int _9254 = _9212 + 1;\n    int param_10 = _9208;\n    int param_11 = _9254;\n    float param_12 = _9232;\n    int param_13 = _9216;\n    int2 param_14 = _9224;\n    int param_15 = _9240;\n    int param_16 = _9254;\n    float param_17 = _9232;\n    int param_18 = _9216;\n    int2 param_19 = _9224;\n    float _9284 = _9204.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9284), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9284), _9204.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _683)\n{\n    return _683.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8874 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8884 = _8874 + float3(dot(_8874, _8874.yzx + float3(33.3300018310546875)));\n    return fract((_8884.x + _8884.y) * _8884.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8898 = floor(p);\n    float2 _8901 = fract(p);\n    float2 _8909 = (_8901 * _8901) * (float2(3.0) - (_8901 * 2.0));\n    float2 _8914 = mod(_8898, float2(period));\n    float2 _8921 = mod(_8898 + float2(1.0), float2(period));\n    float2 param = _8914;\n    float2 param_1 = float2(_8921.x, _8914.y);\n    float _8933 = _8909.x;\n    float2 param_2 = float2(_8914.x, _8921.y);\n    float2 param_3 = _8921;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8933), mix(fa_hash21(param_2), fa_hash21(param_3), _8933), _8909.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _683)\n{\n    float _8976 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8976 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8984 = xz * 3.0;\n    float2 _8990 = mod(floor(_8984), float2(3840.0));\n    float2 param = _8990 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9008 = fract(_8984) - float2(0.5);\n    float2 param_1 = _8990 + float2(3.0);\n    float2 param_2 = _8990 + float2(29.0);\n    float2 _9026 = _9008 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8990 + float2(17.0);\n    float _9038 = fract((_683.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9041 = length(_9026);\n    float _9046 = _9041 - (_9038 * 0.3499999940395355224609375);\n    return (_9026 / float2(fast::max(_9041, 9.9999997473787516355514526367188e-05))) * ((sin(_9046 * 70.0) * (((1.0 - _9038) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9046)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9008.x), abs(_9008.y))))) * _8976);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9300 = fast::clamp(_683.fa_weather.x, 0.0, 1.0);\n    float wet = _9300;\n    float _9304 = fast::clamp(_683.fa_weather.y, 0.0, 1.0);\n    float snow = _9304;\n    float _9308 = fast::clamp(_683.fa_weather.w, 0.0, 1.0);\n    float pud = _9308;\n    if (((_9300 <= 0.0) && (_9304 <= 0.0)) && (_9308 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9326 = 1.0 - fa_shelter(param, _683, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9328 = wet;\n    float _9329 = _9328 * _9326;\n    wet = _9329;\n    float _9331 = snow;\n    float _9332 = _9331 * _9326;\n    snow = _9332;\n    float _9334 = pud;\n    float _9335 = _9334 * _9326;\n    pud = _9335;\n    if (((_9329 <= 0.0) && (_9332 <= 0.0)) && (_9335 <= 0.0))\n    {\n        return;\n    }\n    float3 _9350 = s.normal;\n    float _9354 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9350).y);\n    float _9357 = s.metallic;\n    float _9359 = 1.0 - fast::clamp(_9357, 0.0, 1.0);\n    float _9363 = 1.0 - _9354;\n    float _9364 = wet * _9363;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9364) * _9359));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9364);\n    float _9387 = (0.300000011920928955078125 * _9364) * _9359;\n    if (_9387 > s.clearcoat)\n    {\n        s.clearcoat = _9387;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9400;\n    if (pud > 0.0)\n    {\n        _9400 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9400 = 0.0;\n    }\n    if (_9400 > 0.0)\n    {\n        float2 _9418 = fa_world_pos.xz + fa_weather_origin(_683);\n        float2 param_1 = _9418 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9418 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9452 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9400) * _9363;\n        if (_9452 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9452));\n            float _9467 = fast::clamp(_683.fa_weather2.x, 0.0, 1.0);\n            if (_9467 > 0.0)\n            {\n                float2 param_5 = _9418;\n                float param_6 = _9467;\n                float param_7 = fa_footprint;\n                float2 _9479 = fa_ripples(param_5, param_6, param_7, _683);\n                n += (float3(_9479.x, 0.0, _9479.y) * _9452);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9452));\n            s.metallic *= (1.0 - _9452);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9452);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9452);\n            s.clearcoat = fast::max(s.clearcoat, _9452);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_683.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9354 * 0.949999988079071044921875));\n    s.metallic *= _9363;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9354);\n    s.clearcoat *= _9363;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_683.fa_cl_info.x) + int(_683.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _683, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _683)\n{\n    return li * ((_683.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7027;\n    if (fa_lm.z > 0.5)\n    {\n        _7027 = 0.0;\n    }\n    else\n    {\n        _7027 = 1.0 - fast::clamp(_683.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _7040 = _683.fa_gi_px.y > 0.5;\n    if ((_7027 >= 1.0) && (!_7040))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _683) + 3;\n    float4 _7055 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _7070;\n    if (_7040)\n    {\n        _7070 = (int(_7055.y + 0.5) & (int(_683.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7070 = _7040;\n    }\n    if (_7070)\n    {\n        return 0.0;\n    }\n    bool _7075 = _7027 < 1.0;\n    bool _7081;\n    if (_7075)\n    {\n        _7081 = _7055.w > 0.5;\n    }\n    else\n    {\n        _7081 = _7075;\n    }\n    return _7081 ? _7027 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _851 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _864 = (c - (ru * hx)) - p;\n        float3 _870 = ru * (2.0 * hx);\n        float _876 = fast::max(dot(_870, _870), 9.9999999392252902907785028219223e-09);\n        float _880 = dot(_864, _870);\n        float t = fast::clamp((-_880) / _876, 0.0, 1.0);\n        if (_851)\n        {\n            float _895 = dot(r, _870);\n            float _901 = _876 - (_895 * _895);\n            if (abs(_901) > (9.9999997473787516355514526367188e-06 * _876))\n            {\n                t = fast::clamp(((dot(r, _864) * _895) - _880) / _901, 0.0, 1.0);\n            }\n        }\n        return (p + _864) + (_870 * t);\n    }\n    float3 q = p;\n    float _933 = dot(r, axis);\n    bool _941;\n    if (_851)\n    {\n        _941 = abs(_933) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _941 = _851;\n    }\n    if (_941)\n    {\n        float _951 = dot(c - p, axis) / _933;\n        if (_951 > 0.0)\n        {\n            q = p + (r * _951);\n        }\n    }\n    float3 _964 = q - c;\n    float2 xy = float2(dot(_964, ru), dot(_964, uu));\n    if (shape > 0.5)\n    {\n        float _979 = length(xy);\n        if (_979 > hx)\n        {\n            xy *= (hx / _979);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _770 = dot(d, right);\n    float _774 = dot(d, up);\n    float _785;\n    if (((_770 * _770) + (_774 * _774)) > 1.0000000133514319600180897396058e-10)\n    {\n        _785 = precise::atan2(_774, _770) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _785 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_785 - floor(_785)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _554 = abs(d);\n    float _556 = _554.x;\n    float _558 = _554.y;\n    bool _559 = _556 >= _558;\n    bool _567;\n    if (_559)\n    {\n        _567 = _556 >= _554.z;\n    }\n    else\n    {\n        _567 = _559;\n    }\n    int _568;\n    if (_567)\n    {\n        _568 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _582;\n        if (_558 >= _554.z)\n        {\n            _582 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _582 = (d.z > 0.0) ? 4 : 5;\n        }\n        _568 = _582;\n    }\n    return _568;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1017 = fa_light_base(param, _683);\n    bool _1021 = _683.fa_ambient.w > 4.5;\n    int param_1 = _1017;\n    float4 _1025 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1017 + 1;\n    float4 _1030 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1033 = _1030.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1045 = _1021 && (_1033 > 2.5);\n    fa_light_is_area = _1045;\n    bool _1047 = _1033 < 0.5;\n    float3 l;\n    if (_1047)\n    {\n        l = fast::normalize(_1025.xyz);\n        if (_1021)\n        {\n            int param_3 = _1017 + 6;\n            float4 _1061 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1061.z > 0.5)\n            {\n                int param_4 = _1017 + 4;\n                float4 _1071 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1017 + 5;\n                float4 _1076 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1061.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1071.xyz) * _1071.w, (-dot(world_pos, _1076.xyz)) * _1076.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1106 = _1025.xyz;\n        float3 _1108 = _1106 - world_pos;\n        float3 to_light = _1108;\n        float _1111 = length(_1108);\n        float reach = _1111;\n        bool front = true;\n        if (_1045)\n        {\n            int param_8 = _1017 + 7;\n            reach = fast::max(_1111 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1017 + 4;\n            float4 _1135 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1017 + 5;\n            float4 _1140 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1017 + 6;\n            float4 _1145 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1146 = _1145.w;\n            int param_12 = _1017 + 2;\n            float3 _1153 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1155 = _1146 > 1.5;\n            bool _1163;\n            if (!_1155)\n            {\n                _1163 = dot(_1153, to_light) < 0.0;\n            }\n            else\n            {\n                _1163 = _1155;\n            }\n            front = _1163;\n            float3 r = float3(0.0);\n            bool _1170 = _683.fa_stereo_px.x > 0.0;\n            bool _1181;\n            if (_1170)\n            {\n                _1181 = gl_FragCoord.x >= _683.fa_stereo_px.x;\n            }\n            else\n            {\n                _1181 = _1170;\n            }\n            float4 _1182;\n            if (_1181)\n            {\n                _1182 = _683.fa_camera_pos_r;\n            }\n            else\n            {\n                _1182 = _683.fa_camera_pos;\n            }\n            float3 _1195 = _1182.xyz - world_pos;\n            bool _1199 = dot(n, n) > 0.5;\n            bool _1207;\n            if (_1199)\n            {\n                _1207 = dot(_1195, _1195) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            if (_1207)\n            {\n                r = reflect(-fast::normalize(_1195), fast::normalize(n));\n            }\n            float3 param_13 = _1106;\n            float3 param_14 = _1153;\n            float3 param_15 = _1135.xyz;\n            float3 param_16 = _1140.xyz;\n            float param_17 = _1135.w;\n            float param_18 = _1140.w;\n            float param_19 = _1146;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1243 = length(to_light);\n        dist = _1243;\n        l = to_light / float3(fast::max(_1243, 9.9999997473787516355514526367188e-05));\n        float _1257 = reach / fast::max(_1025.w, 0.001000000047497451305389404296875);\n        float _1263 = fast::clamp(1.0 - (_1257 * _1257), 0.0, 1.0);\n        float _1265;\n        if (front)\n        {\n            _1265 = _1263 * _1263;\n        }\n        else\n        {\n            _1265 = 0.0;\n        }\n        atten = _1265;\n        bool _1276 = _1033 < 2.5;\n        if ((_1033 > 1.5) && _1276)\n        {\n            int param_22 = _1017 + 2;\n            float4 _1284 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1294 = _1284.w;\n            int param_23 = _1017 + 3;\n            float4 _1299 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1300 = _1299.x;\n            float cos_inner = _1300;\n            if (_1300 > 1.5)\n            {\n                cos_inner = mix(_1294, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1294, cos_inner, dot(-l, fast::normalize(_1284.xyz)));\n        }\n        if (_1021 && (_1033 < 1.5))\n        {\n            int param_24 = _1017 + 6;\n            float4 _1324 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1324.z > 0.5)\n            {\n                float3 _1332 = -to_light;\n                int param_25 = _1017 + 4;\n                int param_26 = _1017 + 5;\n                float3 _1346 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1350 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1359 = float3(dot(_1332, _1346), dot(_1332, _1350), dot(_1332, cross(_1346, _1350)));\n                float3 param_27 = _1359;\n                int _1363 = fa_cube_face(param_27);\n                int param_28 = _1363;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1390 = float2(dot(_1359, cross(param_29, param_30)), dot(_1359, param_30)) / float2(fast::max(dot(_1359, param_29), 9.9999997473787516355514526367188e-05));\n                int _1394 = _1363 / 3;\n                float2 param_31 = _1324.xy + (float2(float(_1363 - (_1394 * 3)), float(_1394)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1390.x), 0.5 - (0.5 * _1390.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1017 + 7;\n            float4 _1424 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1424.z > 0.5)\n            {\n                int param_34 = _1017 + 2;\n                int param_35 = _1017 + 4;\n                int param_36 = _1017 + 5;\n                float2 param_37 = _1424.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1021 && _1276)\n            {\n                int param_42 = _1017 + 6;\n                float4 _1471 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1017 + 7;\n                float4 _1476 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1479 = _1471.z > 0.5;\n                bool _1486;\n                if (!_1479)\n                {\n                    _1486 = _1476.z > 0.5;\n                }\n                else\n                {\n                    _1486 = _1479;\n                }\n                if (_1486)\n                {\n                    int param_44 = _1017 + 2;\n                    float4 _1493 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1497 = fast::normalize(_1493.xyz);\n                    int param_45 = _1017 + 4;\n                    float4 _1502 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1017 + 5;\n                    float4 _1507 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1479)\n                    {\n                        float3 _1515 = -to_light;\n                        float _1522 = _1493.w;\n                        float _1538 = 0.5 / fast::max(dot(_1515, _1497) * (sqrt(fast::max(1.0 - (_1522 * _1522), 0.0)) / fast::max(_1522, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1471.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1515, _1502.xyz) * _1538), 0.5 - (dot(_1515, _1507.xyz) * _1538));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1476.z > 0.5)\n                    {\n                        float2 param_49 = _1476.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1497;\n                        float3 param_52 = _1502.xyz;\n                        float3 param_53 = _1507.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10234 = _1030.xyz * atten;\n    if (_1021)\n    {\n        _10234 *= fa_light_tint;\n    }\n    int _1607;\n    if (_1047)\n    {\n        _1607 = 0;\n    }\n    else\n    {\n        _1607 = ((_1033 > 1.5) && (_1033 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10234, atten, 1.0, dist, _1607 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _7369 = n < 0;\n    bool _7376;\n    if (!_7369)\n    {\n        _7376 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _7376 = _7369;\n    }\n    if (_7376)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7384 = fa_cl_light(param, _683, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _7384;\n    float _7388 = fa_baked_keep(param_1, _683, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7388 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7384;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7404 = fa_light_sample_n(param_2, param_3, param_4, _683, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _7404.direction, _7404.color * _7388, _7404.attenuation * _7388, _7404.shadow, _7404._distance, _7404.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _683) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _4968 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _4971 = _4968.w > 0.5;\n    bool _4981;\n    if (_4971)\n    {\n        _4981 = abs(d - _4968.x) <= tol;\n    }\n    else\n    {\n        _4981 = _4971;\n    }\n    if (_4981)\n    {\n        best = fast::min(best, mod(floor(_4968.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2363)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3198 = int(face.y + 0.5);\n    int _3209 = 32 >> _3198;\n    int _3212 = 32 >> ((want < _3198) ? _3198 : want);\n    int n = _3212;\n    float2 _3224 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3236 = int2(fast::clamp(floor(_3224 * float(_3212)), float2(0.0), float2(float(_3212 - 1))));\n    int2 page = _3236;\n    int _3254 = (((((_3209 * _3209) - (_3212 * _3212)) * 4) / 3) + (_3236.y * _3212)) + _3236.x;\n    int param = int(face.x + 0.5) + (_3254 >> 2);\n    float4 _3264 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3267 = _3254 & 3;\n    float _3271;\n    if (_3267 == 0)\n    {\n        _3271 = _3264.x;\n    }\n    else\n    {\n        float _3279;\n        if (_3267 == 1)\n        {\n            _3279 = _3264.y;\n        }\n        else\n        {\n            float _3287;\n            if (_3267 == 2)\n            {\n                _3287 = _3264.z;\n            }\n            else\n            {\n                _3287 = _3264.w;\n            }\n            _3279 = _3287;\n        }\n        _3271 = _3279;\n    }\n    if (_3271 < 0.5)\n    {\n        return -1;\n    }\n    int _3306 = int(_3271 + 0.5);\n    int _3310 = (_3306 >> 14) & 15;\n    int _3312 = 32 >> _3310;\n    n = _3312;\n    float _3315 = float(_3312);\n    page = int2(fast::clamp(floor(_3224 * _3315), float2(0.0), float2(float(_3312 - 1))));\n    int _3327 = (_3306 & 16383) - 1;\n    int _3332 = int(_2363.fa_vsm_az.w + 0.5);\n    float _3343 = ((2.0 * face.z) * q.z) / (_3315 * 128.0);\n    float _3348;\n    if (biases.y > 0.0)\n    {\n        _3348 = biases.y;\n    }\n    else\n    {\n        _3348 = 1.5 * _3343;\n    }\n    float3 _3362 = q + (dq * _3348);\n    float _3370 = _3362.z;\n    int _3390 = _3327 / _3332;\n    float2 _3400 = float2(float(_3327 - (_3390 * _3332)), float(_3390)) * 136.0;\n    uv = ((_3400 + float2(4.0)) + fast::clamp(((((_3362.xy / float2((2.0 * face.z) * fast::max(_3370, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2363.fa_vsm_atlas.xy;\n    rect = float4((_3400 + float2(0.5)) / _2363.fa_vsm_atlas.xy, (_3400 + float2(135.5)) / _2363.fa_vsm_atlas.xy);\n    float _3430;\n    if (biases.x > 0.0)\n    {\n        _3430 = biases.x;\n    }\n    else\n    {\n        _3430 = 1.5 * _3343;\n    }\n    z = float4(_3370 - (_3430 * (1.0 + (0.5 * biases.z))), _3343, (_3343 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3306 >> 18);\n    return _3310;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2410 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2414;\n    if (conv.x < 0.5)\n    {\n        _2414 = _2410;\n    }\n    else\n    {\n        _2414 = (conv.y * conv.z) / (conv.z - (_2410 * (conv.z - conv.y)));\n    }\n    return _2414;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _683, thread float4& gl_FragCoord)\n{\n    float _2312;\n    if (gl_FragCoord.x >= _683.fa_stereo_px.x)\n    {\n        _2312 = _683.fa_stereo_px.x;\n    }\n    else\n    {\n        _2312 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2312, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _683, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2460 = fa_shadow_noise(_683, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2466 = float2(cos(_2460), sin(_2460));\n    float2 dir = _2466;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2475;\n        if (k < 0.0)\n        {\n            _2475 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2475 = k;\n        }\n        float _2498 = fast::clamp((_2475 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2516 = sqrt((float(i) + 0.5) * 0.0625) * _2498;\n            float2 param_3 = uv + (dir * (_2363.fa_shadow_bias.zw * _2516));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2530 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2530 < (zr - (_2516 * plane)))\n            {\n                sum += _2530;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2558 = sum / cnt;\n        float _2568;\n        if (k < 0.0)\n        {\n            _2568 = (-k) / fast::max(_2558, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2568 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2558, 0.0) * unit) * _2568) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2466;\n    }\n    float lit = 0.0;\n    int _2602 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2602; i_1++)\n    {\n        float _2621 = sqrt((float(i_1) + 0.5) / float(_2602)) * radius;\n        float2 param_7 = uv + (dir * (_2363.fa_shadow_bias.zw * _2621));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2621 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2602);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex)\n{\n    bool _3464 = _683.fa_pbr.z < 0.5;\n    bool _3471;\n    if (!_3464)\n    {\n        _3471 = _2363.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3471 = _3464;\n    }\n    if (_3471)\n    {\n        return 1.0;\n    }\n    int param = (int(_2363.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3484 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3485 = _3484.x;\n    if (_3485 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3494 = int(_3485 + 0.5);\n    int param_1 = _3494;\n    float4 _3498 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3494 + 1;\n    float4 _3503 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3506 = _3498.y;\n    if (_3506 > 0.0)\n    {\n        float _3523 = 1.0 - smoothstep(0.75 * _3506, _3506, length(world - _2363.fa_shadow_eye.xyz));\n        fade = _3523;\n        if (_3523 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3531 = _3498.x;\n    bool _3532 = _3531 > 2.5;\n    int face = 0;\n    bool _3536 = _3531 > 3.5;\n    bool _3548;\n    if (!_3536)\n    {\n        bool _3541 = !_3532;\n        bool _3547;\n        if (_3541)\n        {\n            _3547 = _3531 > 1.5;\n        }\n        else\n        {\n            _3547 = _3541;\n        }\n        _3548 = _3547;\n    }\n    else\n    {\n        _3548 = _3536;\n    }\n    if (_3548)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3562 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3568 = sqrt(1.0 - (_3562 * _3562));\n    int _3573 = int(_3498.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3532)\n    {\n        int param_4 = _3494 + 2;\n        float4 _3592 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3494 + 3) + face;\n        float4 _3599 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3599.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3610 = world - lpos;\n        float3 axis;\n        if (_3536)\n        {\n            int param_6 = face;\n            float3 param_7 = _3610;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3568;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3494 + 4;\n            float3 _3640 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3494 + 5;\n            float3 _3646 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3494 + 6;\n            float3 _3652 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3610, _3640), dot(_3610, _3646), dot(_3610, _3652));\n            float3 _3672 = float3(dot(n, _3640), dot(n, _3646), dot(n, _3652));\n            axis = _3672;\n            dq = _3672 * _3568;\n        }\n        planes = _3592.xy;\n        bool _3682 = q.z < _3592.x;\n        bool _3691;\n        if (!_3682)\n        {\n            _3691 = q.z > planes.y;\n        }\n        else\n        {\n            _3691 = _3682;\n        }\n        bool _3704;\n        if (!_3691)\n        {\n            _3704 = abs(q.x) > (_3592.w * q.z);\n        }\n        else\n        {\n            _3704 = _3691;\n        }\n        bool _3717;\n        if (!_3704)\n        {\n            _3717 = abs(q.y) > (_3592.w * q.z);\n        }\n        else\n        {\n            _3717 = _3704;\n        }\n        if (_3717)\n        {\n            return 1.0;\n        }\n        float _3724 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3503.xy, fast::min(sqrt(1.0 - (_3724 * _3724)) / fast::max(abs(dot(n, _3610)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3599.xy, _3592.w, 0.0);\n        int _3797 = clamp(int(floor(log2(fast::max(fast::max((_2363.fa_vsm_sel.x * dot(world - _2363.fa_shadow_eye.xyz, _2363.fa_shadow_fwd.xyz)) + _2363.fa_vsm_sel.y, 0.0) / fast::max(_3592.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3503.z)), int(_3599.z + 0.5), 5);\n        own = _3797;\n        bool _3802 = (_3573 == 2) && (_3797 < 5);\n        wide = _3802;\n        tries = _3802 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3811 = (_3494 + 2) + (face * 6);\n        int param_15 = _3811;\n        int param_16 = _3811 + 1;\n        int param_17 = _3811 + 3;\n        float4 _3825 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3811 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3811 + 5;\n        float4 _3834 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3846 = _3834.x * fast::max(dot(_3825, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3863 = fast::clamp(dot(n, _3825.xyz), -1.0, 1.0);\n        float _3882 = fast::min(sqrt(1.0 - (_3863 * _3863)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3825, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3885 = _3503.y;\n        float _3887;\n        if (_3885 > 0.0)\n        {\n            _3887 = _3885;\n        }\n        else\n        {\n            _3887 = 1.5 * _3846;\n        }\n        float4 _3907 = float4(world + (n * (_3887 * _3568)), 1.0);\n        float _3911 = dot(_3825, _3907);\n        if (_3911 < _3834.y)\n        {\n            return 1.0;\n        }\n        float2 _3928 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3907), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3907)) / float2(_3911);\n        uv = _3928;\n        bool _3933 = _3928.x < rect.x;\n        bool _3942;\n        if (!_3933)\n        {\n            _3942 = uv.x > rect.z;\n        }\n        else\n        {\n            _3942 = _3933;\n        }\n        bool _3951;\n        if (!_3942)\n        {\n            _3951 = uv.y < rect.y;\n        }\n        else\n        {\n            _3951 = _3942;\n        }\n        bool _3960;\n        if (!_3951)\n        {\n            _3960 = uv.y > rect.w;\n        }\n        else\n        {\n            _3960 = _3951;\n        }\n        if (_3960)\n        {\n            return 1.0;\n        }\n        float _3966 = _3503.x;\n        float _3968;\n        if (_3966 > 0.0)\n        {\n            _3968 = _3966;\n        }\n        else\n        {\n            _3968 = 1.5 * _3846;\n        }\n        z = float4(_3911 - (_3968 * (1.0 + (0.5 * _3882))), _3846, (_3846 * fast::min(_3882, 3.0)) * 0.5, 0.0);\n        planes = _3834.yz;\n    }\n    float s = -1.0;\n    int _4008;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4040;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3532)\n        {\n            if (wide)\n            {\n                _4008 = min((own + 2), 5);\n            }\n            else\n            {\n                _4008 = own;\n            }\n            int param_20 = _4008;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4029 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2363);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4029;\n            if (_4029 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4040 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4040 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3573;\n        float param_37 = _3498.w;\n        float param_38 = _4040;\n        float _4083 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _683, fa_shadow_smp, gl_FragCoord, _2363, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4083 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4083;\n        if (_3532)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4103;\n    if (s < 0.0)\n    {\n        _4103 = 1.0;\n    }\n    else\n    {\n        _4103 = mix(1.0, s, fade);\n    }\n    return _4103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5001 = _683.fa_ct_b.w > 0.5;\n    bool _5007;\n    if (_5001)\n    {\n        _5007 = _683.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5007 = _5001;\n    }\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = _2363.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        int param = (int(_2363.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5025 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5026 = _5025.z;\n        if (_5026 > 0.5)\n        {\n            traced = true;\n            float _5039 = dot(_683.fa_ct_fwd.xyz, world) + _683.fa_ct_fwd.w;\n            float _5045 = ((0.00200000009499490261077880859375 * _5039) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5051 = float4(world, 1.0);\n            float _5056 = dot(_683.fa_ct_vpw, _5051);\n            if (_5056 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5073 = float2(dot(_683.fa_ct_vpx, _5051), dot(_683.fa_ct_vpy, _5051)) / float2(_5056);\n                float _5078 = (_5073.x * 0.5) + 0.5;\n                float _5082;\n                if (_683.fa_ct_a.y > 0.5)\n                {\n                    _5082 = (_5073.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5082 = 0.5 - (_5073.y * 0.5);\n                }\n                bool _5098 = _5078 >= 0.0;\n                bool _5104;\n                if (_5098)\n                {\n                    _5104 = _5078 < 1.0;\n                }\n                else\n                {\n                    _5104 = _5098;\n                }\n                bool _5110;\n                if (_5104)\n                {\n                    _5110 = _5082 >= 0.0;\n                }\n                else\n                {\n                    _5110 = _5104;\n                }\n                bool _5116;\n                if (_5110)\n                {\n                    _5116 = _5082 < 1.0;\n                }\n                else\n                {\n                    _5116 = _5110;\n                }\n                if (_5116)\n                {\n                    int2 _5123 = int2(_683.fa_ct_a.zw);\n                    int2 _5134 = clamp(int2(float2(_5078, _5082) * _683.fa_ct_a.zw), int2(0), _5123 - int2(1));\n                    float _5138;\n                    if (_5026 < 1.5)\n                    {\n                        _5138 = 1.0;\n                    }\n                    else\n                    {\n                        _5138 = (_5026 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5153 = fa_screen_tex.read(uint2(_5134), 0);\n                    bool _5156 = _5153.w > 0.5;\n                    bool _5166;\n                    if (_5156)\n                    {\n                        _5166 = abs(_5039 - _5153.x) <= _5045;\n                    }\n                    else\n                    {\n                        _5166 = _5156;\n                    }\n                    if (_5166)\n                    {\n                        best = mod(floor(_5153.z / _5138), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5134 + int2(-1);\n                        int2 param_2 = _5123;\n                        float param_3 = _5039;\n                        float param_4 = _5045;\n                        float param_5 = _5138;\n                        float param_6 = best;\n                        float _5191 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5191;\n                        int2 param_7 = _5134 + int2(0, -1);\n                        int2 param_8 = _5123;\n                        float param_9 = _5039;\n                        float param_10 = _5045;\n                        float param_11 = _5138;\n                        float param_12 = _5191;\n                        float _5206 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5206;\n                        int2 param_13 = _5134 + int2(1, -1);\n                        int2 param_14 = _5123;\n                        float param_15 = _5039;\n                        float param_16 = _5045;\n                        float param_17 = _5138;\n                        float param_18 = _5206;\n                        float _5221 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5221;\n                        int2 param_19 = _5134 + int2(-1, 0);\n                        int2 param_20 = _5123;\n                        float param_21 = _5039;\n                        float param_22 = _5045;\n                        float param_23 = _5138;\n                        float param_24 = _5221;\n                        float _5236 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5236;\n                        int2 param_25 = _5134 + int2(1, 0);\n                        int2 param_26 = _5123;\n                        float param_27 = _5039;\n                        float param_28 = _5045;\n                        float param_29 = _5138;\n                        float param_30 = _5236;\n                        float _5251 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5251;\n                        int2 param_31 = _5134 + int2(-1, 1);\n                        int2 param_32 = _5123;\n                        float param_33 = _5039;\n                        float param_34 = _5045;\n                        float param_35 = _5138;\n                        float param_36 = _5251;\n                        float _5266 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5266;\n                        int2 param_37 = _5134 + int2(0, 1);\n                        int2 param_38 = _5123;\n                        float param_39 = _5039;\n                        float param_40 = _5045;\n                        float param_41 = _5138;\n                        float param_42 = _5266;\n                        float _5281 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5281;\n                        int2 param_43 = _5134 + int2(1);\n                        int2 param_44 = _5123;\n                        float param_45 = _5039;\n                        float param_46 = _5045;\n                        float param_47 = _5138;\n                        float param_48 = _5281;\n                        float _5296 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5296;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5299 = !traced;\n    bool _5306;\n    if (!_5299)\n    {\n        _5306 = _683.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5306 = _5299;\n    }\n    if (_5306)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5319 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _683, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2363, fa_shadow_tex);\n        m = _5319;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2363)\n{\n    float _2351;\n    if (i == 0)\n    {\n        _2351 = _2363.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2369;\n        if (i == 1)\n        {\n            _2369 = _2363.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2377;\n            if (i == 2)\n            {\n                _2377 = _2363.fa_shadow_split.z;\n            }\n            else\n            {\n                _2377 = _2363.fa_shadow_split.w;\n            }\n            _2369 = _2377;\n        }\n        _2351 = _2369;\n    }\n    return _2351;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2363)\n{\n    float _2667 = fast::max(_2363.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2672 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2678 = sqrt(1.0 - (_2672 * _2672));\n    float _2686 = fast::min(_2678 / fast::max(_2672, 0.20000000298023223876953125), 4.0);\n    float _2691;\n    if (_2363.fa_shadow_bias.y > 0.0)\n    {\n        _2691 = _2363.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2691 = 1.5 * _2363.fa_shadow_info[ci].x;\n    }\n    float4 _2716 = _2363.fa_shadow_mat[ci] * float4(world + (n * (_2691 * _2678)), 1.0);\n    rect = _2363.fa_shadow_rect[ci];\n    uv = _2716.xy;\n    z = float4(0.0);\n    float _2724 = _2716.x;\n    bool _2727 = _2724 < rect.x;\n    bool _2736;\n    if (!_2727)\n    {\n        _2736 = _2724 > rect.z;\n    }\n    else\n    {\n        _2736 = _2727;\n    }\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2716.y < rect.y;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2754;\n    if (!_2745)\n    {\n        _2754 = _2716.y > rect.w;\n    }\n    else\n    {\n        _2754 = _2745;\n    }\n    bool _2761;\n    if (!_2754)\n    {\n        _2761 = _2716.z > 1.0;\n    }\n    else\n    {\n        _2761 = _2754;\n    }\n    if (_2761)\n    {\n        return false;\n    }\n    float _2770;\n    if (_2363.fa_shadow_bias.x > 0.0)\n    {\n        _2770 = _2363.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2770 = 1.5 * _2363.fa_shadow_info[ci].x;\n    }\n    z = float4(_2716.z - ((_2770 * (1.0 + (0.5 * _2686))) / _2667), _2363.fa_shadow_info[ci].x, _2667, ((_2363.fa_shadow_info[ci].x * fast::min(_2686, 3.0)) * 0.5) / _2667);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2363)\n{\n    int param = (int(_2363.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2363)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2820 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2363);\n    int _2823 = entry & 3;\n    float _2826;\n    if (_2823 == 0)\n    {\n        _2826 = _2820.x;\n    }\n    else\n    {\n        float _2834;\n        if (_2823 == 1)\n        {\n            _2834 = _2820.y;\n        }\n        else\n        {\n            float _2842;\n            if (_2823 == 2)\n            {\n                _2842 = _2820.z;\n            }\n            else\n            {\n                _2842 = _2820.w;\n            }\n            _2834 = _2842;\n        }\n        _2826 = _2834;\n    }\n    return _2826;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2363)\n{\n    float _2869 = 0.125 * exp2(float(level0));\n    float _2875 = exp2(float(got - level0));\n    float _2898 = _2869 * _2875;\n    return float4(_2363.fa_vsm_win[got].xy + (floor((page + floor(((_2363.fa_vsm_win[level0].xy - _2363.fa_vsm_win[got].xy) / float2(_2869)) + float2(0.5))) / float2(_2875)) * _2898), _2898, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2363)\n{\n    float _2917 = 0.125 * exp2(float(level0));\n    float2 _2926 = floor((at - _2363.fa_vsm_win[level0].xy) / float2(_2917));\n    float _2928 = _2926.x;\n    bool _2929 = _2928 < 0.0;\n    bool _2936;\n    if (!_2929)\n    {\n        _2936 = _2926.y < 0.0;\n    }\n    else\n    {\n        _2936 = _2929;\n    }\n    bool _2943;\n    if (!_2936)\n    {\n        _2943 = _2928 >= 64.0;\n    }\n    else\n    {\n        _2943 = _2936;\n    }\n    bool _2950;\n    if (!_2943)\n    {\n        _2950 = _2926.y >= 64.0;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _2966 = (int2(_2363.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2926)) & int2(63);\n    int param = level0;\n    int param_1 = (_2966.y * 64) + _2966.x;\n    float _2978 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2363);\n    if (_2978 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2990 = (int(_2978 + 0.5) >> 14) & 15;\n    if (_2990 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _2990;\n        float2 param_4 = _2926;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2363).xyz, _2978);\n    }\n    return float4(_2363.fa_vsm_win[level0].xy + (_2926 * _2917), _2917, _2978);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2363)\n{\n    int _3027 = int(found.w + 0.5);\n    int _3035 = (_3027 & 16383) - 1;\n    int _3041 = int(_2363.fa_vsm_az.w + 0.5);\n    float _3045 = found.z * 0.0078125;\n    float _3050;\n    if (_2363.fa_shadow_bias.y > 0.0)\n    {\n        _3050 = _2363.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3050 = found.z * 0.01171875;\n    }\n    float _3063 = _3050 * b.z;\n    int _3089 = _3035 / _3041;\n    float2 _3100 = float2(float(_3035 - (_3089 * _3041)), float(_3089)) * 136.0;\n    uv = ((_3100 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3063)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2363.fa_vsm_atlas.xy;\n    rect = float4((_3100 + float2(0.5)) / _2363.fa_vsm_atlas.xy, (_3100 + float2(135.5)) / _2363.fa_vsm_atlas.xy);\n    float _3134 = fast::max(_2363.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3139;\n    if (_2363.fa_shadow_bias.x > 0.0)\n    {\n        _3139 = _2363.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3139 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3063)) - _2363.fa_vsm_ax.w) * _2363.fa_vsm_ay.w, 0.0, 1.0) - ((_3139 * (1.0 + (0.5 * b.w))) / _3134), _3045, _3134, ((_3045 * fast::min(b.w, 3.0)) * 0.5) / _3134);\n    fa_vsm_fresh = float(_3027 >> 18);\n    return (_3027 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex)\n{\n    if (_683.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4123 = int(_2363.fa_shadow_cfg.x + 0.5);\n    if (_4123 < 1)\n    {\n        return 1.0;\n    }\n    bool _4132 = _2363.fa_shadow_lcfg.y > 0.5;\n    float _4142 = dot(world - _2363.fa_shadow_eye.xyz, _2363.fa_shadow_fwd.xyz);\n    float _4145;\n    if (_4132)\n    {\n        _4145 = _2363.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4123 - 1;\n        _4145 = fa_shadow_split_at(param, _2363);\n    }\n    if (_4142 > _4145)\n    {\n        return 1.0;\n    }\n    int _4167 = int(_2363.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4132)\n    {\n        int _4184 = int(_2363.fa_vsm_sel.w + 0.5);\n        float _4199 = log2(fast::max(((_2363.fa_vsm_sel.x * _4142) + _2363.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2363.fa_vsm_sel.z;\n        int _4204 = clamp(int(floor(_4199)), 0, _4184);\n        own = _4204;\n        if (((_2363.fa_shadow_cfg.y > 0.0) && (_4199 > 0.0)) && (_4204 < _4184))\n        {\n            t = fast::clamp((fract(_4199) - (1.0 - _2363.fa_shadow_cfg.y)) / _2363.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4229 = (_4167 == 2) && (own < _4184);\n        wide = _4229;\n        int _4231;\n        if (_4229)\n        {\n            _4231 = min((own + 2), _4184);\n        }\n        else\n        {\n            _4231 = own;\n        }\n        m = _4231;\n        end = _4184 + 1;\n        tries = _4184 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4247 = _4123 > 1;\n        bool _4254;\n        if (_4247)\n        {\n            _4254 = _4142 > _2363.fa_shadow_split.x;\n        }\n        else\n        {\n            _4254 = _4247;\n        }\n        if (_4254)\n        {\n            m = 1;\n        }\n        bool _4258 = _4123 > 2;\n        bool _4265;\n        if (_4258)\n        {\n            _4265 = _4142 > _2363.fa_shadow_split.y;\n        }\n        else\n        {\n            _4265 = _4258;\n        }\n        if (_4265)\n        {\n            m = 2;\n        }\n        bool _4269 = _4123 > 3;\n        bool _4276;\n        if (_4269)\n        {\n            _4276 = _4142 > _2363.fa_shadow_split.z;\n        }\n        else\n        {\n            _4276 = _4269;\n        }\n        if (_4276)\n        {\n            m = 3;\n        }\n        int _4280 = min(_4123, 4);\n        end = _4280;\n        tries = _4280;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4132)\n    {\n        pa = float4(dot(world, _2363.fa_vsm_ax.xyz), dot(world, _2363.fa_vsm_ay.xyz), dot(n, _2363.fa_vsm_ax.xyz), dot(n, _2363.fa_vsm_ay.xyz));\n        float _4316 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4322 = sqrt(1.0 - (_4316 * _4316));\n        pb = float4(dot(world, _2363.fa_vsm_az.xyz), dot(n, _2363.fa_vsm_az.xyz), _4322, fast::min(_4322 / fast::max(_4316, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4415;\n    int _4486;\n    float _4514;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4132)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4369 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2363);\n            float _4371 = _4369.w;\n            bool _4372 = _4371 >= 0.0;\n            has = _4372;\n            none = (_4371 > (-1.5)) && (!_4372);\n            if (_4372)\n            {\n                float4 param_3 = _4369;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4392 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2363);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4392;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4408 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2363);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4408;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4415 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4415 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4167;\n            float param_25 = _2363.fa_shadow_cfg.w;\n            float param_26 = _4415;\n            float _4457 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _683, fa_shadow_smp, gl_FragCoord, _2363, fa_shadow_tex);\n            v = _4457;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4486 = end;\n            }\n            else\n            {\n                _4486 = m + 1;\n            }\n            m = _4486;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4132)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2363.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4514 = fa_shadow_split_at(param_27, _2363);\n                }\n                else\n                {\n                    _4514 = _2363.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4533 = _2363.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2363) - _4514, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4142 - (fa_shadow_split_at(param_29, _2363) - _4533)) / _4533, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4132)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4132)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4582 = fast::max(_2363.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2363.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4142 - (_2363.fa_shadow_split.x - _4582)) / _4582, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4603;\n        if ((found + 1) < _4123)\n        {\n            _4603 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4603 = 1.0;\n        }\n        s = mix(s, _4603, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4775 = _683.fa_ct_b.y > 0.5;\n    bool _4781;\n    if (_4775)\n    {\n        _4781 = _683.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4781 = _4775;\n    }\n    if (_4781)\n    {\n        float _4795 = dot(_683.fa_ct_fwd.xyz, fa_world_pos) + _683.fa_ct_fwd.w;\n        float4 _4803 = float4(fa_world_pos, 1.0);\n        float _4809 = dot(_683.fa_ct_vpw, _4803);\n        if (_4809 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4828 = float2(dot(_683.fa_ct_vpx, _4803), dot(_683.fa_ct_vpy, _4803)) / float2(_4809);\n            float _4833 = (_4828.x * 0.5) + 0.5;\n            float _4837;\n            if (_683.fa_ct_a.y > 0.5)\n            {\n                _4837 = (_4828.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4837 = 0.5 - (_4828.y * 0.5);\n            }\n            bool _4853 = _4833 >= 0.0;\n            bool _4859;\n            if (_4853)\n            {\n                _4859 = _4833 < 1.0;\n            }\n            else\n            {\n                _4859 = _4853;\n            }\n            bool _4865;\n            if (_4859)\n            {\n                _4865 = _4837 >= 0.0;\n            }\n            else\n            {\n                _4865 = _4859;\n            }\n            bool _4871;\n            if (_4865)\n            {\n                _4871 = _4837 < 1.0;\n            }\n            else\n            {\n                _4871 = _4865;\n            }\n            if (_4871)\n            {\n                float4 _4896 = fa_screen_tex.read(uint2(clamp(int2(float2(_4833, _4837) * _683.fa_ct_a.zw), int2(0), int2(_683.fa_ct_a.zw) - int2(1))), 0);\n                bool _4899 = _4896.w > 0.5;\n                bool _4915;\n                if (_4899)\n                {\n                    _4915 = abs(_4795 - _4896.x) <= (((0.00200000009499490261077880859375 * _4795) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4915 = _4899;\n                }\n                if (_4915)\n                {\n                    rt_hit = true;\n                    rt_vis = _4896.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4922 = !rt_hit;\n    bool _4929;\n    if (!_4922)\n    {\n        _4929 = _683.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4929 = _4922;\n    }\n    if (_4929)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4938 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _683, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2363, fa_shadow_tex);\n        sun = _4938;\n    }\n    if (rt_hit)\n    {\n        float _4945;\n        if (_683.fa_ct_b.z > 0.5)\n        {\n            _4945 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4945 = rt_vis;\n        }\n        return _4945;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_screen_tex)\n{\n    bool _6754 = _683.fa_ct_a.x < 0.5;\n    bool _6761;\n    if (!_6754)\n    {\n        _6761 = _2363.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6761 = _6754;\n    }\n    if (_6761)\n    {\n        return 1.0;\n    }\n    int param = (int(_2363.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6774 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6775 = _6774.y;\n    float len = _6775;\n    if (_6775 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6785 = _683.fa_stereo_px.x > 0.0;\n    bool _6793;\n    if (_6785)\n    {\n        _6793 = gl_FragCoord.x >= _683.fa_stereo_px.x;\n    }\n    else\n    {\n        _6793 = _6785;\n    }\n    float4 _6794;\n    if (_6793)\n    {\n        _6794 = _683.fa_camera_pos_r;\n    }\n    else\n    {\n        _6794 = _683.fa_camera_pos;\n    }\n    float _6805 = length(world - _6794.xyz);\n    float _6814 = 1.0 - smoothstep(0.5 * _683.fa_ct_b.x, _683.fa_ct_b.x, _6805);\n    if (_6814 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6820 = len;\n    float _6823 = fast::min(_6820, 0.89999997615814208984375 * dist);\n    len = _6823;\n    float _6828 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6805);\n    float _6833 = _6828 + (0.5 * _6823);\n    float3 _6839 = world + (gn * _6828);\n    float _6841 = fa_shadow_noise(_683, gl_FragCoord);\n    float occ = 0.0;\n    float _6902;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6856 = (float(k) + _6841) * 0.083333335816860198974609375;\n        float3 _6864 = _6839 + (l * (_6856 * len));\n        float4 _6870 = float4(_6864, 1.0);\n        float _6875 = dot(_683.fa_ct_vpw, _6870);\n        if (_6875 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6893 = float2(dot(_683.fa_ct_vpx, _6870), dot(_683.fa_ct_vpy, _6870)) / float2(_6875);\n        float _6897 = _6893.x * 0.5;\n        float _6898 = _6897 + 0.5;\n        if (_683.fa_ct_a.y > 0.5)\n        {\n            _6902 = (_6893.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6902 = 0.5 - (_6893.y * 0.5);\n        }\n        bool _6918 = _6898 < 0.0;\n        bool _6925;\n        if (!_6918)\n        {\n            _6925 = _6898 >= 1.0;\n        }\n        else\n        {\n            _6925 = _6918;\n        }\n        bool _6932;\n        if (!_6925)\n        {\n            _6932 = _6902 < 0.0;\n        }\n        else\n        {\n            _6932 = _6925;\n        }\n        bool _6939;\n        if (!_6932)\n        {\n            _6939 = _6902 >= 1.0;\n        }\n        else\n        {\n            _6939 = _6932;\n        }\n        if (_6939)\n        {\n            break;\n        }\n        float4 _6963 = fa_screen_tex.read(uint2(clamp(int2(float2(_6898, _6902) * _683.fa_ct_a.zw), int2(0), int2(_683.fa_ct_a.zw) - int2(1))), 0);\n        if (_6963.w < 0.5)\n        {\n            continue;\n        }\n        float _6981 = (dot(_683.fa_ct_fwd.xyz, _6864) + _683.fa_ct_fwd.w) - _6963.x;\n        if ((_6981 > _6828) && (_6981 < _6833))\n        {\n            occ = fast::max(occ, (1.0 - (_6856 * _6856)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6898, 0.5 - _6897), fast::min(_6902, 1.0 - _6902))));\n        }\n    }\n    return 1.0 - (occ * _6814);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7148 = fa_baked_keep(param, _683, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7148 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _683, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7174 = fa_light_sample_n(param_2, param_3, param_4, _683, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _10415 = _7174.color;\n    float _10416 = _7174.attenuation;\n    float _10417 = _7174.shadow;\n    bool _7178 = shadow_always || fa_light_is_area;\n    bool _7185;\n    if (!_7178)\n    {\n        _7185 = _2363.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _7185 = _7178;\n    }\n    bool _7194;\n    if (!_7185)\n    {\n        _7194 = dot(seen, _7174.direction) > 0.0;\n    }\n    else\n    {\n        _7194 = _7185;\n    }\n    bool _7203;\n    if (!_7194)\n    {\n        _7203 = dot(coat, _7174.direction) > 0.0;\n    }\n    else\n    {\n        _7203 = _7194;\n    }\n    bool _7210;\n    if (_7203)\n    {\n        _7210 = _7174.type == 0;\n    }\n    else\n    {\n        _7210 = _7203;\n    }\n    if (_7210 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7174.direction;\n        float _7221 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _683, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2363, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10417 = _7221;\n        _10415 *= _7221;\n    }\n    else\n    {\n        bool _7236;\n        if (_7203)\n        {\n            _7236 = _7174.type != 0;\n        }\n        else\n        {\n            _7236 = _7203;\n        }\n        bool _7242;\n        if (_7236)\n        {\n            _7242 = _10416 > 0.0;\n        }\n        else\n        {\n            _7242 = _7236;\n        }\n        if (_7242)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _683);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7174.direction;\n            float _7261 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _683, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2363, fa_shadow_tex, fa_screen_tex);\n            _10417 = _7261;\n            _10415 *= _7261;\n        }\n    }\n    bool _7275;\n    if (_7203)\n    {\n        _7275 = _683.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _7275 = _7203;\n    }\n    bool _7281;\n    if (_7275)\n    {\n        _7281 = _10416 > 0.0;\n    }\n    else\n    {\n        _7281 = _7275;\n    }\n    if (_7281)\n    {\n        float _7288;\n        if (_7174.type == 0)\n        {\n            _7288 = 1000000000.0;\n        }\n        else\n        {\n            _7288 = _7174._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7174.direction;\n        float param_18 = _7288;\n        float _7306 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _683, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2363, fa_screen_tex);\n        _10417 *= _7306;\n        _10415 *= _7306;\n    }\n    float _7319 = _10416;\n    float _7320 = _7319 * _7148;\n    _10416 = _7320;\n    float3 _7324 = _10415;\n    float3 _7325 = _7324 * _7148;\n    _10415 = _7325;\n    return LightSample{ _7174.direction, _7325, _7320, _10417, _7174._distance, _7174.type };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& n, thread const SurfaceInput& i, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _7336 = n < 0;\n    bool _7343;\n    if (!_7336)\n    {\n        _7343 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _7343 = _7336;\n    }\n    if (_7343)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param, _683, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7365 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _683, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2363, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_lm);\n    return _7365;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5991 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5999 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6002 = int(_5991);\n    int _6005 = int(_5999);\n    float _6015 = _5999 - float(_6005);\n    int _6070 = (_6002 * 9) + _6005;\n    int _6090 = ((_6002 + 1) * 9) + _6005;\n    return mix(mix(_6066[_6070], _6066[_6070 + 1], _6015), mix(_6066[_6090], _6066[_6090 + 1], _6015), _5991 - float(_6002));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10246 = false;\n    float _10247 = 1.0;\n    float _10248 = 1.0;\n    float _10249 = 1.0;\n    float _10250 = 0.0;\n    float _10251 = 0.0;\n    float _10252 = 0.0;\n    float _10253 = 0.0;\n    float _10255 = 1.0;\n    bool _10256 = false;\n    float3 _10257 = float3(0.0);\n    float _10258 = 1.0;\n    float _10259 = 1.0;\n    float _10260 = 1.0;\n    float _10261 = 0.0;\n    float _10262 = 0.0;\n    float3 _10263 = float3(1.0, 0.0, 0.0);\n    float3 _10264 = float3(0.0, 0.0, 1.0);\n    float _10265 = 1.0;\n    float _10266 = 1.0;\n    bool _10267 = false;\n    float _10268 = 0.0;\n    float3 _10269 = float3(1.0, 0.0, 0.0);\n    float _10270 = 0.0;\n    float _10271 = 0.0;\n    float3 _10272 = float3(1.0);\n    float _10273 = 0.0;\n    float _6149 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6153 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6158 = (_6149 != 1.0) || (_6153 != 1.5);\n    bool _6166;\n    if (!_6158)\n    {\n        _6166 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6166 = _6158;\n    }\n    if (_6166)\n    {\n        float _6174 = (_6153 - 1.0) / (_6153 + 1.0);\n        f0 = mix(fast::min(float3(_6174 * _6174) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6149, s.albedo, float3(metallic));\n        _10247 = mix(_6149, 1.0, metallic);\n        _10246 = true;\n    }\n    float _6201 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6201 > 0.0)\n    {\n        float _6209 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10250 = _6201;\n        _10251 = _6209;\n        float _6216 = _6209 * _6209;\n        _10252 = _6216;\n        _10253 = _6216 * _6216;\n        float _6228 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10255 = _6228;\n        _10248 = 1.0 - (_6201 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6228, 0.0, 1.0), 5.0))));\n        _10246 = true;\n    }\n    float3 _6247 = fast::max(s.sheen_color, float3(0.0));\n    float _6256 = fast::max(_6247.x, fast::max(_6247.y, _6247.z));\n    if (_6256 > 0.0)\n    {\n        float _6264 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10256 = true;\n        _10257 = _6247;\n        _10258 = _6264;\n        _10259 = _6264 * _6264;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6264;\n        float _6281 = fa_sheen_albedo(param, param_1);\n        _10261 = _6281;\n        _10260 = 1.0 - fast::min(_6256 * _6281, 1.0);\n        _10246 = true;\n    }\n    _10249 = _10248 * _10260;\n    float _6300 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6300 != 0.0)\n    {\n        float3 _6315 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6315;\n        if (dot(_6315, _6315) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6331 = t;\n        float3 _6332 = fast::normalize(_6331);\n        t = _6332;\n        float3 _6357 = fast::normalize((_6332 * cos(s.anisotropy_rotation)) + ((cross(n, _6332) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10263 = _6357;\n        _10264 = cross(n, _6357);\n        float _6367 = roughness * roughness;\n        float _6373 = mix(_6367, 1.0, _6300 * _6300);\n        bool _6375 = _6300 > 0.0;\n        _10265 = _6375 ? _6373 : _6367;\n        _10266 = _6375 ? _6367 : _6373;\n        _10262 = _6300;\n        _10246 = true;\n    }\n    float _6392 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6392 > 0.0)\n    {\n        float3 _6407 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6407;\n        if (dot(_6407, _6407) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6422 = t_1;\n        float3 _6423 = fast::normalize(_6422);\n        t_1 = _6423;\n        float3 _6432 = cross(n, _6423) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10269 = fast::normalize((t_1 * s.hair_flow.x) + (_6432 * s.hair_flow.y));\n        }\n        else\n        {\n            _10269 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6432 * sin(s.anisotropy_rotation)));\n        }\n        _10267 = true;\n        _10268 = _6392;\n        _10270 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10271 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10272 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10273 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6392;\n        _10246 = true;\n    }\n    return FaLayers{ short(_10246), _10247, _10248, _10249, _10250, _10251, _10252, _10253, i.world_normal, _10255, short(_10256), _10257, _10258, _10259, _10260, _10261, _10262, _10263, _10264, _10265, _10266, short(_10267), _10268, _10269, _10270, _10271, _10272, _10273 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5955 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5958 = _5955.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5958 * _5958, exp2((-9.27999973297119140625) * ndv)) * _5958) + _5955.y)) + _5955.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5536 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5543 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5550 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5556 = dot(bx.xyz, d);\n    float _5560 = dot(by.xyz, d);\n    float _5564 = dot(bz.xyz, d);\n    float _5570;\n    if (_5556 > 9.9999999747524270787835121154785e-07)\n    {\n        _5570 = (1.0 - _5536) / _5556;\n    }\n    else\n    {\n        float _5584;\n        if (_5556 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5584 = ((-1.0) - _5536) / _5556;\n        }\n        else\n        {\n            _5584 = 1000000015047466219876688855040.0;\n        }\n        _5570 = _5584;\n    }\n    float tx = _5570;\n    float _5601;\n    if (_5560 > 9.9999999747524270787835121154785e-07)\n    {\n        _5601 = (1.0 - _5543) / _5560;\n    }\n    else\n    {\n        float _5614;\n        if (_5560 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5614 = ((-1.0) - _5543) / _5560;\n        }\n        else\n        {\n            _5614 = 1000000015047466219876688855040.0;\n        }\n        _5601 = _5614;\n    }\n    float ty = _5601;\n    float _5630;\n    if (_5564 > 9.9999999747524270787835121154785e-07)\n    {\n        _5630 = (1.0 - _5550) / _5564;\n    }\n    else\n    {\n        float _5643;\n        if (_5564 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5643 = ((-1.0) - _5550) / _5564;\n        }\n        else\n        {\n            _5643 = 1000000015047466219876688855040.0;\n        }\n        _5630 = _5643;\n    }\n    float _5655 = tx;\n    float _5658 = (_5655 > 0.0) ? _5655 : 1000000015047466219876688855040.0;\n    tx = _5658;\n    float _5659 = ty;\n    float _5662 = (_5659 > 0.0) ? _5659 : 1000000015047466219876688855040.0;\n    ty = _5662;\n    float _5672 = fast::min(_5658, fast::min(_5662, (_5630 > 0.0) ? _5630 : 1000000015047466219876688855040.0));\n    if (_5672 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _5688 = (fa_world_pos + (d * _5672)) - posw.xyz;\n    float3 _5693;\n    if (dot(_5688, _5688) > 1.0000000133514319600180897396058e-10)\n    {\n        _5693 = fast::normalize(_5688);\n    }\n    else\n    {\n        _5693 = d;\n    }\n    return _5693;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5350 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5353 = _5350.x;\n    float _5355 = _5350.z;\n    float2 e = float2(_5353, _5355);\n    if (_5350.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5355)) * ((_5353 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5353)) * ((_5355 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5402;\n    if (lv == 0)\n    {\n        _5402 = 0.0;\n    }\n    else\n    {\n        _5402 = res + 2.0;\n    }\n    float _5412;\n    if (lv == 0)\n    {\n        _5412 = 0.0;\n    }\n    else\n    {\n        _5412 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5402, _5412)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5458;\n    if (res > 64.5)\n    {\n        _5458 = 5.0;\n    }\n    else\n    {\n        _5458 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5473 = fast::clamp(rough, 0.0, 1.0) * (_5458 - 1.0);\n    int _5480 = int(fast::min(floor(_5473), _5458 - 2.0));\n    float _5485 = _5473 - float(_5480);\n    float3 param = d;\n    float2 _5489 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5480;\n    float2 param_4 = _5489;\n    float3 _5499 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5485 < 0.00200000009499490261077880859375)\n    {\n        return _5499;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5480 + 1;\n    float2 param_8 = _5489;\n    return mix(_5499, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5485));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _683)\n{\n    return 1.0 + (3.0 * fast::clamp(_683.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _683, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5719 = (1.0 - _683.fa_rpa_tile.w) - _683.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _5723 = _5719 > 0.0005000000237487256526947021484375;\n    bool _5729;\n    if (_5723)\n    {\n        _5729 = _683.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _5729 = _5723;\n    }\n    if (_5729)\n    {\n        float _5735 = rough * rough;\n        float _5764 = 0.60000002384185791015625 * _5735;\n        outc = mix(mix(_683.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_683.fa_env_horizon.xyz, _683.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _5735)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _5764, 0.0500000007450580596923828125 + _5764, d.y))), ((_683.fa_env_sky.xyz + _683.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_5735 * 0.60000002384185791015625)) * _5719;\n    }\n    float4 _5829;\n    float4 _5850;\n    float4 _5864;\n    float4 _5878;\n    float4 _5892;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _683.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _5719;\n        bool _5819;\n        if (_5723)\n        {\n            _5819 = _683.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _5819 = _5723;\n        }\n        bool run = _5819;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5829 = _683.fa_rpa_tile;\n            }\n            else\n            {\n                _5829 = _683.fa_rpb_tile;\n            }\n            origin = _5829.xy;\n            res = _5829.z;\n            wgt = _5829.w;\n            run = _5829.w > 0.0;\n            if (t == 1)\n            {\n                _5850 = _683.fa_rpa_pos;\n            }\n            else\n            {\n                _5850 = _683.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5864 = _683.fa_rpa_bx;\n            }\n            else\n            {\n                _5864 = _683.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5878 = _683.fa_rpa_by;\n            }\n            else\n            {\n                _5878 = _683.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5892 = _683.fa_rpa_bz;\n            }\n            else\n            {\n                _5892 = _683.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5850;\n                float4 param_2 = _5864;\n                float4 param_3 = _5878;\n                float4 param_4 = _5892;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_683);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _683, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6511 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6511, _6511) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6511), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _6539;\n            if (L.aniso >= 0.0)\n            {\n                _6539 = L.b;\n            }\n            else\n            {\n                _6539 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_6539, v), _6539), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6570 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6570.x) + (float3(L.f90) * _6570.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6640 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _6640.x) + _6640.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _683, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _683, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6701 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _6705 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _6716 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6716;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6701;\n    float param_5 = _6705;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_6701));\n    FaLayers _6733 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6733;\n    float3 param_8 = _6716;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6705;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _683, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _683, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2363, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _7485)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(fa_cl_ndir, fa_cl_local); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7434 = fa_light_unshadowed(param, param_1, _683, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _7442 = dot(_7434.color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7442 > bestPower)\n        {\n            bestPower = _7442;\n            best = n;\n        }\n    }\n    float3 lit = (_683.fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7471 = fa_light(param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _683, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2363, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _7479;\n        if (dot(s.normal, _7471.direction) > 0.5)\n        {\n            _7479 = 1.0;\n        }\n        else\n        {\n            _7479 = _7485.dark;\n        }\n        lit += ((s.albedo * _7471.color) * _7479);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5, _683, fa_env_smp, fa_world_pos, fa_probe_atlas) * _7485.skyAmount);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2363)\n{\n    if (_2363.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2363.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4647 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4650;\n            if (_4647 == 0)\n            {\n                _4650 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4658;\n                if (_4647 == 1)\n                {\n                    _4658 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4666;\n                    if (_4647 == 2)\n                    {\n                        _4666 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4674;\n                        if (_4647 == 3)\n                        {\n                            _4674 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4674 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4647 == 4));\n                        }\n                        _4666 = _4674;\n                    }\n                    _4658 = _4666;\n                }\n                _4650 = _4658;\n            }\n            paint = mix(_4650, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4706 = int(_2363.fa_shadow_cfg.x + 0.5);\n    float _4716 = dot(world - _2363.fa_shadow_eye.xyz, _2363.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4719 = _4706 > 0;\n    bool _4728;\n    if (_4719)\n    {\n        int param = _4706 - 1;\n        _4728 = _4716 <= fa_shadow_split_at(param, _2363);\n    }\n    else\n    {\n        _4728 = _4719;\n    }\n    if (_4728)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4732 = _4706 > 1;\n        bool _4739;\n        if (_4732)\n        {\n            _4739 = _4716 > _2363.fa_shadow_split.x;\n        }\n        else\n        {\n            _4739 = _4732;\n        }\n        if (_4739)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4743 = _4706 > 2;\n        bool _4750;\n        if (_4743)\n        {\n            _4750 = _4716 > _2363.fa_shadow_split.y;\n        }\n        else\n        {\n            _4750 = _4743;\n        }\n        if (_4750)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4754 = _4706 > 3;\n        bool _4761;\n        if (_4754)\n        {\n            _4761 = _4716 > _2363.fa_shadow_split.z;\n        }\n        else\n        {\n            _4761 = _4754;\n        }\n        if (_4761)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _7964 = int2(frag) & int2(3);\n    int _7967 = _7964.x;\n    int _7970 = _7964.y;\n    int _7971 = _7970 & 1;\n    int _7984 = _7970 >> 1;\n    return (float((4 * ((2 * ((_7967 & 1) ^ _7971)) + _7971)) + ((2 * ((_7967 >> 1) ^ _7984)) + _7984)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _683, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8007 = _683.fa_retro.z > 0.5;\n    if (_8007)\n    {\n        float3 param = c;\n        float3 _8012 = fa_linear_to_srgb(param);\n        c = _8012;\n    }\n    float _8017 = exp2(_683.fa_retro.x) - 1.0;\n    float _8022;\n    if (_683.fa_retro.y > 0.5)\n    {\n        float _8032;\n        if (gl_FragCoord.x >= _683.fa_stereo_px.x)\n        {\n            _8032 = _683.fa_stereo_px.x;\n        }\n        else\n        {\n            _8032 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8032, 0.0);\n        _8022 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8022 = 0.5;\n    }\n    c = floor((c * _8017) + float3(_8022)) / float3(_8017);\n    if (_8007)\n    {\n        float3 param_2 = c;\n        float3 _8062 = fa_srgb_to_linear(param_2);\n        c = _8062;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _683 [[buffer(1)]], constant fa_material& _7485 [[buffer(5)]], constant fa_shadows& _2363 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_decal_tex [[texture(9)]], texture2d<float> fa_screen_tex [[texture(10)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _10017 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10017 = -_10017;\n    }\n    float2 param = in.fa_uv;\n    float2 _9585 = fa_retro_uv(param, _683, gl_FragCoord);\n    bool _9592 = _683.fa_stereo_px.x > 0.0;\n    bool _9600;\n    if (_9592)\n    {\n        _9600 = gl_FragCoord.x >= _683.fa_stereo_px.x;\n    }\n    else\n    {\n        _9600 = _9592;\n    }\n    float4 _9601;\n    if (_9600)\n    {\n        _9601 = _683.fa_camera_pos_r;\n    }\n    else\n    {\n        _9601 = _683.fa_camera_pos;\n    }\n    float3 _9613 = fast::normalize(_9601.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _683, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10017, in.fa_world_tangent, _9585, in.fa_vertex_color, _9613, short(gl_FrontFacing) };\n    Surface _9621 = fa_standard_surface(param_2, _683, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10048 = _9621.albedo;\n    float _10049 = _9621.alpha;\n    float3 _10050 = _9621.normal;\n    float _10051 = _9621.metallic;\n    float _10052 = _9621.roughness;\n    float _10053 = _9621.occlusion;\n    float3 _10054 = _9621.emission;\n    float _10055 = _9621.clearcoat;\n    float _10056 = _9621.clearcoat_roughness;\n    float3 _10057 = _9621.sheen_color;\n    float _10058 = _9621.sheen_roughness;\n    float _10059 = _9621.anisotropy;\n    float _10060 = _9621.anisotropy_rotation;\n    float _10061 = _9621.specular;\n    float _10062 = _9621.ior;\n    float3 _10063 = _9621.specular_color;\n    float _10064 = _9621.transmission;\n    float _10065 = _9621.thickness;\n    float3 _10066 = _9621.attenuation_color;\n    float _10067 = _9621.attenuation_distance;\n    float _10068 = _9621.hair;\n    float _10069 = _9621.hair_shift;\n    float _10070 = _9621.hair_secondary_shift;\n    float3 _10071 = _9621.hair_secondary_color;\n    float _10072 = _9621.hair_wrap;\n    float2 _10073 = _9621.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10017, in.fa_world_tangent, _9585, in.fa_vertex_color, _9613, short(gl_FrontFacing) };\n    Surface param_4 = _9621;\n    surface(param_3, param_4);\n    _10048 = param_4.albedo;\n    _10049 = param_4.alpha;\n    _10050 = param_4.normal;\n    _10051 = param_4.metallic;\n    _10052 = param_4.roughness;\n    _10053 = param_4.occlusion;\n    _10054 = param_4.emission;\n    _10055 = param_4.clearcoat;\n    _10056 = param_4.clearcoat_roughness;\n    _10057 = param_4.sheen_color;\n    _10058 = param_4.sheen_roughness;\n    _10059 = param_4.anisotropy;\n    _10060 = param_4.anisotropy_rotation;\n    _10061 = param_4.specular;\n    _10062 = param_4.ior;\n    _10063 = param_4.specular_color;\n    _10064 = param_4.transmission;\n    _10065 = param_4.thickness;\n    _10066 = param_4.attenuation_color;\n    _10067 = param_4.attenuation_distance;\n    _10068 = param_4.hair;\n    _10069 = param_4.hair_shift;\n    _10070 = param_4.hair_secondary_shift;\n    _10071 = param_4.hair_secondary_color;\n    _10072 = param_4.hair_wrap;\n    _10073 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10017;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _683, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10048 = param_7;\n    _10050 = param_8;\n    if (_683.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073 };\n        float3 param_10 = _10017;\n        fa_apply_weather(param_9, param_10, fa_footprint, _683, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _10048 = param_9.albedo;\n        _10049 = param_9.alpha;\n        _10050 = param_9.normal;\n        _10051 = param_9.metallic;\n        _10052 = param_9.roughness;\n        _10053 = param_9.occlusion;\n        _10054 = param_9.emission;\n        _10055 = param_9.clearcoat;\n        _10056 = param_9.clearcoat_roughness;\n        _10057 = param_9.sheen_color;\n        _10058 = param_9.sheen_roughness;\n        _10059 = param_9.anisotropy;\n        _10060 = param_9.anisotropy_rotation;\n        _10061 = param_9.specular;\n        _10062 = param_9.ior;\n        _10063 = param_9.specular_color;\n        _10064 = param_9.transmission;\n        _10065 = param_9.thickness;\n        _10066 = param_9.attenuation_color;\n        _10067 = param_9.attenuation_distance;\n        _10068 = param_9.hair;\n        _10069 = param_9.hair_shift;\n        _10070 = param_9.hair_secondary_shift;\n        _10071 = param_9.hair_secondary_color;\n        _10072 = param_9.hair_wrap;\n        _10073 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_683.fa_emissive.w > 0.5)\n    {\n        result = _10048;\n    }\n    else\n    {\n        float3 _9672 = _10050;\n        float3 _9673 = fast::normalize(_9672);\n        _10050 = _9673;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _10017, in.fa_world_tangent, _9585, in.fa_vertex_color, _9613, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _10048, _10049, _9673, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073 };\n        float3 _9684 = lighting(param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _683, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2363, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _7485);\n        result = _9684;\n    }\n    float3 _9688 = result;\n    float3 _9689 = _9688 + _10054;\n    result = _9689;\n    float3 param_13 = _9689;\n    float3 param_14 = in.fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14, fa_vsm_level, fa_vsm_fresh, _2363);\n    bool _9698 = _683.fa_fog.w > 0.0;\n    bool _9705;\n    if (!_9698)\n    {\n        _9705 = _683.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _9705 = _9698;\n    }\n    if (_9705)\n    {\n        bool _9721;\n        if (_9592)\n        {\n            _9721 = gl_FragCoord.x >= _683.fa_stereo_px.x;\n        }\n        else\n        {\n            _9721 = _9592;\n        }\n        float4 _9722;\n        if (_9721)\n        {\n            _9722 = _683.fa_camera_pos_r;\n        }\n        else\n        {\n            _9722 = _683.fa_camera_pos;\n        }\n        float3 _9732 = in.fa_world_pos - _9722.xyz;\n        float _9738 = dot(_9732, _683.fa_fog_c.xyz);\n        bool _9742 = _683.fa_fog_c.w > 0.5;\n        float _9743;\n        if (_9742)\n        {\n            _9743 = _9738;\n        }\n        else\n        {\n            _9743 = length(_9732);\n        }\n        float _9755 = _9743 - _683.fa_fog_b.x;\n        if (_9755 > 0.0)\n        {\n            float _9764 = _683.fa_fog.w * _9755;\n            float tau = _9764 * _9764;\n            if (_683.fa_fog_b.y > 0.0)\n            {\n                float _9780;\n                if (_9742)\n                {\n                    _9780 = in.fa_world_pos.y - (_683.fa_fog_c.y * _9738);\n                }\n                else\n                {\n                    bool _9800;\n                    if (_9592)\n                    {\n                        _9800 = gl_FragCoord.x >= _683.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9800 = _9592;\n                    }\n                    float4 _9801;\n                    if (_9800)\n                    {\n                        _9801 = _683.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9801 = _683.fa_camera_pos;\n                    }\n                    _9780 = _9801.y;\n                }\n                float _9820 = mix(_9780, in.fa_world_pos.y, fast::clamp(_683.fa_fog_b.x / _9743, 0.0, 1.0));\n                float _9824 = in.fa_world_pos.y - _9820;\n                float _9829 = _9820 - _683.fa_fog_b.z;\n                float _9834 = in.fa_world_pos.y - _683.fa_fog_b.z;\n                bool _9837 = _9829 <= 0.0;\n                bool _9838 = !_9837;\n                bool _9844;\n                if (_9838)\n                {\n                    _9844 = _683.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9844 = _9837;\n                }\n                float _9845;\n                if (_9844)\n                {\n                    _9845 = _683.fa_fog_b.y;\n                }\n                else\n                {\n                    _9845 = _683.fa_fog_b.y * exp(-fast::min(_683.fa_fog_b.w * _9829, 80.0));\n                }\n                bool _9872;\n                if (_9838)\n                {\n                    _9872 = _683.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9872 = _9837;\n                }\n                float _9873;\n                if (_9872)\n                {\n                    _9873 = _683.fa_fog_b.y * _9829;\n                }\n                else\n                {\n                    _9873 = (_683.fa_fog_b.y * (1.0 - exp(-fast::min(_683.fa_fog_b.w * _9829, 80.0)))) / _683.fa_fog_b.w;\n                }\n                bool _9898 = _9834 <= 0.0;\n                bool _9905;\n                if (!_9898)\n                {\n                    _9905 = _683.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9905 = _9898;\n                }\n                float _9906;\n                if (_9905)\n                {\n                    _9906 = _683.fa_fog_b.y * _9834;\n                }\n                else\n                {\n                    _9906 = (_683.fa_fog_b.y * (1.0 - exp(-fast::min(_683.fa_fog_b.w * _9834, 80.0)))) / _683.fa_fog_b.w;\n                }\n                float _9933;\n                if (abs(_9824) < 0.001000000047497451305389404296875)\n                {\n                    _9933 = _9845;\n                }\n                else\n                {\n                    _9933 = (_9906 - _9873) / _9824;\n                }\n                tau += (_9755 * fast::max(_9933, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_683.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_9743 - _683.fa_retro_b.x) / fast::max(_683.fa_retro_b.y - _683.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _683.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_683.fa_retro.x > 0.0)\n    {\n        float3 param_15 = result;\n        float3 _10003 = fa_retro_depth(param_15, _683, gl_FragCoord);\n        result = _10003;\n    }\n    out.fa_frag_color = float4(result, _10049);\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _364)\n{\n    int _367 = int(_364.fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    int _377 = fa_morph_header(fa_anim_header, _364);\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _396)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + int(gl_VertexIndex)) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(fast::max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _178;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float3 _793 = _602.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(_793, 1.0);\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6, _93);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _649 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _806 = clip;\n        inside = _806.w + (_649 * _806.x);\n        _806.x = (0.5 * _806.x) + ((0.5 * _649) * _806.w);\n        clip = _806;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _364 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _401)\n{\n    int _626 = int(_401.fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _636 = fa_morph_header(fa_anim_header, _401);\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _655)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + int(gl_VertexIndex)) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(fast::max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_401.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _414 = int(_401.fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = as_type<float>(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0))\n        {\n            float4 _547 = float4(total);\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _193;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float3 _1062 = _861.world_pos;\n    fa_world_pos = _1062;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(_1062, 1.0);\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6, _109);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _908 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1087 = clip;\n        inside = _1087.w + (_908 * _1087.x);\n        _1087.x = (0.5 * _1087.x) + ((0.5 * _908) * _1087.w);\n        clip = _1087;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _401 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _401);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1022;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_642 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _649, thread float4& gl_FragCoord)\n{\n    float2 _655;\n    if (_649.fa_retro_b.z > 0.5)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _195;\n    if (info.x < 0.0)\n    {\n        _195 = (-1.0) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level0 >> 1);\n    float4 _214 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _219;\n    if ((level0 & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    float2 _238 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _241 = fract(uv);\n    float2 _256 = fast::min(floor((_241 * _238) * float2(0.0078125)), ceil(_238 * float2(0.0078125)) - float2(1.0));\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    float4 _281 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = fast::max(_289 - 1.0, 0.0);\n    float _324 = floor(_319 * 0.000244140625);\n    float _329 = _319 - (_324 * 4096.0);\n    float _334 = floor(_329 * 0.015625);\n    float2 _350 = fast::max(floor(info.yz * exp2(-_324)), float2(1.0));\n    return float4((((float2(_329 - (_334 * 64.0), _334) * 136.0) + float2(4.0)) + fast::clamp((_241 * _350) - (fast::min(floor(_256 * exp2(float(level0) - _324)), ceil(_350 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _350 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _407 = dx * info.yz;\n    float2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _453 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_416, _420), fast::max(_416, _420) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_456 + 1.0, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _483 = dx * tap.zw;\n    float2 _488 = dy * tap.zw;\n    float _496 = fast::max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0)\n    {\n        _500 = 4.0 / _496;\n    }\n    else\n    {\n        _500 = 1.0;\n    }\n    return float4(_483 * _500, _488 * _500);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _542 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _548 = fast::min(_542, float2(128.0) - _542);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_548.x, _548.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _103;\n    if (bool(i.front_facing))\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = fast::normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = fast::normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (bool(i.front_facing))\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _649, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _682 = dfdx(i.uv);\n    float2 _686 = dfdy(i.uv);\n    float4 base_t;\n    if (_649.fa_vt[0].z > 0.5)\n    {\n        float4 param = _649.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _682;\n        float2 param_3 = _686;\n        float param_4 = _649.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _682;\n        float2 param_9 = _686;\n        float4 param_10 = param_5;\n        float param_11 = _649.fa_vt[0].w;\n        float4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _682;\n        float2 param_13 = _686;\n        float4 param_14 = param_6;\n        float param_15 = _649.fa_vt[0].w;\n        float4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_728.xy, _728.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_739.xy, _739.zw)), float4(param_7));\n        if (_649.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _649.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_19 = _649.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _798 = fa_tex_fix(param_21, param_22);\n    float4 _1952 = base_t;\n    _1952.x = _798.x;\n    _1952.y = _798.y;\n    _1952.z = _798.z;\n    base_t = _1952;\n    float4 _813 = (_1952 * _649.fa_base_color) * i.vertex_color;\n    float3 _1884 = i.world_normal;\n    float2 _1907 = float2(0.0);\n    if (_649.fa_maps.z > 0.5)\n    {\n        float2 _835 = dfdx(i.uv);\n        float2 _839 = dfdy(i.uv);\n        float4 normal_t;\n        if (_649.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _649.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _835;\n            float2 param_26 = _839;\n            float param_27 = _649.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _835;\n            float2 param_32 = _839;\n            float4 param_33 = param_28;\n            float param_34 = _649.fa_vt[1].w;\n            float4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _835;\n            float2 param_36 = _839;\n            float4 param_37 = param_29;\n            float param_38 = _649.fa_vt[1].w;\n            float4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_878.xy, _878.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_889.xy, _889.zw)), float4(param_30));\n            if (_649.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _649.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n        }\n        float param_42 = _649.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _948 = fa_tex_fix(param_44, param_45);\n        float3 m = (_948 * 2.0) - float3(1.0);\n        bool _955 = _649.fa_layers_f.w > 0.5;\n        bool _962;\n        if (_955)\n        {\n            _962 = _649.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1907 = m.xy;\n        }\n        else\n        {\n            float3 _971 = m;\n            float2 _973 = _971.xy * _649.fa_maps.x;\n            float3 _1961 = _971;\n            _1961.x = _973.x;\n            _1961.y = _973.y;\n            m = _1961;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1961;\n            _1884 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _987 = dfdx(i.uv);\n    float2 _991 = dfdy(i.uv);\n    float4 mrt;\n    if (_649.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _649.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _987;\n        float2 param_51 = _991;\n        float param_52 = _649.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _987;\n        float2 param_57 = _991;\n        float4 param_58 = param_53;\n        float param_59 = _649.fa_vt[2].w;\n        float4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _987;\n        float2 param_61 = _991;\n        float4 param_62 = param_54;\n        float param_63 = _649.fa_vt[2].w;\n        float4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1030.xy, _1030.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1041.xy, _1041.zw)), float4(param_55));\n        if (_649.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _649.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_67 = _649.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1099 = fa_tex_fix(param_69, param_70);\n    float4 _1965 = mrt;\n    _1965.x = _1099.x;\n    _1965.y = _1099.y;\n    _1965.z = _1099.z;\n    mrt = _1965;\n    float2 _1125 = dfdx(i.uv);\n    float2 _1129 = dfdy(i.uv);\n    float4 occ_t;\n    if (_649.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _649.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1125;\n        float2 param_74 = _1129;\n        float param_75 = _649.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1125;\n        float2 param_80 = _1129;\n        float4 param_81 = param_76;\n        float param_82 = _649.fa_vt[3].w;\n        float4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1125;\n        float2 param_84 = _1129;\n        float4 param_85 = param_77;\n        float param_86 = _649.fa_vt[3].w;\n        float4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1168.xy, _1168.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1179.xy, _1179.zw)), float4(param_78));\n        if (_649.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _649.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_90 = _649.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1239 = fa_tex_fix(param_92, param_93);\n    float2 _1251 = dfdx(i.uv);\n    float2 _1255 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_649.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _649.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1251;\n        float2 param_97 = _1255;\n        float param_98 = _649.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1251;\n        float2 param_103 = _1255;\n        float4 param_104 = param_99;\n        float param_105 = _649.fa_vt[4].w;\n        float4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1251;\n        float2 param_107 = _1255;\n        float4 param_108 = param_100;\n        float param_109 = _649.fa_vt[4].w;\n        float4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1294.xy, _1294.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1305.xy, _1305.zw)), float4(param_101));\n        if (_649.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _649.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_113 = _649.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1889 = _649.fa_layers_a.x;\n    float _1890 = _649.fa_layers_a.y;\n    float _1893 = _649.fa_layers_a.z;\n    float _1892 = _649.fa_layers_b.w;\n    float _1895 = _649.fa_layers_c.x;\n    if (_649.fa_layers_c.z > 0.5)\n    {\n        if (mod(_649.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1889 *= _1239.y;\n            _1890 *= _1239.z;\n            _1892 *= occ_t.w;\n        }\n        if (_649.fa_layers_c.z > 1.5)\n        {\n            _1893 *= mrt.x;\n            _1895 *= mrt.w;\n        }\n    }\n    return Surface{ _813.xyz, _813.w, _1884, fast::clamp(_649.fa_pbr.x * _1099.z, 0.0, 1.0), fast::clamp(_649.fa_pbr.y * _1099.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_649.fa_maps.y * (_1239.x - 1.0)), _649.fa_emissive.xyz + (_649.fa_model_emissive.xyz * _1369), _1889, _1890, _649.fa_layers_b.xyz, _1892, _1893, _649.fa_layers_a.w, _1895, _649.fa_layers_c.y, _649.fa_layers_d.xyz, _649.fa_tr_a.x, _649.fa_tr_a.y, _649.fa_tr_b.xyz, _649.fa_tr_a.z, _649.fa_layers_e.x, _649.fa_layers_e.y, _649.fa_layers_e.z, _649.fa_layers_f.xyz, _649.fa_layers_e.w, _1907 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _649 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1755 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1755 = -_1755;\n    }\n    float2 param = in.fa_uv;\n    float2 _1537 = fa_retro_uv(param, _649, gl_FragCoord);\n    bool _1545 = _649.fa_stereo_px.x > 0.0;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= _649.fa_stereo_px.x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    float4 _1554;\n    if (_1553)\n    {\n        _1554 = _649.fa_camera_pos_r;\n    }\n    else\n    {\n        _1554 = _649.fa_camera_pos;\n    }\n    float3 _1567 = fast::normalize(_1554.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1755, in.fa_world_tangent, _1537, in.fa_vertex_color, _1567, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1755, in.fa_world_tangent, _1537, in.fa_vertex_color, _1567, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _649, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1582 = fast::normalize(param_3.normal);\n    float3 _1597 = fast::normalize(float3(dot(in.fa_pre_r0, _1582), dot(in.fa_pre_r1, _1582), dot(in.fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    float2 e = _1597.xy / float2((abs(_1597.x) + abs(_1597.y)) + abs(_1609));\n    if (_1609 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1652 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int _392 = int(_389.fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _402 = fa_morph_header(fa_anim_header, _389);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(fast::max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _115.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _151 = _115.fa_retro.x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / float2(_175)) * _171) + float2(0.5)) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _199;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _631)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + int(gl_VertexIndex)) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _679.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _715 = int(_389.fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _389);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, constant fa_vel_params& _824, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1116 = _843.world_pos;\n    float4 _853 = float4(_1116, 1.0);\n    fa_world_pos = _1116;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = fa_view_proj_eye(_115, gl_InstanceIndex) * _853;\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6, _115);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _115);\n    fa_pre_depth = -(_115.fa_light_vp * _853).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0);\n        fa_vel_cur = float3((_824.fa_vel_vp * _853).xyw);\n        fa_vel_prev = float3((_824.fa_vel_prev_vp * float4((_1116 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _940).xyz) - (model * _940).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _824 [[buffer(2)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _115, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, _824, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _434)\n{\n    int _875 = int(_434.fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _885 = fa_morph_header(fa_anim_header, _434);\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _904)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + int(gl_VertexIndex)) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(fast::max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _446 = int(_434.fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = as_type<float>(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0))\n        {\n            float4 _579 = float4(total);\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _139)\n{\n    return _139.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _139)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex)\n{\n    bool _146 = _139.fa_stereo.x > 0.5;\n    bool _156;\n    if (_146)\n    {\n        _156 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139.fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139.fa_view_proj;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _139)\n{\n    bool _174 = _139.fa_retro.x > 0.0;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139.fa_retro.x * _139.fa_retro.y, _139.fa_retro.x) * 0.5;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / float2(_198)) * _194) + float2(0.5)) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _139)\n{\n    float2 _222;\n    if (_139.fa_retro.z > 0.5)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _664 = int(_434.fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = as_type<float>(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0))\n        {\n            float4 _796 = float4(total);\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1114)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + int(gl_VertexIndex)) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1162.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1198 = int(_434.fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _434);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _434, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1489) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1302, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now(_139);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _139);\n    float3 _1615 = _1321.world_pos;\n    float4 _1331 = float4(_1615, 1.0);\n    fa_world_pos = _1615;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = fa_view_proj_eye(_139, gl_InstanceIndex) * _1331;\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6, _139);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _139);\n    fa_pre_depth = -(_139.fa_light_vp * _1331).z;\n    fa_pre_r0 = float3(_139.fa_light_vp[0].x, _139.fa_light_vp[1].x, _139.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139.fa_light_vp[0].y, _139.fa_light_vp[1].y, _139.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139.fa_light_vp[0].z, _139.fa_light_vp[1].z, _139.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0);\n        fa_vel_cur = float3((_1302.fa_vel_vp * _1331).xyw);\n        fa_vel_prev = float3((_1302.fa_vel_prev_vp * float4((_1615 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1418).xyz) - (model * _1418).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _139 [[buffer(0)]], constant fa_vel_params& _1302 [[buffer(2)]], constant fa_skin& _434 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _434);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1571;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _139, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1302, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
