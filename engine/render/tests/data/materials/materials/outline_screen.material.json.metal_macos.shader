{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "metal_macos",
  "params": [
    "outlineColor",
    "outlineWidth"
  ],
  "textures": [
    "outlineMask"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _178 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_178 >> 16) & 255), float((_178 >> 8) & 255), float(_178 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69)\n{\n    float3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _69.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _69, thread uint& gl_InstanceIndex)\n{\n    bool _78 = _69.fa_stereo.x > 0.5;\n    bool _88;\n    if (_78)\n    {\n        _88 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _88 = _78;\n    }\n    float4x4 _90;\n    if (_88)\n    {\n        _90 = _69.fa_view_proj_r;\n    }\n    else\n    {\n        _90 = _69.fa_view_proj;\n    }\n    return _90;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _69, thread uint& gl_InstanceIndex, constant fa_material_vs& _305, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _324 = fast::max(_305.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _328 = length(v.world_normal);\n    if ((_324 <= 0.0) || (_328 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _352 = fa_view_proj_eye(_69, gl_InstanceIndex) * float4(v.world_normal / float3(_328), 0.0);\n    float2 _364 = (_352.xy * clip.w) - (clip.xy * _352.w);\n    float _369 = fast::max(_69.fa_retro.y, 0.001000000047497451305389404296875);\n    _364.x = _364.x * _369;\n    float _377 = length(_364);\n    if (_377 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _391 = ((_364 / float2(_377)) * _324) * 2.0;\n        _391.x = _391.x / _369;\n        float _399 = clip.w;\n        float4 _401 = clip;\n        float2 _403 = _401.xy + (_391 * _399);\n        clip.x = _403.x;\n        clip.y = _403.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _69)\n{\n    bool _107 = _69.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _127 = float2(_69.fa_retro.x * _69.fa_retro.y, _69.fa_retro.x) * 0.5;\n        float4 _128 = p;\n        float _131 = p.w;\n        float _142 = p.w;\n        float2 _143 = (floor(((_128.xy / float2(_131)) * _127) + float2(0.5)) / _127) * _142;\n        p.x = _143.x;\n        p.y = _143.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _69)\n{\n    float2 _155;\n    if (_69.fa_retro.z > 0.5)\n    {\n        _155 = uv * p.w;\n    }\n    else\n    {\n        _155 = uv;\n    }\n    return _155;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69, thread uint& gl_InstanceIndex, constant fa_material_vs& _305, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _424 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69);\n    float3 _618 = _424.world_pos;\n    fa_world_pos = _618;\n    fa_world_normal = _424.world_normal;\n    fa_world_tangent = _424.world_tangent;\n    fa_vertex_color = _424.color;\n    float4 clip = fa_view_proj_eye(_69, gl_InstanceIndex) * float4(_618, 1.0);\n    if (_69.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _424;\n        float4 param_7 = clip;\n        float3 param_8 = _618;\n        float4 _465 = fa_outline_hull(param_6, param_7, param_8, _69, gl_InstanceIndex, _305, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _465;\n        fa_vertex_color = float4(_305.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _476 = fa_retro_snap(param_9, _69);\n    clip = _476;\n    float2 param_10 = _424.uv;\n    float4 param_11 = _476;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _69);\n    float inside = 1.0;\n    if (_69.fa_stereo.x > 0.5)\n    {\n        float _495 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _638 = clip;\n        inside = _638.w + (_495 * _638.x);\n        _638.x = (0.5 * _638.x) + ((0.5 * _495) * _638.w);\n        clip = _638;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _69 [[buffer(0)]], constant fa_material_vs& _305 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69, gl_InstanceIndex, _305, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6545 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _879, thread float4& gl_FragCoord)\n{\n    float2 _10192;\n    if (_879.fa_retro_b.z > 0.5)\n    {\n        _10192 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10192 = uv;\n    }\n    return _10192;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1830 = _879.fa_cl_info.x < 0.0;\n    bool _1837;\n    if (!_1830)\n    {\n        _1837 = _879.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1837 = _1830;\n    }\n    bool _1845;\n    if (!_1837)\n    {\n        _1845 = _879.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1845 = _1837;\n    }\n    bool _1852;\n    if (!_1845)\n    {\n        _1852 = _879.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1852 = _1845;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = _879.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    if (_1859)\n    {\n        return float4(0.0);\n    }\n    float4 _1869 = float4(world_pos, 1.0);\n    float _1875 = dot(_879.fa_cl_vpw, _1869);\n    if (!(_1875 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1897 = float2(dot(_879.fa_cl_vpx, _1869), dot(_879.fa_cl_vpy, _1869)) / float2(_1875);\n    int _1901 = int(_879.fa_cl_grid.x);\n    int _1905 = int(_879.fa_cl_grid.y);\n    int param = (int(_879.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_879.fa_cl_fwd.xyz, world_pos) + _879.fa_cl_fwd.w, _879.fa_cl_grid.w) / _879.fa_cl_grid.w) * _879.fa_cl_grid.z)), 0, int(_879.fa_cl_info.y) - 1) * _1905) + clamp(int(floor(((_1897.y * 0.5) + 0.5) * _879.fa_cl_grid.y)), 0, _1905 - 1)) * _1901)) + clamp(int(floor(((_1897.x * 0.5) + 0.5) * _879.fa_cl_grid.x)), 0, _1901 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1981 = fa_cluster_texel(param, _879, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1981.x), int(_1981.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8525 = dot(_879.fa_ct_fwd.xyz, world_pos) + _879.fa_ct_fwd.w;\n    float _8528 = fwidth(_8525);\n    bool _8531 = _879.fa_ct_b.y > 0.5;\n    bool _8538;\n    if (!_8531)\n    {\n        _8538 = _879.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8538 = _8531;\n    }\n    if (_8538)\n    {\n        fa_rt_slope = fast::min(1.5 * _8528, 0.100000001490116119384765625 * _8525);\n    }\n    fa_cl_ndir = int(_879.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8553 = fa_cluster_lookup(param, _879, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8553.x;\n    fa_cl_local = _8553.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9770;\n    if (info.x < 0.0)\n    {\n        _9770 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9770 = info.x;\n    }\n    int _9781 = int(_9770);\n    int param = _9781 + (level0 >> 1);\n    float4 _9788 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _9793;\n    if ((level0 & 1) == 0)\n    {\n        _9793 = _9788.xy;\n    }\n    else\n    {\n        _9793 = _9788.zw;\n    }\n    float2 _9811 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _9814 = fract(uv);\n    float2 _9828 = fast::min(floor((_9814 * _9811) * float2(0.0078125)), ceil(_9811 * float2(0.0078125)) - float2(1.0));\n    int _9844 = (int(_9793.x) + (int(_9828.y) * int(_9793.y))) + int(_9828.x);\n    int param_1 = (_9781 + 8) + (_9844 >> 2);\n    float4 _9852 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _9855 = _9844 & 3;\n    float _9859;\n    if (_9855 == 0)\n    {\n        _9859 = _9852.x;\n    }\n    else\n    {\n        float _9867;\n        if (_9855 == 1)\n        {\n            _9867 = _9852.y;\n        }\n        else\n        {\n            float _9875;\n            if (_9855 == 2)\n            {\n                _9875 = _9852.z;\n            }\n            else\n            {\n                _9875 = _9852.w;\n            }\n            _9867 = _9875;\n        }\n        _9859 = _9867;\n    }\n    float _9889 = fast::max(_9859 - 1.0, 0.0);\n    float _9894 = floor(_9889 * 0.000244140625);\n    float _9899 = _9889 - (_9894 * 4096.0);\n    float _9903 = floor(_9899 * 0.015625);\n    float2 _9919 = fast::max(floor(info.yz * exp2(-_9894)), float2(1.0));\n    return float4((((float2(_9899 - (_9903 * 64.0), _9903) * 136.0) + float2(4.0)) + fast::clamp((_9814 * _9919) - (fast::min(floor(_9828 * exp2(float(level0) - _9894)), ceil(_9919 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _9919 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _9972 = dx * info.yz;\n    float2 _9977 = dy * info.yz;\n    float _9981 = dot(_9972, _9972);\n    float _9985 = dot(_9977, _9977);\n    float _10006 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10015 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_9981, _9985), fast::max(_9981, _9985) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10006);\n    float _10018 = floor(_10015);\n    weight = _10015 - _10018;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10018);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10018 + 1.0, _10006));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10045 = dx * tap.zw;\n    float2 _10050 = dy * tap.zw;\n    float _10058 = fast::max(length(_10045), length(_10050)) * side;\n    float _10062;\n    if (_10058 > 4.0)\n    {\n        _10062 = 4.0 / _10058;\n    }\n    else\n    {\n        _10062 = 1.0;\n    }\n    return float4(_10045 * _10062, _10050 * _10062);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10104 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10110 = fast::min(_10104, float2(128.0) - _10104);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10110.x, _10110.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10176 = fa_linear_to_srgb(param);\n        c = _10176;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10184 = fa_srgb_to_linear(param_1);\n            c = _10184;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _685;\n    if (bool(i.front_facing))\n    {\n        _685 = i.world_normal;\n    }\n    else\n    {\n        _685 = -i.world_normal;\n    }\n    float3 _709 = fast::normalize(i.world_tangent.xyz - (_685 * dot(_685, i.world_tangent.xyz)));\n    float3 _736 = fast::normalize(((_709 * m.x) + ((cross(_685, _709) * i.world_tangent.w) * m.y)) + (_685 * m.z));\n    float3 _739;\n    if (bool(i.front_facing))\n    {\n        _739 = _736;\n    }\n    else\n    {\n        _739 = -_736;\n    }\n    return _739;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10321 = dfdx(i.uv);\n    float2 _10325 = dfdy(i.uv);\n    float4 base_t;\n    if (_879.fa_vt[0].z > 0.5)\n    {\n        float4 param = _879.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10321;\n        float2 param_3 = _10325;\n        float param_4 = _879.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10321;\n        float2 param_9 = _10325;\n        float4 param_10 = param_5;\n        float param_11 = _879.fa_vt[0].w;\n        float4 _10365 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10321;\n        float2 param_13 = _10325;\n        float4 param_14 = param_6;\n        float param_15 = _879.fa_vt[0].w;\n        float4 _10376 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10365.xy, _10365.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10376.xy, _10376.zw)), float4(param_7));\n        if (_879.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _879.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_19 = _879.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10435 = fa_tex_fix(param_21, param_22);\n    float4 _14374 = base_t;\n    _14374.x = _10435.x;\n    _14374.y = _10435.y;\n    _14374.z = _10435.z;\n    base_t = _14374;\n    float4 _10449 = (_14374 * _879.fa_base_color) * i.vertex_color;\n    float3 _14034 = i.world_normal;\n    float2 _14057 = float2(0.0);\n    if (_879.fa_maps.z > 0.5)\n    {\n        float2 _10469 = dfdx(i.uv);\n        float2 _10473 = dfdy(i.uv);\n        float4 normal_t;\n        if (_879.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _879.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10469;\n            float2 param_26 = _10473;\n            float param_27 = _879.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _10469;\n            float2 param_32 = _10473;\n            float4 param_33 = param_28;\n            float param_34 = _879.fa_vt[1].w;\n            float4 _10512 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10469;\n            float2 param_36 = _10473;\n            float4 param_37 = param_29;\n            float param_38 = _879.fa_vt[1].w;\n            float4 _10523 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_10512.xy, _10512.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_10523.xy, _10523.zw)), float4(param_30));\n            if (_879.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _879.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n        }\n        float param_42 = _879.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _10582 = fa_tex_fix(param_44, param_45);\n        float3 m = (_10582 * 2.0) - float3(1.0);\n        bool _10589 = _879.fa_layers_f.w > 0.5;\n        bool _10596;\n        if (_10589)\n        {\n            _10596 = _879.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10596 = _10589;\n        }\n        if (_10596)\n        {\n            _14057 = m.xy;\n        }\n        else\n        {\n            float3 _10605 = m;\n            float2 _10607 = _10605.xy * _879.fa_maps.x;\n            float3 _14383 = _10605;\n            _14383.x = _10607.x;\n            _14383.y = _10607.y;\n            m = _14383;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14383;\n            _14034 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _10621 = dfdx(i.uv);\n    float2 _10625 = dfdy(i.uv);\n    float4 mrt;\n    if (_879.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _879.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _10621;\n        float2 param_51 = _10625;\n        float param_52 = _879.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _10621;\n        float2 param_57 = _10625;\n        float4 param_58 = param_53;\n        float param_59 = _879.fa_vt[2].w;\n        float4 _10664 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _10621;\n        float2 param_61 = _10625;\n        float4 param_62 = param_54;\n        float param_63 = _879.fa_vt[2].w;\n        float4 _10675 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_10664.xy, _10664.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_10675.xy, _10675.zw)), float4(param_55));\n        if (_879.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _879.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_67 = _879.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _10733 = fa_tex_fix(param_69, param_70);\n    float4 _14387 = mrt;\n    _14387.x = _10733.x;\n    _14387.y = _10733.y;\n    _14387.z = _10733.z;\n    mrt = _14387;\n    float2 _10757 = dfdx(i.uv);\n    float2 _10761 = dfdy(i.uv);\n    float4 occ_t;\n    if (_879.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _879.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _10757;\n        float2 param_74 = _10761;\n        float param_75 = _879.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _10757;\n        float2 param_80 = _10761;\n        float4 param_81 = param_76;\n        float param_82 = _879.fa_vt[3].w;\n        float4 _10800 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _10757;\n        float2 param_84 = _10761;\n        float4 param_85 = param_77;\n        float param_86 = _879.fa_vt[3].w;\n        float4 _10811 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_10800.xy, _10800.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_10811.xy, _10811.zw)), float4(param_78));\n        if (_879.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _879.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_90 = _879.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _10870 = fa_tex_fix(param_92, param_93);\n    float2 _10882 = dfdx(i.uv);\n    float2 _10886 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_879.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _879.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _10882;\n        float2 param_97 = _10886;\n        float param_98 = _879.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _10882;\n        float2 param_103 = _10886;\n        float4 param_104 = param_99;\n        float param_105 = _879.fa_vt[4].w;\n        float4 _10925 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _10882;\n        float2 param_107 = _10886;\n        float4 param_108 = param_100;\n        float param_109 = _879.fa_vt[4].w;\n        float4 _10936 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_10925.xy, _10925.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_10936.xy, _10936.zw)), float4(param_101));\n        if (_879.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _879.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_879.fa_env_horizon.w));\n    }\n    float param_113 = _879.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11000 = fa_tex_fix(param_115, param_116);\n    float _14039 = _879.fa_layers_a.x;\n    float _14040 = _879.fa_layers_a.y;\n    float _14043 = _879.fa_layers_a.z;\n    float _14042 = _879.fa_layers_b.w;\n    float _14045 = _879.fa_layers_c.x;\n    if (_879.fa_layers_c.z > 0.5)\n    {\n        if (mod(_879.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14039 *= _10870.y;\n            _14040 *= _10870.z;\n            _14042 *= occ_t.w;\n        }\n        if (_879.fa_layers_c.z > 1.5)\n        {\n            _14043 *= mrt.x;\n            _14045 *= mrt.w;\n        }\n    }\n    return Surface{ _10449.xyz, _10449.w, _14034, fast::clamp(_879.fa_pbr.x * _10733.z, 0.0, 1.0), fast::clamp(_879.fa_pbr.y * _10733.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_879.fa_maps.y * (_10870.x - 1.0)), _879.fa_emissive.xyz + (_879.fa_model_emissive.xyz * _11000), _14039, _14040, _879.fa_layers_b.xyz, _14042, _14043, _879.fa_layers_a.w, _14045, _879.fa_layers_c.y, _879.fa_layers_d.xyz, _879.fa_tr_a.x, _879.fa_tr_a.y, _879.fa_tr_b.xyz, _879.fa_tr_a.z, _879.fa_layers_e.x, _879.fa_layers_e.y, _879.fa_layers_e.z, _879.fa_layers_f.xyz, _879.fa_layers_e.w, _14057 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2061 = rect.zw - rect.xy;\n    float2 _2065 = _2061 * atlas;\n    float2 _2069 = ddx * _2065;\n    float2 _2073 = ddy * _2065;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2061)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2069, _2069), dot(_2073, _2073)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2106 = _879.fa_counts.y < 0.5;\n    bool _2113;\n    if (!_2106)\n    {\n        _2113 = _879.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2113 = _2106;\n    }\n    if (_2113)\n    {\n        return;\n    }\n    float3 _2119 = dfdx(world_pos);\n    float3 _2122 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2126 = fa_cluster_texel(param, _879, fa_light_tex, fa_shadow_smp);\n    int _2130 = int(_2126.w);\n    if (_2130 < 1)\n    {\n        return;\n    }\n    int _2140 = int(_879.fa_counts.y + 0.5);\n    int param_1 = _2140;\n    float4 _2144 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2147 = _2144.yz;\n    int _2151 = int(_2144.w);\n    int param_2 = _2140 + 1;\n    float4 _2156 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2157 = _2156.x;\n    int _2163 = int(_879.fa_counts.w + 0.5) - 1;\n    int _2167 = int(_2126.z);\n    float3 _2432;\n    for (int k = 0; k < _2130; k++)\n    {\n        int _2180 = _2167 + k;\n        int param_3 = _2151 + (_2180 >> 2);\n        int _2197 = (_2140 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2180 & 3]) * 7);\n        int param_4 = _2197 + 6;\n        float4 _2202 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2202.w + 0.5) >> _2163) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2197;\n        float4 _2217 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2197 + 1;\n        float4 _2222 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2197 + 2;\n        float4 _2227 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2230 = _2217.xyz;\n        float _2235 = dot(_2230, world_pos) + _2217.w;\n        float3 _2237 = _2222.xyz;\n        float _2242 = dot(_2237, world_pos) + _2222.w;\n        float3 _2244 = _2227.xyz;\n        float _2249 = dot(_2244, world_pos) + _2227.w;\n        bool _2254 = abs(_2235) > 0.5;\n        bool _2262;\n        if (!_2254)\n        {\n            _2262 = abs(_2242) > 0.5;\n        }\n        else\n        {\n            _2262 = _2254;\n        }\n        bool _2270;\n        if (!_2262)\n        {\n            _2270 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2270 = _2262;\n        }\n        if (_2270)\n        {\n            continue;\n        }\n        float _2285 = fast::clamp(dot(geo_normal, fast::normalize(_2244)) * _2202.z, 0.0, 1.0);\n        if (_2285 <= 0.0)\n        {\n            continue;\n        }\n        float _2305 = (fast::clamp((0.5 - abs(_2249)) * 10.0, 0.0, 1.0) * _2285) * _2202.x;\n        float2 _2313 = float2(_2235 + 0.5, 0.5 - _2242);\n        float2 _2323 = float2(dot(_2230, _2119), dot(_2237, _2119));\n        float2 _2333 = float2(dot(_2230, _2122), dot(_2237, _2122));\n        int param_8 = _2197 + 5;\n        float4 _2338 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2197 + 3;\n        float4 _2343 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2197 + 4;\n        float4 _2348 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2338.xyz;\n        bool _2358 = _2343.z > _2343.x;\n        if (_2358)\n        {\n            float4 param_11 = _2343;\n            float2 param_12 = _2313;\n            float2 param_13 = _2147;\n            float2 param_14 = _2323;\n            float2 param_15 = _2333;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2157 > 0.5) && (_2157 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2384 = fa_dc_to_linear(param_16);\n                float4 _14135 = tx;\n                _14135.x = _2384.x;\n                _14135.y = _2384.y;\n                _14135.z = _2384.z;\n                tx = _14135;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2305 * tex_a) * _2338.w, 0.0, 1.0)));\n        if (_2348.z > _2348.x)\n        {\n            float4 param_17 = _2348;\n            float2 param_18 = _2313;\n            float2 param_19 = _2147;\n            float2 param_20 = _2323;\n            float2 param_21 = _2333;\n            float4 _2428 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2157 > 1.5)\n            {\n                float3 param_22 = _2428.xyz;\n                float3 _2438 = fa_dc_to_srgb(param_22);\n                _2432 = _2438;\n            }\n            else\n            {\n                _2432 = _2428.xyz;\n            }\n            float3 _2447 = (_2432 * 2.0) - float3(1.0);\n            float2 _2452 = _2447.xy * _2202.y;\n            float3 _2474 = (fast::normalize(_2230) * _2452.x) + (fast::normalize(_2237) * _2452.y);\n            float3 _2477 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2477, fast::normalize((_2477 * fast::max(_2447.z, 0.0500000007450580596923828125)) + (_2474 - (_2477 * dot(_2477, _2474)))), float3(fast::clamp(_2305 * (_2358 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11329 = ix < org.x;\n    bool _11338;\n    if (!_11329)\n    {\n        _11338 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11338 = _11329;\n    }\n    bool _11346;\n    if (!_11338)\n    {\n        _11346 = iz < org.y;\n    }\n    else\n    {\n        _11346 = _11338;\n    }\n    bool _11355;\n    if (!_11346)\n    {\n        _11355 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11355 = _11346;\n    }\n    if (_11355)\n    {\n        return 0.0;\n    }\n    int _11365 = ((ix & 31) * 32) + (iz & 31);\n    int _11370 = base + (_11365 >> 2);\n    float4 _11381 = fa_light_tex.read(uint2(int2(_11370 & 1023, _11370 >> 10)), 0);\n    int _11384 = _11365 & 3;\n    float _11388;\n    if (_11384 == 0)\n    {\n        _11388 = _11381.x;\n    }\n    else\n    {\n        float _11396;\n        if (_11384 == 1)\n        {\n            _11396 = _11381.y;\n        }\n        else\n        {\n            float _11404;\n            if (_11384 == 2)\n            {\n                _11404 = _11381.z;\n            }\n            else\n            {\n                _11404 = _11381.w;\n            }\n            _11396 = _11404;\n        }\n        _11388 = _11396;\n    }\n    return float(y < (_11388 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_879.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11434 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11439 = _11434.xz - float2(0.5);\n    float2 _11442 = floor(_11439);\n    float2 _11446 = _11439 - _11442;\n    int _11450 = int(_11442.x);\n    int _11454 = int(_11442.y);\n    int _11458 = int(_879.fa_weather3.x);\n    int2 _11466 = int2(int(_879.fa_weather3.y), int(_879.fa_weather3.z));\n    int param = _11450;\n    int param_1 = _11454;\n    float _11474 = _11434.y;\n    float param_2 = _11474;\n    int param_3 = _11458;\n    int2 param_4 = _11466;\n    int _11482 = _11450 + 1;\n    int param_5 = _11482;\n    int param_6 = _11454;\n    float param_7 = _11474;\n    int param_8 = _11458;\n    int2 param_9 = _11466;\n    int _11496 = _11454 + 1;\n    int param_10 = _11450;\n    int param_11 = _11496;\n    float param_12 = _11474;\n    int param_13 = _11458;\n    int2 param_14 = _11466;\n    int param_15 = _11482;\n    int param_16 = _11496;\n    float param_17 = _11474;\n    int param_18 = _11458;\n    int2 param_19 = _11466;\n    float _11526 = _11446.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _11526), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _11526), _11446.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _879)\n{\n    return _879.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11116 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11126 = _11116 + float3(dot(_11116, _11116.yzx + float3(33.3300018310546875)));\n    return fract((_11126.x + _11126.y) * _11126.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11140 = floor(p);\n    float2 _11143 = fract(p);\n    float2 _11151 = (_11143 * _11143) * (float2(3.0) - (_11143 * 2.0));\n    float2 _11156 = mod(_11140, float2(period));\n    float2 _11163 = mod(_11140 + float2(1.0), float2(period));\n    float2 param = _11156;\n    float2 param_1 = float2(_11163.x, _11156.y);\n    float _11175 = _11151.x;\n    float2 param_2 = float2(_11156.x, _11163.y);\n    float2 param_3 = _11163;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11175), mix(fa_hash21(param_2), fa_hash21(param_3), _11175), _11151.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _879)\n{\n    float _11218 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11218 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11226 = xz * 3.0;\n    float2 _11232 = mod(floor(_11226), float2(3840.0));\n    float2 param = _11232 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11250 = fract(_11226) - float2(0.5);\n    float2 param_1 = _11232 + float2(3.0);\n    float2 param_2 = _11232 + float2(29.0);\n    float2 _11268 = _11250 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11232 + float2(17.0);\n    float _11280 = fract((_879.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11283 = length(_11268);\n    float _11288 = _11283 - (_11280 * 0.3499999940395355224609375);\n    return (_11268 / float2(fast::max(_11283, 9.9999997473787516355514526367188e-05))) * ((sin(_11288 * 70.0) * (((1.0 - _11280) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11288)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11250.x), abs(_11250.y))))) * _11218);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _11542 = fast::clamp(_879.fa_weather.x, 0.0, 1.0);\n    float wet = _11542;\n    float _11546 = fast::clamp(_879.fa_weather.y, 0.0, 1.0);\n    float snow = _11546;\n    float _11550 = fast::clamp(_879.fa_weather.w, 0.0, 1.0);\n    float pud = _11550;\n    if (((_11542 <= 0.0) && (_11546 <= 0.0)) && (_11550 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11568 = 1.0 - fa_shelter(param, _879, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _11570 = wet;\n    float _11571 = _11570 * _11568;\n    wet = _11571;\n    float _11573 = snow;\n    float _11574 = _11573 * _11568;\n    snow = _11574;\n    float _11576 = pud;\n    float _11577 = _11576 * _11568;\n    pud = _11577;\n    if (((_11571 <= 0.0) && (_11574 <= 0.0)) && (_11577 <= 0.0))\n    {\n        return;\n    }\n    float3 _11592 = s.normal;\n    float _11596 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_11592).y);\n    float _11599 = s.metallic;\n    float _11601 = 1.0 - fast::clamp(_11599, 0.0, 1.0);\n    float _11605 = 1.0 - _11596;\n    float _11606 = wet * _11605;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11606) * _11601));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _11606);\n    float _11629 = (0.300000011920928955078125 * _11606) * _11601;\n    if (_11629 > s.clearcoat)\n    {\n        s.clearcoat = _11629;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11642;\n    if (pud > 0.0)\n    {\n        _11642 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11642 = 0.0;\n    }\n    if (_11642 > 0.0)\n    {\n        float2 _11660 = fa_world_pos.xz + fa_weather_origin(_879);\n        float2 param_1 = _11660 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_11660 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11693 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11642) * _11605;\n        if (_11693 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_11693));\n            float _11708 = fast::clamp(_879.fa_weather2.x, 0.0, 1.0);\n            if (_11708 > 0.0)\n            {\n                float2 param_5 = _11660;\n                float param_6 = _11708;\n                float param_7 = fa_footprint;\n                float2 _11720 = fa_ripples(param_5, param_6, param_7, _879);\n                n += (float3(_11720.x, 0.0, _11720.y) * _11693);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11693));\n            s.metallic *= (1.0 - _11693);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11693);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11693);\n            s.clearcoat = fast::max(s.clearcoat, _11693);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_879.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_11596 * 0.949999988079071044921875));\n    s.metallic *= _11605;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11596);\n    s.clearcoat *= _11605;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6470 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6478 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6481 = int(_6470);\n    int _6484 = int(_6478);\n    float _6494 = _6478 - float(_6484);\n    int _6549 = (_6481 * 9) + _6484;\n    int _6569 = ((_6481 + 1) * 9) + _6484;\n    return mix(mix(_6545[_6549], _6545[_6549 + 1], _6494), mix(_6545[_6569], _6545[_6569 + 1], _6494), _6470 - float(_6481));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13943 = false;\n    float _13944 = 1.0;\n    float _13945 = 1.0;\n    float _13946 = 1.0;\n    float _13947 = 0.0;\n    float _13948 = 0.0;\n    float _13949 = 0.0;\n    float _13950 = 0.0;\n    float _13952 = 1.0;\n    bool _13953 = false;\n    float3 _13954 = float3(0.0);\n    float _13955 = 1.0;\n    float _13956 = 1.0;\n    float _13957 = 1.0;\n    float _13958 = 0.0;\n    float _13959 = 0.0;\n    float3 _13960 = float3(1.0, 0.0, 0.0);\n    float3 _13961 = float3(0.0, 0.0, 1.0);\n    float _13962 = 1.0;\n    float _13963 = 1.0;\n    bool _13964 = false;\n    float _13965 = 0.0;\n    float3 _13966 = float3(1.0, 0.0, 0.0);\n    float _13967 = 0.0;\n    float _13968 = 0.0;\n    float3 _13969 = float3(1.0);\n    float _13970 = 0.0;\n    float _6628 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6632 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6637 = (_6628 != 1.0) || (_6632 != 1.5);\n    bool _6645;\n    if (!_6637)\n    {\n        _6645 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6645 = _6637;\n    }\n    if (_6645)\n    {\n        float _6653 = (_6632 - 1.0) / (_6632 + 1.0);\n        f0 = mix(fast::min(float3(_6653 * _6653) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6628, s.albedo, float3(metallic));\n        _13944 = mix(_6628, 1.0, metallic);\n        _13943 = true;\n    }\n    float _6680 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6680 > 0.0)\n    {\n        float _6688 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13947 = _6680;\n        _13948 = _6688;\n        float _6695 = _6688 * _6688;\n        _13949 = _6695;\n        _13950 = _6695 * _6695;\n        float _6707 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13952 = _6707;\n        _13945 = 1.0 - (_6680 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6707, 0.0, 1.0), 5.0))));\n        _13943 = true;\n    }\n    float3 _6726 = fast::max(s.sheen_color, float3(0.0));\n    float _6735 = fast::max(_6726.x, fast::max(_6726.y, _6726.z));\n    if (_6735 > 0.0)\n    {\n        float _6743 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13953 = true;\n        _13954 = _6726;\n        _13955 = _6743;\n        _13956 = _6743 * _6743;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6743;\n        float _6760 = fa_sheen_albedo(param, param_1);\n        _13958 = _6760;\n        _13957 = 1.0 - fast::min(_6735 * _6760, 1.0);\n        _13943 = true;\n    }\n    _13946 = _13945 * _13957;\n    float _6779 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6779 != 0.0)\n    {\n        float3 _6794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6794;\n        if (dot(_6794, _6794) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6810 = t;\n        float3 _6811 = fast::normalize(_6810);\n        t = _6811;\n        float3 _6836 = fast::normalize((_6811 * cos(s.anisotropy_rotation)) + ((cross(n, _6811) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13960 = _6836;\n        _13961 = cross(n, _6836);\n        float _6846 = roughness * roughness;\n        float _6852 = mix(_6846, 1.0, _6779 * _6779);\n        bool _6854 = _6779 > 0.0;\n        _13962 = _6854 ? _6852 : _6846;\n        _13963 = _6854 ? _6846 : _6852;\n        _13959 = _6779;\n        _13943 = true;\n    }\n    float _6871 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6871 > 0.0)\n    {\n        float3 _6886 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6886;\n        if (dot(_6886, _6886) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6901 = t_1;\n        float3 _6902 = fast::normalize(_6901);\n        t_1 = _6902;\n        float3 _6911 = cross(n, _6902) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13966 = fast::normalize((t_1 * s.hair_flow.x) + (_6911 * s.hair_flow.y));\n        }\n        else\n        {\n            _13966 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6911 * sin(s.anisotropy_rotation)));\n        }\n        _13964 = true;\n        _13965 = _6871;\n        _13967 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13968 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13969 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13970 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6871;\n        _13943 = true;\n    }\n    return FaLayers{ short(_13943), _13944, _13945, _13946, _13947, _13948, _13949, _13950, i.world_normal, _13952, short(_13953), _13954, _13955, _13956, _13957, _13958, _13959, _13960, _13961, _13962, _13963, short(_13964), _13965, _13966, _13967, _13968, _13969, _13970 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _879, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_879.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5630 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5630;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _879)\n{\n    return 1.0 + (3.0 * fast::clamp(_879.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _879, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6282 = (1.0 - _879.fa_rpa_tile.w) - _879.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6287 = _879.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6282 > 0.0005000000237487256526947021484375)\n    {\n        if (_6287)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _879.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _879, fa_env_smp, fa_probe_atlas) * _6282;\n            }\n        }\n        else\n        {\n            amb = _879.fa_ambient.xyz * _6282;\n        }\n    }\n    bool _6337 = _879.fa_rpa_tile.w > 0.0;\n    if (_6337)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _879.fa_rpa_tile.xy;\n            float param_4 = _879.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _879, fa_env_smp, fa_probe_atlas) * _879.fa_rpa_tile.w);\n        }\n    }\n    bool _6368 = _879.fa_rpb_tile.w > 0.0;\n    if (_6368)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _879.fa_rpb_tile.xy;\n            float param_7 = _879.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _879, fa_env_smp, fa_probe_atlas) * _879.fa_rpb_tile.w);\n        }\n    }\n    if ((_6287 || _6337) || _6368)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_879);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5650 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5653 = _5650.x;\n    float _5655 = _5650.z;\n    float2 e = float2(_5653, _5655);\n    if (_5650.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5655)) * ((_5653 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5653)) * ((_5655 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _11808 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _11813 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _11818 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11823 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11826 = _11823.z < 0.5;\n    bool _11834;\n    if (!_11826)\n    {\n        _11834 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11834 = _11826;\n    }\n    if (_11834)\n    {\n        return float3(0.0);\n    }\n    float _11841 = fast::max(_11808.w, 9.9999997473787516355514526367188e-05);\n    float3 _11844 = _11813.xyz;\n    float3 _11848 = _11808.xyz;\n    float3 _11852 = (fa_world_pos - _11848) / float3(_11841);\n    float3 _11861 = fast::min(_11852 + float3(0.5), (_11844 - float3(0.5)) - _11852);\n    float _11870 = fast::min(_11861.x, fast::min(_11861.y, _11861.z));\n    if (!(_11870 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11885 = _11844 - float3(1.0);\n    float3 _11886 = fast::clamp(_11852, float3(0.0), _11885);\n    float3 _11894 = fast::min(floor(_11886), fast::max(_11844 - float3(2.0), float3(0.0)));\n    float3 _11898 = _11886 - _11894;\n    float3 _11909 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11841));\n    int _11914 = int(_11818.y + 0.5);\n    float _11919 = 0.3257350027561187744140625 * n.y;\n    float _11923 = 0.3257350027561187744140625 * n.z;\n    float _11927 = 0.3257350027561187744140625 * n.x;\n    float _11934 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11941 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11950 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11957 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11970 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11977 = 8 + int(_11823.w);\n    float _12004;\n    float _12017;\n    float _12031;\n    for (int k = 0; k < _11977; k++)\n    {\n        float _11990 = float(k & 1);\n        float _11994 = float((k >> 1) & 1);\n        float _11998 = float((k >> 2) & 1);\n        if (_11990 > 0.5)\n        {\n            _12004 = _11898.x;\n        }\n        else\n        {\n            _12004 = 1.0 - _11898.x;\n        }\n        if (_11994 > 0.5)\n        {\n            _12017 = _11898.y;\n        }\n        else\n        {\n            _12017 = 1.0 - _11898.y;\n        }\n        if (_11998 > 0.5)\n        {\n            _12031 = _11898.z;\n        }\n        else\n        {\n            _12031 = 1.0 - _11898.z;\n        }\n        float _12041 = (_12004 * _12017) * _12031;\n        if (!(_12041 > 0.0))\n        {\n            continue;\n        }\n        float3 _12054 = fast::min(_11894 + float3(_11990, _11994, _11998), _11885);\n        int _12074 = int(((_11818.x + _12054.x) + (_11813.x * (_12054.y + (_11813.y * _12054.z)))) + 0.5);\n        float2 _12088 = float2(float(_12074 % _11914) * 10.0, 1024.0 + (float(_12074 / _11914) * 11.0));\n        float2 param_4 = _12088 + float2(9.5, 10.5);\n        float4 _12096 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12099 = _12096.y < 0.5;\n        bool _12108;\n        if (!_12099)\n        {\n            _12108 = _12096.x > _11823.y;\n        }\n        else\n        {\n            _12108 = _12099;\n        }\n        if (_12108)\n        {\n            continue;\n        }\n        float3 _12120 = _11909 - (_11848 + (_12054 * _11841));\n        float _12123 = length(_12120);\n        float3 _12129 = _12120 / float3(fast::max(_12123, 9.9999997473787516355514526367188e-05));\n        float _12139 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12129, n) + 1.0) * 0.5);\n        float w = _12041 * (_12139 * _12139);\n        float3 param_5 = _12129;\n        float2 param_6 = (_12088 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12158 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12165 = _12123 / fast::max(_11818.z, 9.9999997473787516355514526367188e-05);\n        float _12168 = _12158.x;\n        if (_12165 > _12168)\n        {\n            float _12181 = fast::max(_12158.y - (_12168 * _12168), 0.0);\n            float _12186 = _12165 - _12168;\n            float _12195 = _12181 / fast::max(_12181 + (_12186 * _12186), 9.9999999600419720025001879548654e-13);\n            w *= ((_12195 * _12195) * _12195);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12088 + float2(0.5, 10.5);\n        float2 param_8 = _12088 + float2(1.5, 10.5);\n        float2 param_9 = _12088 + float2(2.5, 10.5);\n        float2 param_10 = _12088 + float2(3.5, 10.5);\n        float2 param_11 = _12088 + float2(4.5, 10.5);\n        float2 param_12 = _12088 + float2(5.5, 10.5);\n        float2 param_13 = _12088 + float2(6.5, 10.5);\n        float2 param_14 = _12088 + float2(7.5, 10.5);\n        float2 param_15 = _12088 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11919)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11923)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11927)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11934)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11941)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11950)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11957)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11970)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11870 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12319;\n    if (_879.fa_gi.z > 0.5)\n    {\n        _12319 = _11823.x;\n    }\n    else\n    {\n        _12319 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_11818.w * _12319);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _12340 = _879.fa_stereo_px.x > 0.0;\n    bool _12348;\n    if (_12340)\n    {\n        _12348 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _12348 = _12340;\n    }\n    float4 _12349;\n    if (_12348)\n    {\n        _12349 = _879.fa_camera_pos_r;\n    }\n    else\n    {\n        _12349 = _879.fa_camera_pos;\n    }\n    float3 _12361 = fast::normalize(_12349.xyz - fa_world_pos);\n    int _12366 = int(_879.fa_gi.x + 0.5);\n    int _12371 = int(_879.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12371) && (k < 8); k++)\n    {\n        int param = _12366 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12361;\n        float3 _12396 = fa_gi_grid(param, param_1, param_2, param_3, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12401 = param_3 * left;\n        acc += (_12396 * _12401);\n        left -= _12401;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_879.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12430 = fa_gi_light(param, param_1, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _12430;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _879, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_879.fa_gi_px.x > 0.5)\n    {\n        float4 _12471 = float4(fa_world_pos, 1.0);\n        float2 _12490 = float2(dot(_879.fa_ct_vpx, _12471), dot(_879.fa_ct_vpy, _12471)) / float2(fast::max(dot(_879.fa_ct_vpw, _12471), 9.9999997473787516355514526367188e-05));\n        float _12499;\n        if (_879.fa_ct_a.y > 0.5)\n        {\n            _12499 = (_12490.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12499 = 0.5 - (_12490.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_12490.x * 0.5) + 0.5, _12499) * _879.fa_ct_a.zw), int2(0), int2(_879.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_879.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _879.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _879, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_879.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_879.fa_cl_info.x) + int(_879.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _879, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _879)\n{\n    return li * ((_879.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8458;\n    if (fa_lm.z > 0.5)\n    {\n        _8458 = 0.0;\n    }\n    else\n    {\n        _8458 = 1.0 - fast::clamp(_879.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8471 = _879.fa_gi_px.y > 0.5;\n    if ((_8458 >= 1.0) && (!_8471))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _879) + 3;\n    float4 _8486 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8501;\n    if (_8471)\n    {\n        _8501 = (int(_8486.y + 0.5) & (int(_879.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8501 = _8471;\n    }\n    if (_8501)\n    {\n        return 0.0;\n    }\n    bool _8506 = _8458 < 1.0;\n    bool _8512;\n    if (_8506)\n    {\n        _8512 = _8486.w > 0.5;\n    }\n    else\n    {\n        _8512 = _8506;\n    }\n    return _8512 ? _8458 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _879) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _879);\n    float3 _8767 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8773;\n    if (fa_light_type(param_2, _879, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8773 = fast::normalize(_8767);\n    }\n    else\n    {\n        _8773 = fast::normalize(_8767 - world_pos);\n    }\n    float3 _8788;\n    if (dot(gn, _8773) < 0.0)\n    {\n        _8788 = -gn;\n    }\n    else\n    {\n        _8788 = gn;\n    }\n    return _8788;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1056 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1069 = (c - (ru * hx)) - p;\n        float3 _1075 = ru * (2.0 * hx);\n        float _1081 = fast::max(dot(_1075, _1075), 9.9999999392252902907785028219223e-09);\n        float _1085 = dot(_1069, _1075);\n        float t = fast::clamp((-_1085) / _1081, 0.0, 1.0);\n        if (_1056)\n        {\n            float _1100 = dot(r, _1075);\n            float _1106 = _1081 - (_1100 * _1100);\n            if (abs(_1106) > (9.9999997473787516355514526367188e-06 * _1081))\n            {\n                t = fast::clamp(((dot(r, _1069) * _1100) - _1085) / _1106, 0.0, 1.0);\n            }\n        }\n        return (p + _1069) + (_1075 * t);\n    }\n    float3 q = p;\n    float _1138 = dot(r, axis);\n    bool _1146;\n    if (_1056)\n    {\n        _1146 = abs(_1138) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1146 = _1056;\n    }\n    if (_1146)\n    {\n        float _1156 = dot(c - p, axis) / _1138;\n        if (_1156 > 0.0)\n        {\n            q = p + (r * _1156);\n        }\n    }\n    float3 _1169 = q - c;\n    float2 xy = float2(dot(_1169, ru), dot(_1169, uu));\n    if (shape > 0.5)\n    {\n        float _1184 = length(xy);\n        if (_1184 > hx)\n        {\n            xy *= (hx / _1184);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _751 = abs(d);\n    float _753 = _751.x;\n    float _755 = _751.y;\n    bool _756 = _753 >= _755;\n    bool _764;\n    if (_756)\n    {\n        _764 = _753 >= _751.z;\n    }\n    else\n    {\n        _764 = _756;\n    }\n    int _765;\n    if (_764)\n    {\n        _765 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _779;\n        if (_755 >= _751.z)\n        {\n            _779 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _779 = (d.z > 0.0) ? 4 : 5;\n        }\n        _765 = _779;\n    }\n    return _765;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _975 = dot(d, right);\n    float _979 = dot(d, up);\n    float _990;\n    if (((_975 * _975) + (_979 * _979)) > 1.0000000133514319600180897396058e-10)\n    {\n        _990 = precise::atan2(_979, _975) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _990 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_990 - floor(_990)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1222 = fa_light_base(param, _879);\n    bool _1226 = _879.fa_ambient.w > 4.5;\n    int param_1 = _1222;\n    float4 _1230 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1222 + 1;\n    float4 _1235 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1238 = _1235.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1250 = _1226 && (_1238 > 2.5);\n    fa_light_is_area = _1250;\n    bool _1252 = _1238 < 0.5;\n    float3 l;\n    if (_1252)\n    {\n        l = fast::normalize(_1230.xyz);\n        if (_1226)\n        {\n            int param_3 = _1222 + 6;\n            float4 _1266 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1266.z > 0.5)\n            {\n                int param_4 = _1222 + 4;\n                float4 _1276 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1222 + 5;\n                float4 _1281 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1266.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1276.xyz) * _1276.w, (-dot(world_pos, _1281.xyz)) * _1281.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1311 = _1230.xyz;\n        float3 _1313 = _1311 - world_pos;\n        float3 to_light = _1313;\n        float _1316 = length(_1313);\n        float reach = _1316;\n        bool front = true;\n        if (_1250)\n        {\n            int param_8 = _1222 + 7;\n            reach = fast::max(_1316 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1222 + 4;\n            float4 _1340 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1222 + 5;\n            float4 _1345 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1222 + 6;\n            float4 _1350 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1351 = _1350.w;\n            int param_12 = _1222 + 2;\n            float3 _1358 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1360 = _1351 > 1.5;\n            bool _1368;\n            if (!_1360)\n            {\n                _1368 = dot(_1358, to_light) < 0.0;\n            }\n            else\n            {\n                _1368 = _1360;\n            }\n            front = _1368;\n            float3 r = float3(0.0);\n            bool _1375 = _879.fa_stereo_px.x > 0.0;\n            bool _1386;\n            if (_1375)\n            {\n                _1386 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n            }\n            else\n            {\n                _1386 = _1375;\n            }\n            float4 _1387;\n            if (_1386)\n            {\n                _1387 = _879.fa_camera_pos_r;\n            }\n            else\n            {\n                _1387 = _879.fa_camera_pos;\n            }\n            float3 _1400 = _1387.xyz - world_pos;\n            bool _1404 = dot(n, n) > 0.5;\n            bool _1412;\n            if (_1404)\n            {\n                _1412 = dot(_1400, _1400) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1412 = _1404;\n            }\n            if (_1412)\n            {\n                r = reflect(-fast::normalize(_1400), fast::normalize(n));\n            }\n            float3 param_13 = _1311;\n            float3 param_14 = _1358;\n            float3 param_15 = _1340.xyz;\n            float3 param_16 = _1345.xyz;\n            float param_17 = _1340.w;\n            float param_18 = _1345.w;\n            float param_19 = _1351;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1448 = length(to_light);\n        dist = _1448;\n        l = to_light / float3(fast::max(_1448, 9.9999997473787516355514526367188e-05));\n        float _1462 = reach / fast::max(_1230.w, 0.001000000047497451305389404296875);\n        float _1468 = fast::clamp(1.0 - (_1462 * _1462), 0.0, 1.0);\n        float _1470;\n        if (front)\n        {\n            _1470 = _1468 * _1468;\n        }\n        else\n        {\n            _1470 = 0.0;\n        }\n        atten = _1470;\n        bool _1481 = _1238 < 2.5;\n        if ((_1238 > 1.5) && _1481)\n        {\n            int param_22 = _1222 + 2;\n            float4 _1489 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1499 = _1489.w;\n            int param_23 = _1222 + 3;\n            float4 _1504 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1505 = _1504.x;\n            float cos_inner = _1505;\n            if (_1505 > 1.5)\n            {\n                cos_inner = mix(_1499, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1499, cos_inner, dot(-l, fast::normalize(_1489.xyz)));\n        }\n        if (_1226 && (_1238 < 1.5))\n        {\n            int param_24 = _1222 + 6;\n            float4 _1529 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1529.z > 0.5)\n            {\n                float3 _1537 = -to_light;\n                int param_25 = _1222 + 4;\n                int param_26 = _1222 + 5;\n                float3 _1551 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1555 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1564 = float3(dot(_1537, _1551), dot(_1537, _1555), dot(_1537, cross(_1551, _1555)));\n                float3 param_27 = _1564;\n                int _1568 = fa_cube_face(param_27);\n                int param_28 = _1568;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1595 = float2(dot(_1564, cross(param_29, param_30)), dot(_1564, param_30)) / float2(fast::max(dot(_1564, param_29), 9.9999997473787516355514526367188e-05));\n                int _1599 = _1568 / 3;\n                float2 param_31 = _1529.xy + (float2(float(_1568 - (_1599 * 3)), float(_1599)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1595.x), 0.5 - (0.5 * _1595.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1222 + 7;\n            float4 _1629 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1629.z > 0.5)\n            {\n                int param_34 = _1222 + 2;\n                int param_35 = _1222 + 4;\n                int param_36 = _1222 + 5;\n                float2 param_37 = _1629.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1226 && _1481)\n            {\n                int param_42 = _1222 + 6;\n                float4 _1676 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1222 + 7;\n                float4 _1681 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1684 = _1676.z > 0.5;\n                bool _1691;\n                if (!_1684)\n                {\n                    _1691 = _1681.z > 0.5;\n                }\n                else\n                {\n                    _1691 = _1684;\n                }\n                if (_1691)\n                {\n                    int param_44 = _1222 + 2;\n                    float4 _1698 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1702 = fast::normalize(_1698.xyz);\n                    int param_45 = _1222 + 4;\n                    float4 _1707 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1222 + 5;\n                    float4 _1712 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1684)\n                    {\n                        float3 _1720 = -to_light;\n                        float _1727 = _1698.w;\n                        float _1743 = 0.5 / fast::max(dot(_1720, _1702) * (sqrt(fast::max(1.0 - (_1727 * _1727), 0.0)) / fast::max(_1727, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1676.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1720, _1707.xyz) * _1743), 0.5 - (dot(_1720, _1712.xyz) * _1743));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1681.z > 0.5)\n                    {\n                        float2 param_49 = _1681.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1702;\n                        float3 param_52 = _1707.xyz;\n                        float3 param_53 = _1712.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13931 = _1235.xyz * atten;\n    if (_1226)\n    {\n        _13931 *= fa_light_tint;\n    }\n    int _1812;\n    if (_1252)\n    {\n        _1812 = 0;\n    }\n    else\n    {\n        _1812 = ((_1238 > 1.5) && (_1238 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13931, atten, 1.0, dist, _1812 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2568)\n{\n    float _2556;\n    if (i == 0)\n    {\n        _2556 = _2568.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2574;\n        if (i == 1)\n        {\n            _2574 = _2568.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2582;\n            if (i == 2)\n            {\n                _2582 = _2568.fa_shadow_split.z;\n            }\n            else\n            {\n                _2582 = _2568.fa_shadow_split.w;\n            }\n            _2574 = _2582;\n        }\n        _2556 = _2574;\n    }\n    return _2556;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    int param = (int(_2568.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3025 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2568);\n    int _3028 = entry & 3;\n    float _3031;\n    if (_3028 == 0)\n    {\n        _3031 = _3025.x;\n    }\n    else\n    {\n        float _3039;\n        if (_3028 == 1)\n        {\n            _3039 = _3025.y;\n        }\n        else\n        {\n            float _3047;\n            if (_3028 == 2)\n            {\n                _3047 = _3025.z;\n            }\n            else\n            {\n                _3047 = _3025.w;\n            }\n            _3039 = _3047;\n        }\n        _3031 = _3039;\n    }\n    return _3031;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2568)\n{\n    float _3074 = 0.125 * exp2(float(level0));\n    float _3080 = exp2(float(got - level0));\n    float _3103 = _3074 * _3080;\n    return float4(_2568.fa_vsm_win[got].xy + (floor((page + floor(((_2568.fa_vsm_win[level0].xy - _2568.fa_vsm_win[got].xy) / float2(_3074)) + float2(0.5))) / float2(_3080)) * _3103), _3103, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    float _3122 = 0.125 * exp2(float(level0));\n    float2 _3131 = floor((at - _2568.fa_vsm_win[level0].xy) / float2(_3122));\n    float _3133 = _3131.x;\n    bool _3134 = _3133 < 0.0;\n    bool _3141;\n    if (!_3134)\n    {\n        _3141 = _3131.y < 0.0;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3133 >= 64.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3131.y >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3171 = (int2(_2568.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3131)) & int2(63);\n    int param = level0;\n    int param_1 = (_3171.y * 64) + _3171.x;\n    float _3183 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2568);\n    if (_3183 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3195 = (int(_3183 + 0.5) >> 14) & 15;\n    if (_3195 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3195;\n        float2 param_4 = _3131;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2568).xyz, _3183);\n    }\n    return float4(_2568.fa_vsm_win[level0].xy + (_3131 * _3122), _3122, _3183);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2568)\n{\n    int _3232 = int(found.w + 0.5);\n    int _3240 = (_3232 & 16383) - 1;\n    int _3246 = int(_2568.fa_vsm_az.w + 0.5);\n    float _3250 = found.z * 0.0078125;\n    float _3255;\n    if (_2568.fa_shadow_bias.y > 0.0)\n    {\n        _3255 = _2568.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3255 = found.z * 0.01171875;\n    }\n    float _3268 = _3255 * b.z;\n    int _3294 = _3240 / _3246;\n    float2 _3305 = float2(float(_3240 - (_3294 * _3246)), float(_3294)) * 136.0;\n    uv = ((_3305 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3268)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2568.fa_vsm_atlas.xy;\n    rect = float4((_3305 + float2(0.5)) / _2568.fa_vsm_atlas.xy, (_3305 + float2(135.5)) / _2568.fa_vsm_atlas.xy);\n    float _3339 = fast::max(_2568.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3344;\n    if (_2568.fa_shadow_bias.x > 0.0)\n    {\n        _3344 = _2568.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3344 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3268)) - _2568.fa_vsm_ax.w) * _2568.fa_vsm_ay.w, 0.0, 1.0) - ((_3344 * (1.0 + (0.5 * b.w))) / _3339), _3250, _3339, ((_3250 * fast::min(b.w, 3.0)) * 0.5) / _3339);\n    fa_vsm_fresh = float(_3232 >> 18);\n    return (_3232 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2568)\n{\n    float _2872 = fast::max(_2568.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2877 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2883 = sqrt(1.0 - (_2877 * _2877));\n    float _2891 = fast::min(_2883 / fast::max(_2877, 0.20000000298023223876953125), 4.0);\n    float _2896;\n    if (_2568.fa_shadow_bias.y > 0.0)\n    {\n        _2896 = _2568.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2896 = 1.5 * _2568.fa_shadow_info[ci].x;\n    }\n    float4 _2921 = _2568.fa_shadow_mat[ci] * float4(world + (n * (_2896 * _2883)), 1.0);\n    rect = _2568.fa_shadow_rect[ci];\n    uv = _2921.xy;\n    z = float4(0.0);\n    float _2929 = _2921.x;\n    bool _2932 = _2929 < rect.x;\n    bool _2941;\n    if (!_2932)\n    {\n        _2941 = _2929 > rect.z;\n    }\n    else\n    {\n        _2941 = _2932;\n    }\n    bool _2950;\n    if (!_2941)\n    {\n        _2950 = _2921.y < rect.y;\n    }\n    else\n    {\n        _2950 = _2941;\n    }\n    bool _2959;\n    if (!_2950)\n    {\n        _2959 = _2921.y > rect.w;\n    }\n    else\n    {\n        _2959 = _2950;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2921.z > 1.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    if (_2966)\n    {\n        return false;\n    }\n    float _2975;\n    if (_2568.fa_shadow_bias.x > 0.0)\n    {\n        _2975 = _2568.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2975 = 1.5 * _2568.fa_shadow_info[ci].x;\n    }\n    z = float4(_2921.z - ((_2975 * (1.0 + (0.5 * _2891))) / _2872), _2568.fa_shadow_info[ci].x, _2872, ((_2568.fa_shadow_info[ci].x * fast::min(_2891, 3.0)) * 0.5) / _2872);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2615 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2619;\n    if (conv.x < 0.5)\n    {\n        _2619 = _2615;\n    }\n    else\n    {\n        _2619 = (conv.y * conv.z) / (conv.z - (_2615 * (conv.z - conv.y)));\n    }\n    return _2619;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _879, thread float4& gl_FragCoord)\n{\n    float _2517;\n    if (gl_FragCoord.x >= _879.fa_stereo_px.x)\n    {\n        _2517 = _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _2517 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2517, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2665 = fa_shadow_noise(_879, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2671 = float2(cos(_2665), sin(_2665));\n    float2 dir = _2671;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2680;\n        if (k < 0.0)\n        {\n            _2680 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2680 = k;\n        }\n        float _2703 = fast::clamp((_2680 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2721 = sqrt((float(i) + 0.5) * 0.0625) * _2703;\n            float2 param_3 = uv + (dir * (_2568.fa_shadow_bias.zw * _2721));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2735 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2735 < (zr - (_2721 * plane)))\n            {\n                sum += _2735;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2763 = sum / cnt;\n        float _2773;\n        if (k < 0.0)\n        {\n            _2773 = (-k) / fast::max(_2763, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2773 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2763, 0.0) * unit) * _2773) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2671;\n    }\n    float lit = 0.0;\n    int _2807 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2807; i_1++)\n    {\n        float _2826 = sqrt((float(i_1) + 0.5) / float(_2807)) * radius;\n        float2 param_7 = uv + (dir * (_2568.fa_shadow_bias.zw * _2826));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2826 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2807);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex)\n{\n    if (_879.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4328 = int(_2568.fa_shadow_cfg.x + 0.5);\n    if (_4328 < 1)\n    {\n        return 1.0;\n    }\n    bool _4337 = _2568.fa_shadow_lcfg.y > 0.5;\n    float _4347 = dot(world - _2568.fa_shadow_eye.xyz, _2568.fa_shadow_fwd.xyz);\n    float _4350;\n    if (_4337)\n    {\n        _4350 = _2568.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4328 - 1;\n        _4350 = fa_shadow_split_at(param, _2568);\n    }\n    if (_4347 > _4350)\n    {\n        return 1.0;\n    }\n    int _4372 = int(_2568.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4337)\n    {\n        int _4389 = int(_2568.fa_vsm_sel.w + 0.5);\n        float _4404 = log2(fast::max(((_2568.fa_vsm_sel.x * _4347) + _2568.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2568.fa_vsm_sel.z;\n        int _4409 = clamp(int(floor(_4404)), 0, _4389);\n        own = _4409;\n        if (((_2568.fa_shadow_cfg.y > 0.0) && (_4404 > 0.0)) && (_4409 < _4389))\n        {\n            t = fast::clamp((fract(_4404) - (1.0 - _2568.fa_shadow_cfg.y)) / _2568.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4434 = (_4372 == 2) && (own < _4389);\n        wide = _4434;\n        int _4436;\n        if (_4434)\n        {\n            _4436 = min((own + 2), _4389);\n        }\n        else\n        {\n            _4436 = own;\n        }\n        m = _4436;\n        end = _4389 + 1;\n        tries = _4389 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4452 = _4328 > 1;\n        bool _4459;\n        if (_4452)\n        {\n            _4459 = _4347 > _2568.fa_shadow_split.x;\n        }\n        else\n        {\n            _4459 = _4452;\n        }\n        if (_4459)\n        {\n            m = 1;\n        }\n        bool _4463 = _4328 > 2;\n        bool _4470;\n        if (_4463)\n        {\n            _4470 = _4347 > _2568.fa_shadow_split.y;\n        }\n        else\n        {\n            _4470 = _4463;\n        }\n        if (_4470)\n        {\n            m = 2;\n        }\n        bool _4474 = _4328 > 3;\n        bool _4481;\n        if (_4474)\n        {\n            _4481 = _4347 > _2568.fa_shadow_split.z;\n        }\n        else\n        {\n            _4481 = _4474;\n        }\n        if (_4481)\n        {\n            m = 3;\n        }\n        int _4485 = min(_4328, 4);\n        end = _4485;\n        tries = _4485;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4337)\n    {\n        pa = float4(dot(world, _2568.fa_vsm_ax.xyz), dot(world, _2568.fa_vsm_ay.xyz), dot(n, _2568.fa_vsm_ax.xyz), dot(n, _2568.fa_vsm_ay.xyz));\n        float _4521 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4527 = sqrt(1.0 - (_4521 * _4521));\n        pb = float4(dot(world, _2568.fa_vsm_az.xyz), dot(n, _2568.fa_vsm_az.xyz), _4527, fast::min(_4527 / fast::max(_4521, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4620;\n    int _4691;\n    float _4719;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4337)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4574 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2568);\n            float _4576 = _4574.w;\n            bool _4577 = _4576 >= 0.0;\n            has = _4577;\n            none = (_4576 > (-1.5)) && (!_4577);\n            if (_4577)\n            {\n                float4 param_3 = _4574;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4597 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2568);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4597;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4613 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2568);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4613;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4620 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4620 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4372;\n            float param_25 = _2568.fa_shadow_cfg.w;\n            float param_26 = _4620;\n            float _4662 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _879, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n            v = _4662;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4691 = end;\n            }\n            else\n            {\n                _4691 = m + 1;\n            }\n            m = _4691;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4337)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2568.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4719 = fa_shadow_split_at(param_27, _2568);\n                }\n                else\n                {\n                    _4719 = _2568.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4738 = _2568.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2568) - _4719, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4347 - (fa_shadow_split_at(param_29, _2568) - _4738)) / _4738, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4337)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4337)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4787 = fast::max(_2568.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2568.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4347 - (_2568.fa_shadow_split.x - _4787)) / _4787, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4808;\n        if ((found + 1) < _4328)\n        {\n            _4808 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4808 = 1.0;\n        }\n        s = mix(s, _4808, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4980 = _879.fa_ct_b.y > 0.5;\n    bool _4986;\n    if (_4980)\n    {\n        _4986 = _879.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4986 = _4980;\n    }\n    if (_4986)\n    {\n        float _5000 = dot(_879.fa_ct_fwd.xyz, fa_world_pos) + _879.fa_ct_fwd.w;\n        float4 _5008 = float4(fa_world_pos, 1.0);\n        float _5014 = dot(_879.fa_ct_vpw, _5008);\n        if (_5014 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5033 = float2(dot(_879.fa_ct_vpx, _5008), dot(_879.fa_ct_vpy, _5008)) / float2(_5014);\n            float _5038 = (_5033.x * 0.5) + 0.5;\n            float _5042;\n            if (_879.fa_ct_a.y > 0.5)\n            {\n                _5042 = (_5033.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5042 = 0.5 - (_5033.y * 0.5);\n            }\n            bool _5058 = _5038 >= 0.0;\n            bool _5064;\n            if (_5058)\n            {\n                _5064 = _5038 < 1.0;\n            }\n            else\n            {\n                _5064 = _5058;\n            }\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5042 >= 0.0;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5042 < 1.0;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            if (_5076)\n            {\n                float4 _5101 = fa_screen_tex.read(uint2(clamp(int2(float2(_5038, _5042) * _879.fa_ct_a.zw), int2(0), int2(_879.fa_ct_a.zw) - int2(1))), 0);\n                bool _5104 = _5101.w > 0.5;\n                bool _5120;\n                if (_5104)\n                {\n                    _5120 = abs(_5000 - _5101.x) <= (((0.00200000009499490261077880859375 * _5000) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5120 = _5104;\n                }\n                if (_5120)\n                {\n                    rt_hit = true;\n                    rt_vis = _5101.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5127 = !rt_hit;\n    bool _5134;\n    if (!_5127)\n    {\n        _5134 = _879.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5134 = _5127;\n    }\n    if (_5134)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5143 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n        sun = _5143;\n    }\n    if (rt_hit)\n    {\n        float _5150;\n        if (_879.fa_ct_b.z > 0.5)\n        {\n            _5150 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5150 = rt_vis;\n        }\n        return _5150;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5173 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5176 = _5173.w > 0.5;\n    bool _5186;\n    if (_5176)\n    {\n        _5186 = abs(d - _5173.x) <= tol;\n    }\n    else\n    {\n        _5186 = _5176;\n    }\n    if (_5186)\n    {\n        best = fast::min(best, mod(floor(_5173.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2568)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3403 = int(face.y + 0.5);\n    int _3414 = 32 >> _3403;\n    int _3417 = 32 >> ((want < _3403) ? _3403 : want);\n    int n = _3417;\n    float2 _3429 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3441 = int2(fast::clamp(floor(_3429 * float(_3417)), float2(0.0), float2(float(_3417 - 1))));\n    int2 page = _3441;\n    int _3459 = (((((_3414 * _3414) - (_3417 * _3417)) * 4) / 3) + (_3441.y * _3417)) + _3441.x;\n    int param = int(face.x + 0.5) + (_3459 >> 2);\n    float4 _3469 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3472 = _3459 & 3;\n    float _3476;\n    if (_3472 == 0)\n    {\n        _3476 = _3469.x;\n    }\n    else\n    {\n        float _3484;\n        if (_3472 == 1)\n        {\n            _3484 = _3469.y;\n        }\n        else\n        {\n            float _3492;\n            if (_3472 == 2)\n            {\n                _3492 = _3469.z;\n            }\n            else\n            {\n                _3492 = _3469.w;\n            }\n            _3484 = _3492;\n        }\n        _3476 = _3484;\n    }\n    if (_3476 < 0.5)\n    {\n        return -1;\n    }\n    int _3511 = int(_3476 + 0.5);\n    int _3515 = (_3511 >> 14) & 15;\n    int _3517 = 32 >> _3515;\n    n = _3517;\n    float _3520 = float(_3517);\n    page = int2(fast::clamp(floor(_3429 * _3520), float2(0.0), float2(float(_3517 - 1))));\n    int _3532 = (_3511 & 16383) - 1;\n    int _3537 = int(_2568.fa_vsm_az.w + 0.5);\n    float _3548 = ((2.0 * face.z) * q.z) / (_3520 * 128.0);\n    float _3553;\n    if (biases.y > 0.0)\n    {\n        _3553 = biases.y;\n    }\n    else\n    {\n        _3553 = 1.5 * _3548;\n    }\n    float3 _3567 = q + (dq * _3553);\n    float _3575 = _3567.z;\n    int _3595 = _3532 / _3537;\n    float2 _3605 = float2(float(_3532 - (_3595 * _3537)), float(_3595)) * 136.0;\n    uv = ((_3605 + float2(4.0)) + fast::clamp(((((_3567.xy / float2((2.0 * face.z) * fast::max(_3575, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2568.fa_vsm_atlas.xy;\n    rect = float4((_3605 + float2(0.5)) / _2568.fa_vsm_atlas.xy, (_3605 + float2(135.5)) / _2568.fa_vsm_atlas.xy);\n    float _3635;\n    if (biases.x > 0.0)\n    {\n        _3635 = biases.x;\n    }\n    else\n    {\n        _3635 = 1.5 * _3548;\n    }\n    z = float4(_3575 - (_3635 * (1.0 + (0.5 * biases.z))), _3548, (_3548 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3511 >> 18);\n    return _3515;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex)\n{\n    bool _3669 = _879.fa_pbr.z < 0.5;\n    bool _3676;\n    if (!_3669)\n    {\n        _3676 = _2568.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        return 1.0;\n    }\n    int param = (int(_2568.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3689 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3690 = _3689.x;\n    if (_3690 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3699 = int(_3690 + 0.5);\n    int param_1 = _3699;\n    float4 _3703 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3699 + 1;\n    float4 _3708 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3711 = _3703.y;\n    if (_3711 > 0.0)\n    {\n        float _3728 = 1.0 - smoothstep(0.75 * _3711, _3711, length(world - _2568.fa_shadow_eye.xyz));\n        fade = _3728;\n        if (_3728 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3736 = _3703.x;\n    bool _3737 = _3736 > 2.5;\n    int face = 0;\n    bool _3741 = _3736 > 3.5;\n    bool _3753;\n    if (!_3741)\n    {\n        bool _3746 = !_3737;\n        bool _3752;\n        if (_3746)\n        {\n            _3752 = _3736 > 1.5;\n        }\n        else\n        {\n            _3752 = _3746;\n        }\n        _3753 = _3752;\n    }\n    else\n    {\n        _3753 = _3741;\n    }\n    if (_3753)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3767 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3773 = sqrt(1.0 - (_3767 * _3767));\n    int _3778 = int(_3703.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3737)\n    {\n        int param_4 = _3699 + 2;\n        float4 _3797 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3699 + 3) + face;\n        float4 _3804 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3804.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3815 = world - lpos;\n        float3 axis;\n        if (_3741)\n        {\n            int param_6 = face;\n            float3 param_7 = _3815;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3773;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3699 + 4;\n            float3 _3845 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3699 + 5;\n            float3 _3851 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3699 + 6;\n            float3 _3857 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3815, _3845), dot(_3815, _3851), dot(_3815, _3857));\n            float3 _3877 = float3(dot(n, _3845), dot(n, _3851), dot(n, _3857));\n            axis = _3877;\n            dq = _3877 * _3773;\n        }\n        planes = _3797.xy;\n        bool _3887 = q.z < _3797.x;\n        bool _3896;\n        if (!_3887)\n        {\n            _3896 = q.z > planes.y;\n        }\n        else\n        {\n            _3896 = _3887;\n        }\n        bool _3909;\n        if (!_3896)\n        {\n            _3909 = abs(q.x) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3909 = _3896;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.y) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        if (_3922)\n        {\n            return 1.0;\n        }\n        float _3929 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3708.xy, fast::min(sqrt(1.0 - (_3929 * _3929)) / fast::max(abs(dot(n, _3815)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3804.xy, _3797.w, 0.0);\n        int _4002 = clamp(int(floor(log2(fast::max(fast::max((_2568.fa_vsm_sel.x * dot(world - _2568.fa_shadow_eye.xyz, _2568.fa_shadow_fwd.xyz)) + _2568.fa_vsm_sel.y, 0.0) / fast::max(_3797.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3708.z)), int(_3804.z + 0.5), 5);\n        own = _4002;\n        bool _4007 = (_3778 == 2) && (_4002 < 5);\n        wide = _4007;\n        tries = _4007 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4016 = (_3699 + 2) + (face * 6);\n        int param_15 = _4016;\n        int param_16 = _4016 + 1;\n        int param_17 = _4016 + 3;\n        float4 _4030 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4016 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4016 + 5;\n        float4 _4039 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4051 = _4039.x * fast::max(dot(_4030, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4068 = fast::clamp(dot(n, _4030.xyz), -1.0, 1.0);\n        float _4087 = fast::min(sqrt(1.0 - (_4068 * _4068)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4030, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4090 = _3708.y;\n        float _4092;\n        if (_4090 > 0.0)\n        {\n            _4092 = _4090;\n        }\n        else\n        {\n            _4092 = 1.5 * _4051;\n        }\n        float4 _4112 = float4(world + (n * (_4092 * _3773)), 1.0);\n        float _4116 = dot(_4030, _4112);\n        if (_4116 < _4039.y)\n        {\n            return 1.0;\n        }\n        float2 _4133 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4112), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4112)) / float2(_4116);\n        uv = _4133;\n        bool _4138 = _4133.x < rect.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = uv.x > rect.z;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4156;\n        if (!_4147)\n        {\n            _4156 = uv.y < rect.y;\n        }\n        else\n        {\n            _4156 = _4147;\n        }\n        bool _4165;\n        if (!_4156)\n        {\n            _4165 = uv.y > rect.w;\n        }\n        else\n        {\n            _4165 = _4156;\n        }\n        if (_4165)\n        {\n            return 1.0;\n        }\n        float _4171 = _3708.x;\n        float _4173;\n        if (_4171 > 0.0)\n        {\n            _4173 = _4171;\n        }\n        else\n        {\n            _4173 = 1.5 * _4051;\n        }\n        z = float4(_4116 - (_4173 * (1.0 + (0.5 * _4087))), _4051, (_4051 * fast::min(_4087, 3.0)) * 0.5, 0.0);\n        planes = _4039.yz;\n    }\n    float s = -1.0;\n    int _4213;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4245;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3737)\n        {\n            if (wide)\n            {\n                _4213 = min((own + 2), 5);\n            }\n            else\n            {\n                _4213 = own;\n            }\n            int param_20 = _4213;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4234 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2568);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4234;\n            if (_4234 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4245 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4245 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3778;\n        float param_37 = _3703.w;\n        float param_38 = _4245;\n        float _4288 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _879, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4288 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4288;\n        if (_3737)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4308;\n    if (s < 0.0)\n    {\n        _4308 = 1.0;\n    }\n    else\n    {\n        _4308 = mix(1.0, s, fade);\n    }\n    return _4308;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5206 = _879.fa_ct_b.w > 0.5;\n    bool _5212;\n    if (_5206)\n    {\n        _5212 = _879.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5212 = _5206;\n    }\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = _2568.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    if (_5218)\n    {\n        int param = (int(_2568.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5230 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5231 = _5230.z;\n        if (_5231 > 0.5)\n        {\n            traced = true;\n            float _5244 = dot(_879.fa_ct_fwd.xyz, world) + _879.fa_ct_fwd.w;\n            float _5250 = ((0.00200000009499490261077880859375 * _5244) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5256 = float4(world, 1.0);\n            float _5261 = dot(_879.fa_ct_vpw, _5256);\n            if (_5261 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5278 = float2(dot(_879.fa_ct_vpx, _5256), dot(_879.fa_ct_vpy, _5256)) / float2(_5261);\n                float _5283 = (_5278.x * 0.5) + 0.5;\n                float _5287;\n                if (_879.fa_ct_a.y > 0.5)\n                {\n                    _5287 = (_5278.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5287 = 0.5 - (_5278.y * 0.5);\n                }\n                bool _5303 = _5283 >= 0.0;\n                bool _5309;\n                if (_5303)\n                {\n                    _5309 = _5283 < 1.0;\n                }\n                else\n                {\n                    _5309 = _5303;\n                }\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5287 >= 0.0;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5287 < 1.0;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                if (_5321)\n                {\n                    int2 _5328 = int2(_879.fa_ct_a.zw);\n                    int2 _5339 = clamp(int2(float2(_5283, _5287) * _879.fa_ct_a.zw), int2(0), _5328 - int2(1));\n                    float _5343;\n                    if (_5231 < 1.5)\n                    {\n                        _5343 = 1.0;\n                    }\n                    else\n                    {\n                        _5343 = (_5231 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5358 = fa_screen_tex.read(uint2(_5339), 0);\n                    bool _5361 = _5358.w > 0.5;\n                    bool _5371;\n                    if (_5361)\n                    {\n                        _5371 = abs(_5244 - _5358.x) <= _5250;\n                    }\n                    else\n                    {\n                        _5371 = _5361;\n                    }\n                    if (_5371)\n                    {\n                        best = mod(floor(_5358.z / _5343), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5339 + int2(-1);\n                        int2 param_2 = _5328;\n                        float param_3 = _5244;\n                        float param_4 = _5250;\n                        float param_5 = _5343;\n                        float param_6 = best;\n                        float _5396 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5396;\n                        int2 param_7 = _5339 + int2(0, -1);\n                        int2 param_8 = _5328;\n                        float param_9 = _5244;\n                        float param_10 = _5250;\n                        float param_11 = _5343;\n                        float param_12 = _5396;\n                        float _5411 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5411;\n                        int2 param_13 = _5339 + int2(1, -1);\n                        int2 param_14 = _5328;\n                        float param_15 = _5244;\n                        float param_16 = _5250;\n                        float param_17 = _5343;\n                        float param_18 = _5411;\n                        float _5426 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5426;\n                        int2 param_19 = _5339 + int2(-1, 0);\n                        int2 param_20 = _5328;\n                        float param_21 = _5244;\n                        float param_22 = _5250;\n                        float param_23 = _5343;\n                        float param_24 = _5426;\n                        float _5441 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5441;\n                        int2 param_25 = _5339 + int2(1, 0);\n                        int2 param_26 = _5328;\n                        float param_27 = _5244;\n                        float param_28 = _5250;\n                        float param_29 = _5343;\n                        float param_30 = _5441;\n                        float _5456 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5456;\n                        int2 param_31 = _5339 + int2(-1, 1);\n                        int2 param_32 = _5328;\n                        float param_33 = _5244;\n                        float param_34 = _5250;\n                        float param_35 = _5343;\n                        float param_36 = _5456;\n                        float _5471 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5471;\n                        int2 param_37 = _5339 + int2(0, 1);\n                        int2 param_38 = _5328;\n                        float param_39 = _5244;\n                        float param_40 = _5250;\n                        float param_41 = _5343;\n                        float param_42 = _5471;\n                        float _5486 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5486;\n                        int2 param_43 = _5339 + int2(1);\n                        int2 param_44 = _5328;\n                        float param_45 = _5244;\n                        float param_46 = _5250;\n                        float param_47 = _5343;\n                        float param_48 = _5486;\n                        float _5501 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5501;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5504 = !traced;\n    bool _5511;\n    if (!_5504)\n    {\n        _5511 = _879.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5511 = _5504;\n    }\n    if (_5511)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5524 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex);\n        m = _5524;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_screen_tex)\n{\n    bool _7656 = _879.fa_ct_a.x < 0.5;\n    bool _7663;\n    if (!_7656)\n    {\n        _7663 = _2568.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7663 = _7656;\n    }\n    if (_7663)\n    {\n        return 1.0;\n    }\n    int param = (int(_2568.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7676 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7677 = _7676.y;\n    float len = _7677;\n    if (_7677 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7687 = _879.fa_stereo_px.x > 0.0;\n    bool _7695;\n    if (_7687)\n    {\n        _7695 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _7695 = _7687;\n    }\n    float4 _7696;\n    if (_7695)\n    {\n        _7696 = _879.fa_camera_pos_r;\n    }\n    else\n    {\n        _7696 = _879.fa_camera_pos;\n    }\n    float _7707 = length(world - _7696.xyz);\n    float _7716 = 1.0 - smoothstep(0.5 * _879.fa_ct_b.x, _879.fa_ct_b.x, _7707);\n    if (_7716 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7722 = len;\n    float _7725 = fast::min(_7722, 0.89999997615814208984375 * dist);\n    len = _7725;\n    float _7730 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7707);\n    float _7735 = _7730 + (0.5 * _7725);\n    float3 _7741 = world + (gn * _7730);\n    float _7743 = fa_shadow_noise(_879, gl_FragCoord);\n    float occ = 0.0;\n    float _7804;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7758 = (float(k) + _7743) * 0.083333335816860198974609375;\n        float3 _7766 = _7741 + (l * (_7758 * len));\n        float4 _7772 = float4(_7766, 1.0);\n        float _7777 = dot(_879.fa_ct_vpw, _7772);\n        if (_7777 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7795 = float2(dot(_879.fa_ct_vpx, _7772), dot(_879.fa_ct_vpy, _7772)) / float2(_7777);\n        float _7799 = _7795.x * 0.5;\n        float _7800 = _7799 + 0.5;\n        if (_879.fa_ct_a.y > 0.5)\n        {\n            _7804 = (_7795.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7804 = 0.5 - (_7795.y * 0.5);\n        }\n        bool _7820 = _7800 < 0.0;\n        bool _7827;\n        if (!_7820)\n        {\n            _7827 = _7800 >= 1.0;\n        }\n        else\n        {\n            _7827 = _7820;\n        }\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7804 < 0.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7804 >= 1.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        if (_7841)\n        {\n            break;\n        }\n        float4 _7865 = fa_screen_tex.read(uint2(clamp(int2(float2(_7800, _7804) * _879.fa_ct_a.zw), int2(0), int2(_879.fa_ct_a.zw) - int2(1))), 0);\n        if (_7865.w < 0.5)\n        {\n            continue;\n        }\n        float _7883 = (dot(_879.fa_ct_fwd.xyz, _7766) + _879.fa_ct_fwd.w) - _7865.x;\n        if ((_7883 > _7730) && (_7883 < _7735))\n        {\n            occ = fast::max(occ, (1.0 - (_7758 * _7758)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7800, 0.5 - _7799), fast::min(_7804, 1.0 - _7804))));\n        }\n    }\n    return 1.0 - (occ * _7716);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2568, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8579 = fa_baked_keep(param, _879, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8579 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _879, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8605 = fa_light_sample_n(param_2, param_3, param_4, _879, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14014 = _8605.color;\n    float _14015 = _8605.attenuation;\n    float _14016 = _8605.shadow;\n    bool _8609 = shadow_always || fa_light_is_area;\n    bool _8616;\n    if (!_8609)\n    {\n        _8616 = _2568.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    bool _8625;\n    if (!_8616)\n    {\n        _8625 = dot(seen, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8625 = _8616;\n    }\n    bool _8634;\n    if (!_8625)\n    {\n        _8634 = dot(coat, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8634 = _8625;\n    }\n    bool _8641;\n    if (_8634)\n    {\n        _8641 = _8605.type == 0;\n    }\n    else\n    {\n        _8641 = _8634;\n    }\n    if (_8641 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8605.direction;\n        float _8652 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14016 = _8652;\n        _14014 *= _8652;\n    }\n    else\n    {\n        bool _8667;\n        if (_8634)\n        {\n            _8667 = _8605.type != 0;\n        }\n        else\n        {\n            _8667 = _8634;\n        }\n        bool _8673;\n        if (_8667)\n        {\n            _8673 = _14015 > 0.0;\n        }\n        else\n        {\n            _8673 = _8667;\n        }\n        if (_8673)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _879);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8605.direction;\n            float _8692 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_shadow_tex, fa_screen_tex);\n            _14016 = _8692;\n            _14014 *= _8692;\n        }\n    }\n    bool _8706;\n    if (_8634)\n    {\n        _8706 = _879.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8706 = _8634;\n    }\n    bool _8712;\n    if (_8706)\n    {\n        _8712 = _14015 > 0.0;\n    }\n    else\n    {\n        _8712 = _8706;\n    }\n    if (_8712)\n    {\n        float _8719;\n        if (_8605.type == 0)\n        {\n            _8719 = 1000000000.0;\n        }\n        else\n        {\n            _8719 = _8605._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8605.direction;\n        float param_18 = _8719;\n        float _8737 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _879, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2568, fa_screen_tex);\n        _14016 *= _8737;\n        _14014 *= _8737;\n    }\n    float _8750 = _14015;\n    float _8751 = _8750 * _8579;\n    _14015 = _8751;\n    float3 _8755 = _14014;\n    float3 _8756 = _8755 * _8579;\n    _14014 = _8756;\n    return LightSample{ _8605.direction, _8756, _8751, _14016, _8605._distance, _8605.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8827 = v - (n * dot(v, n));\n    float3 t = _8827;\n    float _8831 = dot(_8827, _8827);\n    float l2 = _8831;\n    if (_8831 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8841;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8841 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8841 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8841;\n        l2 = dot(_8841, _8841);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9228;\n    if ((j == 0) || (j == 7))\n    {\n        _9228 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9238;\n        if ((j == 3) || (j == 4))\n        {\n            _9238 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9238 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9228 = _9238;\n    }\n    float _9259;\n    if ((j == 1) || (j == 2))\n    {\n        _9259 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9268;\n        if ((j == 5) || (j == 6))\n        {\n            _9268 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9268 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9259 = _9268;\n    }\n    return (pc + (ex * _9228)) + (ey * _9259);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8876 = dot(a, a);\n    float _8880 = dot(b, b);\n    if ((_8876 < 1.0000000195414813782625560981111e-24) || (_8880 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8894 = a * rsqrt(_8876);\n    float3 _8899 = b * rsqrt(_8880);\n    float _8903 = dot(_8894, _8899);\n    float _8906 = abs(_8903);\n    float g = (((((((((((0.0416471660137176513671875 * _8906) - 0.1924748718738555908203125) * _8906) + 0.4179156124591827392578125) * _8906) - 0.616057217121124267578125) * _8906) + 0.777722418308258056640625) * _8906) - 0.999542415142059326171875) * _8906) + 1.570791721343994140625;\n    if (_8903 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8903 * _8903), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8894, _8899) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8963 = a.z > 0.0;\n    bool _8967 = b.z > 0.0;\n    if (_8963 && _8967)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8963 != _8967)\n        {\n            float3 _9002 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9002.z = 0.0;\n            if (_8963)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9002;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9002;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9002;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9002;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9051 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9077 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9103 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9129 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9051;\n    float3 param_1 = _9077;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9077;\n    float3 param_7 = _9103;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9103;\n    float3 param_13 = _9129;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9129;\n    float3 param_19 = _9051;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9297 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9315;\n    for (int k = 0; k < (2 * _9297); k++)\n    {\n        bool _9312 = k >= _9297;\n        if (_9312)\n        {\n            _9315 = k - _9297;\n        }\n        else\n        {\n            _9315 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9297 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9361 = 2 * _9315;\n            int param_4 = _9361 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9361 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9361 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9312));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9409 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9312)\n        {\n            float2 _14340 = sum;\n            _14340.y = _14340.y + _9409;\n            sum = _14340;\n        }\n        else\n        {\n            float2 _14343 = sum;\n            _14343.x = _14343.x + _9409;\n            sum = _14343;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9433 = fa_light_base(param, _879);\n    int param_1 = _9433;\n    int param_2 = _9433 + 1;\n    int param_3 = _9433 + 2;\n    int param_4 = _9433 + 4;\n    float4 _9455 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9433 + 5;\n    float4 _9460 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9433 + 6;\n    float4 _9465 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9466 = _9465.w;\n    float3 _9471 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9473 = _9466 < 1.5;\n    bool _9480;\n    if (_9473)\n    {\n        _9480 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9471) >= 0.0;\n    }\n    else\n    {\n        _9480 = _9473;\n    }\n    if (_9480)\n    {\n        return float3(0.0);\n    }\n    bool _9489 = (_9466 > 0.5) && _9473;\n    float _9493 = _9489 ? 1.0539000034332275390625 : 1.0;\n    float3 _9496 = _9455.xyz;\n    float _9498 = _9455.w;\n    float3 _9504 = _9460.xyz;\n    float _9506 = _9460.w;\n    float3 up = _9504 * (_9506 * _9493);\n    float _9512;\n    if (_9489)\n    {\n        _9512 = (3.1415927410125732421875 * _9498) * _9498;\n    }\n    else\n    {\n        _9512 = (4.0 * _9498) * _9506;\n    }\n    if (_9466 > 1.5)\n    {\n        float3 _9538 = cross(_9496, -_9471);\n        float3 perp = _9538;\n        float _9542 = dot(_9538, _9538);\n        float3 _9545;\n        if (_9542 > 1.0000000133514319600180897396058e-10)\n        {\n            _9545 = perp * rsqrt(_9542);\n        }\n        else\n        {\n            _9545 = _9504;\n        }\n        perp = _9545;\n        up = _9545 * _9506;\n    }\n    float _9566 = fast::max(_9512, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9576 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9576;\n    float3 param_10 = n;\n    float3 param_11 = _9471;\n    float3 param_12 = _9576;\n    float3 param_13 = n;\n    float3 param_14 = _9496 * (_9498 * _9493);\n    float3 param_15 = _9576;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9607 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9607;\n    float2 param_21 = _9607 + float2(64.0, 0.0);\n    float4 _9617 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9466;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9629 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9629.x) + (((f0 * _9617.x) + ((float3(f90) - f0) * _9617.y)) * _9629.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9471, _9471)) + _9566) / _9566) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _879) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7267 = 1.0 / alpha;\n    return ((2.0 + _7267) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7267)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7302 = fast::max(dot(L.nc, l), 0.0);\n    float _7308 = fast::max(dot(L.nc, h), 0.0);\n    float _7317 = ((_7308 * _7308) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7317) * _7317)) * (0.5 / fast::max(mix((2.0 * _7302) * L.coat_ndv, _7302 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7302)) * _7302;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _879, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9666;\n    if (bool(L.sheen_on))\n    {\n        _9666 = L.sheen_scale;\n    }\n    else\n    {\n        _9666 = 1.0;\n    }\n    float3 result = base * (L.keep * _9666);\n    float3 _9679 = fast::normalize(l + v);\n    int param = li;\n    float3 _9690 = fa_light_rgb(param, _879, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9699 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9679), 0.0);\n        float param_3 = _9699;\n        float param_4 = ndv;\n        result += ((L.sheen * _9690) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9699)) * _9699) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9679;\n        float param_8 = fast::max(dot(v, _9679), 0.0);\n        result += (_9690 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7170 = tdh / at;\n    float _7174 = bdh / ab;\n    float _7186 = ((_7170 * _7170) + (_7174 * _7174)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7186) * _7186);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7370 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7374 = fast::max(_7370 * 0.25, 1.0);\n    float _7396 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7400 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7396) * powr(sqrt(fast::max(1.0 - (_7396 * _7396), 0.0)), _7370)) * (_7370 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7400) * powr(sqrt(fast::max(1.0 - (_7400 * _7400), 0.0)), _7374)) * (_7374 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7447 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7460 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7526 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7526) * _7526);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7460;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7447));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6434 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6437 = _6434.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6437 * _6437, exp2((-9.27999973297119140625) * ndv)) * _6437) + _6434.y)) + _6434.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5869 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5876 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5883 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5889 = dot(bx.xyz, d);\n    float _5893 = dot(by.xyz, d);\n    float _5897 = dot(bz.xyz, d);\n    float _5903;\n    if (_5889 > 9.9999999747524270787835121154785e-07)\n    {\n        _5903 = (1.0 - _5869) / _5889;\n    }\n    else\n    {\n        float _5917;\n        if (_5889 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5917 = ((-1.0) - _5869) / _5889;\n        }\n        else\n        {\n            _5917 = 1000000015047466219876688855040.0;\n        }\n        _5903 = _5917;\n    }\n    float tx = _5903;\n    float _5934;\n    if (_5893 > 9.9999999747524270787835121154785e-07)\n    {\n        _5934 = (1.0 - _5876) / _5893;\n    }\n    else\n    {\n        float _5947;\n        if (_5893 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5947 = ((-1.0) - _5876) / _5893;\n        }\n        else\n        {\n            _5947 = 1000000015047466219876688855040.0;\n        }\n        _5934 = _5947;\n    }\n    float ty = _5934;\n    float _5963;\n    if (_5897 > 9.9999999747524270787835121154785e-07)\n    {\n        _5963 = (1.0 - _5883) / _5897;\n    }\n    else\n    {\n        float _5976;\n        if (_5897 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5976 = ((-1.0) - _5883) / _5897;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0;\n        }\n        _5963 = _5976;\n    }\n    float _5988 = tx;\n    float _5991 = (_5988 > 0.0) ? _5988 : 1000000015047466219876688855040.0;\n    tx = _5991;\n    float _5992 = ty;\n    float _5995 = (_5992 > 0.0) ? _5992 : 1000000015047466219876688855040.0;\n    ty = _5995;\n    float _6005 = fast::min(_5991, fast::min(_5995, (_5963 > 0.0) ? _5963 : 1000000015047466219876688855040.0));\n    if (_6005 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6021 = (fa_world_pos + (d * _6005)) - posw.xyz;\n    float3 _6026;\n    if (dot(_6021, _6021) > 1.0000000133514319600180897396058e-10)\n    {\n        _6026 = fast::normalize(_6021);\n    }\n    else\n    {\n        _6026 = d;\n    }\n    return _6026;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5702;\n    if (lv == 0)\n    {\n        _5702 = 0.0;\n    }\n    else\n    {\n        _5702 = res + 2.0;\n    }\n    float _5712;\n    if (lv == 0)\n    {\n        _5712 = 0.0;\n    }\n    else\n    {\n        _5712 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5702, _5712)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5758;\n    if (res > 64.5)\n    {\n        _5758 = 5.0;\n    }\n    else\n    {\n        _5758 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5773 = fast::clamp(rough, 0.0, 1.0) * (_5758 - 1.0);\n    int _5780 = int(fast::min(floor(_5773), _5758 - 2.0));\n    float _5785 = _5773 - float(_5780);\n    float3 param = d;\n    float2 _5789 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5780;\n    float2 param_4 = _5789;\n    float3 _5799 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5785 < 0.00200000009499490261077880859375)\n    {\n        return _5799;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5780 + 1;\n    float2 param_8 = _5789;\n    return mix(_5799, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5785));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _879, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6052 = (1.0 - _879.fa_rpa_tile.w) - _879.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6056 = _6052 > 0.0005000000237487256526947021484375;\n    bool _6062;\n    if (_6056)\n    {\n        _6062 = _879.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6062 = _6056;\n    }\n    if (_6062)\n    {\n        float _6068 = rough * rough;\n        float _6097 = 0.60000002384185791015625 * _6068;\n        outc = mix(mix(_879.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_879.fa_env_horizon.xyz, _879.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6068)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6097, 0.0500000007450580596923828125 + _6097, d.y))), ((_879.fa_env_sky.xyz + _879.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6068 * 0.60000002384185791015625)) * _6052;\n    }\n    float4 _6161;\n    float4 _6182;\n    float4 _6196;\n    float4 _6210;\n    float4 _6224;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _879.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6052;\n        bool _6151;\n        if (_6056)\n        {\n            _6151 = _879.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6151 = _6056;\n        }\n        bool run = _6151;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6161 = _879.fa_rpa_tile;\n            }\n            else\n            {\n                _6161 = _879.fa_rpb_tile;\n            }\n            origin = _6161.xy;\n            res = _6161.z;\n            wgt = _6161.w;\n            run = _6161.w > 0.0;\n            if (t == 1)\n            {\n                _6182 = _879.fa_rpa_pos;\n            }\n            else\n            {\n                _6182 = _879.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6196 = _879.fa_rpa_bx;\n            }\n            else\n            {\n                _6196 = _879.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6210 = _879.fa_rpa_by;\n            }\n            else\n            {\n                _6210 = _879.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6224 = _879.fa_rpa_bz;\n            }\n            else\n            {\n                _6224 = _879.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6182;\n                float4 param_2 = _6196;\n                float4 param_3 = _6210;\n                float4 param_4 = _6224;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_879);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _879, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6990 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6990, _6990) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6990), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7018;\n            if (L.aniso >= 0.0)\n            {\n                _7018 = L.b;\n            }\n            else\n            {\n                _7018 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7018, v), _7018), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7049 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7049.x) + (float3(L.f90) * _7049.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7119 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7119.x) + _7119.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _879, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _879)\n{\n    return fast::max(floor(_879.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _879)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _879).y;\n    }\n    return float2(_879.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7986 = fa_xm_size(param, _879);\n    int param_1 = k;\n    float2 _7990 = fa_xm_origin(param_1, _879);\n    float2 _7996 = (uv * _7986) - float2(0.5);\n    float2 _7999 = fract(_7996);\n    float2 _8002 = floor(_7996);\n    float2 param_2 = _7986;\n    float2 param_3 = _7990;\n    float2 param_4 = _8002;\n    float2 param_5 = _7986;\n    float2 param_6 = _7990;\n    float2 param_7 = _8002 + float2(1.0, 0.0);\n    float2 param_8 = _7986;\n    float2 param_9 = _7990;\n    float2 param_10 = _8002 + float2(0.0, 1.0);\n    float2 param_11 = _7986;\n    float2 param_12 = _7990;\n    float2 param_13 = _8002 + float2(1.0);\n    float3 _8044 = float3(_7999.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8044), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8044), float3(_7999.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8063 = fast::max(_879.fa_tr_b.w - 1.0, 0.0);\n    float _8067 = fast::clamp(lod, 0.0, _8063);\n    int _8071 = int(floor(_8067));\n    int param = _8071;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _879, fa_shadow_smp, fa_screen_tex);\n    float _8081 = float(_8071);\n    float _8082 = _8067 - _8081;\n    bool _8084 = _8082 > 0.001000000047497451305389404296875;\n    bool _8091;\n    if (_8084)\n    {\n        _8091 = _8081 < _8063;\n    }\n    else\n    {\n        _8091 = _8084;\n    }\n    if (_8091)\n    {\n        int param_2 = _8071 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _879, fa_shadow_smp, fa_screen_tex), float3(_8082));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _879, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8117 = fa_env_brdf(param, param_1);\n    float3 _8141 = ((float3(1.0) - fast::clamp((f0 * _8117.x) + (float3(f90) * _8117.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8141;\n    float _8147 = fast::max(s.thickness, 0.0);\n    bool _8152 = _8147 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8152)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8147);\n    }\n    bool _8177 = _879.fa_tr_a.w > 1.5;\n    bool _8183;\n    if (_8177)\n    {\n        _8183 = _879.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8183 = _8177;\n    }\n    bool _8190;\n    if (!_8183)\n    {\n        _8190 = _879.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8190 = _8183;\n    }\n    if (_8190)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8205 = float4(fa_world_pos, 1.0);\n    float _8210 = dot(_879.fa_ct_vpw, _8205);\n    float2 uv0 = float2(0.5);\n    if (_8210 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8228 = float2(dot(_879.fa_ct_vpx, _8205), dot(_879.fa_ct_vpy, _8205)) / float2(_8210);\n        float _8236;\n        if (_879.fa_ct_a.y > 0.5)\n        {\n            _8236 = (_8228.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8236 = 0.5 - (_8228.y * 0.5);\n        }\n        uv0 = float2((_8228.x * 0.5) + 0.5, _8236);\n    }\n    if (_879.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8257 = fa_xm_size(param_2, _879);\n        float2 _8265 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8257);\n        if (fa_screen_tex.read(uint2(int2(_8265)), 0).w > 0.5)\n        {\n            int _8285 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8308 = abs(dx) > _8285;\n                    bool _8316;\n                    if (!_8308)\n                    {\n                        _8316 = abs(dy) > _8285;\n                    }\n                    else\n                    {\n                        _8316 = _8308;\n                    }\n                    if (_8316)\n                    {\n                        continue;\n                    }\n                    float4 _8337 = fa_screen_tex.read(uint2(int2(fast::clamp(_8265 + float2(float(dx), float(dy)), float2(0.0), _8257 - float2(1.0)))), 0);\n                    if (_8337.w > 0.5)\n                    {\n                        acc += _8337.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8141 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8152)\n    {\n        float4 _8385 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8147), 1.0);\n        float _8390 = dot(_879.fa_ct_vpw, _8385);\n        uv = float2(0.5);\n        if (_8390 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8407 = float2(dot(_879.fa_ct_vpx, _8385), dot(_879.fa_ct_vpy, _8385)) / float2(_8390);\n            float _8415;\n            if (_879.fa_ct_a.y > 0.5)\n            {\n                _8415 = (_8407.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8415 = 0.5 - (_8407.y * 0.5);\n            }\n            uv = float2((_8407.x * 0.5) + 0.5, _8415);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_879.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _879, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2568)\n{\n    if (_2568.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2568.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4852 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4855;\n            if (_4852 == 0)\n            {\n                _4855 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4863;\n                if (_4852 == 1)\n                {\n                    _4863 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4871;\n                    if (_4852 == 2)\n                    {\n                        _4871 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4879;\n                        if (_4852 == 3)\n                        {\n                            _4879 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4879 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4852 == 4));\n                        }\n                        _4871 = _4879;\n                    }\n                    _4863 = _4871;\n                }\n                _4855 = _4863;\n            }\n            paint = mix(_4855, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4911 = int(_2568.fa_shadow_cfg.x + 0.5);\n    float _4921 = dot(world - _2568.fa_shadow_eye.xyz, _2568.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4924 = _4911 > 0;\n    bool _4933;\n    if (_4924)\n    {\n        int param = _4911 - 1;\n        _4933 = _4921 <= fa_shadow_split_at(param, _2568);\n    }\n    else\n    {\n        _4933 = _4924;\n    }\n    if (_4933)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4937 = _4911 > 1;\n        bool _4944;\n        if (_4937)\n        {\n            _4944 = _4921 > _2568.fa_shadow_split.x;\n        }\n        else\n        {\n            _4944 = _4937;\n        }\n        if (_4944)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4948 = _4911 > 2;\n        bool _4955;\n        if (_4948)\n        {\n            _4955 = _4921 > _2568.fa_shadow_split.y;\n        }\n        else\n        {\n            _4955 = _4948;\n        }\n        if (_4955)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4959 = _4911 > 3;\n        bool _4966;\n        if (_4959)\n        {\n            _4966 = _4921 > _2568.fa_shadow_split.z;\n        }\n        else\n        {\n            _4966 = _4959;\n        }\n        if (_4966)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10208 = int2(frag) & int2(3);\n    int _10211 = _10208.x;\n    int _10214 = _10208.y;\n    int _10215 = _10214 & 1;\n    int _10228 = _10214 >> 1;\n    return (float((4 * ((2 * ((_10211 & 1) ^ _10215)) + _10215)) + ((2 * ((_10211 >> 1) ^ _10228)) + _10228)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _879, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10251 = _879.fa_retro.z > 0.5;\n    if (_10251)\n    {\n        float3 param = c;\n        float3 _10256 = fa_linear_to_srgb(param);\n        c = _10256;\n    }\n    float _10261 = exp2(_879.fa_retro.x) - 1.0;\n    float _10266;\n    if (_879.fa_retro.y > 0.5)\n    {\n        float _10276;\n        if (gl_FragCoord.x >= _879.fa_stereo_px.x)\n        {\n            _10276 = _879.fa_stereo_px.x;\n        }\n        else\n        {\n            _10276 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10276, 0.0);\n        _10266 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10266 = 0.5;\n    }\n    c = floor((c * _10261) + float3(_10266)) / float3(_10261);\n    if (_10251)\n    {\n        float3 param_2 = c;\n        float3 _10306 = fa_srgb_to_linear(param_2);\n        c = _10306;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _879 [[buffer(1)]], constant fa_shadows& _2568 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13535 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13535 = -_13535;\n    }\n    float2 param = in.fa_uv;\n    float2 _12605 = fa_retro_uv(param, _879, gl_FragCoord);\n    float4 _13538 = in.fa_vertex_color;\n    bool _12613 = in.fa_vertex_color.w < (-0.5);\n    if (_12613)\n    {\n        _13538 = float4(1.0);\n    }\n    bool _12621 = _879.fa_stereo_px.x > 0.0;\n    bool _12629;\n    if (_12621)\n    {\n        _12629 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n    }\n    else\n    {\n        _12629 = _12621;\n    }\n    float4 _12630;\n    if (_12629)\n    {\n        _12630 = _879.fa_camera_pos_r;\n    }\n    else\n    {\n        _12630 = _879.fa_camera_pos;\n    }\n    float3 _12642 = fast::normalize(_12630.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13535, in.fa_world_tangent, _12605, _13538, _12642, short(gl_FrontFacing) };\n    Surface _12650 = fa_standard_surface(param_2, _879, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13566 = _12650.albedo;\n    float _13567 = _12650.alpha;\n    float3 _13568 = _12650.normal;\n    float _13569 = _12650.metallic;\n    float _13570 = _12650.roughness;\n    float _13571 = _12650.occlusion;\n    float3 _13572 = _12650.emission;\n    float _13573 = _12650.clearcoat;\n    float _13574 = _12650.clearcoat_roughness;\n    float3 _13575 = _12650.sheen_color;\n    float _13576 = _12650.sheen_roughness;\n    float _13577 = _12650.anisotropy;\n    float _13578 = _12650.anisotropy_rotation;\n    float _13579 = _12650.specular;\n    float _13580 = _12650.ior;\n    float3 _13581 = _12650.specular_color;\n    float _13582 = _12650.transmission;\n    float _13583 = _12650.thickness;\n    float3 _13584 = _12650.attenuation_color;\n    float _13585 = _12650.attenuation_distance;\n    float _13586 = _12650.hair;\n    float _13587 = _12650.hair_shift;\n    float _13588 = _12650.hair_secondary_shift;\n    float3 _13589 = _12650.hair_secondary_color;\n    float _13590 = _12650.hair_wrap;\n    float2 _13591 = _12650.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13535, in.fa_world_tangent, _12605, _13538, _12642, short(gl_FrontFacing) };\n    Surface param_4 = _12650;\n    surface(param_3, param_4);\n    _13566 = param_4.albedo;\n    _13567 = param_4.alpha;\n    _13568 = param_4.normal;\n    _13569 = param_4.metallic;\n    _13570 = param_4.roughness;\n    _13571 = param_4.occlusion;\n    _13572 = param_4.emission;\n    _13573 = param_4.clearcoat;\n    _13574 = param_4.clearcoat_roughness;\n    _13575 = param_4.sheen_color;\n    _13576 = param_4.sheen_roughness;\n    _13577 = param_4.anisotropy;\n    _13578 = param_4.anisotropy_rotation;\n    _13579 = param_4.specular;\n    _13580 = param_4.ior;\n    _13581 = param_4.specular_color;\n    _13582 = param_4.transmission;\n    _13583 = param_4.thickness;\n    _13584 = param_4.attenuation_color;\n    _13585 = param_4.attenuation_distance;\n    _13586 = param_4.hair;\n    _13587 = param_4.hair_shift;\n    _13588 = param_4.hair_secondary_shift;\n    _13589 = param_4.hair_secondary_color;\n    _13590 = param_4.hair_wrap;\n    _13591 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13535;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13566 = param_7;\n    _13568 = param_8;\n    if (_879.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590, _13591 };\n        float3 param_10 = _13535;\n        fa_apply_weather(param_9, param_10, fa_footprint, _879, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13566 = param_9.albedo;\n        _13567 = param_9.alpha;\n        _13568 = param_9.normal;\n        _13569 = param_9.metallic;\n        _13570 = param_9.roughness;\n        _13571 = param_9.occlusion;\n        _13572 = param_9.emission;\n        _13573 = param_9.clearcoat;\n        _13574 = param_9.clearcoat_roughness;\n        _13575 = param_9.sheen_color;\n        _13576 = param_9.sheen_roughness;\n        _13577 = param_9.anisotropy;\n        _13578 = param_9.anisotropy_rotation;\n        _13579 = param_9.specular;\n        _13580 = param_9.ior;\n        _13581 = param_9.specular_color;\n        _13582 = param_9.transmission;\n        _13583 = param_9.thickness;\n        _13584 = param_9.attenuation_color;\n        _13585 = param_9.attenuation_distance;\n        _13586 = param_9.hair;\n        _13587 = param_9.hair_shift;\n        _13588 = param_9.hair_secondary_shift;\n        _13589 = param_9.hair_secondary_color;\n        _13590 = param_9.hair_wrap;\n        _13591 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_12613)\n    {\n        float3 _12694;\n        if (_879.fa_retro.z > 0.5)\n        {\n            float3 param_11 = in.fa_vertex_color.xyz;\n            float3 _12700 = fa_srgb_to_linear(param_11);\n            _12694 = _12700;\n        }\n        else\n        {\n            _12694 = in.fa_vertex_color.xyz;\n        }\n        result = _12694;\n    }\n    else\n    {\n        if (_879.fa_emissive.w > 0.5)\n        {\n            result = _13566;\n        }\n        else\n        {\n            float3 _12720 = fast::normalize(_13568);\n            float _12727 = fast::clamp(_13569, 0.0, 1.0);\n            float _12731 = fast::clamp(_13570, 0.0500000007450580596923828125, 1.0);\n            float _12735 = _12731 * _12731;\n            float _12739 = _12735 * _12735;\n            float _12744 = fast::max(dot(_12720, _12642), 9.9999997473787516355514526367188e-05);\n            float _12750 = 1.0 - _12727;\n            float _12751 = fast::clamp(_13582, 0.0, 1.0) * _12750;\n            float3 _12760 = (_13566 * _12750) * (1.0 - _12751);\n            float3 _12767 = mix(float3(0.039999999105930328369140625), _13566, float3(_12727));\n            float3 f0 = _12767;\n            SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _13535, in.fa_world_tangent, _12605, _13538, _12642, short(gl_FrontFacing) };\n            Surface param_13 = Surface{ _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590, _13591 };\n            float3 param_14 = _12720;\n            float3 param_15 = _12642;\n            float param_16 = _12727;\n            float param_17 = _12731;\n            float3 param_18 = _12767;\n            FaLayers _12783 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _12720;\n            float3 lit = (fa_indirect_diffuse(param_19, _879, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12760) * _13571;\n            if (_12783.on)\n            {\n                lit *= _12783.base_scale;\n            }\n            int _12805 = fa_cl_ndir + fa_cl_local;\n            float3 _12858;\n            float _12929;\n            for (int ln = 0; ln < _12805; ln++)\n            {\n                int param_20 = ln;\n                int _12818 = fa_cl_light(param_20, _879, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n                int param_21 = _12818;\n                if (fa_baked_keep(param_21, _879, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n                {\n                    continue;\n                }\n                float3 sgn = _13535;\n                bool _12831 = _879.fa_leaf_a.x > 0.0;\n                bool _12838;\n                if (_12831)\n                {\n                    int param_22 = _12818;\n                    _12838 = fa_light_type(param_22, _879, fa_light_tex, fa_shadow_smp) < 2.5;\n                }\n                else\n                {\n                    _12838 = _12831;\n                }\n                if (_12838)\n                {\n                    int param_23 = _12818;\n                    float3 param_24 = in.fa_world_pos;\n                    float3 param_25 = _13535;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _879, fa_light_tex, fa_shadow_smp);\n                }\n                bool _12857;\n                if (_12783.on)\n                {\n                    _12857 = _12783.coat > 0.0;\n                }\n                else\n                {\n                    _12857 = _12783.on;\n                }\n                if (_12857)\n                {\n                    _12858 = _12783.nc;\n                }\n                else\n                {\n                    _12858 = _12720;\n                }\n                bool _12878;\n                if (!_12831)\n                {\n                    _12878 = _12783.on && _12783.hair_on;\n                }\n                else\n                {\n                    _12878 = _12831;\n                }\n                int param_26 = _12818;\n                float3 param_27 = in.fa_world_pos;\n                float3 param_28 = sgn;\n                float3 param_29 = _12720;\n                float3 param_30 = _12858;\n                bool param_31 = _12878;\n                LightSample _12893 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _879, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2568, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n                float _12900 = dot(_12720, _12893.direction);\n                float _12901 = fast::max(_12900, 0.0);\n                float _12907 = _12893.attenuation * _12893.shadow;\n                float3 _12912 = fast::normalize(_12893.direction + _12642);\n                float _12917 = fast::max(dot(_12720, _12912), 0.0);\n                float _12922 = fast::max(dot(_12642, _12912), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_12783.on)\n                    {\n                        _12929 = _12783.f90;\n                    }\n                    else\n                    {\n                        _12929 = 1.0;\n                    }\n                    int param_32 = _12818;\n                    float3 param_33 = in.fa_world_pos;\n                    float3 param_34 = _12720;\n                    float3 param_35 = _12642;\n                    float3 param_36 = _12760;\n                    float3 param_37 = f0;\n                    float param_38 = _12929;\n                    float param_39 = _12731;\n                    float param_40 = _12744;\n                    float param_41 = _12907;\n                    float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _879, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                    if (_12783.on)\n                    {\n                        FaLayers param_42 = _12783;\n                        float3 param_43 = area;\n                        int param_44 = _12818;\n                        float3 param_45 = _12720;\n                        float3 param_46 = _12642;\n                        float3 param_47 = _12893.direction;\n                        float param_48 = _12744;\n                        float param_49 = _12907;\n                        area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, _879, fa_light_tex, fa_shadow_smp);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_12783.on)\n                    {\n                        FaLayers param_50 = _12783;\n                        float3 param_51 = _12760;\n                        float3 param_52 = f0;\n                        float3 param_53 = _12720;\n                        float3 param_54 = _12642;\n                        float3 param_55 = _12893.direction;\n                        float3 param_56 = _12912;\n                        float param_57 = _12901;\n                        float param_58 = _12744;\n                        float param_59 = _12917;\n                        float param_60 = _12922;\n                        float param_61 = _12735;\n                        float param_62 = _12739;\n                        int param_63 = _12818;\n                        lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63, _879, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12907));\n                    }\n                    else\n                    {\n                        float _13031 = ((_12917 * _12917) * (_12739 - 1.0)) + 1.0;\n                        int param_64 = _12818;\n                        lit += (((_12760 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12922, 5.0))) * (((_12739 / ((3.1415927410125732421875 * _13031) * _13031)) * (0.5 / fast::max(mix((2.0 * _12901) * _12744, _12901 + _12744, _12735), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12901))) * (fa_light_rgb(param_64, _879, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12901 * _12907));\n                    }\n                }\n                if (_12831 && (!fa_light_is_area))\n                {\n                    float _13099 = fast::clamp(-_12900, 0.0, 1.0);\n                    if (_13099 > 0.0)\n                    {\n                        int param_65 = _12818;\n                        lit += (((_12760 * _879.fa_leaf_b.xyz) * (fa_light_rgb(param_65, _879, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12907 * _13099) * powr(fast::clamp(dot(_12642, -_12893.direction), 9.9999997473787516355514526367188e-05, 1.0), _879.fa_leaf_a.y)) * _879.fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_66 = _12783;\n            float3 param_67 = _12720;\n            float3 param_68 = _12642;\n            float3 param_69 = f0;\n            float param_70 = _12731;\n            float param_71 = _13571;\n            lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _879, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            if (_12751 > 0.0)\n            {\n                float _13160;\n                if (_12783.on)\n                {\n                    _13160 = _12783.f90;\n                }\n                else\n                {\n                    _13160 = 1.0;\n                }\n                float _13168;\n                if (_12783.on)\n                {\n                    _13168 = _12783.base_scale;\n                }\n                else\n                {\n                    _13168 = 1.0;\n                }\n                Surface param_72 = Surface{ _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590, _13591 };\n                float3 param_73 = _12720;\n                float3 param_74 = _12642;\n                float param_75 = _12731;\n                float3 param_76 = f0;\n                float param_77 = _13160;\n                float param_78 = _13168;\n                float param_79 = _12751;\n                float param_80 = fa_tr_blend;\n                float3 _13192 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _879, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n                fa_tr_blend = param_80;\n                lit += _13192;\n            }\n            result = lit;\n        }\n    }\n    if (!_12613)\n    {\n        result += _13572;\n    }\n    float3 param_81 = result;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, fa_vsm_level, fa_vsm_fresh, _2568);\n    bool _13213 = _879.fa_fog.w > 0.0;\n    bool _13220;\n    if (!_13213)\n    {\n        _13220 = _879.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13220 = _13213;\n    }\n    if (_13220)\n    {\n        bool _13236;\n        if (_12621)\n        {\n            _13236 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n        }\n        else\n        {\n            _13236 = _12621;\n        }\n        float4 _13237;\n        if (_13236)\n        {\n            _13237 = _879.fa_camera_pos_r;\n        }\n        else\n        {\n            _13237 = _879.fa_camera_pos;\n        }\n        float3 _13247 = in.fa_world_pos - _13237.xyz;\n        float _13253 = dot(_13247, _879.fa_fog_c.xyz);\n        bool _13257 = _879.fa_fog_c.w > 0.5;\n        float _13258;\n        if (_13257)\n        {\n            _13258 = _13253;\n        }\n        else\n        {\n            _13258 = length(_13247);\n        }\n        float _13270 = _13258 - _879.fa_fog_b.x;\n        if (_13270 > 0.0)\n        {\n            float _13279 = _879.fa_fog.w * _13270;\n            float tau = _13279 * _13279;\n            if (_879.fa_fog_b.y > 0.0)\n            {\n                float _13295;\n                if (_13257)\n                {\n                    _13295 = in.fa_world_pos.y - (_879.fa_fog_c.y * _13253);\n                }\n                else\n                {\n                    bool _13315;\n                    if (_12621)\n                    {\n                        _13315 = gl_FragCoord.x >= _879.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13315 = _12621;\n                    }\n                    float4 _13316;\n                    if (_13315)\n                    {\n                        _13316 = _879.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13316 = _879.fa_camera_pos;\n                    }\n                    _13295 = _13316.y;\n                }\n                float _13335 = mix(_13295, in.fa_world_pos.y, fast::clamp(_879.fa_fog_b.x / _13258, 0.0, 1.0));\n                float _13339 = in.fa_world_pos.y - _13335;\n                float _13344 = _13335 - _879.fa_fog_b.z;\n                float _13349 = in.fa_world_pos.y - _879.fa_fog_b.z;\n                bool _13352 = _13344 <= 0.0;\n                bool _13353 = !_13352;\n                bool _13359;\n                if (_13353)\n                {\n                    _13359 = _879.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13359 = _13352;\n                }\n                float _13360;\n                if (_13359)\n                {\n                    _13360 = _879.fa_fog_b.y;\n                }\n                else\n                {\n                    _13360 = _879.fa_fog_b.y * exp(-fast::min(_879.fa_fog_b.w * _13344, 80.0));\n                }\n                bool _13387;\n                if (_13353)\n                {\n                    _13387 = _879.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13387 = _13352;\n                }\n                float _13388;\n                if (_13387)\n                {\n                    _13388 = _879.fa_fog_b.y * _13344;\n                }\n                else\n                {\n                    _13388 = (_879.fa_fog_b.y * (1.0 - exp(-fast::min(_879.fa_fog_b.w * _13344, 80.0)))) / _879.fa_fog_b.w;\n                }\n                bool _13413 = _13349 <= 0.0;\n                bool _13420;\n                if (!_13413)\n                {\n                    _13420 = _879.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13420 = _13413;\n                }\n                float _13421;\n                if (_13420)\n                {\n                    _13421 = _879.fa_fog_b.y * _13349;\n                }\n                else\n                {\n                    _13421 = (_879.fa_fog_b.y * (1.0 - exp(-fast::min(_879.fa_fog_b.w * _13349, 80.0)))) / _879.fa_fog_b.w;\n                }\n                float _13448;\n                if (abs(_13339) < 0.001000000047497451305389404296875)\n                {\n                    _13448 = _13360;\n                }\n                else\n                {\n                    _13448 = (_13421 - _13388) / _13339;\n                }\n                tau += (_13270 * fast::max(_13448, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_879.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13258 - _879.fa_retro_b.x) / fast::max(_879.fa_retro_b.y - _879.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _879.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13501 = 1.0 - fa_tr_blend;\n        result /= float3(_13501);\n        _13567 *= _13501;\n    }\n    if (_879.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _13518 = fa_retro_depth(param_83, _879, gl_FragCoord);\n        result = _13518;\n    }\n    out.fa_frag_color = float4(result, _13567);\n    return out;\n}\n\n",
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
            "inst_name": "_64",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_274",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _207 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_207 >> 16) & 255), float((_207 >> 8) & 255), float(_207 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _474)\n{\n    int _477 = int(_474.fa_skin_info.y);\n    return (_477 == (-2)) ? fa_anim_header : _477;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _474, thread uint& gl_VertexIndex)\n{\n    int _487 = fa_morph_header(fa_anim_header, _474);\n    if (_487 < 0)\n    {\n        return;\n    }\n    int param = _487;\n    float4 _496 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _502 = min(int(_496.x), 64);\n    int _506 = int(_496.y);\n    int _511 = max(int(_496.z), 1);\n    int _515 = int(_496.w);\n    int _518 = _515 & 1;\n    int _519 = 1 + _518;\n    int _523 = _519 + ((_515 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _506)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _562;\n    for (int i = 0; i < _502; i++)\n    {\n        int param_1 = (_487 + 1) + (i >> 1);\n        float4 _557 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _562 = _557.xy;\n        }\n        else\n        {\n            _562 = _557.zw;\n        }\n        int _580 = ((int(_562.x) * _506) + int(gl_VertexIndex)) * _523;\n        int param_2 = _580;\n        int param_3 = _511;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _562.y);\n        if (shading)\n        {\n            if (_518 != 0)\n            {\n                int param_4 = _580 + 1;\n                int param_5 = _511;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _562.y);\n            }\n            if ((_515 & 2) != 0)\n            {\n                int param_6 = _580 + _519;\n                int param_7 = _511;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _562.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _639 = tangent;\n    float3 _641 = _639.xyz + dt;\n    tangent.x = _641.x;\n    tangent.y = _641.y;\n    tangent.z = _641.z;\n    bool _655;\n    if (shading)\n    {\n        _655 = int(_474.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _655 = shading;\n    }\n    if (_655)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_515 & 2) != 0)\n        {\n            float4 _671 = tangent;\n            float4 _673 = tangent;\n            float4 _678 = tangent;\n            float3 _680 = _678.xyz * rsqrt(fast::max(dot(_671.xyz, _673.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _680.x;\n            tangent.y = _680.y;\n            tangent.z = _680.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _474, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _474, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100)\n{\n    float3 _255 = cross(model[1].xyz, model[2].xyz);\n    float _259 = (dot(model[0].xyz, _255) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_255 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _259, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _259), texcoord0 * _100.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _100, thread uint& gl_InstanceIndex)\n{\n    bool _108 = _100.fa_stereo.x > 0.5;\n    bool _118;\n    if (_108)\n    {\n        _118 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _118 = _108;\n    }\n    float4x4 _120;\n    if (_118)\n    {\n        _120 = _100.fa_view_proj_r;\n    }\n    else\n    {\n        _120 = _100.fa_view_proj;\n    }\n    return _120;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _100, thread uint& gl_InstanceIndex, constant fa_material_vs& _334, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _353 = fast::max(_334.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _357 = length(v.world_normal);\n    if ((_353 <= 0.0) || (_357 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _381 = fa_view_proj_eye(_100, gl_InstanceIndex) * float4(v.world_normal / float3(_357), 0.0);\n    float2 _393 = (_381.xy * clip.w) - (clip.xy * _381.w);\n    float _398 = fast::max(_100.fa_retro.y, 0.001000000047497451305389404296875);\n    _393.x = _393.x * _398;\n    float _406 = length(_393);\n    if (_406 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _420 = ((_393 / float2(_406)) * _353) * 2.0;\n        _420.x = _420.x / _398;\n        float _428 = clip.w;\n        float4 _430 = clip;\n        float2 _432 = _430.xy + (_420 * _428);\n        clip.x = _432.x;\n        clip.y = _432.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _100)\n{\n    bool _137 = _100.fa_retro.x > 0.0;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        float2 _157 = float2(_100.fa_retro.x * _100.fa_retro.y, _100.fa_retro.x) * 0.5;\n        float4 _158 = p;\n        float _161 = p.w;\n        float _172 = p.w;\n        float2 _173 = (floor(((_158.xy / float2(_161)) * _157) + float2(0.5)) / _157) * _172;\n        p.x = _173.x;\n        p.y = _173.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _100)\n{\n    float2 _185;\n    if (_100.fa_retro.z > 0.5)\n    {\n        _185 = uv * p.w;\n    }\n    else\n    {\n        _185 = uv;\n    }\n    return _185;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100, thread uint& gl_InstanceIndex, constant fa_material_vs& _334, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _712 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _100);\n    float3 _924 = _712.world_pos;\n    fa_world_pos = _924;\n    fa_world_normal = _712.world_normal;\n    fa_world_tangent = _712.world_tangent;\n    fa_vertex_color = _712.color;\n    float4 clip = fa_view_proj_eye(_100, gl_InstanceIndex) * float4(_924, 1.0);\n    if (_100.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _712;\n        float4 param_7 = clip;\n        float3 param_8 = _924;\n        float4 _753 = fa_outline_hull(param_6, param_7, param_8, _100, gl_InstanceIndex, _334, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _753;\n        fa_vertex_color = float4(_334.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _764 = fa_retro_snap(param_9, _100);\n    clip = _764;\n    float2 param_10 = _712.uv;\n    float4 param_11 = _764;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _100);\n    float inside = 1.0;\n    if (_100.fa_stereo.x > 0.5)\n    {\n        float _783 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _952 = clip;\n        inside = _952.w + (_783 * _952.x);\n        _952.x = (0.5 * _952.x) + ((0.5 * _783) * _952.w);\n        clip = _952;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _100 [[buffer(0)]], constant fa_skin& _474 [[buffer(3)]], constant fa_material_vs& _334 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _474, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _100, gl_InstanceIndex, _334, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_96",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_304",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_447",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _452 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _452) & 65535u);\n    return float((weights[i >> 1] >> _452) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_486.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _499 = int(_486.fa_skin_layout.x);\n    if (_499 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _516 = as_type<float>(weights[i]);\n            int _529 = base + ((int(joints[i]) + ((_516 < 0.0) ? 256 : 0)) * 3);\n            float _532 = abs(_516);\n            int param = _529;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _532);\n            int param_1 = _529 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _532);\n            int param_2 = _529 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _532);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _499)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _583 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_583 == 0.0)\n            {\n                break;\n            }\n            int _594 = base + (param_6 * 3);\n            total += _583;\n            int param_7 = _594;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _583);\n            int param_8 = _594 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _583);\n            int param_9 = _594 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _583);\n        }\n        if ((_499 < 8) && (total > 0.0))\n        {\n            float4 _632 = float4(total);\n            r0 /= _632;\n            r1 /= _632;\n            r2 /= _632;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _91)\n{\n    float3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * _91.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _91, thread uint& gl_InstanceIndex)\n{\n    bool _98 = _91.fa_stereo.x > 0.5;\n    bool _108;\n    if (_98)\n    {\n        _108 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _91.fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _91.fa_view_proj;\n    }\n    return _110;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _91, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _343 = fast::max(_324.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0) || (_347 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _371 = fa_view_proj_eye(_91, gl_InstanceIndex) * float4(v.world_normal / float3(_347), 0.0);\n    float2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = fast::max(_91.fa_retro.y, 0.001000000047497451305389404296875);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _410 = ((_383 / float2(_396)) * _343) * 2.0;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        float4 _420 = clip;\n        float2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _91)\n{\n    bool _127 = _91.fa_retro.x > 0.0;\n    bool _134;\n    if (_127)\n    {\n        _134 = p.w > 0.0;\n    }\n    else\n    {\n        _134 = _127;\n    }\n    if (_134)\n    {\n        float2 _147 = float2(_91.fa_retro.x * _91.fa_retro.y, _91.fa_retro.x) * 0.5;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / float2(_151)) * _147) + float2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _91)\n{\n    float2 _175;\n    if (_91.fa_retro.z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _91, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _706 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _91);\n    float3 _913 = _706.world_pos;\n    fa_world_pos = _913;\n    fa_world_normal = _706.world_normal;\n    fa_world_tangent = _706.world_tangent;\n    fa_vertex_color = _706.color;\n    float4 clip = fa_view_proj_eye(_91, gl_InstanceIndex) * float4(_913, 1.0);\n    if (_91.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _706;\n        float4 param_7 = clip;\n        float3 param_8 = _913;\n        float4 _747 = fa_outline_hull(param_6, param_7, param_8, _91, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _747;\n        fa_vertex_color = float4(_324.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _758 = fa_retro_snap(param_9, _91);\n    clip = _758;\n    float2 param_10 = _706.uv;\n    float4 param_11 = _758;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _91);\n    float inside = 1.0;\n    if (_91.fa_stereo.x > 0.5)\n    {\n        float _777 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _945 = clip;\n        inside = _945.w + (_777 * _945.x);\n        _945.x = (0.5 * _945.x) + ((0.5 * _777) * _945.w);\n        clip = _945;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _91 [[buffer(0)]], constant fa_skin& _486 [[buffer(3)]], constant fa_material_vs& _324 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _871 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _486);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _871;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _91, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_86",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_293",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_458",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _222 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_222 >> 16) & 255), float((_222 >> 8) & 255), float(_222 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _511)\n{\n    int _736 = int(_511.fa_skin_info.y);\n    return (_736 == (-2)) ? fa_anim_header : _736;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _511, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _746 = fa_morph_header(fa_anim_header, _511);\n    if (_746 < 0)\n    {\n        return;\n    }\n    int param = _746;\n    float4 _755 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _761 = min(int(_755.x), 64);\n    int _765 = int(_755.y);\n    int _770 = max(int(_755.z), 1);\n    int _774 = int(_755.w);\n    int _777 = _774 & 1;\n    int _778 = 1 + _777;\n    int _782 = _778 + ((_774 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _765)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _821;\n    for (int i = 0; i < _761; i++)\n    {\n        int param_1 = (_746 + 1) + (i >> 1);\n        float4 _816 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _821 = _816.xy;\n        }\n        else\n        {\n            _821 = _816.zw;\n        }\n        int _839 = ((int(_821.x) * _765) + int(gl_VertexIndex)) * _782;\n        int param_2 = _839;\n        int param_3 = _770;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _821.y);\n        if (shading)\n        {\n            if (_777 != 0)\n            {\n                int param_4 = _839 + 1;\n                int param_5 = _770;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _821.y);\n            }\n            if ((_774 & 2) != 0)\n            {\n                int param_6 = _839 + _778;\n                int param_7 = _770;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _821.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _898 = tangent;\n    float3 _900 = _898.xyz + dt;\n    tangent.x = _900.x;\n    tangent.y = _900.y;\n    tangent.z = _900.z;\n    bool _914;\n    if (shading)\n    {\n        _914 = int(_511.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _914 = shading;\n    }\n    if (_914)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_774 & 2) != 0)\n        {\n            float4 _930 = tangent;\n            float4 _932 = tangent;\n            float4 _937 = tangent;\n            float3 _939 = _937.xyz * rsqrt(fast::max(dot(_930.xyz, _932.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _939.x;\n            tangent.y = _939.y;\n            tangent.z = _939.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _511, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _511, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _477 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _477) & 65535u);\n    return float((weights[i >> 1] >> _477) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _511)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_511.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _524 = int(_511.fa_skin_layout.x);\n    if (_524 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _541 = as_type<float>(weights[i]);\n            int _554 = base + ((int(joints[i]) + ((_541 < 0.0) ? 256 : 0)) * 3);\n            float _557 = abs(_541);\n            int param = _554;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _557);\n            int param_1 = _554 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _557);\n            int param_2 = _554 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _557);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _524)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _608 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_608 == 0.0)\n            {\n                break;\n            }\n            int _619 = base + (param_6 * 3);\n            total += _608;\n            int param_7 = _619;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _608);\n            int param_8 = _619 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _608);\n            int param_9 = _619 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _608);\n        }\n        if ((_524 < 8) && (total > 0.0))\n        {\n            float4 _657 = float4(total);\n            r0 /= _657;\n            r1 /= _657;\n            r2 /= _657;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _116)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _116.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _116, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _116.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _116.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _116.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _116, thread uint& gl_InstanceIndex, constant fa_material_vs& _349, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _368 = fast::max(_349.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _372 = length(v.world_normal);\n    if ((_368 <= 0.0) || (_372 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _396 = fa_view_proj_eye(_116, gl_InstanceIndex) * float4(v.world_normal / float3(_372), 0.0);\n    float2 _408 = (_396.xy * clip.w) - (clip.xy * _396.w);\n    float _413 = fast::max(_116.fa_retro.y, 0.001000000047497451305389404296875);\n    _408.x = _408.x * _413;\n    float _421 = length(_408);\n    if (_421 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _435 = ((_408 / float2(_421)) * _368) * 2.0;\n        _435.x = _435.x / _413;\n        float _443 = clip.w;\n        float4 _445 = clip;\n        float2 _447 = _445.xy + (_435 * _443);\n        clip.x = _447.x;\n        clip.y = _447.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _116)\n{\n    bool _152 = _116.fa_retro.x > 0.0;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        float2 _172 = float2(_116.fa_retro.x * _116.fa_retro.y, _116.fa_retro.x) * 0.5;\n        float4 _173 = p;\n        float _176 = p.w;\n        float _187 = p.w;\n        float2 _188 = (floor(((_173.xy / float2(_176)) * _172) + float2(0.5)) / _172) * _187;\n        p.x = _188.x;\n        p.y = _188.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _116)\n{\n    float2 _200;\n    if (_116.fa_retro.z > 0.5)\n    {\n        _200 = uv * p.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _116, thread uint& gl_InstanceIndex, constant fa_material_vs& _349, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _971 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _116);\n    float3 _1193 = _971.world_pos;\n    fa_world_pos = _1193;\n    fa_world_normal = _971.world_normal;\n    fa_world_tangent = _971.world_tangent;\n    fa_vertex_color = _971.color;\n    float4 clip = fa_view_proj_eye(_116, gl_InstanceIndex) * float4(_1193, 1.0);\n    if (_116.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _971;\n        float4 param_7 = clip;\n        float3 param_8 = _1193;\n        float4 _1012 = fa_outline_hull(param_6, param_7, param_8, _116, gl_InstanceIndex, _349, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _1012;\n        fa_vertex_color = float4(_349.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1023 = fa_retro_snap(param_9, _116);\n    clip = _1023;\n    float2 param_10 = _971.uv;\n    float4 param_11 = _1023;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _116);\n    float inside = 1.0;\n    if (_116.fa_stereo.x > 0.5)\n    {\n        float _1042 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1233 = clip;\n        inside = _1233.w + (_1042 * _1233.x);\n        _1233.x = (0.5 * _1233.x) + ((0.5 * _1042) * _1233.w);\n        clip = _1233;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _116 [[buffer(0)]], constant fa_skin& _511 [[buffer(3)]], constant fa_material_vs& _349 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _511, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1156 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _511);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1156;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _116, gl_InstanceIndex, _349, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_112",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_319",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_484",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _85)\n{\n    return _85.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _85)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _85.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex)\n{\n    bool _94 = _85.fa_stereo.x > 0.5;\n    bool _104;\n    if (_94)\n    {\n        _104 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _104 = _94;\n    }\n    float4x4 _106;\n    if (_104)\n    {\n        _106 = _85.fa_view_proj_r;\n    }\n    else\n    {\n        _106 = _85.fa_view_proj;\n    }\n    return _106;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _343 = fast::max(_324.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0) || (_347 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _371 = fa_view_proj_eye(_85, gl_InstanceIndex) * float4(v.world_normal / float3(_347), 0.0);\n    float2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = fast::max(_85.fa_retro.y, 0.001000000047497451305389404296875);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _410 = ((_383 / float2(_396)) * _343) * 2.0;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        float4 _420 = clip;\n        float2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _85)\n{\n    bool _122 = _85.fa_retro.x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        float2 _142 = float2(_85.fa_retro.x * _85.fa_retro.y, _85.fa_retro.x) * 0.5;\n        float4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        float2 _158 = (floor(((_143.xy / float2(_146)) * _142) + float2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _85)\n{\n    float2 _170;\n    if (_85.fa_retro.z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, constant fa_vel_params& _487, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _491;\n    if (has_prev)\n    {\n        _491 = _487.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _491 = has_prev;\n    }\n    fa_vtime = fa_time_now(_85);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _506 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _85);\n    float3 _769 = _506.world_pos;\n    float4 _516 = float4(_769, 1.0);\n    fa_world_pos = _769;\n    fa_world_normal = _506.world_normal;\n    fa_world_tangent = _506.world_tangent;\n    fa_vertex_color = _506.color;\n    float4 clip = fa_view_proj_eye(_85, gl_InstanceIndex) * _516;\n    float3 seen = _769;\n    if (_85.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _506;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _550 = fa_outline_hull(param_6, param_7, param_8, _85, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _550;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _555 = fa_retro_snap(param_9, _85);\n    clip = _555;\n    float2 param_10 = _506.uv;\n    float4 param_11 = _555;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _85);\n    fa_pre_depth = -(_85.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_85.fa_light_vp[0].x, _85.fa_light_vp[1].x, _85.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_85.fa_light_vp[0].y, _85.fa_light_vp[1].y, _85.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_85.fa_light_vp[0].z, _85.fa_light_vp[1].z, _85.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_491)\n    {\n        float4 _619 = float4(position, 1.0);\n        fa_vel_cur = float3((_487.fa_vel_vp * _516).xyw);\n        fa_vel_prev = float3((_487.fa_vel_prev_vp * float4((_769 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _619).xyz) - (model * _619).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _85 [[buffer(0)]], constant fa_vel_params& _487 [[buffer(2)]], constant fa_material_vs& _324 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _85, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp, _487, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _649, thread float4& gl_FragCoord)\n{\n    float2 _655;\n    if (_649.fa_retro_b.z > 0.5)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _195;\n    if (info.x < 0.0)\n    {\n        _195 = (-1.0) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level0 >> 1);\n    float4 _214 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _219;\n    if ((level0 & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    float2 _238 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _241 = fract(uv);\n    float2 _256 = fast::min(floor((_241 * _238) * float2(0.0078125)), ceil(_238 * float2(0.0078125)) - float2(1.0));\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    float4 _281 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = fast::max(_289 - 1.0, 0.0);\n    float _324 = floor(_319 * 0.000244140625);\n    float _329 = _319 - (_324 * 4096.0);\n    float _334 = floor(_329 * 0.015625);\n    float2 _350 = fast::max(floor(info.yz * exp2(-_324)), float2(1.0));\n    return float4((((float2(_329 - (_334 * 64.0), _334) * 136.0) + float2(4.0)) + fast::clamp((_241 * _350) - (fast::min(floor(_256 * exp2(float(level0) - _324)), ceil(_350 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _350 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _407 = dx * info.yz;\n    float2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _453 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_416, _420), fast::max(_416, _420) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_456 + 1.0, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _483 = dx * tap.zw;\n    float2 _488 = dy * tap.zw;\n    float _496 = fast::max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0)\n    {\n        _500 = 4.0 / _496;\n    }\n    else\n    {\n        _500 = 1.0;\n    }\n    return float4(_483 * _500, _488 * _500);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _542 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _548 = fast::min(_542, float2(128.0) - _542);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_548.x, _548.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _103;\n    if (bool(i.front_facing))\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = fast::normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = fast::normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (bool(i.front_facing))\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _649, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _682 = dfdx(i.uv);\n    float2 _686 = dfdy(i.uv);\n    float4 base_t;\n    if (_649.fa_vt[0].z > 0.5)\n    {\n        float4 param = _649.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _682;\n        float2 param_3 = _686;\n        float param_4 = _649.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _682;\n        float2 param_9 = _686;\n        float4 param_10 = param_5;\n        float param_11 = _649.fa_vt[0].w;\n        float4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _682;\n        float2 param_13 = _686;\n        float4 param_14 = param_6;\n        float param_15 = _649.fa_vt[0].w;\n        float4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_728.xy, _728.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_739.xy, _739.zw)), float4(param_7));\n        if (_649.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _649.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_19 = _649.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _798 = fa_tex_fix(param_21, param_22);\n    float4 _1905 = base_t;\n    _1905.x = _798.x;\n    _1905.y = _798.y;\n    _1905.z = _798.z;\n    base_t = _1905;\n    float4 _813 = (_1905 * _649.fa_base_color) * i.vertex_color;\n    float3 _1837 = i.world_normal;\n    float2 _1860 = float2(0.0);\n    if (_649.fa_maps.z > 0.5)\n    {\n        float2 _835 = dfdx(i.uv);\n        float2 _839 = dfdy(i.uv);\n        float4 normal_t;\n        if (_649.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _649.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _835;\n            float2 param_26 = _839;\n            float param_27 = _649.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _835;\n            float2 param_32 = _839;\n            float4 param_33 = param_28;\n            float param_34 = _649.fa_vt[1].w;\n            float4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _835;\n            float2 param_36 = _839;\n            float4 param_37 = param_29;\n            float param_38 = _649.fa_vt[1].w;\n            float4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_878.xy, _878.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_889.xy, _889.zw)), float4(param_30));\n            if (_649.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _649.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n        }\n        float param_42 = _649.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _948 = fa_tex_fix(param_44, param_45);\n        float3 m = (_948 * 2.0) - float3(1.0);\n        bool _955 = _649.fa_layers_f.w > 0.5;\n        bool _962;\n        if (_955)\n        {\n            _962 = _649.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1860 = m.xy;\n        }\n        else\n        {\n            float3 _971 = m;\n            float2 _973 = _971.xy * _649.fa_maps.x;\n            float3 _1914 = _971;\n            _1914.x = _973.x;\n            _1914.y = _973.y;\n            m = _1914;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1914;\n            _1837 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _987 = dfdx(i.uv);\n    float2 _991 = dfdy(i.uv);\n    float4 mrt;\n    if (_649.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _649.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _987;\n        float2 param_51 = _991;\n        float param_52 = _649.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _987;\n        float2 param_57 = _991;\n        float4 param_58 = param_53;\n        float param_59 = _649.fa_vt[2].w;\n        float4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _987;\n        float2 param_61 = _991;\n        float4 param_62 = param_54;\n        float param_63 = _649.fa_vt[2].w;\n        float4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1030.xy, _1030.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1041.xy, _1041.zw)), float4(param_55));\n        if (_649.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _649.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_67 = _649.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1099 = fa_tex_fix(param_69, param_70);\n    float4 _1918 = mrt;\n    _1918.x = _1099.x;\n    _1918.y = _1099.y;\n    _1918.z = _1099.z;\n    mrt = _1918;\n    float2 _1125 = dfdx(i.uv);\n    float2 _1129 = dfdy(i.uv);\n    float4 occ_t;\n    if (_649.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _649.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1125;\n        float2 param_74 = _1129;\n        float param_75 = _649.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1125;\n        float2 param_80 = _1129;\n        float4 param_81 = param_76;\n        float param_82 = _649.fa_vt[3].w;\n        float4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1125;\n        float2 param_84 = _1129;\n        float4 param_85 = param_77;\n        float param_86 = _649.fa_vt[3].w;\n        float4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1168.xy, _1168.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1179.xy, _1179.zw)), float4(param_78));\n        if (_649.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _649.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_90 = _649.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1239 = fa_tex_fix(param_92, param_93);\n    float2 _1251 = dfdx(i.uv);\n    float2 _1255 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_649.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _649.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1251;\n        float2 param_97 = _1255;\n        float param_98 = _649.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1251;\n        float2 param_103 = _1255;\n        float4 param_104 = param_99;\n        float param_105 = _649.fa_vt[4].w;\n        float4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1251;\n        float2 param_107 = _1255;\n        float4 param_108 = param_100;\n        float param_109 = _649.fa_vt[4].w;\n        float4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1294.xy, _1294.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1305.xy, _1305.zw)), float4(param_101));\n        if (_649.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _649.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_649.fa_env_horizon.w));\n    }\n    float param_113 = _649.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1842 = _649.fa_layers_a.x;\n    float _1843 = _649.fa_layers_a.y;\n    float _1846 = _649.fa_layers_a.z;\n    float _1845 = _649.fa_layers_b.w;\n    float _1848 = _649.fa_layers_c.x;\n    if (_649.fa_layers_c.z > 0.5)\n    {\n        if (mod(_649.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1842 *= _1239.y;\n            _1843 *= _1239.z;\n            _1845 *= occ_t.w;\n        }\n        if (_649.fa_layers_c.z > 1.5)\n        {\n            _1846 *= mrt.x;\n            _1848 *= mrt.w;\n        }\n    }\n    return Surface{ _813.xyz, _813.w, _1837, fast::clamp(_649.fa_pbr.x * _1099.z, 0.0, 1.0), fast::clamp(_649.fa_pbr.y * _1099.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_649.fa_maps.y * (_1239.x - 1.0)), _649.fa_emissive.xyz + (_649.fa_model_emissive.xyz * _1369), _1842, _1843, _649.fa_layers_b.xyz, _1845, _1846, _649.fa_layers_a.w, _1848, _649.fa_layers_c.y, _649.fa_layers_d.xyz, _649.fa_tr_a.x, _649.fa_tr_a.y, _649.fa_tr_b.xyz, _649.fa_tr_a.z, _649.fa_layers_e.x, _649.fa_layers_e.y, _649.fa_layers_e.z, _649.fa_layers_f.xyz, _649.fa_layers_e.w, _1860 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _649 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1708 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1708 = -_1708;\n    }\n    float2 param = in.fa_uv;\n    float2 _1537 = fa_retro_uv(param, _649, gl_FragCoord);\n    bool _1545 = _649.fa_stereo_px.x > 0.0;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= _649.fa_stereo_px.x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    float4 _1554;\n    if (_1553)\n    {\n        _1554 = _649.fa_camera_pos_r;\n    }\n    else\n    {\n        _1554 = _649.fa_camera_pos;\n    }\n    float3 _1567 = fast::normalize(_1554.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1708, in.fa_world_tangent, _1537, in.fa_vertex_color, _1567, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1708, in.fa_world_tangent, _1537, in.fa_vertex_color, _1567, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _649, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1582 = fast::normalize(param_3.normal);\n    float3 _1597 = fast::normalize(float3(dot(in.fa_pre_r0, _1582), dot(in.fa_pre_r1, _1582), dot(in.fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    float2 e = _1597.xy / float2((abs(_1597.x) + abs(_1597.y)) + abs(_1609));\n    if (_1609 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1652 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_82",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_295",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_460",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
              "msl_texture_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _228 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_228 >> 16) & 255), float((_228 >> 8) & 255), float(_228 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _499)\n{\n    int _502 = int(_499.fa_skin_info.y);\n    return (_502 == (-2)) ? fa_anim_header : _502;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex)\n{\n    int _512 = fa_morph_header(fa_anim_header, _499);\n    if (_512 < 0)\n    {\n        return;\n    }\n    int param = _512;\n    float4 _521 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _527 = min(int(_521.x), 64);\n    int _531 = int(_521.y);\n    int _536 = max(int(_521.z), 1);\n    int _540 = int(_521.w);\n    int _543 = _540 & 1;\n    int _544 = 1 + _543;\n    int _548 = _544 + ((_540 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _531)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _587;\n    for (int i = 0; i < _527; i++)\n    {\n        int param_1 = (_512 + 1) + (i >> 1);\n        float4 _582 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _587 = _582.xy;\n        }\n        else\n        {\n            _587 = _582.zw;\n        }\n        int _605 = ((int(_587.x) * _531) + int(gl_VertexIndex)) * _548;\n        int param_2 = _605;\n        int param_3 = _536;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _587.y);\n        if (shading)\n        {\n            if (_543 != 0)\n            {\n                int param_4 = _605 + 1;\n                int param_5 = _536;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _587.y);\n            }\n            if ((_540 & 2) != 0)\n            {\n                int param_6 = _605 + _544;\n                int param_7 = _536;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _587.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _664 = tangent;\n    float3 _666 = _664.xyz + dt;\n    tangent.x = _666.x;\n    tangent.y = _666.y;\n    tangent.z = _666.z;\n    bool _680;\n    if (shading)\n    {\n        _680 = int(_499.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _680 = shading;\n    }\n    if (_680)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_540 & 2) != 0)\n        {\n            float4 _696 = tangent;\n            float4 _698 = tangent;\n            float4 _703 = tangent;\n            float3 _705 = _703.xyz * rsqrt(fast::max(dot(_696.xyz, _698.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _705.x;\n            tangent.y = _705.y;\n            tangent.z = _705.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _122)\n{\n    return _122.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _122)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _122.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _122, thread uint& gl_InstanceIndex)\n{\n    bool _130 = _122.fa_stereo.x > 0.5;\n    bool _140;\n    if (_130)\n    {\n        _140 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _122.fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _122.fa_view_proj;\n    }\n    return _142;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _122, thread uint& gl_InstanceIndex, constant fa_material_vs& _359, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _378 = fast::max(_359.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _382 = length(v.world_normal);\n    if ((_378 <= 0.0) || (_382 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _406 = fa_view_proj_eye(_122, gl_InstanceIndex) * float4(v.world_normal / float3(_382), 0.0);\n    float2 _418 = (_406.xy * clip.w) - (clip.xy * _406.w);\n    float _423 = fast::max(_122.fa_retro.y, 0.001000000047497451305389404296875);\n    _418.x = _418.x * _423;\n    float _431 = length(_418);\n    if (_431 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _445 = ((_418 / float2(_431)) * _378) * 2.0;\n        _445.x = _445.x / _423;\n        float _453 = clip.w;\n        float4 _455 = clip;\n        float2 _457 = _455.xy + (_445 * _453);\n        clip.x = _457.x;\n        clip.y = _457.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _122)\n{\n    bool _158 = _122.fa_retro.x > 0.0;\n    bool _165;\n    if (_158)\n    {\n        _165 = p.w > 0.0;\n    }\n    else\n    {\n        _165 = _158;\n    }\n    if (_165)\n    {\n        float2 _178 = float2(_122.fa_retro.x * _122.fa_retro.y, _122.fa_retro.x) * 0.5;\n        float4 _179 = p;\n        float _182 = p.w;\n        float _193 = p.w;\n        float2 _194 = (floor(((_179.xy / float2(_182)) * _178) + float2(0.5)) / _178) * _193;\n        p.x = _194.x;\n        p.y = _194.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _122)\n{\n    float2 _206;\n    if (_122.fa_retro.z > 0.5)\n    {\n        _206 = uv * p.w;\n    }\n    else\n    {\n        _206 = uv;\n    }\n    return _206;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _732 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _737 = min(int(_732.x), 64);\n    int _741 = int(_732.y);\n    int _746 = max(int(_732.z), 1);\n    int _750 = int(_732.w);\n    int _758 = (1 + (_750 & 1)) + ((_750 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _741)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _789;\n    for (int i = 0; i < _737; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _784 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _789 = _784.xy;\n        }\n        else\n        {\n            _789 = _784.zw;\n        }\n        int param_2 = ((int(_789.x) * _741) + int(gl_VertexIndex)) * _758;\n        int param_3 = _746;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _789.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex)\n{\n    int _825 = int(_499.fa_skin_info.z);\n    int hp = _825;\n    if (_825 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _499);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _122, thread uint& gl_InstanceIndex, constant fa_material_vs& _359, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex, constant fa_vel_params& _934, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _938;\n    if (has_prev)\n    {\n        _938 = _934.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _938 = has_prev;\n    }\n    fa_vtime = fa_time_now(_122);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _953 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _122);\n    float3 _1238 = _953.world_pos;\n    float4 _963 = float4(_1238, 1.0);\n    fa_world_pos = _1238;\n    fa_world_normal = _953.world_normal;\n    fa_world_tangent = _953.world_tangent;\n    fa_vertex_color = _953.color;\n    float4 clip = fa_view_proj_eye(_122, gl_InstanceIndex) * _963;\n    float3 seen = _1238;\n    if (_122.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _953;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _997 = fa_outline_hull(param_6, param_7, param_8, _122, gl_InstanceIndex, _359, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _997;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1002 = fa_retro_snap(param_9, _122);\n    clip = _1002;\n    float2 param_10 = _953.uv;\n    float4 param_11 = _1002;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _122);\n    fa_pre_depth = -(_122.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_122.fa_light_vp[0].x, _122.fa_light_vp[1].x, _122.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_122.fa_light_vp[0].y, _122.fa_light_vp[1].y, _122.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_122.fa_light_vp[0].z, _122.fa_light_vp[1].z, _122.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_938)\n    {\n        float4 _1065 = float4(position, 1.0);\n        fa_vel_cur = float3((_934.fa_vel_vp * _963).xyw);\n        fa_vel_prev = float3((_934.fa_vel_prev_vp * float4((_1238 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1065).xyz) - (model * _1065).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _122 [[buffer(0)]], constant fa_vel_params& _934 [[buffer(2)]], constant fa_skin& _499 [[buffer(3)]], constant fa_material_vs& _359 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _122, gl_InstanceIndex, _359, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex, _934, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_119",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_330",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_473",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_909",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _479 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _479) & 65535u);\n    return float((weights[i >> 1] >> _479) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _513)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_513.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _525 = int(_513.fa_skin_layout.x);\n    if (_525 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _542 = as_type<float>(weights[i]);\n            int _555 = base + ((int(joints[i]) + ((_542 < 0.0) ? 256 : 0)) * 3);\n            float _558 = abs(_542);\n            int param = _555;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _558);\n            int param_1 = _555 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _558);\n            int param_2 = _555 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _558);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _525)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _609 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_609 == 0.0)\n            {\n                break;\n            }\n            int _620 = base + (param_6 * 3);\n            total += _609;\n            int param_7 = _620;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _609);\n            int param_8 = _620 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _609);\n            int param_9 = _620 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _609);\n        }\n        if ((_525 < 8) && (total > 0.0))\n        {\n            float4 _658 = float4(total);\n            r0 /= _658;\n            r1 /= _658;\n            r2 /= _658;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _122 = _115.fa_stereo.x > 0.5;\n    bool _132;\n    if (_122)\n    {\n        _132 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _132 = _122;\n    }\n    float4x4 _134;\n    if (_132)\n    {\n        _134 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _134 = _115.fa_view_proj;\n    }\n    return _134;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, constant fa_material_vs& _351, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _370 = fast::max(_351.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _374 = length(v.world_normal);\n    if ((_370 <= 0.0) || (_374 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _398 = fa_view_proj_eye(_115, gl_InstanceIndex) * float4(v.world_normal / float3(_374), 0.0);\n    float2 _410 = (_398.xy * clip.w) - (clip.xy * _398.w);\n    float _415 = fast::max(_115.fa_retro.y, 0.001000000047497451305389404296875);\n    _410.x = _410.x * _415;\n    float _423 = length(_410);\n    if (_423 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _437 = ((_410 / float2(_423)) * _370) * 2.0;\n        _437.x = _437.x / _415;\n        float _445 = clip.w;\n        float4 _447 = clip;\n        float2 _449 = _447.xy + (_437 * _445);\n        clip.x = _449.x;\n        clip.y = _449.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _150 = _115.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _198;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _513, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_513.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _743 = int(_513.fa_skin_layout.x);\n    if (_743 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _760 = as_type<float>(weights[i]);\n            int _772 = base + ((int(joints[i]) + ((_760 < 0.0) ? 256 : 0)) * 3);\n            float _775 = abs(_760);\n            int param = _772;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _775);\n            int param_1 = _772 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _775);\n            int param_2 = _772 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _775);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _743)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _826 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_826 == 0.0)\n            {\n                break;\n            }\n            int _837 = base + (param_6 * 3);\n            total += _826;\n            int param_7 = _837;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _826);\n            int param_8 = _837 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _826);\n            int param_9 = _837 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _826);\n        }\n        if ((_743 < 8) && (total > 0.0))\n        {\n            float4 _875 = float4(total);\n            r0 /= _875;\n            r1 /= _875;\n            r2 /= _875;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _513, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1196 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _513, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1196;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, constant fa_material_vs& _351, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, sampler fa_pal_smp, constant fa_skin& _513, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _993, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _997;\n    if (has_prev)\n    {\n        _997 = _993.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _997 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1012 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1301 = _1012.world_pos;\n    float4 _1022 = float4(_1301, 1.0);\n    fa_world_pos = _1301;\n    fa_world_normal = _1012.world_normal;\n    fa_world_tangent = _1012.world_tangent;\n    fa_vertex_color = _1012.color;\n    float4 clip = fa_view_proj_eye(_115, gl_InstanceIndex) * _1022;\n    float3 seen = _1301;\n    if (_115.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1012;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1056 = fa_outline_hull(param_6, param_7, param_8, _115, gl_InstanceIndex, _351, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1056;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1061 = fa_retro_snap(param_9, _115);\n    clip = _1061;\n    float2 param_10 = _1012.uv;\n    float4 param_11 = _1061;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _115);\n    fa_pre_depth = -(_115.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_997)\n    {\n        float4 _1125 = float4(position, 1.0);\n        fa_vel_cur = float3((_993.fa_vel_vp * _1022).xyw);\n        fa_vel_prev = float3((_993.fa_vel_prev_vp * float4((_1301 + (fa_prev_model(fa_pal_smp, _513, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1125).xyz) - (model * _1125).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _993 [[buffer(2)]], constant fa_skin& _513 [[buffer(3)]], constant fa_material_vs& _351 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1256 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _513);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1256;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _115, gl_InstanceIndex, _351, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_smp, _513, fa_prev_pal_tex, _993, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_112",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_487",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_967",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _251 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_251 >> 16) & 255), float((_251 >> 8) & 255), float(_251 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _544)\n{\n    int _985 = int(_544.fa_skin_info.y);\n    return (_985 == (-2)) ? fa_anim_header : _985;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _544, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _995 = fa_morph_header(fa_anim_header, _544);\n    if (_995 < 0)\n    {\n        return;\n    }\n    int param = _995;\n    float4 _1004 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1010 = min(int(_1004.x), 64);\n    int _1014 = int(_1004.y);\n    int _1019 = max(int(_1004.z), 1);\n    int _1023 = int(_1004.w);\n    int _1026 = _1023 & 1;\n    int _1027 = 1 + _1026;\n    int _1031 = _1027 + ((_1023 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1014)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1070;\n    for (int i = 0; i < _1010; i++)\n    {\n        int param_1 = (_995 + 1) + (i >> 1);\n        float4 _1065 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1070 = _1065.xy;\n        }\n        else\n        {\n            _1070 = _1065.zw;\n        }\n        int _1088 = ((int(_1070.x) * _1014) + int(gl_VertexIndex)) * _1031;\n        int param_2 = _1088;\n        int param_3 = _1019;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1070.y);\n        if (shading)\n        {\n            if (_1026 != 0)\n            {\n                int param_4 = _1088 + 1;\n                int param_5 = _1019;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1070.y);\n            }\n            if ((_1023 & 2) != 0)\n            {\n                int param_6 = _1088 + _1027;\n                int param_7 = _1019;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1070.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1147 = tangent;\n    float3 _1149 = _1147.xyz + dt;\n    tangent.x = _1149.x;\n    tangent.y = _1149.y;\n    tangent.z = _1149.z;\n    bool _1163;\n    if (shading)\n    {\n        _1163 = int(_544.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1163 = shading;\n    }\n    if (_1163)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_1023 & 2) != 0)\n        {\n            float4 _1179 = tangent;\n            float4 _1181 = tangent;\n            float4 _1186 = tangent;\n            float3 _1188 = _1186.xyz * rsqrt(fast::max(dot(_1179.xyz, _1181.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1188.x;\n            tangent.y = _1188.y;\n            tangent.z = _1188.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _544, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _544, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _510 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _510) & 65535u);\n    return float((weights[i >> 1] >> _510) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _544)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_544.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _556 = int(_544.fa_skin_layout.x);\n    if (_556 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _573 = as_type<float>(weights[i]);\n            int _586 = base + ((int(joints[i]) + ((_573 < 0.0) ? 256 : 0)) * 3);\n            float _589 = abs(_573);\n            int param = _586;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _589);\n            int param_1 = _586 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _589);\n            int param_2 = _586 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _589);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _556)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _640 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_640 == 0.0)\n            {\n                break;\n            }\n            int _651 = base + (param_6 * 3);\n            total += _640;\n            int param_7 = _651;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _640);\n            int param_8 = _651 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _640);\n            int param_9 = _651 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _640);\n        }\n        if ((_556 < 8) && (total > 0.0))\n        {\n            float4 _689 = float4(total);\n            r0 /= _689;\n            r1 /= _689;\n            r2 /= _689;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _146)\n{\n    return _146.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _146)\n{\n    float3 _305 = cross(model[1].xyz, model[2].xyz);\n    float _309 = (dot(model[0].xyz, _305) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_305 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _309, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _309), texcoord0 * _146.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _146, thread uint& gl_InstanceIndex)\n{\n    bool _153 = _146.fa_stereo.x > 0.5;\n    bool _163;\n    if (_153)\n    {\n        _163 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _163 = _153;\n    }\n    float4x4 _165;\n    if (_163)\n    {\n        _165 = _146.fa_view_proj_r;\n    }\n    else\n    {\n        _165 = _146.fa_view_proj;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _146, thread uint& gl_InstanceIndex, constant fa_material_vs& _382, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _401 = fast::max(_382.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _405 = length(v.world_normal);\n    if ((_401 <= 0.0) || (_405 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _429 = fa_view_proj_eye(_146, gl_InstanceIndex) * float4(v.world_normal / float3(_405), 0.0);\n    float2 _441 = (_429.xy * clip.w) - (clip.xy * _429.w);\n    float _446 = fast::max(_146.fa_retro.y, 0.001000000047497451305389404296875);\n    _441.x = _441.x * _446;\n    float _454 = length(_441);\n    if (_454 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _468 = ((_441 / float2(_454)) * _401) * 2.0;\n        _468.x = _468.x / _446;\n        float _476 = clip.w;\n        float4 _478 = clip;\n        float2 _480 = _478.xy + (_468 * _476);\n        clip.x = _480.x;\n        clip.y = _480.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _146)\n{\n    bool _181 = _146.fa_retro.x > 0.0;\n    bool _188;\n    if (_181)\n    {\n        _188 = p.w > 0.0;\n    }\n    else\n    {\n        _188 = _181;\n    }\n    if (_188)\n    {\n        float2 _201 = float2(_146.fa_retro.x * _146.fa_retro.y, _146.fa_retro.x) * 0.5;\n        float4 _202 = p;\n        float _205 = p.w;\n        float _216 = p.w;\n        float2 _217 = (floor(((_202.xy / float2(_205)) * _201) + float2(0.5)) / _201) * _216;\n        p.x = _217.x;\n        p.y = _217.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _146)\n{\n    float2 _229;\n    if (_146.fa_retro.z > 0.5)\n    {\n        _229 = uv * p.w;\n    }\n    else\n    {\n        _229 = uv;\n    }\n    return _229;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _544, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_544.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _774 = int(_544.fa_skin_layout.x);\n    if (_774 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _791 = as_type<float>(weights[i]);\n            int _803 = base + ((int(joints[i]) + ((_791 < 0.0) ? 256 : 0)) * 3);\n            float _806 = abs(_791);\n            int param = _803;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _806);\n            int param_1 = _803 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _806);\n            int param_2 = _803 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _806);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _774)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _857 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_857 == 0.0)\n            {\n                break;\n            }\n            int _868 = base + (param_6 * 3);\n            total += _857;\n            int param_7 = _868;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _857);\n            int param_8 = _868 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _857);\n            int param_9 = _868 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _857);\n        }\n        if ((_774 < 8) && (total > 0.0))\n        {\n            float4 _906 = float4(total);\n            r0 /= _906;\n            r1 /= _906;\n            r2 /= _906;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1215 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1220 = min(int(_1215.x), 64);\n    int _1224 = int(_1215.y);\n    int _1229 = max(int(_1215.z), 1);\n    int _1233 = int(_1215.w);\n    int _1241 = (1 + (_1233 & 1)) + ((_1233 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1224)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1272;\n    for (int i = 0; i < _1220; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1267 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1272 = _1267.xy;\n        }\n        else\n        {\n            _1272 = _1267.zw;\n        }\n        int param_2 = ((int(_1272.x) * _1224) + int(gl_VertexIndex)) * _1241;\n        int param_3 = _1229;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1272.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _544, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1308 = int(_544.fa_skin_info.z);\n    int hp = _1308;\n    if (_1308 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _544);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _544, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1614 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _544, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1614) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _544, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _146, thread uint& gl_InstanceIndex, constant fa_material_vs& _382, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _544, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1412, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1416;\n    if (has_prev)\n    {\n        _1416 = _1412.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1416 = has_prev;\n    }\n    fa_vtime = fa_time_now(_146);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1431 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _146);\n    float3 _1737 = _1431.world_pos;\n    float4 _1441 = float4(_1737, 1.0);\n    fa_world_pos = _1737;\n    fa_world_normal = _1431.world_normal;\n    fa_world_tangent = _1431.world_tangent;\n    fa_vertex_color = _1431.color;\n    float4 clip = fa_view_proj_eye(_146, gl_InstanceIndex) * _1441;\n    float3 seen = _1737;\n    if (_146.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1431;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1475 = fa_outline_hull(param_6, param_7, param_8, _146, gl_InstanceIndex, _382, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1475;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1480 = fa_retro_snap(param_9, _146);\n    clip = _1480;\n    float2 param_10 = _1431.uv;\n    float4 param_11 = _1480;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _146);\n    fa_pre_depth = -(_146.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_146.fa_light_vp[0].x, _146.fa_light_vp[1].x, _146.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_146.fa_light_vp[0].y, _146.fa_light_vp[1].y, _146.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_146.fa_light_vp[0].z, _146.fa_light_vp[1].z, _146.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1416)\n    {\n        float4 _1543 = float4(position, 1.0);\n        fa_vel_cur = float3((_1412.fa_vel_vp * _1441).xyw);\n        fa_vel_prev = float3((_1412.fa_vel_prev_vp * float4((_1737 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _544, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1543).xyz) - (model * _1543).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _146 [[buffer(0)]], constant fa_vel_params& _1412 [[buffer(2)]], constant fa_skin& _544 [[buffer(3)]], constant fa_material_vs& _382 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _544, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1696 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _544);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1696;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _146, gl_InstanceIndex, _382, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, _544, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1412, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_143",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_353",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_518",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1387",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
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
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
