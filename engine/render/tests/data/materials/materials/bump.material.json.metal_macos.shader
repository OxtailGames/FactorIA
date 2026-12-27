{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6545 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _879, thread float4& gl_FragCoord)\n{\n    float2 _10206;\n    if (_879.fa_retro_b.z > 0.5)\n    {\n        _10206 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10206 = uv;\n    }\n    return _10206;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1830 = _879.fa_cl_info.x < 0.0;\n    bool _1837;\n    if (!_1830)\n    {\n        _1837 = _879.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1837 = _1830;\n    }\n    bool _1845;\n    if (!_1837)\n    {\n        _1845 = _879.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1845 = _1837;\n    }\n    bool _1852;\n    if (!_1845)\n    {\n        _1852 = _879.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1852 = _1845;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = _879.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    if (_1859)\n    {\n        return float4(0.0);\n    }\n    float4 _1869 = float4(world_pos, 1.0);\n    float _1875 = dot(_879.fa_cl_vpw, _1869);\n    if (!(_1875 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1897 = float2(dot(_879.fa_cl_vpx, _1869), dot(_879.fa_cl_vpy, _1869)) / float2(_1875);\n    int _1901 = int(_879.fa_cl_grid.x);\n    int _1905 = int(_879.fa_cl_grid.y);\n    int param = (int(_879.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_879.fa_cl_fwd.xyz, world_pos) + _879.fa_cl_fwd.w, _879.fa_cl_grid.w) / _879.fa_cl_grid.w) * _879.fa_cl_grid.z)), 0, int(_879.fa_cl_info.y) - 1) * _1905) + clamp(int(floor(((_1897.y * 0.5) + 0.5) * _879.fa_cl_grid.y)), 0, _1905 - 1)) * _1901)) + clamp(int(floor(((_1897.x * 0.5) + 0.5) * _879.fa_cl_grid.x)), 0, _1901 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1981 = fa_cluster_texel(param, _879, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1981.x), int(_1981.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8525 = dot(_879.fa_ct_fwd.xyz, world_pos) + _879.fa_ct_fwd.w;\n    float _8528 = fwidth(_8525);\n    bool _8531 = _879.fa_ct_b.y > 0.5;\n    bool _8538;\n    if (!_8531)\n    {\n        _8538 = _879.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8538 = _8531;\n    }\n    if (_8538)\n    {\n        fa_rt_slope = fast::min(1.5 * _8528, 0.100000001490116119384765625 * _8525);\n    }\n    fa_cl_ndir = int(_879.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8553 = fa_cluster_lookup(param, _879, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8553.x;\n    fa_cl_local = _8553.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9784;\n    if (info.x < 0.0)\n    {\n        _9784 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9784 = info.x;\n    }\n    int _9795 = int(_9784);\n    int param = _9795 + (level0 >> 1);\n    float4 _9802 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _9807;\n    if ((level0 & 1) == 0)\n    {\n        _9807 = _9802.xy;\n    }\n    else\n    {\n        _9807 = _9802.zw;\n    }\n    float2 _9825 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _9828 = fract(uv);\n    float2 _9842 = fast::min(floor((_9828 * _9825) * float2(0.0078125)), ceil(_9825 * float2(0.0078125)) - float2(1.0));\n    int _9858 = (int(_9807.x) + (int(_9842.y) * int(_9807.y))) + int(_9842.x);\n    int param_1 = (_9795 + 8) + (_9858 >> 2);\n    float4 _9866 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _9869 = _9858 & 3;\n    float _9873;\n    if (_9869 == 0)\n    {\n        _9873 = _9866.x;\n    }\n    else\n    {\n        float _9881;\n        if (_9869 == 1)\n        {\n            _9881 = _9866.y;\n        }\n        else\n        {\n            float _9889;\n            if (_9869 == 2)\n            {\n                _9889 = _9866.z;\n            }\n            else\n            {\n                _9889 = _9866.w;\n            }\n            _9881 = _9889;\n        }\n        _9873 = _9881;\n    }\n    float _9903 = fast::max(_9873 - 1.0, 0.0);\n    float _9908 = floor(_9903 * 0.000244140625);\n    float _9913 = _9903 - (_9908 * 4096.0);\n    float _9917 = floor(_9913 * 0.015625);\n    float2 _9933 = fast::max(floor(info.yz * exp2(-_9908)), float2(1.0));\n    return float4((((float2(_9913 - (_9917 * 64.0), _9917) * 136.0) + float2(4.0)) + fast::clamp((_9828 * _9933) - (fast::min(floor(_9842 * exp2(float(level0) - _9908)), ceil(_9933 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _9933 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _9986 = dx * info.yz;\n    float2 _9991 = dy * info.yz;\n    float _9995 = dot(_9986, _9986);\n    float _9999 = dot(_9991, _9991);\n    float _10020 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10029 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_9995, _9999), fast::max(_9995, _9999) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10020);\n    float _10032 = floor(_10029);\n    weight = _10029 - _10032;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10032);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10032 + 1.0, _10020));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10059 = dx * tap.zw;\n    float2 _10064 = dy * tap.zw;\n    float _10072 = fast::max(length(_10059), length(_10064)) * side;\n    float _10076;\n    if (_10072 > 4.0)\n    {\n        _10076 = 4.0 / _10072;\n    }\n    else\n    {\n        _10076 = 1.0;\n    }\n    return float4(_10059 * _10076, _10064 * _10076);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10118 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10124 = fast::min(_10118, float2(128.0) - _10118);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10124.x, _10124.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10190 = fa_linear_to_srgb(param);\n        c = _10190;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10198 = fa_srgb_to_linear(param_1);\n            c = _10198;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _685;\n    if (bool(i.front_facing))\n    {\n        _685 = i.world_normal;\n    }\n    else\n    {\n        _685 = -i.world_normal;\n    }\n    float3 _709 = fast::normalize(i.world_tangent.xyz - (_685 * dot(_685, i.world_tangent.xyz)));\n    float3 _736 = fast::normalize(((_709 * m.x) + ((cross(_685, _709) * i.world_tangent.w) * m.y)) + (_685 * m.z));\n    float3 _739;\n    if (bool(i.front_facing))\n    {\n        _739 = _736;\n    }\n    else\n    {\n        _739 = -_736;\n    }\n    return _739;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10335 = dfdx(i.uv);\n    float2 _10339 = dfdy(i.uv);\n    float4 base_t;\n    if (_879.fa_vt[0].z > 0.5)\n    {\n        float4 param = _879.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10335;\n        float2 param_3 = _10339;\n        float param_4 = _879.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10335;\n        float2 param_9 = _10339;\n        float4 param_10 = param_5;\n        float param_11 = _879.fa_vt[0].w;\n        float4 _10379 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10335;\n        float2 param_13 = _10339;\n        float4 param_14 = param_6;\n        float param_15 = _879.fa_vt[0].w;\n        float4 _10390 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10379.xy, _10379.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10390.xy, _10390.zw)), float4(param_7));\n        if (_879.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _879.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_19 = _879.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10449 = fa_tex_fix(param_21, param_22);\n    float4 _14355 = base_t;\n    _14355.x = _10449.x;\n    _14355.y = _10449.y;\n    _14355.z = _10449.z;\n    base_t = _14355;\n    float4 _10463 = (_14355 * _879.fa_base_color) * i.vertex_color;\n    float3 _14015 = i.world_normal;\n    float2 _14038 = float2(0.0);\n    if (_879.fa_maps.z > 0.5)\n    {\n        float2 _10483 = dfdx(i.uv);\n        float2 _10487 = dfdy(i.uv);\n        float4 normal_t;\n        if (_879.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _879.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10483;\n            float2 param_26 = _10487;\n            float param_27 = _879.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _10483;\n            float2 param_32 = _10487;\n            float4 param_33 = param_28;\n            float param_34 = _879.fa_vt[1].w;\n            float4 _10526 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10483;\n            float2 param_36 = _10487;\n            float4 param_37 = param_29;\n            float param_38 = _879.fa_vt[1].w;\n            float4 _10537 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_10526.xy, _10526.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_10537.xy, _10537.zw)), float4(param_30));\n            if (_879.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _879.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n        }\n        float param_42 = _879.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _10596 = fa_tex_fix(param_44, param_45);\n        float3 m = (_10596 * 2.0) - float3(1.0);\n        bool _10603 = _879.fa_layers_f.w > 0.5;\n        bool _10610;\n        if (_10603)\n        {\n            _10610 = _879.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10610 = _10603;\n        }\n        if (_10610)\n        {\n            _14038 = m.xy;\n        }\n        else\n        {\n            float3 _10619 = m;\n            float2 _10621 = _10619.xy * _879.fa_maps.x;\n            float3 _14364 = _10619;\n            _14364.x = _10621.x;\n            _14364.y = _10621.y;\n            m = _14364;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14364;\n            _14015 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _10635 = dfdx(i.uv);\n    float2 _10639 = dfdy(i.uv);\n    float4 mrt;\n    if (_879.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _879.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _10635;\n        float2 param_51 = _10639;\n        float param_52 = _879.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _10635;\n        float2 param_57 = _10639;\n        float4 param_58 = param_53;\n        float param_59 = _879.fa_vt[2].w;\n        float4 _10678 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _10635;\n        float2 param_61 = _10639;\n        float4 param_62 = param_54;\n        float param_63 = _879.fa_vt[2].w;\n        float4 _10689 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_10678.xy, _10678.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_10689.xy, _10689.zw)), float4(param_55));\n        if (_879.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _879.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_67 = _879.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _10747 = fa_tex_fix(param_69, param_70);\n    float4 _14368 = mrt;\n    _14368.x = _10747.x;\n    _14368.y = _10747.y;\n    _14368.z = _10747.z;\n    mrt = _14368;\n    float2 _10771 = dfdx(i.uv);\n    float2 _10775 = dfdy(i.uv);\n    float4 occ_t;\n    if (_879.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _879.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _10771;\n        float2 param_74 = _10775;\n        float param_75 = _879.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _10771;\n        float2 param_80 = _10775;\n        float4 param_81 = param_76;\n        float param_82 = _879.fa_vt[3].w;\n        float4 _10814 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _10771;\n        float2 param_84 = _10775;\n        float4 param_85 = param_77;\n        float param_86 = _879.fa_vt[3].w;\n        float4 _10825 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_10814.xy, _10814.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_10825.xy, _10825.zw)), float4(param_78));\n        if (_879.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _879.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_90 = _879.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _10884 = fa_tex_fix(param_92, param_93);\n    float2 _10896 = dfdx(i.uv);\n    float2 _10900 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_879.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _879.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _10896;\n        float2 param_97 = _10900;\n        float param_98 = _879.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _10896;\n        float2 param_103 = _10900;\n        float4 param_104 = param_99;\n        float param_105 = _879.fa_vt[4].w;\n        float4 _10939 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _10896;\n        float2 param_107 = _10900;\n        float4 param_108 = param_100;\n        float param_109 = _879.fa_vt[4].w;\n        float4 _10950 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_10939.xy, _10939.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_10950.xy, _10950.zw)), float4(param_101));\n        if (_879.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _879.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_113 = _879.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11014 = fa_tex_fix(param_115, param_116);\n    float _14020 = _879.fa_layers_a.x;\n    float _14021 = _879.fa_layers_a.y;\n    float _14024 = _879.fa_layers_a.z;\n    float _14023 = _879.fa_layers_b.w;\n    float _14026 = _879.fa_layers_c.x;\n    if (_879.fa_layers_c.z > 0.5)\n    {\n        if (mod(_879.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14020 *= _10884.y;\n            _14021 *= _10884.z;\n            _14023 *= occ_t.w;\n        }\n        if (_879.fa_layers_c.z > 1.5)\n        {\n            _14024 *= mrt.x;\n            _14026 *= mrt.w;\n        }\n    }\n    return Surface{ _10463.xyz, _10463.w, _14015, fast::clamp(_879.fa_pbr.x * _10747.z, 0.0, 1.0), fast::clamp(_879.fa_pbr.y * _10747.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_879.fa_maps.y * (_10884.x - 1.0)), _879.fa_emissive.xyz + (_879.fa_model_emissive.xyz * _11014), _14020, _14021, _879.fa_layers_b.xyz, _14023, _14024, _879.fa_layers_a.w, _14026, _879.fa_layers_c.y, _879.fa_layers_d.xyz, _879.fa_tr_a.x, _879.fa_tr_a.y, _879.fa_tr_b.xyz, _879.fa_tr_a.z, _879.fa_layers_e.x, _879.fa_layers_e.y, _879.fa_layers_e.z, _879.fa_layers_f.xyz, _879.fa_layers_e.w, _14038 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2061 = rect.zw - rect.xy;\n    float2 _2065 = _2061 * atlas;\n    float2 _2069 = ddx * _2065;\n    float2 _2073 = ddy * _2065;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2061)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2069, _2069), dot(_2073, _2073)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2106 = _879.fa_counts.y < 0.5;\n    bool _2113;\n    if (!_2106)\n    {\n        _2113 = _879.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2113 = _2106;\n    }\n    if (_2113)\n    {\n        return;\n    }\n    float3 _2119 = dfdx(world_pos);\n    float3 _2122 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2126 = fa_cluster_texel(param, _879, fa_light_tex, fa_shadow_smp);\n    int _2130 = int(_2126.w);\n    if (_2130 < 1)\n    {\n        return;\n    }\n    int _2140 = int(_879.fa_counts.y + 0.5);\n    int param_1 = _2140;\n    float4 _2144 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2147 = _2144.yz;\n    int _2151 = int(_2144.w);\n    int param_2 = _2140 + 1;\n    float4 _2156 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2157 = _2156.x;\n    int _2163 = int(_879.fa_counts.w + 0.5) - 1;\n    int _2167 = int(_2126.z);\n    float3 _2432;\n    for (int k = 0; k < _2130; k++)\n    {\n        int _2180 = _2167 + k;\n        int param_3 = _2151 + (_2180 >> 2);\n        int _2197 = (_2140 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2180 & 3]) * 7);\n        int param_4 = _2197 + 6;\n        float4 _2202 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2202.w + 0.5) >> _2163) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2197;\n        float4 _2217 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2197 + 1;\n        float4 _2222 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2197 + 2;\n        float4 _2227 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2230 = _2217.xyz;\n        float _2235 = dot(_2230, world_pos) + _2217.w;\n        float3 _2237 = _2222.xyz;\n        float _2242 = dot(_2237, world_pos) + _2222.w;\n        float3 _2244 = _2227.xyz;\n        float _2249 = dot(_2244, world_pos) + _2227.w;\n        bool _2254 = abs(_2235) > 0.5;\n        bool _2262;\n        if (!_2254)\n        {\n            _2262 = abs(_2242) > 0.5;\n        }\n        else\n        {\n            _2262 = _2254;\n        }\n        bool _2270;\n        if (!_2262)\n        {\n            _2270 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2270 = _2262;\n        }\n        if (_2270)\n        {\n            continue;\n        }\n        float _2285 = fast::clamp(dot(geo_normal, fast::normalize(_2244)) * _2202.z, 0.0, 1.0);\n        if (_2285 <= 0.0)\n        {\n            continue;\n        }\n        float _2305 = (fast::clamp((0.5 - abs(_2249)) * 10.0, 0.0, 1.0) * _2285) * _2202.x;\n        float2 _2313 = float2(_2235 + 0.5, 0.5 - _2242);\n        float2 _2323 = float2(dot(_2230, _2119), dot(_2237, _2119));\n        float2 _2333 = float2(dot(_2230, _2122), dot(_2237, _2122));\n        int param_8 = _2197 + 5;\n        float4 _2338 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2197 + 3;\n        float4 _2343 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2197 + 4;\n        float4 _2348 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2338.xyz;\n        bool _2358 = _2343.z > _2343.x;\n        if (_2358)\n        {\n            float4 param_11 = _2343;\n            float2 param_12 = _2313;\n            float2 param_13 = _2147;\n            float2 param_14 = _2323;\n            float2 param_15 = _2333;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2157 > 0.5) && (_2157 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2384 = fa_dc_to_linear(param_16);\n                float4 _14116 = tx;\n                _14116.x = _2384.x;\n                _14116.y = _2384.y;\n                _14116.z = _2384.z;\n                tx = _14116;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2305 * tex_a) * _2338.w, 0.0, 1.0)));\n        if (_2348.z > _2348.x)\n        {\n            float4 param_17 = _2348;\n            float2 param_18 = _2313;\n            float2 param_19 = _2147;\n            float2 param_20 = _2323;\n            float2 param_21 = _2333;\n            float4 _2428 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2157 > 1.5)\n            {\n                float3 param_22 = _2428.xyz;\n                float3 _2438 = fa_dc_to_srgb(param_22);\n                _2432 = _2438;\n            }\n            else\n            {\n                _2432 = _2428.xyz;\n            }\n            float3 _2447 = (_2432 * 2.0) - float3(1.0);\n            float2 _2452 = _2447.xy * _2202.y;\n            float3 _2474 = (fast::normalize(_2230) * _2452.x) + (fast::normalize(_2237) * _2452.y);\n            float3 _2477 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2477, fast::normalize((_2477 * fast::max(_2447.z, 0.0500000007450580596923828125)) + (_2474 - (_2477 * dot(_2477, _2474)))), float3(fast::clamp(_2305 * (_2358 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11343 = ix < org.x;\n    bool _11352;\n    if (!_11343)\n    {\n        _11352 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11352 = _11343;\n    }\n    bool _11360;\n    if (!_11352)\n    {\n        _11360 = iz < org.y;\n    }\n    else\n    {\n        _11360 = _11352;\n    }\n    bool _11369;\n    if (!_11360)\n    {\n        _11369 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11369 = _11360;\n    }\n    if (_11369)\n    {\n        return 0.0;\n    }\n    int _11379 = ((ix & 31) * 32) + (iz & 31);\n    int _11384 = base + (_11379 >> 2);\n    float4 _11395 = fa_light_tex.read(uint2(int2(_11384 & 1023, _11384 >> 10)), 0);\n    int _11398 = _11379 & 3;\n    float _11402;\n    if (_11398 == 0)\n    {\n        _11402 = _11395.x;\n    }\n    else\n    {\n        float _11410;\n        if (_11398 == 1)\n        {\n            _11410 = _11395.y;\n        }\n        else\n        {\n            float _11418;\n            if (_11398 == 2)\n            {\n                _11418 = _11395.z;\n            }\n            else\n            {\n                _11418 = _11395.w;\n            }\n            _11410 = _11418;\n        }\n        _11402 = _11410;\n    }\n    return float(y < (_11402 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_879.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11448 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11453 = _11448.xz - float2(0.5);\n    float2 _11456 = floor(_11453);\n    float2 _11460 = _11453 - _11456;\n    int _11464 = int(_11456.x);\n    int _11468 = int(_11456.y);\n    int _11472 = int(_879.fa_weather3.x);\n    int2 _11480 = int2(int(_879.fa_weather3.y), int(_879.fa_weather3.z));\n    int param = _11464;\n    int param_1 = _11468;\n    float _11488 = _11448.y;\n    float param_2 = _11488;\n    int param_3 = _11472;\n    int2 param_4 = _11480;\n    int _11496 = _11464 + 1;\n    int param_5 = _11496;\n    int param_6 = _11468;\n    float param_7 = _11488;\n    int param_8 = _11472;\n    int2 param_9 = _11480;\n    int _11510 = _11468 + 1;\n    int param_10 = _11464;\n    int param_11 = _11510;\n    float param_12 = _11488;\n    int param_13 = _11472;\n    int2 param_14 = _11480;\n    int param_15 = _11496;\n    int param_16 = _11510;\n    float param_17 = _11488;\n    int param_18 = _11472;\n    int2 param_19 = _11480;\n    float _11540 = _11460.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _11540), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _11540), _11460.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _879)\n{\n    return _879.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11130 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11140 = _11130 + float3(dot(_11130, _11130.yzx + float3(33.3300018310546875)));\n    return fract((_11140.x + _11140.y) * _11140.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11154 = floor(p);\n    float2 _11157 = fract(p);\n    float2 _11165 = (_11157 * _11157) * (float2(3.0) - (_11157 * 2.0));\n    float2 _11170 = mod(_11154, float2(period));\n    float2 _11177 = mod(_11154 + float2(1.0), float2(period));\n    float2 param = _11170;\n    float2 param_1 = float2(_11177.x, _11170.y);\n    float _11189 = _11165.x;\n    float2 param_2 = float2(_11170.x, _11177.y);\n    float2 param_3 = _11177;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11189), mix(fa_hash21(param_2), fa_hash21(param_3), _11189), _11165.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _879)\n{\n    float _11232 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11232 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11240 = xz * 3.0;\n    float2 _11246 = mod(floor(_11240), float2(3840.0));\n    float2 param = _11246 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11264 = fract(_11240) - float2(0.5);\n    float2 param_1 = _11246 + float2(3.0);\n    float2 param_2 = _11246 + float2(29.0);\n    float2 _11282 = _11264 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11246 + float2(17.0);\n    float _11294 = fract((_879.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11297 = length(_11282);\n    float _11302 = _11297 - (_11294 * 0.3499999940395355224609375);\n    return (_11282 / float2(fast::max(_11297, 9.9999997473787516355514526367188e-05))) * ((sin(_11302 * 70.0) * (((1.0 - _11294) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11302)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11264.x), abs(_11264.y))))) * _11232);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _11556 = fast::clamp(_879.fa_weather.x, 0.0, 1.0);\n    float wet = _11556;\n    float _11560 = fast::clamp(_879.fa_weather.y, 0.0, 1.0);\n    float snow = _11560;\n    float _11564 = fast::clamp(_879.fa_weather.w, 0.0, 1.0);\n    float pud = _11564;\n    if (((_11556 <= 0.0) && (_11560 <= 0.0)) && (_11564 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11582 = 1.0 - fa_shelter(param, _879, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _11584 = wet;\n    float _11585 = _11584 * _11582;\n    wet = _11585;\n    float _11587 = snow;\n    float _11588 = _11587 * _11582;\n    snow = _11588;\n    float _11590 = pud;\n    float _11591 = _11590 * _11582;\n    pud = _11591;\n    if (((_11585 <= 0.0) && (_11588 <= 0.0)) && (_11591 <= 0.0))\n    {\n        return;\n    }\n    float3 _11606 = s.normal;\n    float _11610 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_11606).y);\n    float _11613 = s.metallic;\n    float _11615 = 1.0 - fast::clamp(_11613, 0.0, 1.0);\n    float _11619 = 1.0 - _11610;\n    float _11620 = wet * _11619;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11620) * _11615));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _11620);\n    float _11643 = (0.300000011920928955078125 * _11620) * _11615;\n    if (_11643 > s.clearcoat)\n    {\n        s.clearcoat = _11643;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11656;\n    if (pud > 0.0)\n    {\n        _11656 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11656 = 0.0;\n    }\n    if (_11656 > 0.0)\n    {\n        float2 _11674 = fa_world_pos.xz + fa_weather_origin(_879);\n        float2 param_1 = _11674 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_11674 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11707 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11656) * _11619;\n        if (_11707 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_11707));\n            float _11722 = fast::clamp(_879.fa_weather2.x, 0.0, 1.0);\n            if (_11722 > 0.0)\n            {\n                float2 param_5 = _11674;\n                float param_6 = _11722;\n                float param_7 = fa_footprint;\n                float2 _11734 = fa_ripples(param_5, param_6, param_7, _879);\n                n += (float3(_11734.x, 0.0, _11734.y) * _11707);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11707));\n            s.metallic *= (1.0 - _11707);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11707);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11707);\n            s.clearcoat = fast::max(s.clearcoat, _11707);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_879.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_11610 * 0.949999988079071044921875));\n    s.metallic *= _11619;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11610);\n    s.clearcoat *= _11619;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6470 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6478 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6481 = int(_6470);\n    int _6484 = int(_6478);\n    float _6494 = _6478 - float(_6484);\n    int _6549 = (_6481 * 9) + _6484;\n    int _6569 = ((_6481 + 1) * 9) + _6484;\n    return mix(mix(_6545[_6549], _6545[_6549 + 1], _6494), mix(_6545[_6569], _6545[_6569 + 1], _6494), _6470 - float(_6481));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13924 = false;\n    float _13925 = 1.0;\n    float _13926 = 1.0;\n    float _13927 = 1.0;\n    float _13928 = 0.0;\n    float _13929 = 0.0;\n    float _13930 = 0.0;\n    float _13931 = 0.0;\n    float _13933 = 1.0;\n    bool _13934 = false;\n    float3 _13935 = float3(0.0);\n    float _13936 = 1.0;\n    float _13937 = 1.0;\n    float _13938 = 1.0;\n    float _13939 = 0.0;\n    float _13940 = 0.0;\n    float3 _13941 = float3(1.0, 0.0, 0.0);\n    float3 _13942 = float3(0.0, 0.0, 1.0);\n    float _13943 = 1.0;\n    float _13944 = 1.0;\n    bool _13945 = false;\n    float _13946 = 0.0;\n    float3 _13947 = float3(1.0, 0.0, 0.0);\n    float _13948 = 0.0;\n    float _13949 = 0.0;\n    float3 _13950 = float3(1.0);\n    float _13951 = 0.0;\n    float _6628 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6632 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6637 = (_6628 != 1.0) || (_6632 != 1.5);\n    bool _6645;\n    if (!_6637)\n    {\n        _6645 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6645 = _6637;\n    }\n    if (_6645)\n    {\n        float _6653 = (_6632 - 1.0) / (_6632 + 1.0);\n        f0 = mix(fast::min(float3(_6653 * _6653) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6628, s.albedo, float3(metallic));\n        _13925 = mix(_6628, 1.0, metallic);\n        _13924 = true;\n    }\n    float _6680 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6680 > 0.0)\n    {\n        float _6688 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13928 = _6680;\n        _13929 = _6688;\n        float _6695 = _6688 * _6688;\n        _13930 = _6695;\n        _13931 = _6695 * _6695;\n        float _6707 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13933 = _6707;\n        _13926 = 1.0 - (_6680 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6707, 0.0, 1.0), 5.0))));\n        _13924 = true;\n    }\n    float3 _6726 = fast::max(s.sheen_color, float3(0.0));\n    float _6735 = fast::max(_6726.x, fast::max(_6726.y, _6726.z));\n    if (_6735 > 0.0)\n    {\n        float _6743 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13934 = true;\n        _13935 = _6726;\n        _13936 = _6743;\n        _13937 = _6743 * _6743;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6743;\n        float _6760 = fa_sheen_albedo(param, param_1);\n        _13939 = _6760;\n        _13938 = 1.0 - fast::min(_6735 * _6760, 1.0);\n        _13924 = true;\n    }\n    _13927 = _13926 * _13938;\n    float _6779 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6779 != 0.0)\n    {\n        float3 _6794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6794;\n        if (dot(_6794, _6794) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6810 = t;\n        float3 _6811 = fast::normalize(_6810);\n        t = _6811;\n        float3 _6836 = fast::normalize((_6811 * cos(s.anisotropy_rotation)) + ((cross(n, _6811) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13941 = _6836;\n        _13942 = cross(n, _6836);\n        float _6846 = roughness * roughness;\n        float _6852 = mix(_6846, 1.0, _6779 * _6779);\n        bool _6854 = _6779 > 0.0;\n        _13943 = _6854 ? _6852 : _6846;\n        _13944 = _6854 ? _6846 : _6852;\n        _13940 = _6779;\n        _13924 = true;\n    }\n    float _6871 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6871 > 0.0)\n    {\n        float3 _6886 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6886;\n        if (dot(_6886, _6886) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6901 = t_1;\n        float3 _6902 = fast::normalize(_6901);\n        t_1 = _6902;\n        float3 _6911 = cross(n, _6902) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13947 = fast::normalize((t_1 * s.hair_flow.x) + (_6911 * s.hair_flow.y));\n        }\n        else\n        {\n            _13947 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6911 * sin(s.anisotropy_rotation)));\n        }\n        _13945 = true;\n        _13946 = _6871;\n        _13948 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13949 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13950 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13951 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6871;\n        _13924 = true;\n    }\n    return FaLayers{ short(_13924), _13925, _13926, _13927, _13928, _13929, _13930, _13931, i.world_normal, _13933, short(_13934), _13935, _13936, _13937, _13938, _13939, _13940, _13941, _13942, _13943, _13944, short(_13945), _13946, _13947, _13948, _13949, _13950, _13951 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _879, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_879.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5630 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5630;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _879)\n{\n    return 1.0 + (3.0 * fast::clamp(_879.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _879, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6282 = (1.0 - _879.fa_rpa_tile.w) - _879.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6287 = _879.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6282 > 0.0005000000237487256526947021484375)\n    {\n        if (_6287)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _879.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _879, fa_env_smp, fa_probe_atlas) * _6282;\n            }\n        }\n        else\n        {\n            amb = _879.fa_ambient.xyz * _6282;\n        }\n    }\n    bool _6337 = _879.fa_rpa_tile.w > 0.0;\n    if (_6337)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _879.fa_rpa_tile.xy;\n            float param_4 = _879.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _879, fa_env_smp, fa_probe_atlas) * _879.fa_rpa_tile.w);\n        }\n    }\n    bool _6368 = _879.fa_rpb_tile.w > 0.0;\n    if (_6368)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _879.fa_rpb_tile.xy;\n            float param_7 = _879.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _879, fa_env_smp, fa_probe_atlas) * _879.fa_rpb_tile.w);\n        }\n    }\n    if ((_6287 || _6337) || _6368)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_879);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5650 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5653 = _5650.x;\n    float _5655 = _5650.z;\n    float2 e = float2(_5653, _5655);\n    if (_5650.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5655)) * ((_5653 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5653)) * ((_5655 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _11822 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _11827 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _11832 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11837 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11840 = _11837.z < 0.5;\n    bool _11848;\n    if (!_11840)\n    {\n        _11848 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11848 = _11840;\n    }\n    if (_11848)\n    {\n        return float3(0.0);\n    }\n    float _11855 = fast::max(_11822.w, 9.9999997473787516355514526367188e-05);\n    float3 _11858 = _11827.xyz;\n    float3 _11862 = _11822.xyz;\n    float3 _11866 = (fa_world_pos - _11862) / float3(_11855);\n    float3 _11875 = fast::min(_11866 + float3(0.5), (_11858 - float3(0.5)) - _11866);\n    float _11884 = fast::min(_11875.x, fast::min(_11875.y, _11875.z));\n    if (!(_11884 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11899 = _11858 - float3(1.0);\n    float3 _11900 = fast::clamp(_11866, float3(0.0), _11899);\n    float3 _11908 = fast::min(floor(_11900), fast::max(_11858 - float3(2.0), float3(0.0)));\n    float3 _11912 = _11900 - _11908;\n    float3 _11923 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11855));\n    int _11928 = int(_11832.y + 0.5);\n    float _11933 = 0.3257350027561187744140625 * n.y;\n    float _11937 = 0.3257350027561187744140625 * n.z;\n    float _11941 = 0.3257350027561187744140625 * n.x;\n    float _11948 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11955 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11964 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11971 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11984 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11991 = 8 + int(_11837.w);\n    float _12018;\n    float _12031;\n    float _12045;\n    for (int k = 0; k < _11991; k++)\n    {\n        float _12004 = float(k & 1);\n        float _12008 = float((k >> 1) & 1);\n        float _12012 = float((k >> 2) & 1);\n        if (_12004 > 0.5)\n        {\n            _12018 = _11912.x;\n        }\n        else\n        {\n            _12018 = 1.0 - _11912.x;\n        }\n        if (_12008 > 0.5)\n        {\n            _12031 = _11912.y;\n        }\n        else\n        {\n            _12031 = 1.0 - _11912.y;\n        }\n        if (_12012 > 0.5)\n        {\n            _12045 = _11912.z;\n        }\n        else\n        {\n            _12045 = 1.0 - _11912.z;\n        }\n        float _12055 = (_12018 * _12031) * _12045;\n        if (!(_12055 > 0.0))\n        {\n            continue;\n        }\n        float3 _12068 = fast::min(_11908 + float3(_12004, _12008, _12012), _11899);\n        int _12088 = int(((_11832.x + _12068.x) + (_11827.x * (_12068.y + (_11827.y * _12068.z)))) + 0.5);\n        float2 _12102 = float2(float(_12088 % _11928) * 10.0, 1024.0 + (float(_12088 / _11928) * 11.0));\n        float2 param_4 = _12102 + float2(9.5, 10.5);\n        float4 _12110 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12113 = _12110.y < 0.5;\n        bool _12122;\n        if (!_12113)\n        {\n            _12122 = _12110.x > _11837.y;\n        }\n        else\n        {\n            _12122 = _12113;\n        }\n        if (_12122)\n        {\n            continue;\n        }\n        float3 _12134 = _11923 - (_11862 + (_12068 * _11855));\n        float _12137 = length(_12134);\n        float3 _12143 = _12134 / float3(fast::max(_12137, 9.9999997473787516355514526367188e-05));\n        float _12153 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12143, n) + 1.0) * 0.5);\n        float w = _12055 * (_12153 * _12153);\n        float3 param_5 = _12143;\n        float2 param_6 = (_12102 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12172 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12179 = _12137 / fast::max(_11832.z, 9.9999997473787516355514526367188e-05);\n        float _12182 = _12172.x;\n        if (_12179 > _12182)\n        {\n            float _12195 = fast::max(_12172.y - (_12182 * _12182), 0.0);\n            float _12200 = _12179 - _12182;\n            float _12209 = _12195 / fast::max(_12195 + (_12200 * _12200), 9.9999999600419720025001879548654e-13);\n            w *= ((_12209 * _12209) * _12209);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12102 + float2(0.5, 10.5);\n        float2 param_8 = _12102 + float2(1.5, 10.5);\n        float2 param_9 = _12102 + float2(2.5, 10.5);\n        float2 param_10 = _12102 + float2(3.5, 10.5);\n        float2 param_11 = _12102 + float2(4.5, 10.5);\n        float2 param_12 = _12102 + float2(5.5, 10.5);\n        float2 param_13 = _12102 + float2(6.5, 10.5);\n        float2 param_14 = _12102 + float2(7.5, 10.5);\n        float2 param_15 = _12102 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11933)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11937)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11941)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11948)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11955)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11964)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11971)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11984)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11884 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12333;\n    if (_879.fa_gi.z > 0.5)\n    {\n        _12333 = _11837.x;\n    }\n    else\n    {\n        _12333 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_11832.w * _12333);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _12354 = _879.fa_stereo_px.x > 0.0;\n    bool _12362;\n    if (_12354)\n    {\n        _12362 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _12362 = _12354;\n    }\n    float4 _12363;\n    if (_12362)\n    {\n        _12363 = _879.fa_camera_pos_r;\n    }\n    else\n    {\n        _12363 = _879.fa_camera_pos;\n    }\n    float3 _12375 = fast::normalize(_12363.xyz - fa_world_pos);\n    int _12380 = int(_879.fa_gi.x + 0.5);\n    int _12385 = int(_879.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12385) && (k < 8); k++)\n    {\n        int param = _12380 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12375;\n        float3 _12410 = fa_gi_grid(param, param_1, param_2, param_3, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12415 = param_3 * left;\n        acc += (_12410 * _12415);\n        left -= _12415;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_879.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12444 = fa_gi_light(param, param_1, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _12444;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _879, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_879.fa_gi_px.x > 0.5)\n    {\n        float4 _12485 = float4(fa_world_pos, 1.0);\n        float2 _12504 = float2(dot(_879.fa_ct_vpx, _12485), dot(_879.fa_ct_vpy, _12485)) / float2(fast::max(dot(_879.fa_ct_vpw, _12485), 9.9999997473787516355514526367188e-05));\n        float _12513;\n        if (_879.fa_ct_a.y > 0.5)\n        {\n            _12513 = (_12504.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12513 = 0.5 - (_12504.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_12504.x * 0.5) + 0.5, _12513) * _879.fa_ct_a.zw), int2(0), int2(_879.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_879.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _879.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _879, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_879.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_879.fa_cl_info.x) + int(_879.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _879, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _879)\n{\n    return li * ((_879.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8458;\n    if (fa_lm.z > 0.5)\n    {\n        _8458 = 0.0;\n    }\n    else\n    {\n        _8458 = 1.0 - fast::clamp(_879.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8471 = _879.fa_gi_px.y > 0.5;\n    if ((_8458 >= 1.0) && (!_8471))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _879) + 3;\n    float4 _8486 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8501;\n    if (_8471)\n    {\n        _8501 = (int(_8486.y + 0.5) & (int(_879.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8501 = _8471;\n    }\n    if (_8501)\n    {\n        return 0.0;\n    }\n    bool _8506 = _8458 < 1.0;\n    bool _8512;\n    if (_8506)\n    {\n        _8512 = _8486.w > 0.5;\n    }\n    else\n    {\n        _8512 = _8506;\n    }\n    return _8512 ? _8458 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _879) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _879);\n    float3 _8767 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8773;\n    if (fa_light_type(param_2, _879, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8773 = fast::normalize(_8767);\n    }\n    else\n    {\n        _8773 = fast::normalize(_8767 - world_pos);\n    }\n    float3 _8788;\n    if (dot(gn, _8773) < 0.0)\n    {\n        _8788 = -gn;\n    }\n    else\n    {\n        _8788 = gn;\n    }\n    return _8788;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1056 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1069 = (c - (ru * hx)) - p;\n        float3 _1075 = ru * (2.0 * hx);\n        float _1081 = fast::max(dot(_1075, _1075), 9.9999999392252902907785028219223e-09);\n        float _1085 = dot(_1069, _1075);\n        float t = fast::clamp((-_1085) / _1081, 0.0, 1.0);\n        if (_1056)\n        {\n            float _1100 = dot(r, _1075);\n            float _1106 = _1081 - (_1100 * _1100);\n            if (abs(_1106) > (9.9999997473787516355514526367188e-06 * _1081))\n            {\n                t = fast::clamp(((dot(r, _1069) * _1100) - _1085) / _1106, 0.0, 1.0);\n            }\n        }\n        return (p + _1069) + (_1075 * t);\n    }\n    float3 q = p;\n    float _1138 = dot(r, axis);\n    bool _1146;\n    if (_1056)\n    {\n        _1146 = abs(_1138) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1146 = _1056;\n    }\n    if (_1146)\n    {\n        float _1156 = dot(c - p, axis) / _1138;\n        if (_1156 > 0.0)\n        {\n            q = p + (r * _1156);\n        }\n    }\n    float3 _1169 = q - c;\n    float2 xy = float2(dot(_1169, ru), dot(_1169, uu));\n    if (shape > 0.5)\n    {\n        float _1184 = length(xy);\n        if (_1184 > hx)\n        {\n            xy *= (hx / _1184);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _751 = abs(d);\n    float _753 = _751.x;\n    float _755 = _751.y;\n    bool _756 = _753 >= _755;\n    bool _764;\n    if (_756)\n    {\n        _764 = _753 >= _751.z;\n    }\n    else\n    {\n        _764 = _756;\n    }\n    int _765;\n    if (_764)\n    {\n        _765 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _779;\n        if (_755 >= _751.z)\n        {\n            _779 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _779 = (d.z > 0.0) ? 4 : 5;\n        }\n        _765 = _779;\n    }\n    return _765;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _975 = dot(d, right);\n    float _979 = dot(d, up);\n    float _990;\n    if (((_975 * _975) + (_979 * _979)) > 1.0000000133514319600180897396058e-10)\n    {\n        _990 = precise::atan2(_979, _975) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _990 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_990 - floor(_990)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1222 = fa_light_base(param, _879);\n    bool _1226 = _879.fa_ambient.w > 4.5;\n    int param_1 = _1222;\n    float4 _1230 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1222 + 1;\n    float4 _1235 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1238 = _1235.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1250 = _1226 && (_1238 > 2.5);\n    fa_light_is_area = _1250;\n    bool _1252 = _1238 < 0.5;\n    float3 l;\n    if (_1252)\n    {\n        l = fast::normalize(_1230.xyz);\n        if (_1226)\n        {\n            int param_3 = _1222 + 6;\n            float4 _1266 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1266.z > 0.5)\n            {\n                int param_4 = _1222 + 4;\n                float4 _1276 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1222 + 5;\n                float4 _1281 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1266.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1276.xyz) * _1276.w, (-dot(world_pos, _1281.xyz)) * _1281.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1311 = _1230.xyz;\n        float3 _1313 = _1311 - world_pos;\n        float3 to_light = _1313;\n        float _1316 = length(_1313);\n        float reach = _1316;\n        bool front = true;\n        if (_1250)\n        {\n            int param_8 = _1222 + 7;\n            reach = fast::max(_1316 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1222 + 4;\n            float4 _1340 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1222 + 5;\n            float4 _1345 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1222 + 6;\n            float4 _1350 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1351 = _1350.w;\n            int param_12 = _1222 + 2;\n            float3 _1358 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1360 = _1351 > 1.5;\n            bool _1368;\n            if (!_1360)\n            {\n                _1368 = dot(_1358, to_light) < 0.0;\n            }\n            else\n            {\n                _1368 = _1360;\n            }\n            front = _1368;\n            float3 r = float3(0.0);\n            bool _1375 = _879.fa_stereo_px.x > 0.0;\n            bool _1386;\n            if (_1375)\n            {\n                _1386 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n            }\n            else\n            {\n                _1386 = _1375;\n            }\n            float4 _1387;\n            if (_1386)\n            {\n                _1387 = _879.fa_camera_pos_r;\n            }\n            else\n            {\n                _1387 = _879.fa_camera_pos;\n            }\n            float3 _1400 = _1387.xyz - world_pos;\n            bool _1404 = dot(n, n) > 0.5;\n            bool _1412;\n            if (_1404)\n            {\n                _1412 = dot(_1400, _1400) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1412 = _1404;\n            }\n            if (_1412)\n            {\n                r = reflect(-fast::normalize(_1400), fast::normalize(n));\n            }\n            float3 param_13 = _1311;\n            float3 param_14 = _1358;\n            float3 param_15 = _1340.xyz;\n            float3 param_16 = _1345.xyz;\n            float param_17 = _1340.w;\n            float param_18 = _1345.w;\n            float param_19 = _1351;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1448 = length(to_light);\n        dist = _1448;\n        l = to_light / float3(fast::max(_1448, 9.9999997473787516355514526367188e-05));\n        float _1462 = reach / fast::max(_1230.w, 0.001000000047497451305389404296875);\n        float _1468 = fast::clamp(1.0 - (_1462 * _1462), 0.0, 1.0);\n        float _1470;\n        if (front)\n        {\n            _1470 = _1468 * _1468;\n        }\n        else\n        {\n            _1470 = 0.0;\n        }\n        atten = _1470;\n        bool _1481 = _1238 < 2.5;\n        if ((_1238 > 1.5) && _1481)\n        {\n            int param_22 = _1222 + 2;\n            float4 _1489 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1499 = _1489.w;\n            int param_23 = _1222 + 3;\n            float4 _1504 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1505 = _1504.x;\n            float cos_inner = _1505;\n            if (_1505 > 1.5)\n            {\n                cos_inner = mix(_1499, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1499, cos_inner, dot(-l, fast::normalize(_1489.xyz)));\n        }\n        if (_1226 && (_1238 < 1.5))\n        {\n            int param_24 = _1222 + 6;\n            float4 _1529 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1529.z > 0.5)\n            {\n                float3 _1537 = -to_light;\n                int param_25 = _1222 + 4;\n                int param_26 = _1222 + 5;\n                float3 _1551 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1555 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1564 = float3(dot(_1537, _1551), dot(_1537, _1555), dot(_1537, cross(_1551, _1555)));\n                float3 param_27 = _1564;\n                int _1568 = fa_cube_face(param_27);\n                int param_28 = _1568;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1595 = float2(dot(_1564, cross(param_29, param_30)), dot(_1564, param_30)) / float2(fast::max(dot(_1564, param_29), 9.9999997473787516355514526367188e-05));\n                int _1599 = _1568 / 3;\n                float2 param_31 = _1529.xy + (float2(float(_1568 - (_1599 * 3)), float(_1599)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1595.x), 0.5 - (0.5 * _1595.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1222 + 7;\n            float4 _1629 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1629.z > 0.5)\n            {\n                int param_34 = _1222 + 2;\n                int param_35 = _1222 + 4;\n                int param_36 = _1222 + 5;\n                float2 param_37 = _1629.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1226 && _1481)\n            {\n                int param_42 = _1222 + 6;\n                float4 _1676 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1222 + 7;\n                float4 _1681 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1684 = _1676.z > 0.5;\n                bool _1691;\n                if (!_1684)\n                {\n                    _1691 = _1681.z > 0.5;\n                }\n                else\n                {\n                    _1691 = _1684;\n                }\n                if (_1691)\n                {\n                    int param_44 = _1222 + 2;\n                    float4 _1698 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1702 = fast::normalize(_1698.xyz);\n                    int param_45 = _1222 + 4;\n                    float4 _1707 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1222 + 5;\n                    float4 _1712 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1684)\n                    {\n                        float3 _1720 = -to_light;\n                        float _1727 = _1698.w;\n                        float _1743 = 0.5 / fast::max(dot(_1720, _1702) * (sqrt(fast::max(1.0 - (_1727 * _1727), 0.0)) / fast::max(_1727, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1676.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1720, _1707.xyz) * _1743), 0.5 - (dot(_1720, _1712.xyz) * _1743));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1681.z > 0.5)\n                    {\n                        float2 param_49 = _1681.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1702;\n                        float3 param_52 = _1707.xyz;\n                        float3 param_53 = _1712.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13912 = _1235.xyz * atten;\n    if (_1226)\n    {\n        _13912 *= fa_light_tint;\n    }\n    int _1812;\n    if (_1252)\n    {\n        _1812 = 0;\n    }\n    else\n    {\n        _1812 = ((_1238 > 1.5) && (_1238 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13912, atten, 1.0, dist, _1812 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2568)\n{\n    float _2556;\n    if (i == 0)\n    {\n        _2556 = _2568.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2574;\n        if (i == 1)\n        {\n            _2574 = _2568.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2582;\n            if (i == 2)\n            {\n                _2582 = _2568.fa_shadow_split.z;\n            }\n            else\n            {\n                _2582 = _2568.fa_shadow_split.w;\n            }\n            _2574 = _2582;\n        }\n        _2556 = _2574;\n    }\n    return _2556;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    int param = (int(_2568.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3025 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2568);\n    int _3028 = entry & 3;\n    float _3031;\n    if (_3028 == 0)\n    {\n        _3031 = _3025.x;\n    }\n    else\n    {\n        float _3039;\n        if (_3028 == 1)\n        {\n            _3039 = _3025.y;\n        }\n        else\n        {\n            float _3047;\n            if (_3028 == 2)\n            {\n                _3047 = _3025.z;\n            }\n            else\n            {\n                _3047 = _3025.w;\n            }\n            _3039 = _3047;\n        }\n        _3031 = _3039;\n    }\n    return _3031;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2568)\n{\n    float _3074 = 0.125 * exp2(float(level0));\n    float _3080 = exp2(float(got - level0));\n    float _3103 = _3074 * _3080;\n    return float4(_2568.fa_vsm_win[got].xy + (floor((page + floor(((_2568.fa_vsm_win[level0].xy - _2568.fa_vsm_win[got].xy) / float2(_3074)) + float2(0.5))) / float2(_3080)) * _3103), _3103, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    float _3122 = 0.125 * exp2(float(level0));\n    float2 _3131 = floor((at - _2568.fa_vsm_win[level0].xy) / float2(_3122));\n    float _3133 = _3131.x;\n    bool _3134 = _3133 < 0.0;\n    bool _3141;\n    if (!_3134)\n    {\n        _3141 = _3131.y < 0.0;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3133 >= 64.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3131.y >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3171 = (int2(_2568.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3131)) & int2(63);\n    int param = level0;\n    int param_1 = (_3171.y * 64) + _3171.x;\n    float _3183 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2568);\n    if (_3183 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3195 = (int(_3183 + 0.5) >> 14) & 15;\n    if (_3195 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3195;\n        float2 param_4 = _3131;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2568).xyz, _3183);\n    }\n    return float4(_2568.fa_vsm_win[level0].xy + (_3131 * _3122), _3122, _3183);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2568)\n{\n    int _3232 = int(found.w + 0.5);\n    int _3240 = (_3232 & 16383) - 1;\n    int _3246 = int(_2568.fa_vsm_az.w + 0.5);\n    float _3250 = found.z * 0.0078125;\n    float _3255;\n    if (_2568.fa_shadow_bias.y > 0.0)\n    {\n        _3255 = _2568.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3255 = found.z * 0.01171875;\n    }\n    float _3268 = _3255 * b.z;\n    int _3294 = _3240 / _3246;\n    float2 _3305 = float2(float(_3240 - (_3294 * _3246)), float(_3294)) * 136.0;\n    uv = ((_3305 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3268)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2568.fa_vsm_atlas.xy;\n    rect = float4((_3305 + float2(0.5)) / _2568.fa_vsm_atlas.xy, (_3305 + float2(135.5)) / _2568.fa_vsm_atlas.xy);\n    float _3339 = fast::max(_2568.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3344;\n    if (_2568.fa_shadow_bias.x > 0.0)\n    {\n        _3344 = _2568.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3344 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3268)) - _2568.fa_vsm_ax.w) * _2568.fa_vsm_ay.w, 0.0, 1.0) - ((_3344 * (1.0 + (0.5 * b.w))) / _3339), _3250, _3339, ((_3250 * fast::min(b.w, 3.0)) * 0.5) / _3339);\n    fa_vsm_fresh = float(_3232 >> 18);\n    return (_3232 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2568)\n{\n    float _2872 = fast::max(_2568.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2877 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2883 = sqrt(1.0 - (_2877 * _2877));\n    float _2891 = fast::min(_2883 / fast::max(_2877, 0.20000000298023223876953125), 4.0);\n    float _2896;\n    if (_2568.fa_shadow_bias.y > 0.0)\n    {\n        _2896 = _2568.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2896 = 1.5 * _2568.fa_shadow_info[ci].x;\n    }\n    float4 _2921 = _2568.fa_shadow_mat[ci] * float4(world + (n * (_2896 * _2883)), 1.0);\n    rect = _2568.fa_shadow_rect[ci];\n    uv = _2921.xy;\n    z = float4(0.0);\n    float _2929 = _2921.x;\n    bool _2932 = _2929 < rect.x;\n    bool _2941;\n    if (!_2932)\n    {\n        _2941 = _2929 > rect.z;\n    }\n    else\n    {\n        _2941 = _2932;\n    }\n    bool _2950;\n    if (!_2941)\n    {\n        _2950 = _2921.y < rect.y;\n    }\n    else\n    {\n        _2950 = _2941;\n    }\n    bool _2959;\n    if (!_2950)\n    {\n        _2959 = _2921.y > rect.w;\n    }\n    else\n    {\n        _2959 = _2950;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2921.z > 1.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    if (_2966)\n    {\n        return false;\n    }\n    float _2975;\n    if (_2568.fa_shadow_bias.x > 0.0)\n    {\n        _2975 = _2568.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2975 = 1.5 * _2568.fa_shadow_info[ci].x;\n    }\n    z = float4(_2921.z - ((_2975 * (1.0 + (0.5 * _2891))) / _2872), _2568.fa_shadow_info[ci].x, _2872, ((_2568.fa_shadow_info[ci].x * fast::min(_2891, 3.0)) * 0.5) / _2872);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2615 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2619;\n    if (conv.x < 0.5)\n    {\n        _2619 = _2615;\n    }\n    else\n    {\n        _2619 = (conv.y * conv.z) / (conv.z - (_2615 * (conv.z - conv.y)));\n    }\n    return _2619;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _879, thread float4& gl_FragCoord)\n{\n    float _2517;\n    if (gl_FragCoord.x >= _879.fa_stereo_px.x)\n    {\n        _2517 = _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _2517 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2517, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2665 = fa_shadow_noise(_879, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2671 = float2(cos(_2665), sin(_2665));\n    float2 dir = _2671;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2680;\n        if (k < 0.0)\n        {\n            _2680 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2680 = k;\n        }\n        float _2703 = fast::clamp((_2680 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2721 = sqrt((float(i) + 0.5) * 0.0625) * _2703;\n            float2 param_3 = uv + (dir * (_2568.fa_shadow_bias.zw * _2721));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2735 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2735 < (zr - (_2721 * plane)))\n            {\n                sum += _2735;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2763 = sum / cnt;\n        float _2773;\n        if (k < 0.0)\n        {\n            _2773 = (-k) / fast::max(_2763, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2773 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2763, 0.0) * unit) * _2773) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2671;\n    }\n    float lit = 0.0;\n    int _2807 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2807; i_1++)\n    {\n        float _2826 = sqrt((float(i_1) + 0.5) / float(_2807)) * radius;\n        float2 param_7 = uv + (dir * (_2568.fa_shadow_bias.zw * _2826));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2826 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2807);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex)\n{\n    if (_879.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4328 = int(_2568.fa_shadow_cfg.x + 0.5);\n    if (_4328 < 1)\n    {\n        return 1.0;\n    }\n    bool _4337 = _2568.fa_shadow_lcfg.y > 0.5;\n    float _4347 = dot(world - _2568.fa_shadow_eye.xyz, _2568.fa_shadow_fwd.xyz);\n    float _4350;\n    if (_4337)\n    {\n        _4350 = _2568.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4328 - 1;\n        _4350 = fa_shadow_split_at(param, _2568);\n    }\n    if (_4347 > _4350)\n    {\n        return 1.0;\n    }\n    int _4372 = int(_2568.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4337)\n    {\n        int _4389 = int(_2568.fa_vsm_sel.w + 0.5);\n        float _4404 = log2(fast::max(((_2568.fa_vsm_sel.x * _4347) + _2568.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2568.fa_vsm_sel.z;\n        int _4409 = clamp(int(floor(_4404)), 0, _4389);\n        own = _4409;\n        if (((_2568.fa_shadow_cfg.y > 0.0) && (_4404 > 0.0)) && (_4409 < _4389))\n        {\n            t = fast::clamp((fract(_4404) - (1.0 - _2568.fa_shadow_cfg.y)) / _2568.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4434 = (_4372 == 2) && (own < _4389);\n        wide = _4434;\n        int _4436;\n        if (_4434)\n        {\n            _4436 = min((own + 2), _4389);\n        }\n        else\n        {\n            _4436 = own;\n        }\n        m = _4436;\n        end = _4389 + 1;\n        tries = _4389 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4452 = _4328 > 1;\n        bool _4459;\n        if (_4452)\n        {\n            _4459 = _4347 > _2568.fa_shadow_split.x;\n        }\n        else\n        {\n            _4459 = _4452;\n        }\n        if (_4459)\n        {\n            m = 1;\n        }\n        bool _4463 = _4328 > 2;\n        bool _4470;\n        if (_4463)\n        {\n            _4470 = _4347 > _2568.fa_shadow_split.y;\n        }\n        else\n        {\n            _4470 = _4463;\n        }\n        if (_4470)\n        {\n            m = 2;\n        }\n        bool _4474 = _4328 > 3;\n        bool _4481;\n        if (_4474)\n        {\n            _4481 = _4347 > _2568.fa_shadow_split.z;\n        }\n        else\n        {\n            _4481 = _4474;\n        }\n        if (_4481)\n        {\n            m = 3;\n        }\n        int _4485 = min(_4328, 4);\n        end = _4485;\n        tries = _4485;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4337)\n    {\n        pa = float4(dot(world, _2568.fa_vsm_ax.xyz), dot(world, _2568.fa_vsm_ay.xyz), dot(n, _2568.fa_vsm_ax.xyz), dot(n, _2568.fa_vsm_ay.xyz));\n        float _4521 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4527 = sqrt(1.0 - (_4521 * _4521));\n        pb = float4(dot(world, _2568.fa_vsm_az.xyz), dot(n, _2568.fa_vsm_az.xyz), _4527, fast::min(_4527 / fast::max(_4521, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4620;\n    int _4691;\n    float _4719;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4337)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4574 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2568);\n            float _4576 = _4574.w;\n            bool _4577 = _4576 >= 0.0;\n            has = _4577;\n            none = (_4576 > (-1.5)) && (!_4577);\n            if (_4577)\n            {\n                float4 param_3 = _4574;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4597 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2568);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4597;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4613 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2568);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4613;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4620 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4620 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4372;\n            float param_25 = _2568.fa_shadow_cfg.w;\n            float param_26 = _4620;\n            float _4662 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _879, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n            v = _4662;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4691 = end;\n            }\n            else\n            {\n                _4691 = m + 1;\n            }\n            m = _4691;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4337)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2568.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4719 = fa_shadow_split_at(param_27, _2568);\n                }\n                else\n                {\n                    _4719 = _2568.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4738 = _2568.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2568) - _4719, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4347 - (fa_shadow_split_at(param_29, _2568) - _4738)) / _4738, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4337)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4337)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4787 = fast::max(_2568.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2568.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4347 - (_2568.fa_shadow_split.x - _4787)) / _4787, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4808;\n        if ((found + 1) < _4328)\n        {\n            _4808 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4808 = 1.0;\n        }\n        s = mix(s, _4808, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4980 = _879.fa_ct_b.y > 0.5;\n    bool _4986;\n    if (_4980)\n    {\n        _4986 = _879.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4986 = _4980;\n    }\n    if (_4986)\n    {\n        float _5000 = dot(_879.fa_ct_fwd.xyz, fa_world_pos) + _879.fa_ct_fwd.w;\n        float4 _5008 = float4(fa_world_pos, 1.0);\n        float _5014 = dot(_879.fa_ct_vpw, _5008);\n        if (_5014 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5033 = float2(dot(_879.fa_ct_vpx, _5008), dot(_879.fa_ct_vpy, _5008)) / float2(_5014);\n            float _5038 = (_5033.x * 0.5) + 0.5;\n            float _5042;\n            if (_879.fa_ct_a.y > 0.5)\n            {\n                _5042 = (_5033.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5042 = 0.5 - (_5033.y * 0.5);\n            }\n            bool _5058 = _5038 >= 0.0;\n            bool _5064;\n            if (_5058)\n            {\n                _5064 = _5038 < 1.0;\n            }\n            else\n            {\n                _5064 = _5058;\n            }\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5042 >= 0.0;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5042 < 1.0;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            if (_5076)\n            {\n                float4 _5101 = fa_screen_tex.read(uint2(clamp(int2(float2(_5038, _5042) * _879.fa_ct_a.zw), int2(0), int2(_879.fa_ct_a.zw) - int2(1))), 0);\n                bool _5104 = _5101.w > 0.5;\n                bool _5120;\n                if (_5104)\n                {\n                    _5120 = abs(_5000 - _5101.x) <= (((0.00200000009499490261077880859375 * _5000) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5120 = _5104;\n                }\n                if (_5120)\n                {\n                    rt_hit = true;\n                    rt_vis = _5101.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5127 = !rt_hit;\n    bool _5134;\n    if (!_5127)\n    {\n        _5134 = _879.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5134 = _5127;\n    }\n    if (_5134)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5143 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n        sun = _5143;\n    }\n    if (rt_hit)\n    {\n        float _5150;\n        if (_879.fa_ct_b.z > 0.5)\n        {\n            _5150 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5150 = rt_vis;\n        }\n        return _5150;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5173 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5176 = _5173.w > 0.5;\n    bool _5186;\n    if (_5176)\n    {\n        _5186 = abs(d - _5173.x) <= tol;\n    }\n    else\n    {\n        _5186 = _5176;\n    }\n    if (_5186)\n    {\n        best = fast::min(best, mod(floor(_5173.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3403 = int(face.y + 0.5);\n    int _3414 = 32 >> _3403;\n    int _3417 = 32 >> ((want < _3403) ? _3403 : want);\n    int n = _3417;\n    float2 _3429 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3441 = int2(fast::clamp(floor(_3429 * float(_3417)), float2(0.0), float2(float(_3417 - 1))));\n    int2 page = _3441;\n    int _3459 = (((((_3414 * _3414) - (_3417 * _3417)) * 4) / 3) + (_3441.y * _3417)) + _3441.x;\n    int param = int(face.x + 0.5) + (_3459 >> 2);\n    float4 _3469 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3472 = _3459 & 3;\n    float _3476;\n    if (_3472 == 0)\n    {\n        _3476 = _3469.x;\n    }\n    else\n    {\n        float _3484;\n        if (_3472 == 1)\n        {\n            _3484 = _3469.y;\n        }\n        else\n        {\n            float _3492;\n            if (_3472 == 2)\n            {\n                _3492 = _3469.z;\n            }\n            else\n            {\n                _3492 = _3469.w;\n            }\n            _3484 = _3492;\n        }\n        _3476 = _3484;\n    }\n    if (_3476 < 0.5)\n    {\n        return -1;\n    }\n    int _3511 = int(_3476 + 0.5);\n    int _3515 = (_3511 >> 14) & 15;\n    int _3517 = 32 >> _3515;\n    n = _3517;\n    float _3520 = float(_3517);\n    page = int2(fast::clamp(floor(_3429 * _3520), float2(0.0), float2(float(_3517 - 1))));\n    int _3532 = (_3511 & 16383) - 1;\n    int _3537 = int(_2568.fa_vsm_az.w + 0.5);\n    float _3548 = ((2.0 * face.z) * q.z) / (_3520 * 128.0);\n    float _3553;\n    if (biases.y > 0.0)\n    {\n        _3553 = biases.y;\n    }\n    else\n    {\n        _3553 = 1.5 * _3548;\n    }\n    float3 _3567 = q + (dq * _3553);\n    float _3575 = _3567.z;\n    int _3595 = _3532 / _3537;\n    float2 _3605 = float2(float(_3532 - (_3595 * _3537)), float(_3595)) * 136.0;\n    uv = ((_3605 + float2(4.0)) + fast::clamp(((((_3567.xy / float2((2.0 * face.z) * fast::max(_3575, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2568.fa_vsm_atlas.xy;\n    rect = float4((_3605 + float2(0.5)) / _2568.fa_vsm_atlas.xy, (_3605 + float2(135.5)) / _2568.fa_vsm_atlas.xy);\n    float _3635;\n    if (biases.x > 0.0)\n    {\n        _3635 = biases.x;\n    }\n    else\n    {\n        _3635 = 1.5 * _3548;\n    }\n    z = float4(_3575 - (_3635 * (1.0 + (0.5 * biases.z))), _3548, (_3548 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3511 >> 18);\n    return _3515;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex)\n{\n    bool _3669 = _879.fa_pbr.z < 0.5;\n    bool _3676;\n    if (!_3669)\n    {\n        _3676 = _2568.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        return 1.0;\n    }\n    int param = (int(_2568.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3689 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3690 = _3689.x;\n    if (_3690 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3699 = int(_3690 + 0.5);\n    int param_1 = _3699;\n    float4 _3703 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3699 + 1;\n    float4 _3708 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3711 = _3703.y;\n    if (_3711 > 0.0)\n    {\n        float _3728 = 1.0 - smoothstep(0.75 * _3711, _3711, length(world - _2568.fa_shadow_eye.xyz));\n        fade = _3728;\n        if (_3728 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3736 = _3703.x;\n    bool _3737 = _3736 > 2.5;\n    int face = 0;\n    bool _3741 = _3736 > 3.5;\n    bool _3753;\n    if (!_3741)\n    {\n        bool _3746 = !_3737;\n        bool _3752;\n        if (_3746)\n        {\n            _3752 = _3736 > 1.5;\n        }\n        else\n        {\n            _3752 = _3746;\n        }\n        _3753 = _3752;\n    }\n    else\n    {\n        _3753 = _3741;\n    }\n    if (_3753)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3767 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3773 = sqrt(1.0 - (_3767 * _3767));\n    int _3778 = int(_3703.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3737)\n    {\n        int param_4 = _3699 + 2;\n        float4 _3797 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3699 + 3) + face;\n        float4 _3804 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3804.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3815 = world - lpos;\n        float3 axis;\n        if (_3741)\n        {\n            int param_6 = face;\n            float3 param_7 = _3815;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3773;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3699 + 4;\n            float3 _3845 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3699 + 5;\n            float3 _3851 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3699 + 6;\n            float3 _3857 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3815, _3845), dot(_3815, _3851), dot(_3815, _3857));\n            float3 _3877 = float3(dot(n, _3845), dot(n, _3851), dot(n, _3857));\n            axis = _3877;\n            dq = _3877 * _3773;\n        }\n        planes = _3797.xy;\n        bool _3887 = q.z < _3797.x;\n        bool _3896;\n        if (!_3887)\n        {\n            _3896 = q.z > planes.y;\n        }\n        else\n        {\n            _3896 = _3887;\n        }\n        bool _3909;\n        if (!_3896)\n        {\n            _3909 = abs(q.x) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3909 = _3896;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.y) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        if (_3922)\n        {\n            return 1.0;\n        }\n        float _3929 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3708.xy, fast::min(sqrt(1.0 - (_3929 * _3929)) / fast::max(abs(dot(n, _3815)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3804.xy, _3797.w, 0.0);\n        int _4002 = clamp(int(floor(log2(fast::max(fast::max((_2568.fa_vsm_sel.x * dot(world - _2568.fa_shadow_eye.xyz, _2568.fa_shadow_fwd.xyz)) + _2568.fa_vsm_sel.y, 0.0) / fast::max(_3797.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3708.z)), int(_3804.z + 0.5), 5);\n        own = _4002;\n        bool _4007 = (_3778 == 2) && (_4002 < 5);\n        wide = _4007;\n        tries = _4007 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4016 = (_3699 + 2) + (face * 6);\n        int param_15 = _4016;\n        int param_16 = _4016 + 1;\n        int param_17 = _4016 + 3;\n        float4 _4030 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4016 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4016 + 5;\n        float4 _4039 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4051 = _4039.x * fast::max(dot(_4030, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4068 = fast::clamp(dot(n, _4030.xyz), -1.0, 1.0);\n        float _4087 = fast::min(sqrt(1.0 - (_4068 * _4068)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4030, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4090 = _3708.y;\n        float _4092;\n        if (_4090 > 0.0)\n        {\n            _4092 = _4090;\n        }\n        else\n        {\n            _4092 = 1.5 * _4051;\n        }\n        float4 _4112 = float4(world + (n * (_4092 * _3773)), 1.0);\n        float _4116 = dot(_4030, _4112);\n        if (_4116 < _4039.y)\n        {\n            return 1.0;\n        }\n        float2 _4133 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4112), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4112)) / float2(_4116);\n        uv = _4133;\n        bool _4138 = _4133.x < rect.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = uv.x > rect.z;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4156;\n        if (!_4147)\n        {\n            _4156 = uv.y < rect.y;\n        }\n        else\n        {\n            _4156 = _4147;\n        }\n        bool _4165;\n        if (!_4156)\n        {\n            _4165 = uv.y > rect.w;\n        }\n        else\n        {\n            _4165 = _4156;\n        }\n        if (_4165)\n        {\n            return 1.0;\n        }\n        float _4171 = _3708.x;\n        float _4173;\n        if (_4171 > 0.0)\n        {\n            _4173 = _4171;\n        }\n        else\n        {\n            _4173 = 1.5 * _4051;\n        }\n        z = float4(_4116 - (_4173 * (1.0 + (0.5 * _4087))), _4051, (_4051 * fast::min(_4087, 3.0)) * 0.5, 0.0);\n        planes = _4039.yz;\n    }\n    float s = -1.0;\n    int _4213;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4245;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3737)\n        {\n            if (wide)\n            {\n                _4213 = min((own + 2), 5);\n            }\n            else\n            {\n                _4213 = own;\n            }\n            int param_20 = _4213;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4234 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2568);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4234;\n            if (_4234 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4245 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4245 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3778;\n        float param_37 = _3703.w;\n        float param_38 = _4245;\n        float _4288 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _879, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4288 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4288;\n        if (_3737)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4308;\n    if (s < 0.0)\n    {\n        _4308 = 1.0;\n    }\n    else\n    {\n        _4308 = mix(1.0, s, fade);\n    }\n    return _4308;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5206 = _879.fa_ct_b.w > 0.5;\n    bool _5212;\n    if (_5206)\n    {\n        _5212 = _879.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5212 = _5206;\n    }\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = _2568.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    if (_5218)\n    {\n        int param = (int(_2568.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5230 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5231 = _5230.z;\n        if (_5231 > 0.5)\n        {\n            traced = true;\n            float _5244 = dot(_879.fa_ct_fwd.xyz, world) + _879.fa_ct_fwd.w;\n            float _5250 = ((0.00200000009499490261077880859375 * _5244) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5256 = float4(world, 1.0);\n            float _5261 = dot(_879.fa_ct_vpw, _5256);\n            if (_5261 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5278 = float2(dot(_879.fa_ct_vpx, _5256), dot(_879.fa_ct_vpy, _5256)) / float2(_5261);\n                float _5283 = (_5278.x * 0.5) + 0.5;\n                float _5287;\n                if (_879.fa_ct_a.y > 0.5)\n                {\n                    _5287 = (_5278.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5287 = 0.5 - (_5278.y * 0.5);\n                }\n                bool _5303 = _5283 >= 0.0;\n                bool _5309;\n                if (_5303)\n                {\n                    _5309 = _5283 < 1.0;\n                }\n                else\n                {\n                    _5309 = _5303;\n                }\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5287 >= 0.0;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5287 < 1.0;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                if (_5321)\n                {\n                    int2 _5328 = int2(_879.fa_ct_a.zw);\n                    int2 _5339 = clamp(int2(float2(_5283, _5287) * _879.fa_ct_a.zw), int2(0), _5328 - int2(1));\n                    float _5343;\n                    if (_5231 < 1.5)\n                    {\n                        _5343 = 1.0;\n                    }\n                    else\n                    {\n                        _5343 = (_5231 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5358 = fa_screen_tex.read(uint2(_5339), 0);\n                    bool _5361 = _5358.w > 0.5;\n                    bool _5371;\n                    if (_5361)\n                    {\n                        _5371 = abs(_5244 - _5358.x) <= _5250;\n                    }\n                    else\n                    {\n                        _5371 = _5361;\n                    }\n                    if (_5371)\n                    {\n                        best = mod(floor(_5358.z / _5343), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5339 + int2(-1);\n                        int2 param_2 = _5328;\n                        float param_3 = _5244;\n                        float param_4 = _5250;\n                        float param_5 = _5343;\n                        float param_6 = best;\n                        float _5396 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5396;\n                        int2 param_7 = _5339 + int2(0, -1);\n                        int2 param_8 = _5328;\n                        float param_9 = _5244;\n                        float param_10 = _5250;\n                        float param_11 = _5343;\n                        float param_12 = _5396;\n                        float _5411 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5411;\n                        int2 param_13 = _5339 + int2(1, -1);\n                        int2 param_14 = _5328;\n                        float param_15 = _5244;\n                        float param_16 = _5250;\n                        float param_17 = _5343;\n                        float param_18 = _5411;\n                        float _5426 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5426;\n                        int2 param_19 = _5339 + int2(-1, 0);\n                        int2 param_20 = _5328;\n                        float param_21 = _5244;\n                        float param_22 = _5250;\n                        float param_23 = _5343;\n                        float param_24 = _5426;\n                        float _5441 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5441;\n                        int2 param_25 = _5339 + int2(1, 0);\n                        int2 param_26 = _5328;\n                        float param_27 = _5244;\n                        float param_28 = _5250;\n                        float param_29 = _5343;\n                        float param_30 = _5441;\n                        float _5456 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5456;\n                        int2 param_31 = _5339 + int2(-1, 1);\n                        int2 param_32 = _5328;\n                        float param_33 = _5244;\n                        float param_34 = _5250;\n                        float param_35 = _5343;\n                        float param_36 = _5456;\n                        float _5471 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5471;\n                        int2 param_37 = _5339 + int2(0, 1);\n                        int2 param_38 = _5328;\n                        float param_39 = _5244;\n                        float param_40 = _5250;\n                        float param_41 = _5343;\n                        float param_42 = _5471;\n                        float _5486 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5486;\n                        int2 param_43 = _5339 + int2(1);\n                        int2 param_44 = _5328;\n                        float param_45 = _5244;\n                        float param_46 = _5250;\n                        float param_47 = _5343;\n                        float param_48 = _5486;\n                        float _5501 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5501;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5504 = !traced;\n    bool _5511;\n    if (!_5504)\n    {\n        _5511 = _879.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5511 = _5504;\n    }\n    if (_5511)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5524 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n        m = _5524;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_screen_tex)\n{\n    bool _7656 = _879.fa_ct_a.x < 0.5;\n    bool _7663;\n    if (!_7656)\n    {\n        _7663 = _2568.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7663 = _7656;\n    }\n    if (_7663)\n    {\n        return 1.0;\n    }\n    int param = (int(_2568.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7676 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7677 = _7676.y;\n    float len = _7677;\n    if (_7677 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7687 = _879.fa_stereo_px.x > 0.0;\n    bool _7695;\n    if (_7687)\n    {\n        _7695 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _7695 = _7687;\n    }\n    float4 _7696;\n    if (_7695)\n    {\n        _7696 = _879.fa_camera_pos_r;\n    }\n    else\n    {\n        _7696 = _879.fa_camera_pos;\n    }\n    float _7707 = length(world - _7696.xyz);\n    float _7716 = 1.0 - smoothstep(0.5 * _879.fa_ct_b.x, _879.fa_ct_b.x, _7707);\n    if (_7716 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7722 = len;\n    float _7725 = fast::min(_7722, 0.89999997615814208984375 * dist);\n    len = _7725;\n    float _7730 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7707);\n    float _7735 = _7730 + (0.5 * _7725);\n    float3 _7741 = world + (gn * _7730);\n    float _7743 = fa_shadow_noise(_879, gl_FragCoord);\n    float occ = 0.0;\n    float _7804;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7758 = (float(k) + _7743) * 0.083333335816860198974609375;\n        float3 _7766 = _7741 + (l * (_7758 * len));\n        float4 _7772 = float4(_7766, 1.0);\n        float _7777 = dot(_879.fa_ct_vpw, _7772);\n        if (_7777 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7795 = float2(dot(_879.fa_ct_vpx, _7772), dot(_879.fa_ct_vpy, _7772)) / float2(_7777);\n        float _7799 = _7795.x * 0.5;\n        float _7800 = _7799 + 0.5;\n        if (_879.fa_ct_a.y > 0.5)\n        {\n            _7804 = (_7795.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7804 = 0.5 - (_7795.y * 0.5);\n        }\n        bool _7820 = _7800 < 0.0;\n        bool _7827;\n        if (!_7820)\n        {\n            _7827 = _7800 >= 1.0;\n        }\n        else\n        {\n            _7827 = _7820;\n        }\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7804 < 0.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7804 >= 1.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        if (_7841)\n        {\n            break;\n        }\n        float4 _7865 = fa_screen_tex.read(uint2(clamp(int2(float2(_7800, _7804) * _879.fa_ct_a.zw), int2(0), int2(_879.fa_ct_a.zw) - int2(1))), 0);\n        if (_7865.w < 0.5)\n        {\n            continue;\n        }\n        float _7883 = (dot(_879.fa_ct_fwd.xyz, _7766) + _879.fa_ct_fwd.w) - _7865.x;\n        if ((_7883 > _7730) && (_7883 < _7735))\n        {\n            occ = fast::max(occ, (1.0 - (_7758 * _7758)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7800, 0.5 - _7799), fast::min(_7804, 1.0 - _7804))));\n        }\n    }\n    return 1.0 - (occ * _7716);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8579 = fa_baked_keep(param, _879, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8579 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _879, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8605 = fa_light_sample_n(param_2, param_3, param_4, _879, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _13995 = _8605.color;\n    float _13996 = _8605.attenuation;\n    float _13997 = _8605.shadow;\n    bool _8609 = shadow_always || fa_light_is_area;\n    bool _8616;\n    if (!_8609)\n    {\n        _8616 = _2568.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    bool _8625;\n    if (!_8616)\n    {\n        _8625 = dot(seen, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8625 = _8616;\n    }\n    bool _8634;\n    if (!_8625)\n    {\n        _8634 = dot(coat, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8634 = _8625;\n    }\n    bool _8641;\n    if (_8634)\n    {\n        _8641 = _8605.type == 0;\n    }\n    else\n    {\n        _8641 = _8634;\n    }\n    if (_8641 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8605.direction;\n        float _8652 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13997 = _8652;\n        _13995 *= _8652;\n    }\n    else\n    {\n        bool _8667;\n        if (_8634)\n        {\n            _8667 = _8605.type != 0;\n        }\n        else\n        {\n            _8667 = _8634;\n        }\n        bool _8673;\n        if (_8667)\n        {\n            _8673 = _13996 > 0.0;\n        }\n        else\n        {\n            _8673 = _8667;\n        }\n        if (_8673)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _879);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8605.direction;\n            float _8692 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex, fa_screen_tex);\n            _13997 = _8692;\n            _13995 *= _8692;\n        }\n    }\n    bool _8706;\n    if (_8634)\n    {\n        _8706 = _879.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8706 = _8634;\n    }\n    bool _8712;\n    if (_8706)\n    {\n        _8712 = _13996 > 0.0;\n    }\n    else\n    {\n        _8712 = _8706;\n    }\n    if (_8712)\n    {\n        float _8719;\n        if (_8605.type == 0)\n        {\n            _8719 = 1000000000.0;\n        }\n        else\n        {\n            _8719 = _8605._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8605.direction;\n        float param_18 = _8719;\n        float _8737 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_screen_tex);\n        _13997 *= _8737;\n        _13995 *= _8737;\n    }\n    float _8750 = _13996;\n    float _8751 = _8750 * _8579;\n    _13996 = _8751;\n    float3 _8755 = _13995;\n    float3 _8756 = _8755 * _8579;\n    _13995 = _8756;\n    return LightSample{ _8605.direction, _8756, _8751, _13997, _8605._distance, _8605.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8827 = v - (n * dot(v, n));\n    float3 t = _8827;\n    float _8831 = dot(_8827, _8827);\n    float l2 = _8831;\n    if (_8831 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8841;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8841 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8841 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8841;\n        l2 = dot(_8841, _8841);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9228;\n    if ((j == 0) || (j == 7))\n    {\n        _9228 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9238;\n        if ((j == 3) || (j == 4))\n        {\n            _9238 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9238 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9228 = _9238;\n    }\n    float _9259;\n    if ((j == 1) || (j == 2))\n    {\n        _9259 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9268;\n        if ((j == 5) || (j == 6))\n        {\n            _9268 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9268 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9259 = _9268;\n    }\n    return (pc + (ex * _9228)) + (ey * _9259);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8876 = dot(a, a);\n    float _8880 = dot(b, b);\n    if ((_8876 < 1.0000000195414813782625560981111e-24) || (_8880 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8894 = a * rsqrt(_8876);\n    float3 _8899 = b * rsqrt(_8880);\n    float _8903 = dot(_8894, _8899);\n    float _8906 = abs(_8903);\n    float g = (((((((((((0.0416471660137176513671875 * _8906) - 0.1924748718738555908203125) * _8906) + 0.4179156124591827392578125) * _8906) - 0.616057217121124267578125) * _8906) + 0.777722418308258056640625) * _8906) - 0.999542415142059326171875) * _8906) + 1.570791721343994140625;\n    if (_8903 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8903 * _8903), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8894, _8899) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8963 = a.z > 0.0;\n    bool _8967 = b.z > 0.0;\n    if (_8963 && _8967)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8963 != _8967)\n        {\n            float3 _9002 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9002.z = 0.0;\n            if (_8963)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9002;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9002;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9002;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9002;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9051 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9077 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9103 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9129 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9051;\n    float3 param_1 = _9077;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9077;\n    float3 param_7 = _9103;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9103;\n    float3 param_13 = _9129;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9129;\n    float3 param_19 = _9051;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9297 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9315;\n    for (int k = 0; k < (2 * _9297); k++)\n    {\n        bool _9312 = k >= _9297;\n        if (_9312)\n        {\n            _9315 = k - _9297;\n        }\n        else\n        {\n            _9315 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9297 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9361 = 2 * _9315;\n            int param_4 = _9361 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9361 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9361 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9312));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9409 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9312)\n        {\n            float2 _14321 = sum;\n            _14321.y = _14321.y + _9409;\n            sum = _14321;\n        }\n        else\n        {\n            float2 _14324 = sum;\n            _14324.x = _14324.x + _9409;\n            sum = _14324;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9433 = fa_light_base(param, _879);\n    int param_1 = _9433;\n    int param_2 = _9433 + 1;\n    int param_3 = _9433 + 2;\n    int param_4 = _9433 + 4;\n    float4 _9455 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9433 + 5;\n    float4 _9460 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9433 + 6;\n    float4 _9465 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9466 = _9465.w;\n    float3 _9471 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9473 = _9466 < 1.5;\n    bool _9480;\n    if (_9473)\n    {\n        _9480 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9471) >= 0.0;\n    }\n    else\n    {\n        _9480 = _9473;\n    }\n    if (_9480)\n    {\n        return float3(0.0);\n    }\n    bool _9489 = (_9466 > 0.5) && _9473;\n    float _9493 = _9489 ? 1.0539000034332275390625 : 1.0;\n    float3 _9496 = _9455.xyz;\n    float _9498 = _9455.w;\n    float3 _9504 = _9460.xyz;\n    float _9506 = _9460.w;\n    float3 up = _9504 * (_9506 * _9493);\n    float _9512;\n    if (_9489)\n    {\n        _9512 = (3.1415927410125732421875 * _9498) * _9498;\n    }\n    else\n    {\n        _9512 = (4.0 * _9498) * _9506;\n    }\n    if (_9466 > 1.5)\n    {\n        float3 _9538 = cross(_9496, -_9471);\n        float3 perp = _9538;\n        float _9542 = dot(_9538, _9538);\n        float3 _9545;\n        if (_9542 > 1.0000000133514319600180897396058e-10)\n        {\n            _9545 = perp * rsqrt(_9542);\n        }\n        else\n        {\n            _9545 = _9504;\n        }\n        perp = _9545;\n        up = _9545 * _9506;\n    }\n    float _9566 = fast::max(_9512, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9576 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9576;\n    float3 param_10 = n;\n    float3 param_11 = _9471;\n    float3 param_12 = _9576;\n    float3 param_13 = n;\n    float3 param_14 = _9496 * (_9498 * _9493);\n    float3 param_15 = _9576;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9607 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9607;\n    float2 param_21 = _9607 + float2(64.0, 0.0);\n    float4 _9617 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9466;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9629 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9629.x) + (((f0 * _9617.x) + ((float3(f90) - f0) * _9617.y)) * _9629.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9471, _9471)) + _9566) / _9566) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _879) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7267 = 1.0 / alpha;\n    return ((2.0 + _7267) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7267)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7302 = fast::max(dot(L.nc, l), 0.0);\n    float _7308 = fast::max(dot(L.nc, h), 0.0);\n    float _7317 = ((_7308 * _7308) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7317) * _7317)) * (0.5 / fast::max(mix((2.0 * _7302) * L.coat_ndv, _7302 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7302)) * _7302;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9666;\n    if (bool(L.sheen_on))\n    {\n        _9666 = L.sheen_scale;\n    }\n    else\n    {\n        _9666 = 1.0;\n    }\n    float3 result = base * (L.keep * _9666);\n    float3 _9679 = fast::normalize(l + v);\n    int param = li;\n    float3 _9690 = fa_light_rgb(param, _879, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9699 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9679), 0.0);\n        float param_3 = _9699;\n        float param_4 = ndv;\n        result += ((L.sheen * _9690) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9699)) * _9699) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9679;\n        float param_8 = fast::max(dot(v, _9679), 0.0);\n        result += (_9690 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7170 = tdh / at;\n    float _7174 = bdh / ab;\n    float _7186 = ((_7170 * _7170) + (_7174 * _7174)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7186) * _7186);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7370 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7374 = fast::max(_7370 * 0.25, 1.0);\n    float _7396 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7400 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7396) * powr(sqrt(fast::max(1.0 - (_7396 * _7396), 0.0)), _7370)) * (_7370 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7400) * powr(sqrt(fast::max(1.0 - (_7400 * _7400), 0.0)), _7374)) * (_7374 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7447 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7460 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7526 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7526) * _7526);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7460;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7447));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6434 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6437 = _6434.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6437 * _6437, exp2((-9.27999973297119140625) * ndv)) * _6437) + _6434.y)) + _6434.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5869 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5876 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5883 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5889 = dot(bx.xyz, d);\n    float _5893 = dot(by.xyz, d);\n    float _5897 = dot(bz.xyz, d);\n    float _5903;\n    if (_5889 > 9.9999999747524270787835121154785e-07)\n    {\n        _5903 = (1.0 - _5869) / _5889;\n    }\n    else\n    {\n        float _5917;\n        if (_5889 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5917 = ((-1.0) - _5869) / _5889;\n        }\n        else\n        {\n            _5917 = 1000000015047466219876688855040.0;\n        }\n        _5903 = _5917;\n    }\n    float tx = _5903;\n    float _5934;\n    if (_5893 > 9.9999999747524270787835121154785e-07)\n    {\n        _5934 = (1.0 - _5876) / _5893;\n    }\n    else\n    {\n        float _5947;\n        if (_5893 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5947 = ((-1.0) - _5876) / _5893;\n        }\n        else\n        {\n            _5947 = 1000000015047466219876688855040.0;\n        }\n        _5934 = _5947;\n    }\n    float ty = _5934;\n    float _5963;\n    if (_5897 > 9.9999999747524270787835121154785e-07)\n    {\n        _5963 = (1.0 - _5883) / _5897;\n    }\n    else\n    {\n        float _5976;\n        if (_5897 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5976 = ((-1.0) - _5883) / _5897;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0;\n        }\n        _5963 = _5976;\n    }\n    float _5988 = tx;\n    float _5991 = (_5988 > 0.0) ? _5988 : 1000000015047466219876688855040.0;\n    tx = _5991;\n    float _5992 = ty;\n    float _5995 = (_5992 > 0.0) ? _5992 : 1000000015047466219876688855040.0;\n    ty = _5995;\n    float _6005 = fast::min(_5991, fast::min(_5995, (_5963 > 0.0) ? _5963 : 1000000015047466219876688855040.0));\n    if (_6005 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6021 = (fa_world_pos + (d * _6005)) - posw.xyz;\n    float3 _6026;\n    if (dot(_6021, _6021) > 1.0000000133514319600180897396058e-10)\n    {\n        _6026 = fast::normalize(_6021);\n    }\n    else\n    {\n        _6026 = d;\n    }\n    return _6026;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5702;\n    if (lv == 0)\n    {\n        _5702 = 0.0;\n    }\n    else\n    {\n        _5702 = res + 2.0;\n    }\n    float _5712;\n    if (lv == 0)\n    {\n        _5712 = 0.0;\n    }\n    else\n    {\n        _5712 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5702, _5712)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5758;\n    if (res > 64.5)\n    {\n        _5758 = 5.0;\n    }\n    else\n    {\n        _5758 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5773 = fast::clamp(rough, 0.0, 1.0) * (_5758 - 1.0);\n    int _5780 = int(fast::min(floor(_5773), _5758 - 2.0));\n    float _5785 = _5773 - float(_5780);\n    float3 param = d;\n    float2 _5789 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5780;\n    float2 param_4 = _5789;\n    float3 _5799 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5785 < 0.00200000009499490261077880859375)\n    {\n        return _5799;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5780 + 1;\n    float2 param_8 = _5789;\n    return mix(_5799, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5785));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _879, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6052 = (1.0 - _879.fa_rpa_tile.w) - _879.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6056 = _6052 > 0.0005000000237487256526947021484375;\n    bool _6062;\n    if (_6056)\n    {\n        _6062 = _879.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6062 = _6056;\n    }\n    if (_6062)\n    {\n        float _6068 = rough * rough;\n        float _6097 = 0.60000002384185791015625 * _6068;\n        outc = mix(mix(_879.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_879.fa_env_horizon.xyz, _879.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6068)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6097, 0.0500000007450580596923828125 + _6097, d.y))), ((_879.fa_env_sky.xyz + _879.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6068 * 0.60000002384185791015625)) * _6052;\n    }\n    float4 _6161;\n    float4 _6182;\n    float4 _6196;\n    float4 _6210;\n    float4 _6224;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _879.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6052;\n        bool _6151;\n        if (_6056)\n        {\n            _6151 = _879.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6151 = _6056;\n        }\n        bool run = _6151;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6161 = _879.fa_rpa_tile;\n            }\n            else\n            {\n                _6161 = _879.fa_rpb_tile;\n            }\n            origin = _6161.xy;\n            res = _6161.z;\n            wgt = _6161.w;\n            run = _6161.w > 0.0;\n            if (t == 1)\n            {\n                _6182 = _879.fa_rpa_pos;\n            }\n            else\n            {\n                _6182 = _879.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6196 = _879.fa_rpa_bx;\n            }\n            else\n            {\n                _6196 = _879.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6210 = _879.fa_rpa_by;\n            }\n            else\n            {\n                _6210 = _879.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6224 = _879.fa_rpa_bz;\n            }\n            else\n            {\n                _6224 = _879.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6182;\n                float4 param_2 = _6196;\n                float4 param_3 = _6210;\n                float4 param_4 = _6224;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_879);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _879, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6990 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6990, _6990) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6990), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7018;\n            if (L.aniso >= 0.0)\n            {\n                _7018 = L.b;\n            }\n            else\n            {\n                _7018 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7018, v), _7018), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7049 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7049.x) + (float3(L.f90) * _7049.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7119 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7119.x) + _7119.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _879, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _879)\n{\n    return fast::max(floor(_879.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _879)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _879).y;\n    }\n    return float2(_879.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7986 = fa_xm_size(param, _879);\n    int param_1 = k;\n    float2 _7990 = fa_xm_origin(param_1, _879);\n    float2 _7996 = (uv * _7986) - float2(0.5);\n    float2 _7999 = fract(_7996);\n    float2 _8002 = floor(_7996);\n    float2 param_2 = _7986;\n    float2 param_3 = _7990;\n    float2 param_4 = _8002;\n    float2 param_5 = _7986;\n    float2 param_6 = _7990;\n    float2 param_7 = _8002 + float2(1.0, 0.0);\n    float2 param_8 = _7986;\n    float2 param_9 = _7990;\n    float2 param_10 = _8002 + float2(0.0, 1.0);\n    float2 param_11 = _7986;\n    float2 param_12 = _7990;\n    float2 param_13 = _8002 + float2(1.0);\n    float3 _8044 = float3(_7999.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8044), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8044), float3(_7999.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8063 = fast::max(_879.fa_tr_b.w - 1.0, 0.0);\n    float _8067 = fast::clamp(lod, 0.0, _8063);\n    int _8071 = int(floor(_8067));\n    int param = _8071;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _879, fa_shadow_smp, fa_screen_tex);\n    float _8081 = float(_8071);\n    float _8082 = _8067 - _8081;\n    bool _8084 = _8082 > 0.001000000047497451305389404296875;\n    bool _8091;\n    if (_8084)\n    {\n        _8091 = _8081 < _8063;\n    }\n    else\n    {\n        _8091 = _8084;\n    }\n    if (_8091)\n    {\n        int param_2 = _8071 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _879, fa_shadow_smp, fa_screen_tex), float3(_8082));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8117 = fa_env_brdf(param, param_1);\n    float3 _8141 = ((float3(1.0) - fast::clamp((f0 * _8117.x) + (float3(f90) * _8117.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8141;\n    float _8147 = fast::max(s.thickness, 0.0);\n    bool _8152 = _8147 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8152)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8147);\n    }\n    bool _8177 = _879.fa_tr_a.w > 1.5;\n    bool _8183;\n    if (_8177)\n    {\n        _8183 = _879.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8183 = _8177;\n    }\n    bool _8190;\n    if (!_8183)\n    {\n        _8190 = _879.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8190 = _8183;\n    }\n    if (_8190)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8205 = float4(fa_world_pos, 1.0);\n    float _8210 = dot(_879.fa_ct_vpw, _8205);\n    float2 uv0 = float2(0.5);\n    if (_8210 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8228 = float2(dot(_879.fa_ct_vpx, _8205), dot(_879.fa_ct_vpy, _8205)) / float2(_8210);\n        float _8236;\n        if (_879.fa_ct_a.y > 0.5)\n        {\n            _8236 = (_8228.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8236 = 0.5 - (_8228.y * 0.5);\n        }\n        uv0 = float2((_8228.x * 0.5) + 0.5, _8236);\n    }\n    if (_879.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8257 = fa_xm_size(param_2, _879);\n        float2 _8265 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8257);\n        if (fa_screen_tex.read(uint2(int2(_8265)), 0).w > 0.5)\n        {\n            int _8285 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8308 = abs(dx) > _8285;\n                    bool _8316;\n                    if (!_8308)\n                    {\n                        _8316 = abs(dy) > _8285;\n                    }\n                    else\n                    {\n                        _8316 = _8308;\n                    }\n                    if (_8316)\n                    {\n                        continue;\n                    }\n                    float4 _8337 = fa_screen_tex.read(uint2(int2(fast::clamp(_8265 + float2(float(dx), float(dy)), float2(0.0), _8257 - float2(1.0)))), 0);\n                    if (_8337.w > 0.5)\n                    {\n                        acc += _8337.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8141 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8152)\n    {\n        float4 _8385 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8147), 1.0);\n        float _8390 = dot(_879.fa_ct_vpw, _8385);\n        uv = float2(0.5);\n        if (_8390 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8407 = float2(dot(_879.fa_ct_vpx, _8385), dot(_879.fa_ct_vpy, _8385)) / float2(_8390);\n            float _8415;\n            if (_879.fa_ct_a.y > 0.5)\n            {\n                _8415 = (_8407.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8415 = 0.5 - (_8407.y * 0.5);\n            }\n            uv = float2((_8407.x * 0.5) + 0.5, _8415);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_879.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _879, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2568)\n{\n    if (_2568.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2568.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4852 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4855;\n            if (_4852 == 0)\n            {\n                _4855 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4863;\n                if (_4852 == 1)\n                {\n                    _4863 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4871;\n                    if (_4852 == 2)\n                    {\n                        _4871 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4879;\n                        if (_4852 == 3)\n                        {\n                            _4879 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4879 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4852 == 4));\n                        }\n                        _4871 = _4879;\n                    }\n                    _4863 = _4871;\n                }\n                _4855 = _4863;\n            }\n            paint = mix(_4855, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4911 = int(_2568.fa_shadow_cfg.x + 0.5);\n    float _4921 = dot(world - _2568.fa_shadow_eye.xyz, _2568.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4924 = _4911 > 0;\n    bool _4933;\n    if (_4924)\n    {\n        int param = _4911 - 1;\n        _4933 = _4921 <= fa_shadow_split_at(param, _2568);\n    }\n    else\n    {\n        _4933 = _4924;\n    }\n    if (_4933)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4937 = _4911 > 1;\n        bool _4944;\n        if (_4937)\n        {\n            _4944 = _4921 > _2568.fa_shadow_split.x;\n        }\n        else\n        {\n            _4944 = _4937;\n        }\n        if (_4944)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4948 = _4911 > 2;\n        bool _4955;\n        if (_4948)\n        {\n            _4955 = _4921 > _2568.fa_shadow_split.y;\n        }\n        else\n        {\n            _4955 = _4948;\n        }\n        if (_4955)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4959 = _4911 > 3;\n        bool _4966;\n        if (_4959)\n        {\n            _4966 = _4921 > _2568.fa_shadow_split.z;\n        }\n        else\n        {\n            _4966 = _4959;\n        }\n        if (_4966)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10222 = int2(frag) & int2(3);\n    int _10225 = _10222.x;\n    int _10228 = _10222.y;\n    int _10229 = _10228 & 1;\n    int _10242 = _10228 >> 1;\n    return (float((4 * ((2 * ((_10225 & 1) ^ _10229)) + _10229)) + ((2 * ((_10225 >> 1) ^ _10242)) + _10242)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _879, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10265 = _879.fa_retro.z > 0.5;\n    if (_10265)\n    {\n        float3 param = c;\n        float3 _10270 = fa_linear_to_srgb(param);\n        c = _10270;\n    }\n    float _10275 = exp2(_879.fa_retro.x) - 1.0;\n    float _10280;\n    if (_879.fa_retro.y > 0.5)\n    {\n        float _10290;\n        if (gl_FragCoord.x >= _879.fa_stereo_px.x)\n        {\n            _10290 = _879.fa_stereo_px.x;\n        }\n        else\n        {\n            _10290 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10290, 0.0);\n        _10280 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10280 = 0.5;\n    }\n    c = floor((c * _10275) + float3(_10280)) / float3(_10275);\n    if (_10265)\n    {\n        float3 param_2 = c;\n        float3 _10320 = fa_srgb_to_linear(param_2);\n        c = _10320;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _879 [[buffer(1)]], constant fa_shadows& _2568 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> height [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13516 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13516 = -_13516;\n    }\n    float2 param = in.fa_uv;\n    float2 _12619 = fa_retro_uv(param, _879, gl_FragCoord);\n    bool _12626 = _879.fa_stereo_px.x > 0.0;\n    bool _12634;\n    if (_12626)\n    {\n        _12634 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _12634 = _12626;\n    }\n    float4 _12635;\n    if (_12634)\n    {\n        _12635 = _879.fa_camera_pos_r;\n    }\n    else\n    {\n        _12635 = _879.fa_camera_pos;\n    }\n    float3 _12647 = fast::normalize(_12635.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13516, in.fa_world_tangent, _12619, in.fa_vertex_color, _12647, short(gl_FrontFacing) };\n    Surface _12655 = fa_standard_surface(param_2, _879, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13547 = _12655.albedo;\n    float _13548 = _12655.alpha;\n    float3 _13549 = _12655.normal;\n    float _13550 = _12655.metallic;\n    float _13551 = _12655.roughness;\n    float _13552 = _12655.occlusion;\n    float3 _13553 = _12655.emission;\n    float _13554 = _12655.clearcoat;\n    float _13555 = _12655.clearcoat_roughness;\n    float3 _13556 = _12655.sheen_color;\n    float _13557 = _12655.sheen_roughness;\n    float _13558 = _12655.anisotropy;\n    float _13559 = _12655.anisotropy_rotation;\n    float _13560 = _12655.specular;\n    float _13561 = _12655.ior;\n    float3 _13562 = _12655.specular_color;\n    float _13563 = _12655.transmission;\n    float _13564 = _12655.thickness;\n    float3 _13565 = _12655.attenuation_color;\n    float _13566 = _12655.attenuation_distance;\n    float _13567 = _12655.hair;\n    float _13568 = _12655.hair_shift;\n    float _13569 = _12655.hair_secondary_shift;\n    float3 _13570 = _12655.hair_secondary_color;\n    float _13571 = _12655.hair_wrap;\n    float2 _13572 = _12655.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13516, in.fa_world_tangent, _12619, in.fa_vertex_color, _12647, short(gl_FrontFacing) };\n    Surface param_4 = _12655;\n    surface(param_3, param_4, height, height_smp);\n    _13547 = param_4.albedo;\n    _13548 = param_4.alpha;\n    _13549 = param_4.normal;\n    _13550 = param_4.metallic;\n    _13551 = param_4.roughness;\n    _13552 = param_4.occlusion;\n    _13553 = param_4.emission;\n    _13554 = param_4.clearcoat;\n    _13555 = param_4.clearcoat_roughness;\n    _13556 = param_4.sheen_color;\n    _13557 = param_4.sheen_roughness;\n    _13558 = param_4.anisotropy;\n    _13559 = param_4.anisotropy_rotation;\n    _13560 = param_4.specular;\n    _13561 = param_4.ior;\n    _13562 = param_4.specular_color;\n    _13563 = param_4.transmission;\n    _13564 = param_4.thickness;\n    _13565 = param_4.attenuation_color;\n    _13566 = param_4.attenuation_distance;\n    _13567 = param_4.hair;\n    _13568 = param_4.hair_shift;\n    _13569 = param_4.hair_secondary_shift;\n    _13570 = param_4.hair_secondary_color;\n    _13571 = param_4.hair_wrap;\n    _13572 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13516;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13547 = param_7;\n    _13549 = param_8;\n    if (_879.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572 };\n        float3 param_10 = _13516;\n        fa_apply_weather(param_9, param_10, fa_footprint, _879, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13547 = param_9.albedo;\n        _13548 = param_9.alpha;\n        _13549 = param_9.normal;\n        _13550 = param_9.metallic;\n        _13551 = param_9.roughness;\n        _13552 = param_9.occlusion;\n        _13553 = param_9.emission;\n        _13554 = param_9.clearcoat;\n        _13555 = param_9.clearcoat_roughness;\n        _13556 = param_9.sheen_color;\n        _13557 = param_9.sheen_roughness;\n        _13558 = param_9.anisotropy;\n        _13559 = param_9.anisotropy_rotation;\n        _13560 = param_9.specular;\n        _13561 = param_9.ior;\n        _13562 = param_9.specular_color;\n        _13563 = param_9.transmission;\n        _13564 = param_9.thickness;\n        _13565 = param_9.attenuation_color;\n        _13566 = param_9.attenuation_distance;\n        _13567 = param_9.hair;\n        _13568 = param_9.hair_shift;\n        _13569 = param_9.hair_secondary_shift;\n        _13570 = param_9.hair_secondary_color;\n        _13571 = param_9.hair_wrap;\n        _13572 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_879.fa_emissive.w > 0.5)\n    {\n        result = _13547;\n    }\n    else\n    {\n        float3 _12707 = fast::normalize(_13549);\n        float _12714 = fast::clamp(_13550, 0.0, 1.0);\n        float _12718 = fast::clamp(_13551, 0.0500000007450580596923828125, 1.0);\n        float _12722 = _12718 * _12718;\n        float _12726 = _12722 * _12722;\n        float _12731 = fast::max(dot(_12707, _12647), 9.9999997473787516355514526367188e-05);\n        float _12737 = 1.0 - _12714;\n        float _12738 = fast::clamp(_13563, 0.0, 1.0) * _12737;\n        float3 _12747 = (_13547 * _12737) * (1.0 - _12738);\n        float3 _12754 = mix(float3(0.039999999105930328369140625), _13547, float3(_12714));\n        float3 f0 = _12754;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _13516, in.fa_world_tangent, _12619, in.fa_vertex_color, _12647, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572 };\n        float3 param_13 = _12707;\n        float3 param_14 = _12647;\n        float param_15 = _12714;\n        float param_16 = _12718;\n        float3 param_17 = _12754;\n        FaLayers _12770 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _12707;\n        float3 lit = (fa_indirect_diffuse(param_18, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12747) * _13552;\n        if (_12770.on)\n        {\n            lit *= _12770.base_scale;\n        }\n        int _12792 = fa_cl_ndir + fa_cl_local;\n        float3 _12845;\n        float _12916;\n        for (int ln = 0; ln < _12792; ln++)\n        {\n            int param_19 = ln;\n            int _12805 = fa_cl_light(param_19, _879, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _12805;\n            if (fa_baked_keep(param_20, _879, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _13516;\n            bool _12818 = _879.fa_leaf_a.x > 0.0;\n            bool _12825;\n            if (_12818)\n            {\n                int param_21 = _12805;\n                _12825 = fa_light_type(param_21, _879, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _12825 = _12818;\n            }\n            if (_12825)\n            {\n                int param_22 = _12805;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _13516;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _879, fa_light_tex, fa_shadow_smp);\n            }\n            bool _12844;\n            if (_12770.on)\n            {\n                _12844 = _12770.coat > 0.0;\n            }\n            else\n            {\n                _12844 = _12770.on;\n            }\n            if (_12844)\n            {\n                _12845 = _12770.nc;\n            }\n            else\n            {\n                _12845 = _12707;\n            }\n            bool _12865;\n            if (!_12818)\n            {\n                _12865 = _12770.on && _12770.hair_on;\n            }\n            else\n            {\n                _12865 = _12818;\n            }\n            int param_25 = _12805;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _12707;\n            float3 param_29 = _12845;\n            bool param_30 = _12865;\n            LightSample _12880 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2568, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _12887 = dot(_12707, _12880.direction);\n            float _12888 = fast::max(_12887, 0.0);\n            float _12894 = _12880.attenuation * _12880.shadow;\n            float3 _12899 = fast::normalize(_12880.direction + _12647);\n            float _12904 = fast::max(dot(_12707, _12899), 0.0);\n            float _12909 = fast::max(dot(_12647, _12899), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12770.on)\n                {\n                    _12916 = _12770.f90;\n                }\n                else\n                {\n                    _12916 = 1.0;\n                }\n                int param_31 = _12805;\n                float3 param_32 = in.fa_world_pos;\n                float3 param_33 = _12707;\n                float3 param_34 = _12647;\n                float3 param_35 = _12747;\n                float3 param_36 = f0;\n                float param_37 = _12916;\n                float param_38 = _12718;\n                float param_39 = _12731;\n                float param_40 = _12894;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, _879, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_12770.on)\n                {\n                    FaLayers param_41 = _12770;\n                    float3 param_42 = area;\n                    int param_43 = _12805;\n                    float3 param_44 = _12707;\n                    float3 param_45 = _12647;\n                    float3 param_46 = _12880.direction;\n                    float param_47 = _12731;\n                    float param_48 = _12894;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, _879, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12770.on)\n                {\n                    FaLayers param_49 = _12770;\n                    float3 param_50 = _12747;\n                    float3 param_51 = f0;\n                    float3 param_52 = _12707;\n                    float3 param_53 = _12647;\n                    float3 param_54 = _12880.direction;\n                    float3 param_55 = _12899;\n                    float param_56 = _12888;\n                    float param_57 = _12731;\n                    float param_58 = _12904;\n                    float param_59 = _12909;\n                    float param_60 = _12722;\n                    float param_61 = _12726;\n                    int param_62 = _12805;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62, _879, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12894));\n                }\n                else\n                {\n                    float _13018 = ((_12904 * _12904) * (_12726 - 1.0)) + 1.0;\n                    int param_63 = _12805;\n                    lit += (((_12747 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12909, 5.0))) * (((_12726 / ((3.1415927410125732421875 * _13018) * _13018)) * (0.5 / fast::max(mix((2.0 * _12888) * _12731, _12888 + _12731, _12722), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12888))) * (fa_light_rgb(param_63, _879, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12888 * _12894));\n                }\n            }\n            if (_12818 && (!fa_light_is_area))\n            {\n                float _13086 = fast::clamp(-_12887, 0.0, 1.0);\n                if (_13086 > 0.0)\n                {\n                    int param_64 = _12805;\n                    lit += (((_12747 * _879.fa_leaf_b.xyz) * (fa_light_rgb(param_64, _879, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12894 * _13086) * powr(fast::clamp(dot(_12647, -_12880.direction), 9.9999997473787516355514526367188e-05, 1.0), _879.fa_leaf_a.y)) * _879.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _12770;\n        float3 param_66 = _12707;\n        float3 param_67 = _12647;\n        float3 param_68 = f0;\n        float param_69 = _12718;\n        float param_70 = _13552;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70, _879, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_12738 > 0.0)\n        {\n            float _13147;\n            if (_12770.on)\n            {\n                _13147 = _12770.f90;\n            }\n            else\n            {\n                _13147 = 1.0;\n            }\n            float _13155;\n            if (_12770.on)\n            {\n                _13155 = _12770.base_scale;\n            }\n            else\n            {\n                _13155 = 1.0;\n            }\n            Surface param_71 = Surface{ _13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572 };\n            float3 param_72 = _12707;\n            float3 param_73 = _12647;\n            float param_74 = _12718;\n            float3 param_75 = f0;\n            float param_76 = _13147;\n            float param_77 = _13155;\n            float param_78 = _12738;\n            float param_79 = fa_tr_blend;\n            float3 _13179 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, _879, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_79;\n            lit += _13179;\n        }\n        result = lit;\n    }\n    float3 _13186 = result;\n    float3 _13187 = _13186 + _13553;\n    result = _13187;\n    float3 param_80 = _13187;\n    float3 param_81 = in.fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81, fa_vsm_level, fa_vsm_fresh, _2568);\n    bool _13196 = _879.fa_fog.w > 0.0;\n    bool _13203;\n    if (!_13196)\n    {\n        _13203 = _879.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13203 = _13196;\n    }\n    if (_13203)\n    {\n        bool _13219;\n        if (_12626)\n        {\n            _13219 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n        }\n        else\n        {\n            _13219 = _12626;\n        }\n        float4 _13220;\n        if (_13219)\n        {\n            _13220 = _879.fa_camera_pos_r;\n        }\n        else\n        {\n            _13220 = _879.fa_camera_pos;\n        }\n        float3 _13230 = in.fa_world_pos - _13220.xyz;\n        float _13236 = dot(_13230, _879.fa_fog_c.xyz);\n        bool _13240 = _879.fa_fog_c.w > 0.5;\n        float _13241;\n        if (_13240)\n        {\n            _13241 = _13236;\n        }\n        else\n        {\n            _13241 = length(_13230);\n        }\n        float _13253 = _13241 - _879.fa_fog_b.x;\n        if (_13253 > 0.0)\n        {\n            float _13262 = _879.fa_fog.w * _13253;\n            float tau = _13262 * _13262;\n            if (_879.fa_fog_b.y > 0.0)\n            {\n                float _13278;\n                if (_13240)\n                {\n                    _13278 = in.fa_world_pos.y - (_879.fa_fog_c.y * _13236);\n                }\n                else\n                {\n                    bool _13298;\n                    if (_12626)\n                    {\n                        _13298 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13298 = _12626;\n                    }\n                    float4 _13299;\n                    if (_13298)\n                    {\n                        _13299 = _879.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13299 = _879.fa_camera_pos;\n                    }\n                    _13278 = _13299.y;\n                }\n                float _13318 = mix(_13278, in.fa_world_pos.y, fast::clamp(_879.fa_fog_b.x / _13241, 0.0, 1.0));\n                float _13322 = in.fa_world_pos.y - _13318;\n                float _13327 = _13318 - _879.fa_fog_b.z;\n                float _13332 = in.fa_world_pos.y - _879.fa_fog_b.z;\n                bool _13335 = _13327 <= 0.0;\n                bool _13336 = !_13335;\n                bool _13342;\n                if (_13336)\n                {\n                    _13342 = _879.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13342 = _13335;\n                }\n                float _13343;\n                if (_13342)\n                {\n                    _13343 = _879.fa_fog_b.y;\n                }\n                else\n                {\n                    _13343 = _879.fa_fog_b.y * exp(-fast::min(_879.fa_fog_b.w * _13327, 80.0));\n                }\n                bool _13370;\n                if (_13336)\n                {\n                    _13370 = _879.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13370 = _13335;\n                }\n                float _13371;\n                if (_13370)\n                {\n                    _13371 = _879.fa_fog_b.y * _13327;\n                }\n                else\n                {\n                    _13371 = (_879.fa_fog_b.y * (1.0 - exp(-fast::min(_879.fa_fog_b.w * _13327, 80.0)))) / _879.fa_fog_b.w;\n                }\n                bool _13396 = _13332 <= 0.0;\n                bool _13403;\n                if (!_13396)\n                {\n                    _13403 = _879.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13403 = _13396;\n                }\n                float _13404;\n                if (_13403)\n                {\n                    _13404 = _879.fa_fog_b.y * _13332;\n                }\n                else\n                {\n                    _13404 = (_879.fa_fog_b.y * (1.0 - exp(-fast::min(_879.fa_fog_b.w * _13332, 80.0)))) / _879.fa_fog_b.w;\n                }\n                float _13431;\n                if (abs(_13322) < 0.001000000047497451305389404296875)\n                {\n                    _13431 = _13343;\n                }\n                else\n                {\n                    _13431 = (_13404 - _13371) / _13322;\n                }\n                tau += (_13253 * fast::max(_13431, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_879.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13241 - _879.fa_retro_b.x) / fast::max(_879.fa_retro_b.y - _879.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _879.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13484 = 1.0 - fa_tr_blend;\n        result /= float3(_13484);\n        _13548 *= _13484;\n    }\n    if (_879.fa_retro.x > 0.0)\n    {\n        float3 param_82 = result;\n        float3 _13501 = fa_retro_depth(param_82, _879, gl_FragCoord);\n        result = _13501;\n    }\n    out.fa_frag_color = float4(result, _13548);\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2568",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _663, thread float4& gl_FragCoord)\n{\n    float2 _669;\n    if (_663.fa_retro_b.z > 0.5)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _212;\n    if (info.x < 0.0)\n    {\n        _212 = (-1.0) - info.x;\n    }\n    else\n    {\n        _212 = info.x;\n    }\n    int _223 = int(_212);\n    int param = _223 + (level0 >> 1);\n    float4 _230 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _235;\n    if ((level0 & 1) == 0)\n    {\n        _235 = _230.xy;\n    }\n    else\n    {\n        _235 = _230.zw;\n    }\n    float2 _254 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _257 = fract(uv);\n    float2 _272 = fast::min(floor((_257 * _254) * float2(0.0078125)), ceil(_254 * float2(0.0078125)) - float2(1.0));\n    int _288 = (int(_235.x) + (int(_272.y) * int(_235.y))) + int(_272.x);\n    int param_1 = (_223 + 8) + (_288 >> 2);\n    float4 _297 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _300 = _288 & 3;\n    float _304;\n    if (_300 == 0)\n    {\n        _304 = _297.x;\n    }\n    else\n    {\n        float _312;\n        if (_300 == 1)\n        {\n            _312 = _297.y;\n        }\n        else\n        {\n            float _320;\n            if (_300 == 2)\n            {\n                _320 = _297.z;\n            }\n            else\n            {\n                _320 = _297.w;\n            }\n            _312 = _320;\n        }\n        _304 = _312;\n    }\n    float _334 = fast::max(_304 - 1.0, 0.0);\n    float _339 = floor(_334 * 0.000244140625);\n    float _344 = _334 - (_339 * 4096.0);\n    float _349 = floor(_344 * 0.015625);\n    float2 _365 = fast::max(floor(info.yz * exp2(-_339)), float2(1.0));\n    return float4((((float2(_344 - (_349 * 64.0), _349) * 136.0) + float2(4.0)) + fast::clamp((_257 * _365) - (fast::min(floor(_272 * exp2(float(level0) - _339)), ceil(_365 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _365 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _422 = dx * info.yz;\n    float2 _427 = dy * info.yz;\n    float _431 = dot(_422, _422);\n    float _435 = dot(_427, _427);\n    float _457 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _467 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_431, _435), fast::max(_431, _435) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _457);\n    float _470 = floor(_467);\n    weight = _467 - _470;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_470);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_470 + 1.0, _457));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _497 = dx * tap.zw;\n    float2 _502 = dy * tap.zw;\n    float _510 = fast::max(length(_497), length(_502)) * side;\n    float _514;\n    if (_510 > 4.0)\n    {\n        _514 = 4.0 / _510;\n    }\n    else\n    {\n        _514 = 1.0;\n    }\n    return float4(_497 * _514, _502 * _514);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _556 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _562 = fast::min(_556, float2(128.0) - _556);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_562.x, _562.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _103;\n    if (bool(i.front_facing))\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = fast::normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = fast::normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (bool(i.front_facing))\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _663, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _696 = dfdx(i.uv);\n    float2 _700 = dfdy(i.uv);\n    float4 base_t;\n    if (_663.fa_vt[0].z > 0.5)\n    {\n        float4 param = _663.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _696;\n        float2 param_3 = _700;\n        float param_4 = _663.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _696;\n        float2 param_9 = _700;\n        float4 param_10 = param_5;\n        float param_11 = _663.fa_vt[0].w;\n        float4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _696;\n        float2 param_13 = _700;\n        float4 param_14 = param_6;\n        float param_15 = _663.fa_vt[0].w;\n        float4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_742.xy, _742.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_753.xy, _753.zw)), float4(param_7));\n        if (_663.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _663.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_19 = _663.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _812 = fa_tex_fix(param_21, param_22);\n    float4 _1917 = base_t;\n    _1917.x = _812.x;\n    _1917.y = _812.y;\n    _1917.z = _812.z;\n    base_t = _1917;\n    float4 _827 = (_1917 * _663.fa_base_color) * i.vertex_color;\n    float3 _1849 = i.world_normal;\n    float2 _1872 = float2(0.0);\n    if (_663.fa_maps.z > 0.5)\n    {\n        float2 _849 = dfdx(i.uv);\n        float2 _853 = dfdy(i.uv);\n        float4 normal_t;\n        if (_663.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _663.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _849;\n            float2 param_26 = _853;\n            float param_27 = _663.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _849;\n            float2 param_32 = _853;\n            float4 param_33 = param_28;\n            float param_34 = _663.fa_vt[1].w;\n            float4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _849;\n            float2 param_36 = _853;\n            float4 param_37 = param_29;\n            float param_38 = _663.fa_vt[1].w;\n            float4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_892.xy, _892.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_903.xy, _903.zw)), float4(param_30));\n            if (_663.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _663.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n        }\n        float param_42 = _663.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _962 = fa_tex_fix(param_44, param_45);\n        float3 m = (_962 * 2.0) - float3(1.0);\n        bool _969 = _663.fa_layers_f.w > 0.5;\n        bool _976;\n        if (_969)\n        {\n            _976 = _663.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1872 = m.xy;\n        }\n        else\n        {\n            float3 _985 = m;\n            float2 _987 = _985.xy * _663.fa_maps.x;\n            float3 _1926 = _985;\n            _1926.x = _987.x;\n            _1926.y = _987.y;\n            m = _1926;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1926;\n            _1849 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1001 = dfdx(i.uv);\n    float2 _1005 = dfdy(i.uv);\n    float4 mrt;\n    if (_663.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _663.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1001;\n        float2 param_51 = _1005;\n        float param_52 = _663.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1001;\n        float2 param_57 = _1005;\n        float4 param_58 = param_53;\n        float param_59 = _663.fa_vt[2].w;\n        float4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1001;\n        float2 param_61 = _1005;\n        float4 param_62 = param_54;\n        float param_63 = _663.fa_vt[2].w;\n        float4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1044.xy, _1044.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1055.xy, _1055.zw)), float4(param_55));\n        if (_663.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _663.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_67 = _663.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1113 = fa_tex_fix(param_69, param_70);\n    float4 _1930 = mrt;\n    _1930.x = _1113.x;\n    _1930.y = _1113.y;\n    _1930.z = _1113.z;\n    mrt = _1930;\n    float2 _1139 = dfdx(i.uv);\n    float2 _1143 = dfdy(i.uv);\n    float4 occ_t;\n    if (_663.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _663.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1139;\n        float2 param_74 = _1143;\n        float param_75 = _663.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1139;\n        float2 param_80 = _1143;\n        float4 param_81 = param_76;\n        float param_82 = _663.fa_vt[3].w;\n        float4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1139;\n        float2 param_84 = _1143;\n        float4 param_85 = param_77;\n        float param_86 = _663.fa_vt[3].w;\n        float4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1182.xy, _1182.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1193.xy, _1193.zw)), float4(param_78));\n        if (_663.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _663.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_90 = _663.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1253 = fa_tex_fix(param_92, param_93);\n    float2 _1265 = dfdx(i.uv);\n    float2 _1269 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_663.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _663.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1265;\n        float2 param_97 = _1269;\n        float param_98 = _663.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1265;\n        float2 param_103 = _1269;\n        float4 param_104 = param_99;\n        float param_105 = _663.fa_vt[4].w;\n        float4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1265;\n        float2 param_107 = _1269;\n        float4 param_108 = param_100;\n        float param_109 = _663.fa_vt[4].w;\n        float4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1308.xy, _1308.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1319.xy, _1319.zw)), float4(param_101));\n        if (_663.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _663.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_113 = _663.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1383 = fa_tex_fix(param_115, param_116);\n    float _1854 = _663.fa_layers_a.x;\n    float _1855 = _663.fa_layers_a.y;\n    float _1858 = _663.fa_layers_a.z;\n    float _1857 = _663.fa_layers_b.w;\n    float _1860 = _663.fa_layers_c.x;\n    if (_663.fa_layers_c.z > 0.5)\n    {\n        if (mod(_663.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1854 *= _1253.y;\n            _1855 *= _1253.z;\n            _1857 *= occ_t.w;\n        }\n        if (_663.fa_layers_c.z > 1.5)\n        {\n            _1858 *= mrt.x;\n            _1860 *= mrt.w;\n        }\n    }\n    return Surface{ _827.xyz, _827.w, _1849, fast::clamp(_663.fa_pbr.x * _1113.z, 0.0, 1.0), fast::clamp(_663.fa_pbr.y * _1113.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_663.fa_maps.y * (_1253.x - 1.0)), _663.fa_emissive.xyz + (_663.fa_model_emissive.xyz * _1383), _1854, _1855, _663.fa_layers_b.xyz, _1857, _1858, _663.fa_layers_a.w, _1860, _663.fa_layers_c.y, _663.fa_layers_d.xyz, _663.fa_tr_a.x, _663.fa_tr_a.y, _663.fa_tr_b.xyz, _663.fa_tr_a.z, _663.fa_layers_e.x, _663.fa_layers_e.y, _663.fa_layers_e.z, _663.fa_layers_f.xyz, _663.fa_layers_e.w, _1872 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _663 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> height [[texture(5)]], texture2d<float> fa_light_tex [[texture(6)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1720 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1720 = -_1720;\n    }\n    float2 param = in.fa_uv;\n    float2 _1551 = fa_retro_uv(param, _663, gl_FragCoord);\n    bool _1559 = _663.fa_stereo_px.x > 0.0;\n    bool _1567;\n    if (_1559)\n    {\n        _1567 = gl_FragCoord.x >= _663.fa_stereo_px.x;\n    }\n    else\n    {\n        _1567 = _1559;\n    }\n    float4 _1568;\n    if (_1567)\n    {\n        _1568 = _663.fa_camera_pos_r;\n    }\n    else\n    {\n        _1568 = _663.fa_camera_pos;\n    }\n    float3 _1581 = fast::normalize(_1568.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1720, in.fa_world_tangent, _1551, in.fa_vertex_color, _1581, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1720, in.fa_world_tangent, _1551, in.fa_vertex_color, _1581, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _663, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, height, height_smp);\n    float3 _1596 = fast::normalize(param_3.normal);\n    float3 _1611 = fast::normalize(float3(dot(in.fa_pre_r0, _1596), dot(in.fa_pre_r1, _1596), dot(in.fa_pre_r2, _1596)));\n    float _1623 = _1611.z;\n    float2 e = _1611.xy / float2((abs(_1611.x) + abs(_1611.y)) + abs(_1623));\n    if (_1623 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1666 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1673;\n    if (_1666)\n    {\n        _1673 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1673 = _1666;\n    }\n    if (_1673)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1136,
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
            "size": 1136,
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
            "size": 1136,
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
            "size": 1136,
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
