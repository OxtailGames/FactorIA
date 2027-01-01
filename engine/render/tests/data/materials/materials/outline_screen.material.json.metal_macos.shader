{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _7484 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float2 _11139;\n    if (_1277.fa_retro_b.z > 0.5)\n    {\n        _11139 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11139 = uv;\n    }\n    return _11139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    bool _2351 = _1277.fa_cl_info.x < 0.0;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = _1277.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = _1277.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = _1277.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = _1277.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return float4(0.0);\n    }\n    float4 _2389 = float4(world_pos, 1.0);\n    float _2395 = dot(_1277.fa_cl_vpw, _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2417 = float2(dot(_1277.fa_cl_vpx, _2389), dot(_1277.fa_cl_vpy, _2389)) / float2(_2395);\n    int _2421 = int(_1277.fa_cl_grid.x);\n    int _2425 = int(_1277.fa_cl_grid.y);\n    int param = (int(_1277.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1277.fa_cl_fwd.xyz, world_pos) + _1277.fa_cl_fwd.w, _1277.fa_cl_grid.w) / _1277.fa_cl_grid.w) * _1277.fa_cl_grid.z)), 0, int(_1277.fa_cl_info.y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5) + 0.5) * _1277.fa_cl_grid.y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5) + 0.5) * _1277.fa_cl_grid.x)), 0, _2421 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2501 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    return int2(int(_2501.x), int(_2501.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9466 = dot(_1277.fa_ct_fwd.xyz, world_pos) + _1277.fa_ct_fwd.w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = _1277.fa_ct_b.y > 0.5;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = _1277.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = fast::min(1.5 * _9469, 0.100000001490116119384765625 * _9466);\n    }\n    fa_cl_ndir = int(_1277.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9494 = fa_cluster_lookup(param, fa_shadow_smp, _1277, fa_light_tex);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10718;\n    if (info.x < 0.0)\n    {\n        _10718 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10718 = info.x;\n    }\n    int _10729 = int(_10718);\n    int param = _10729 + (level0 >> 1);\n    float4 _10736 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10741;\n    if ((level0 & 1) == 0)\n    {\n        _10741 = _10736.xy;\n    }\n    else\n    {\n        _10741 = _10736.zw;\n    }\n    float2 _10759 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10762 = fract(uv);\n    float2 _10776 = fast::min(floor((_10762 * _10759) * float2(0.0078125)), ceil(_10759 * float2(0.0078125)) - float2(1.0));\n    int _10792 = (int(_10741.x) + (int(_10776.y) * int(_10741.y))) + int(_10776.x);\n    int param_1 = (_10729 + 8) + (_10792 >> 2);\n    float4 _10800 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10803 = _10792 & 3;\n    float _10807;\n    if (_10803 == 0)\n    {\n        _10807 = _10800.x;\n    }\n    else\n    {\n        float _10815;\n        if (_10803 == 1)\n        {\n            _10815 = _10800.y;\n        }\n        else\n        {\n            float _10823;\n            if (_10803 == 2)\n            {\n                _10823 = _10800.z;\n            }\n            else\n            {\n                _10823 = _10800.w;\n            }\n            _10815 = _10823;\n        }\n        _10807 = _10815;\n    }\n    float _10837 = fast::max(_10807 - 1.0, 0.0);\n    float _10841 = floor(_10837 * 0.000244140625);\n    float _10846 = _10837 - (_10841 * 4096.0);\n    float _10850 = floor(_10846 * 0.015625);\n    float2 _10866 = fast::max(floor(info.yz * exp2(-_10841)), float2(1.0));\n    return float4((((float2(_10846 - (_10850 * 64.0), _10850) * 136.0) + float2(4.0)) + fast::clamp((_10762 * _10866) - (fast::min(floor(_10776 * exp2(float(level0) - _10841)), ceil(_10866 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10866 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _10919 = dx * info.yz;\n    float2 _10924 = dy * info.yz;\n    float _10928 = dot(_10919, _10919);\n    float _10932 = dot(_10924, _10924);\n    float _10953 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10962 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10928, _10932), fast::max(_10928, _10932) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10953);\n    float _10965 = floor(_10962);\n    weight = _10962 - _10965;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10965);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10965 + 1.0, _10953));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10992 = dx * tap.zw;\n    float2 _10997 = dy * tap.zw;\n    float _11005 = fast::max(length(_10992), length(_10997)) * side;\n    float _11009;\n    if (_11005 > 4.0)\n    {\n        _11009 = 4.0 / _11005;\n    }\n    else\n    {\n        _11009 = 1.0;\n    }\n    return float4(_10992 * _11009, _10997 * _11009);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _11051 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _11057 = fast::min(_11051, float2(128.0) - _11051);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_11057.x, _11057.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _11123 = fa_linear_to_srgb(param);\n        c = _11123;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _11131 = fa_srgb_to_linear(param_1);\n            c = _11131;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _1089;\n    if (bool(i.front_facing))\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    float3 _1112 = fast::normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    float3 _1135 = fast::normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    float3 _1138;\n    if (bool(i.front_facing))\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _11268 = dfdx(i.uv);\n    float2 _11272 = dfdy(i.uv);\n    float4 base_t;\n    if (_1277.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1277.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11268;\n        float2 param_3 = _11272;\n        float param_4 = _1277.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _11268;\n        float2 param_9 = _11272;\n        float4 param_10 = param_5;\n        float param_11 = _1277.fa_vt[0].w;\n        float4 _11312 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11268;\n        float2 param_13 = _11272;\n        float4 param_14 = param_6;\n        float param_15 = _1277.fa_vt[0].w;\n        float4 _11323 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_11312.xy, _11312.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_11323.xy, _11323.zw)), float4(param_7));\n        if (_1277.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1277.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_19 = _1277.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11382 = fa_tex_fix(param_21, param_22);\n    float4 _17527 = base_t;\n    _17527.x = _11382.x;\n    _17527.y = _11382.y;\n    _17527.z = _11382.z;\n    base_t = _17527;\n    float4 _11396 = (_17527 * _1277.fa_base_color) * i.vertex_color;\n    float3 _17158 = i.world_normal;\n    float2 _17181 = float2(0.0);\n    if (_1277.fa_maps.z > 0.5)\n    {\n        float2 _11416 = dfdx(i.uv);\n        float2 _11420 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1277.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1277.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11416;\n            float2 param_26 = _11420;\n            float param_27 = _1277.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _11416;\n            float2 param_32 = _11420;\n            float4 param_33 = param_28;\n            float param_34 = _1277.fa_vt[1].w;\n            float4 _11459 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11416;\n            float2 param_36 = _11420;\n            float4 param_37 = param_29;\n            float param_38 = _1277.fa_vt[1].w;\n            float4 _11470 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11459.xy, _11459.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11470.xy, _11470.zw)), float4(param_30));\n            if (_1277.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1277.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n        }\n        float param_42 = _1277.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11529 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11529 * 2.0) - float3(1.0);\n        bool _11536 = _1277.fa_layers_f.w > 0.5;\n        bool _11543;\n        if (_11536)\n        {\n            _11543 = _1277.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11543 = _11536;\n        }\n        if (_11543)\n        {\n            _17181 = m.xy;\n        }\n        else\n        {\n            float3 _11552 = m;\n            float2 _11554 = _11552.xy * _1277.fa_maps.x;\n            float3 _17536 = _11552;\n            _17536.x = _11554.x;\n            _17536.y = _11554.y;\n            m = _17536;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17536;\n            _17158 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11568 = dfdx(i.uv);\n    float2 _11572 = dfdy(i.uv);\n    float4 mrt;\n    if (_1277.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1277.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11568;\n        float2 param_51 = _11572;\n        float param_52 = _1277.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _11568;\n        float2 param_57 = _11572;\n        float4 param_58 = param_53;\n        float param_59 = _1277.fa_vt[2].w;\n        float4 _11611 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11568;\n        float2 param_61 = _11572;\n        float4 param_62 = param_54;\n        float param_63 = _1277.fa_vt[2].w;\n        float4 _11622 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11611.xy, _11611.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11622.xy, _11622.zw)), float4(param_55));\n        if (_1277.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1277.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_67 = _1277.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11680 = fa_tex_fix(param_69, param_70);\n    float4 _17540 = mrt;\n    _17540.x = _11680.x;\n    _17540.y = _11680.y;\n    _17540.z = _11680.z;\n    mrt = _17540;\n    float2 _11704 = dfdx(i.uv);\n    float2 _11708 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1277.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1277.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11704;\n        float2 param_74 = _11708;\n        float param_75 = _1277.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _11704;\n        float2 param_80 = _11708;\n        float4 param_81 = param_76;\n        float param_82 = _1277.fa_vt[3].w;\n        float4 _11747 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11704;\n        float2 param_84 = _11708;\n        float4 param_85 = param_77;\n        float param_86 = _1277.fa_vt[3].w;\n        float4 _11758 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11747.xy, _11747.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11758.xy, _11758.zw)), float4(param_78));\n        if (_1277.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1277.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_90 = _1277.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11817 = fa_tex_fix(param_92, param_93);\n    float2 _11829 = dfdx(i.uv);\n    float2 _11833 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1277.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1277.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11829;\n        float2 param_97 = _11833;\n        float param_98 = _1277.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _11829;\n        float2 param_103 = _11833;\n        float4 param_104 = param_99;\n        float param_105 = _1277.fa_vt[4].w;\n        float4 _11872 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11829;\n        float2 param_107 = _11833;\n        float4 param_108 = param_100;\n        float param_109 = _1277.fa_vt[4].w;\n        float4 _11883 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11872.xy, _11872.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11883.xy, _11883.zw)), float4(param_101));\n        if (_1277.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1277.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1277.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11953 = fa_tex_fix(param_115, param_116);\n    float _17163 = _1277.fa_layers_a.x;\n    float _17164 = _1277.fa_layers_a.y;\n    float _17167 = _1277.fa_layers_a.z;\n    float _17166 = _1277.fa_layers_b.w;\n    float _17169 = _1277.fa_layers_c.x;\n    if (_1277.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1277.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _17163 *= _11817.y;\n            _17164 *= _11817.z;\n            _17166 *= occ_t.w;\n        }\n        if (_1277.fa_layers_c.z > 1.5)\n        {\n            _17167 *= mrt.x;\n            _17169 *= mrt.w;\n        }\n    }\n    return Surface{ _11396.xyz, _11396.w, _17158, fast::clamp(_1277.fa_pbr.x * _11680.z, 0.0, 1.0), fast::clamp(_1277.fa_pbr.y * _11680.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1277.fa_maps.y * (_11817.x - 1.0)), _1277.fa_emissive.xyz + (_1277.fa_model_emissive.xyz * _11953), _17163, _17164, _1277.fa_layers_b.xyz, _17166, _17167, _1277.fa_layers_a.w, _17169, _1277.fa_layers_c.y, _1277.fa_layers_d.xyz, _1277.fa_tr_a.x, _1277.fa_tr_a.y, _1277.fa_tr_b.xyz, _1277.fa_tr_a.z, _1277.fa_layers_e.x, _1277.fa_layers_e.y, _1277.fa_layers_e.z, _1277.fa_layers_f.xyz, _1277.fa_layers_e.w, _17181 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14846 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _14851;\n    if ((level0 & 1) == 0)\n    {\n        _14851 = _14846.xy;\n    }\n    else\n    {\n        _14851 = _14846.zw;\n    }\n    float2 _14869 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14883 = fast::min(floor((uv * _14869) * float2(0.0078125)), ceil(_14869 * float2(0.0078125)) - float2(1.0));\n    int _14899 = (int(_14851.x) + (int(_14883.y) * int(_14851.y))) + int(_14883.x);\n    int param_1 = (base_levels + 8) + (_14899 >> 2);\n    float4 _14907 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _14910 = _14899 & 3;\n    float _14914;\n    if (_14910 == 0)\n    {\n        _14914 = _14907.x;\n    }\n    else\n    {\n        float _14922;\n        if (_14910 == 1)\n        {\n            _14922 = _14907.y;\n        }\n        else\n        {\n            float _14930;\n            if (_14910 == 2)\n            {\n                _14930 = _14907.z;\n            }\n            else\n            {\n                _14930 = _14907.w;\n            }\n            _14922 = _14930;\n        }\n        _14914 = _14922;\n    }\n    float _14944 = fast::max(_14914 - 1.0, 0.0);\n    float _14948 = floor(_14944 * 0.000244140625);\n    float _14953 = _14944 - (_14948 * 4096.0);\n    float _14957 = floor(_14953 * 0.015625);\n    float2 _14973 = fast::max(floor(g0.yz * exp2(-_14948)), float2(1.0));\n    return float4(((float2(_14953 - (_14957 * 64.0), _14957) * 136.0) + float2(4.0)) + fast::clamp((uv * _14973) - (fast::min(floor(_14883 * exp2(float(level0) - _14948)), ceil(_14973 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14973);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _15020 = int(_1277.fa_retro_b.w + 0.5);\n    int param = _15020 - 1;\n    float4 _15025 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _15020;\n    float4 _15030 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _15020 + 1;\n    float4 _15035 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _15020 + 2;\n    float4 _15040 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _15020 + 3;\n    float4 _15045 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _15020 + 4;\n    float4 _15050 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _15056 = float4(world, 1.0);\n    float _15063 = dot(_15030, _15056);\n    float3 _15070 = dfdx(world);\n    float3 _15073 = dfdy(world);\n    float2 _15078 = _15045.xy;\n    float2 _15081 = (float3(dot(_15025, _15056), _15063, dot(_15035, _15056)).xz * _15078) + float2(0.5);\n    bool _15085 = any(_15081 < float2(0.0));\n    bool _15092;\n    if (!_15085)\n    {\n        _15092 = any(_15081 > float2(1.0));\n    }\n    else\n    {\n        _15092 = _15085;\n    }\n    if (_15092)\n    {\n        return;\n    }\n    float3 _15098 = _15025.xyz;\n    float3 _15102 = _15035.xyz;\n    float2 _15110 = _15040.yz;\n    float2 _15111 = (float2(dot(_15098, _15070), dot(_15102, _15070)) * _15078) * _15110;\n    float2 _15127 = (float2(dot(_15098, _15073), dot(_15102, _15073)) * _15078) * _15110;\n    float _15131 = dot(_15111, _15111);\n    float _15135 = dot(_15127, _15127);\n    float4 param_6 = _15040;\n    int param_7 = int(_15040.x + 0.5);\n    float2 param_8 = _15081;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_15131, _15135), fast::max(_15131, _15135) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15045.z - 1.0));\n    float4 _15168 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _15173 = _15168.xy - float2(0.5);\n    float2 _15176 = floor(_15173);\n    int2 _15177 = int2(_15176);\n    float2 _15188 = _15173 - _15176;\n    float4 _15195 = fa_emissive_tex.read(uint2(_15177), 0);\n    float4 _15203 = fa_emissive_tex.read(uint2((_15177 + int2(1, 0))), 0);\n    float4 _15211 = fa_emissive_tex.read(uint2((_15177 + int2(0, 1))), 0);\n    float4 _15219 = fa_emissive_tex.read(uint2((_15177 + int2(1))), 0);\n    int2 _15226 = _15177 + int2(int(_15040.w + 0.5), 0);\n    float4 _15228 = fa_emissive_tex.read(uint2(_15226), 0);\n    float4 _15238 = fa_emissive_tex.read(uint2((_15226 + int2(1, 0))), 0);\n    float4 _15248 = fa_emissive_tex.read(uint2((_15226 + int2(0, 1))), 0);\n    float4 _15258 = fa_emissive_tex.read(uint2((_15226 + int2(1))), 0);\n    float _15269 = ((_15195.w * 65280.0) + (_15228.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15278 = ((_15203.w * 65280.0) + (_15238.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15287 = ((_15211.w * 65280.0) + (_15248.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15296 = ((_15219.w * 65280.0) + (_15258.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15303 = _15188.x;\n    float _15311 = _15188.y;\n    float _15314 = _15050.y;\n    float _15329 = 1.0 - smoothstep(0.0, _1277.fa_leaf_b.w, (_15063 - (_15050.x + (mix(mix(_15269, _15278, _15303), mix(_15287, _15296, _15303), _15311) * _15314))) * _15050.z);\n    if (_15329 <= 0.0)\n    {\n        return;\n    }\n    float4 _15340 = float4(_15303);\n    float4 _15350 = float4(_15311);\n    float4 _15351 = mix(mix(_15195, _15203, _15340), mix(_15211, _15219, _15340), _15350);\n    float4 _15368 = mix(mix(_15228, _15238, _15340), mix(_15248, _15258, _15340), _15350);\n    float2 _15378 = float2(1.0) / fast::max(_15078 * _15168.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15416 = (_15368.xy * 2.0) - float2(1.0);\n    float3 _15436 = (fast::normalize(float3(-((mix(_15278 - _15269, _15296 - _15287, _15311) * _15314) / _15378.x), 1.0, -((mix(_15287 - _15269, _15296 - _15278, _15303) * _15314) / _15378.y))) * sqrt(fast::max(1.0 - dot(_15416, _15416), 0.0))) + float3(_15416.x, 0.0, _15416.y);\n    float3 _15461;\n    if (_15045.w > 0.5)\n    {\n        float3 param_10 = _15351.xyz;\n        float param_11 = 1.0;\n        float3 _15468 = fa_tex_fix(param_10, param_11);\n        _15461 = _15468;\n    }\n    else\n    {\n        _15461 = _15351.xyz;\n    }\n    float3 _15474 = float3(_15329);\n    s.albedo = mix(s.albedo, _15461, _15474);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_15098 * _15436.x) + (_15030.xyz * _15436.y)) + (_15102 * _15436.z)), _15474));\n    s.roughness = mix(s.roughness, _15368.z, _15329);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2581 = rect.zw - rect.xy;\n    float2 _2585 = _2581 * atlas;\n    float2 _2589 = ddx * _2585;\n    float2 _2593 = ddy * _2585;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2581)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2626 = _1277.fa_counts.y < 0.5;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = _1277.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    float3 _2639 = dfdx(world_pos);\n    float3 _2642 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2646 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(_1277.fa_counts.y + 0.5);\n    int param_1 = _2660;\n    float4 _2664 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    float4 _2676 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2677 = _2676.x;\n    int _2683 = int(_1277.fa_counts.w + 0.5) - 1;\n    int _2687 = int(_2646.z);\n    float3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        float4 _2722 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2722.w + 0.5) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        float4 _2737 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2717 + 1;\n        float4 _2742 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2717 + 2;\n        float4 _2747 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        float3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        float3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = fast::clamp(dot(geo_normal, fast::normalize(_2764)) * _2722.z, 0.0, 1.0);\n        if (_2805 <= 0.0)\n        {\n            continue;\n        }\n        float _2825 = (fast::clamp((0.5 - abs(_2769)) * 10.0, 0.0, 1.0) * _2805) * _2722.x;\n        float2 _2833 = float2(_2755 + 0.5, 0.5 - _2762);\n        float2 _2843 = float2(dot(_2750, _2639), dot(_2757, _2639));\n        float2 _2853 = float2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        float4 _2858 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2717 + 3;\n        float4 _2863 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2717 + 4;\n        float4 _2868 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            float4 param_11 = _2863;\n            float2 param_12 = _2833;\n            float2 param_13 = _2667;\n            float2 param_14 = _2843;\n            float2 param_15 = _2853;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2677 > 0.5) && (_2677 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2904 = fa_dc_to_linear(param_16);\n                float4 _17277 = tx;\n                _17277.x = _2904.x;\n                _17277.y = _2904.y;\n                _17277.z = _2904.z;\n                tx = _17277;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2825 * tex_a) * _2858.w, 0.0, 1.0)));\n        if (_2868.z > _2868.x)\n        {\n            float4 param_17 = _2868;\n            float2 param_18 = _2833;\n            float2 param_19 = _2667;\n            float2 param_20 = _2843;\n            float2 param_21 = _2853;\n            float4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2677 > 1.5)\n            {\n                float3 param_22 = _2948.xyz;\n                float3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            float3 _2967 = (_2952 * 2.0) - float3(1.0);\n            float2 _2972 = _2967.xy * _2722.y;\n            float3 _2994 = (fast::normalize(_2750) * _2972.x) + (fast::normalize(_2757) * _2972.y);\n            float3 _2997 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2997, fast::normalize((_2997 * fast::max(_2967.z, 0.0500000007450580596923828125)) + (_2994 - (_2997 * dot(_2997, _2994)))), float3(fast::clamp(_2825 * (_2878 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _12282 = ix < org.x;\n    bool _12291;\n    if (!_12282)\n    {\n        _12291 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12291 = _12282;\n    }\n    bool _12299;\n    if (!_12291)\n    {\n        _12299 = iz < org.y;\n    }\n    else\n    {\n        _12299 = _12291;\n    }\n    bool _12308;\n    if (!_12299)\n    {\n        _12308 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12308 = _12299;\n    }\n    if (_12308)\n    {\n        return 0.0;\n    }\n    int _12318 = ((ix & 31) * 32) + (iz & 31);\n    int _12323 = base + (_12318 >> 2);\n    float4 _12334 = fa_light_tex.read(uint2(int2(_12323 & 1023, _12323 >> 10)), 0);\n    int _12337 = _12318 & 3;\n    float _12341;\n    if (_12337 == 0)\n    {\n        _12341 = _12334.x;\n    }\n    else\n    {\n        float _12349;\n        if (_12337 == 1)\n        {\n            _12349 = _12334.y;\n        }\n        else\n        {\n            float _12357;\n            if (_12337 == 2)\n            {\n                _12357 = _12334.z;\n            }\n            else\n            {\n                _12357 = _12334.w;\n            }\n            _12349 = _12357;\n        }\n        _12341 = _12349;\n    }\n    return float(y < (_12341 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1277.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12387 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12392 = _12387.xz - float2(0.5);\n    float2 _12395 = floor(_12392);\n    float2 _12399 = _12392 - _12395;\n    int _12403 = int(_12395.x);\n    int _12407 = int(_12395.y);\n    int _12411 = int(_1277.fa_weather3.x);\n    int2 _12419 = int2(int(_1277.fa_weather3.y), int(_1277.fa_weather3.z));\n    int param = _12403;\n    int param_1 = _12407;\n    float _12427 = _12387.y;\n    float param_2 = _12427;\n    int param_3 = _12411;\n    int2 param_4 = _12419;\n    int _12435 = _12403 + 1;\n    int param_5 = _12435;\n    int param_6 = _12407;\n    float param_7 = _12427;\n    int param_8 = _12411;\n    int2 param_9 = _12419;\n    int _12449 = _12407 + 1;\n    int param_10 = _12403;\n    int param_11 = _12449;\n    float param_12 = _12427;\n    int param_13 = _12411;\n    int2 param_14 = _12419;\n    int param_15 = _12435;\n    int param_16 = _12449;\n    float param_17 = _12427;\n    int param_18 = _12411;\n    int2 param_19 = _12419;\n    float _12479 = _12399.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _12479), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _12479), _12399.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1277)\n{\n    return _1277.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _12069 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _12079 = _12069 + float3(dot(_12069, _12069.yzx + float3(33.3300018310546875)));\n    return fract((_12079.x + _12079.y) * _12079.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _12093 = floor(p);\n    float2 _12096 = fract(p);\n    float2 _12104 = (_12096 * _12096) * (float2(3.0) - (_12096 * 2.0));\n    float2 _12109 = mod(_12093, float2(period));\n    float2 _12116 = mod(_12093 + float2(1.0), float2(period));\n    float2 param = _12109;\n    float2 param_1 = float2(_12116.x, _12109.y);\n    float _12128 = _12104.x;\n    float2 param_2 = float2(_12109.x, _12116.y);\n    float2 param_3 = _12116;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12128), mix(fa_hash21(param_2), fa_hash21(param_3), _12128), _12104.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1277)\n{\n    float _12171 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12171 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _12179 = xz * 3.0;\n    float2 _12185 = mod(floor(_12179), float2(3840.0));\n    float2 param = _12185 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _12203 = fract(_12179) - float2(0.5);\n    float2 param_1 = _12185 + float2(3.0);\n    float2 param_2 = _12185 + float2(29.0);\n    float2 _12221 = _12203 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _12185 + float2(17.0);\n    float _12233 = fract((_1277.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _12236 = length(_12221);\n    float _12241 = _12236 - (_12233 * 0.3499999940395355224609375);\n    return (_12221 / float2(fast::max(_12236, 9.9999997473787516355514526367188e-05))) * ((sin(_12241 * 70.0) * (((1.0 - _12233) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12241)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_12203.x), abs(_12203.y))))) * _12171);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _12495 = fast::clamp(_1277.fa_weather.x, 0.0, 1.0);\n    float wet = _12495;\n    float _12499 = fast::clamp(_1277.fa_weather.y, 0.0, 1.0);\n    float snow = _12499;\n    float _12503 = fast::clamp(_1277.fa_weather.w, 0.0, 1.0);\n    float pud = _12503;\n    if (((_12495 <= 0.0) && (_12499 <= 0.0)) && (_12503 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12521 = 1.0 - fa_shelter(param, fa_shadow_smp, _1277, fa_light_tex, fa_world_pos);\n    float _12523 = wet;\n    float _12524 = _12523 * _12521;\n    wet = _12524;\n    float _12526 = snow;\n    float _12527 = _12526 * _12521;\n    snow = _12527;\n    float _12529 = pud;\n    float _12530 = _12529 * _12521;\n    pud = _12530;\n    if (((_12524 <= 0.0) && (_12527 <= 0.0)) && (_12530 <= 0.0))\n    {\n        return;\n    }\n    float3 _12545 = s.normal;\n    float _12549 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12545).y);\n    float _12552 = s.metallic;\n    float _12554 = 1.0 - fast::clamp(_12552, 0.0, 1.0);\n    float _12558 = 1.0 - _12549;\n    float _12559 = wet * _12558;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12559) * _12554));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12559);\n    float _12582 = (0.300000011920928955078125 * _12559) * _12554;\n    if (_12582 > s.clearcoat)\n    {\n        s.clearcoat = _12582;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12595;\n    if (pud > 0.0)\n    {\n        _12595 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12595 = 0.0;\n    }\n    if (_12595 > 0.0)\n    {\n        float2 _12613 = fa_world_pos.xz + fa_weather_origin(_1277);\n        float2 param_1 = _12613 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12613 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12645 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12595) * _12558;\n        if (_12645 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12645));\n            float _12660 = fast::clamp(_1277.fa_weather2.x, 0.0, 1.0);\n            if (_12660 > 0.0)\n            {\n                float2 param_5 = _12613;\n                float param_6 = _12660;\n                float param_7 = fa_footprint;\n                float2 _12672 = fa_ripples(param_5, param_6, param_7, _1277);\n                n += (float3(_12672.x, 0.0, _12672.y) * _12645);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12645));\n            s.metallic *= (1.0 - _12645);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12645);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12645);\n            s.clearcoat = fast::max(s.clearcoat, _12645);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1277.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12549 * 0.949999988079071044921875));\n    s.metallic *= _12558;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12549);\n    s.clearcoat *= _12558;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _13374 = float(3 << rootLevel);\n    float span = _13374;\n    float3 _13380 = floor(rel / float3(_13374));\n    bool _13383 = any(_13380 < float3(0.0));\n    bool _13391;\n    if (!_13383)\n    {\n        _13391 = any(_13380 >= dims);\n    }\n    else\n    {\n        _13391 = _13383;\n    }\n    if (_13391)\n    {\n        return 0;\n    }\n    int _13411 = int((_13380.x + (dims.x * (_13380.y + (dims.y * _13380.z)))) + 0.5);\n    int param = base + (_13411 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_13411 & 3]);\n    float3 org = _13380 * span;\n    int _13429 = rootLevel + 2;\n    for (int k = 0; (k < _13429) && (code > 0); k++)\n    {\n        float _13442 = span;\n        float _13443 = _13442 * 0.5;\n        span = _13443;\n        float3 _13445 = org;\n        float3 _13450 = step(_13445 + float3(_13443), rel);\n        org = _13445 + (_13450 * _13443);\n        int _13468 = int(((_13450.x + (2.0 * _13450.y)) + (4.0 * _13450.z)) + 0.5);\n        int param_1 = (base + code) + (_13468 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_13468 & 3]);\n    }\n    int _13485;\n    if (code < 0)\n    {\n        _13485 = -code;\n    }\n    else\n    {\n        _13485 = 0;\n    }\n    return _13485;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6590 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    float2 e = float2(_6593, _6595);\n    if (_6590.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6595)) * ((_6593 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6593)) * ((_6595 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13500 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13508 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13516 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _13520 = fast::max(_13500.w, 9.9999997473787516355514526367188e-05);\n    float3 _13528 = (fa_world_pos - _13500.xyz) / float3(_13520);\n    int _13535 = region + int(_13516.x + 0.5);\n    int param_3 = _13535;\n    float3 param_4 = _13528;\n    float3 param_5 = _13508.xyz;\n    int param_6 = int(_13508.w + 0.5);\n    int _13549 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_13549 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13563 = _13528 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13567 = _13535 + _13549;\n    int param_7 = _13567;\n    float4 _13569 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _13573 = _13569.x < 0.0;\n    int _13576;\n    if (_13573)\n    {\n        _13576 = min(int(_13569.y + 0.5), 8);\n    }\n    else\n    {\n        _13576 = 1;\n    }\n    float _13590 = 0.3257350027561187744140625 * n.y;\n    float _13594 = 0.3257350027561187744140625 * n.z;\n    float _13598 = 0.3257350027561187744140625 * n.x;\n    float _13605 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13612 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13621 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13628 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13641 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13651 = 8 + int(_13516.w);\n    int _13663;\n    float _13819;\n    float _13832;\n    float _13846;\n    for (int i = 0; i < _13576; i++)\n    {\n        if (_13573)\n        {\n            int param_8 = (_13567 + 1) + (i / 4);\n            _13663 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _13663 = _13549;\n        }\n        float4 brick = _13569;\n        if (_13573)\n        {\n            int param_9 = _13535 + _13663;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _13696 = int(brick.x + 0.5);\n        int _13699 = _13696 & 15;\n        float _13703 = float(1 << _13699);\n        bool _13706 = !_13573;\n        bool _13712;\n        if (_13706)\n        {\n            _13712 = (_13696 & 16) != 0;\n        }\n        else\n        {\n            _13712 = _13706;\n        }\n        bool _13716 = (_13696 & 32) != 0;\n        float3 spot = _13528;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13573)\n        {\n            float3 _13725 = spot;\n            float3 _13734 = fast::clamp(_13725, brick.yzw, brick.yzw + float3(3.0 * _13703));\n            float _13741 = 1.0 - (length(_13725 - _13734) / _13703);\n            within = _13741;\n            spot = _13734;\n            if (!(_13741 > 0.0))\n            {\n                continue;\n            }\n            float _13751 = 1.0 - within;\n            pull = within / fast::max(_13751 * _13751, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13520 * _13703;\n            info.x = float(_13699);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13778 = (spot - brick.yzw) / float3(_13703);\n        float3 _13781 = floor(_13778);\n        float3 _13782 = fast::clamp(_13781, float3(0.0), float3(2.0));\n        float3 _13787 = fast::clamp(_13778 - _13782, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13651; k++)\n        {\n            float _13805 = float(k & 1);\n            float _13809 = float((k >> 1) & 1);\n            float _13813 = float((k >> 2) & 1);\n            if (_13805 > 0.5)\n            {\n                _13819 = _13787.x;\n            }\n            else\n            {\n                _13819 = 1.0 - _13787.x;\n            }\n            if (_13809 > 0.5)\n            {\n                _13832 = _13787.y;\n            }\n            else\n            {\n                _13832 = 1.0 - _13787.y;\n            }\n            if (_13813 > 0.5)\n            {\n                _13846 = _13787.z;\n            }\n            else\n            {\n                _13846 = 1.0 - _13787.z;\n            }\n            float w = (_13819 * _13832) * _13846;\n            float3 _13860 = _13782 + float3(_13805, _13809, _13813);\n            int _13873 = int(((_13860.x + (4.0 * _13860.y)) + (16.0 * _13860.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13535 + _13663) + 1) + (_13873 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _13893 = int(blocks[_13873 & 3]);\n            if (_13893 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13893 < 0))\n            {\n                continue;\n            }\n            float2 _13920 = float2(float(_13893 % 102) * 10.0, 1024.0 + (float(_13893 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13716)\n            {\n                float2 param_11 = _13920 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13943 = ((_13563 - (brick.yzw + (_13860 * _13703))) * _13520) - moved;\n            float _13946 = length(_13943);\n            if (_13946 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13955 = _13943 / float3(_13946);\n                float _13962 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13955, n)) * 0.5);\n                w *= (_13962 * _13962);\n                if (!_13712)\n                {\n                    float3 param_12 = _13955;\n                    float2 param_13 = (_13920 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13983 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _13990 = fast::min(_13946 / _13516.y, 1.0);\n                    float _13993 = _13983.x;\n                    if (_13990 > _13993)\n                    {\n                        float _14006 = fast::max(_13983.y - (_13993 * _13993), 0.0);\n                        float _14011 = _13990 - _13993;\n                        float _14020 = _14006 / fast::max(_14006 + (_14011 * _14011), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14020 * _14020) * _14020);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13920 + float2(0.5, 10.5);\n            float4 _14040 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13920 + float2(1.5, 10.5);\n            float4 _14045 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13920 + float2(2.5, 10.5);\n            float4 _14050 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13920 + float2(3.5, 10.5);\n            float4 _14055 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13920 + float2(4.5, 10.5);\n            float4 _14060 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13920 + float2(5.5, 10.5);\n            float4 _14065 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13920 + float2(6.5, 10.5);\n            here += ((((((((((_14040.xyz * 0.2820948064327239990234375) + (float3(_14040.w, _14045.xy) * _13590)) + (float3(_14045.zw, _14050.x) * _13594)) + (_14050.yzw * _13598)) + (_14055.xyz * _13605)) + (float3(_14055.w, _14060.xy) * _13612)) + (float3(_14060.zw, _14065.x) * _13621)) + (_14065.yzw * _13628)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13641)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14156 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14156 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14156 / total));\n        weights += _14156;\n        if (_13706 || (_14156 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13781, float3(1.0)), 2.0);\n        }\n        if (_13573 && (_14156 > strongest))\n        {\n            strongest = _14156;\n            spacing = _13520 * _13703;\n            info.x = float(_13699);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13516.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _14230 = !moving;\n    bool _14237;\n    if (_14230)\n    {\n        _14237 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14237 = _14230;\n    }\n    if (_14237)\n    {\n        return;\n    }\n    float4 _14242 = slot;\n    float _14244 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14242;\n    spacing = _14244;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _14253 = left * layer.w;\n    bool _14256 = !(left > 0.001000000047497451305389404296875);\n    bool _14263;\n    if (!_14256)\n    {\n        _14263 = !(_14253 > 0.0);\n    }\n    else\n    {\n        _14263 = _14256;\n    }\n    if (_14263)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14253);\n    left -= _14253;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _14281 = int(_1277.fa_pv.x + 0.5);\n    int _14286 = int(_1277.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14286) && (i < 8); i++)\n    {\n        int param = _14281;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14328 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _14328;\n        if (!(_14328.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14286 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _7410 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7418 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return mix(mix(_7484[_7488], _7484[_7488 + 1], _7434), mix(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _17067 = false;\n    float _17068 = 1.0;\n    float _17069 = 1.0;\n    float _17070 = 1.0;\n    float _17071 = 0.0;\n    float _17072 = 0.0;\n    float _17073 = 0.0;\n    float _17074 = 0.0;\n    float _17076 = 1.0;\n    bool _17077 = false;\n    float3 _17078 = float3(0.0);\n    float _17079 = 1.0;\n    float _17080 = 1.0;\n    float _17081 = 1.0;\n    float _17082 = 0.0;\n    float _17083 = 0.0;\n    float3 _17084 = float3(1.0, 0.0, 0.0);\n    float3 _17085 = float3(0.0, 0.0, 1.0);\n    float _17086 = 1.0;\n    float _17087 = 1.0;\n    bool _17088 = false;\n    float _17089 = 0.0;\n    float3 _17090 = float3(1.0, 0.0, 0.0);\n    float _17091 = 0.0;\n    float _17092 = 0.0;\n    float3 _17093 = float3(1.0);\n    float _17094 = 0.0;\n    float _7567 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7571 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7576 = (_7567 != 1.0) || (_7571 != 1.5);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0) / (_7571 + 1.0);\n        f0 = mix(fast::min(float3(_7592 * _7592) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7567, s.albedo, float3(metallic));\n        _17068 = mix(_7567, 1.0, metallic);\n        _17067 = true;\n    }\n    float _7619 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7619 > 0.0)\n    {\n        float _7627 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17071 = _7619;\n        _17072 = _7627;\n        float _7634 = _7627 * _7627;\n        _17073 = _7634;\n        _17074 = _7634 * _7634;\n        float _7646 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17076 = _7646;\n        _17069 = 1.0 - (_7619 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7646, 0.0, 1.0), 5.0))));\n        _17067 = true;\n    }\n    float3 _7665 = fast::max(s.sheen_color, float3(0.0));\n    float _7674 = fast::max(_7665.x, fast::max(_7665.y, _7665.z));\n    if (_7674 > 0.0)\n    {\n        float _7682 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17077 = true;\n        _17078 = _7665;\n        _17079 = _7682;\n        _17080 = _7682 * _7682;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17082 = _7699;\n        _17081 = 1.0 - fast::min(_7674 * _7699, 1.0);\n        _17067 = true;\n    }\n    _17070 = _17069 * _17081;\n    float _7718 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7718 != 0.0)\n    {\n        float3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7749 = t;\n        float3 _7750 = fast::normalize(_7749);\n        t = _7750;\n        float3 _7775 = fast::normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17084 = _7775;\n        _17085 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = mix(_7785, 1.0, _7718 * _7718);\n        bool _7793 = _7718 > 0.0;\n        _17086 = _7793 ? _7791 : _7785;\n        _17087 = _7793 ? _7785 : _7791;\n        _17083 = _7718;\n        _17067 = true;\n    }\n    float _7810 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7810 > 0.0)\n    {\n        float3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7840 = t_1;\n        float3 _7841 = fast::normalize(_7840);\n        t_1 = _7841;\n        float3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17090 = fast::normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17090 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17088 = true;\n        _17089 = _7810;\n        _17091 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _17092 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17093 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _17094 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7810;\n        _17067 = true;\n    }\n    return FaLayers{ short(_17067), _17068, _17069, _17070, _17071, _17072, _17073, _17074, i.world_normal, _17076, short(_17077), _17078, _17079, _17080, _17081, _17082, _17083, _17084, _17085, _17086, _17087, short(_17088), _17089, _17090, _17091, _17092, _17093, _17094 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1277.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6570 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6570;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1277)\n{\n    return 1.0 + (3.0 * fast::clamp(_1277.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _7222 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _7227 = _1277.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_7222 > 0.0005000000237487256526947021484375)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1277.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1277, fa_env_smp, fa_probe_atlas) * _7222;\n            }\n        }\n        else\n        {\n            amb = _1277.fa_ambient.xyz * _7222;\n        }\n    }\n    bool _7277 = _1277.fa_rpa_tile.w > 0.0;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1277.fa_rpa_tile.xy;\n            float param_4 = _1277.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpa_tile.w);\n        }\n    }\n    bool _7308 = _1277.fa_rpb_tile.w > 0.0;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1277.fa_rpb_tile.xy;\n            float param_7 = _1277.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpb_tile.w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12760 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _12765 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _12770 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _12775 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _12778 = _12775.z < 0.5;\n    bool _12786;\n    if (!_12778)\n    {\n        _12786 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12786 = _12778;\n    }\n    if (_12786)\n    {\n        return float3(0.0);\n    }\n    float _12793 = fast::max(_12760.w, 9.9999997473787516355514526367188e-05);\n    float3 _12796 = _12765.xyz;\n    float3 _12800 = _12760.xyz;\n    float3 _12804 = (fa_world_pos - _12800) / float3(_12793);\n    float3 _12813 = fast::min(_12804 + float3(0.5), (_12796 - float3(0.5)) - _12804);\n    float _12822 = fast::min(_12813.x, fast::min(_12813.y, _12813.z));\n    if (!(_12822 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12837 = _12796 - float3(1.0);\n    float3 _12838 = fast::clamp(_12804, float3(0.0), _12837);\n    float3 _12846 = fast::min(floor(_12838), fast::max(_12796 - float3(2.0), float3(0.0)));\n    float3 _12850 = _12838 - _12846;\n    float3 _12861 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12793));\n    int _12866 = int(_12770.y + 0.5);\n    float _12871 = 0.3257350027561187744140625 * n.y;\n    float _12875 = 0.3257350027561187744140625 * n.z;\n    float _12879 = 0.3257350027561187744140625 * n.x;\n    float _12886 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12893 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12902 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12909 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12922 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12929 = 8 + int(_12775.w);\n    float _12956;\n    float _12969;\n    float _12983;\n    for (int k = 0; k < _12929; k++)\n    {\n        float _12942 = float(k & 1);\n        float _12946 = float((k >> 1) & 1);\n        float _12950 = float((k >> 2) & 1);\n        if (_12942 > 0.5)\n        {\n            _12956 = _12850.x;\n        }\n        else\n        {\n            _12956 = 1.0 - _12850.x;\n        }\n        if (_12946 > 0.5)\n        {\n            _12969 = _12850.y;\n        }\n        else\n        {\n            _12969 = 1.0 - _12850.y;\n        }\n        if (_12950 > 0.5)\n        {\n            _12983 = _12850.z;\n        }\n        else\n        {\n            _12983 = 1.0 - _12850.z;\n        }\n        float _12993 = (_12956 * _12969) * _12983;\n        if (!(_12993 > 0.0))\n        {\n            continue;\n        }\n        float3 _13006 = fast::min(_12846 + float3(_12942, _12946, _12950), _12837);\n        int _13026 = int(((_12770.x + _13006.x) + (_12765.x * (_13006.y + (_12765.y * _13006.z)))) + 0.5);\n        float2 _13040 = float2(float(_13026 % _12866) * 10.0, 1024.0 + (float(_13026 / _12866) * 11.0));\n        float2 param_4 = _13040 + float2(9.5, 10.5);\n        float4 _13048 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _13051 = _13048.y < 0.5;\n        bool _13060;\n        if (!_13051)\n        {\n            _13060 = _13048.x > _12775.y;\n        }\n        else\n        {\n            _13060 = _13051;\n        }\n        if (_13060)\n        {\n            continue;\n        }\n        float3 _13072 = _12861 - (_12800 + (_13006 * _12793));\n        float _13075 = length(_13072);\n        float3 _13081 = _13072 / float3(fast::max(_13075, 9.9999997473787516355514526367188e-05));\n        float _13091 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_13081, n) + 1.0) * 0.5);\n        float w = _12993 * (_13091 * _13091);\n        float3 param_5 = _13081;\n        float2 param_6 = (_13040 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _13110 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _13117 = _13075 / fast::max(_12770.z, 9.9999997473787516355514526367188e-05);\n        float _13120 = _13110.x;\n        if (_13117 > _13120)\n        {\n            float _13133 = fast::max(_13110.y - (_13120 * _13120), 0.0);\n            float _13138 = _13117 - _13120;\n            float _13147 = _13133 / fast::max(_13133 + (_13138 * _13138), 9.9999999600419720025001879548654e-13);\n            w *= ((_13147 * _13147) * _13147);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _13040 + float2(0.5, 10.5);\n        float2 param_8 = _13040 + float2(1.5, 10.5);\n        float2 param_9 = _13040 + float2(2.5, 10.5);\n        float2 param_10 = _13040 + float2(3.5, 10.5);\n        float2 param_11 = _13040 + float2(4.5, 10.5);\n        float2 param_12 = _13040 + float2(5.5, 10.5);\n        float2 param_13 = _13040 + float2(6.5, 10.5);\n        float2 param_14 = _13040 + float2(7.5, 10.5);\n        float2 param_15 = _13040 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12871)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12875)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12879)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12886)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12893)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12902)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12909)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12922)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12822 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13271;\n    if (_1277.fa_gi.z > 0.5)\n    {\n        _13271 = _12775.x;\n    }\n    else\n    {\n        _13271 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12770.w * _13271);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _13291 = _1277.fa_stereo_px.x > 0.0;\n    bool _13299;\n    if (_13291)\n    {\n        _13299 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _13299 = _13291;\n    }\n    float4 _13300;\n    if (_13299)\n    {\n        _13300 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _13300 = _1277.fa_camera_pos;\n    }\n    float3 _13312 = fast::normalize(_13300.xyz - fa_world_pos);\n    int _13317 = int(_1277.fa_gi.x + 0.5);\n    int _13322 = int(_1277.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13322) && (k < 8); k++)\n    {\n        int param = _13317 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13312;\n        float3 _13347 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _13352 = param_3 * left;\n        acc += (_13347 * _13352);\n        left -= _13352;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14665 = 1.0 - fa_pv_cover;\n    float left = _14665;\n    if ((_1277.fa_gi.y > 0.5) && (_14665 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14680 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14680;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1277, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1277.fa_gi_px.x > 0.5)\n    {\n        float4 _14721 = float4(fa_world_pos, 1.0);\n        float2 _14740 = float2(dot(_1277.fa_ct_vpx, _14721), dot(_1277.fa_ct_vpy, _14721)) / float2(fast::max(dot(_1277.fa_ct_vpw, _14721), 9.9999997473787516355514526367188e-05));\n        float _14749;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _14749 = (_14740.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14749 = 0.5 - (_14740.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14740.x * 0.5) + 0.5, _14749) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1277.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1277.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1277.fa_cl_info.x) + int(_1277.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1277, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1277)\n{\n    return li * ((_1277.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _9396;\n    if (fa_lm.z > 0.5)\n    {\n        _9396 = 0.0;\n    }\n    else\n    {\n        _9396 = (1.0 - fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9412 = _1277.fa_gi_px.y > 0.5;\n    if ((_9396 >= 1.0) && (!_9412))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    float4 _9427 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5) & (int(_1277.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0;\n    }\n    bool _9447 = _9396 < 1.0;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277);\n    float3 _9715 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n    int param_2 = li;\n    float3 _9721;\n    if (fa_light_type(param_2, fa_shadow_smp, _1277, fa_light_tex) < 0.5)\n    {\n        _9721 = fast::normalize(_9715);\n    }\n    else\n    {\n        _9721 = fast::normalize(_9715 - world_pos);\n    }\n    float3 _9736;\n    if (dot(gn, _9721) < 0.0)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1390 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1403 = abs(_1390 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1409 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1409 * 4096.0), _1409);\n    float2 param_1 = fract(_1390);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1403.x, _1403.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1544 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1557 = (c - (ru * hx)) - p;\n        float3 _1563 = ru * (2.0 * hx);\n        float _1569 = fast::max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09);\n        float _1573 = dot(_1557, _1563);\n        float t = fast::clamp((-_1573) / _1569, 0.0, 1.0);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06 * _1569))\n            {\n                t = fast::clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0, 1.0);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    float3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    float3 _1656 = q - c;\n    float2 xy = float2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1479 = precise::atan2(_1468, _1464) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1479 - floor(_1479)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1709 = fa_light_base(param, _1277);\n    bool _1713 = _1277.fa_ambient.w > 4.5;\n    int param_1 = _1709;\n    float4 _1717 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1709 + 1;\n    float4 _1722 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1725 = _1722.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1735 = _1713 && (_1725 > 2.5);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5;\n    float3 l;\n    if (_1737)\n    {\n        l = fast::normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            float4 _1751 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5)\n            {\n                int param_4 = _1709 + 4;\n                float4 _1761 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1709 + 5;\n                float4 _1766 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1787 = _1753 < 1.5;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    float2 param_6 = _1751.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1753 > 1.5)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1751.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1834 = _1717.xyz;\n        float3 _1836 = _1834 - world_pos;\n        float3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = fast::max(_1839 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1709 + 4;\n            float4 _1862 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1709 + 5;\n            float4 _1867 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1709 + 6;\n            float4 _1872 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            float3 _1880 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1882 = _1873 > 1.5;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            float3 r = float3(0.0);\n            bool _1896 = _1277.fa_stereo_px.x > 0.0;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            float4 _1908;\n            if (_1907)\n            {\n                _1908 = _1277.fa_camera_pos_r;\n            }\n            else\n            {\n                _1908 = _1277.fa_camera_pos;\n            }\n            float3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-fast::normalize(_1921), fast::normalize(n));\n            }\n            float3 param_19 = _1834;\n            float3 param_20 = _1880;\n            float3 param_21 = _1862.xyz;\n            float3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / float3(fast::max(_1969, 9.9999997473787516355514526367188e-05));\n        float _1983 = reach / fast::max(_1717.w, 0.001000000047497451305389404296875);\n        float _1989 = fast::clamp(1.0 - (_1983 * _1983), 0.0, 1.0);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5;\n        if ((_1725 > 1.5) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            float4 _2010 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            float4 _2025 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5)\n            {\n                cos_inner = mix(_2020, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, fast::normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5))\n        {\n            int param_30 = _1709 + 6;\n            float4 _2050 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_2050.z > 0.5)\n            {\n                float3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                float3 _2072 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2076 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2085 = float3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                float3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2116 = float2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / float2(fast::max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05));\n                int _2120 = _2089 / 3;\n                float2 param_37 = _2050.xy + (float2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _2116.x), 0.5 - (0.5 * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1709 + 7;\n            float4 _2150 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_2150.z > 0.5)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                float2 param_43 = _2150.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                float4 _2197 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1709 + 7;\n                float4 _2202 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _2205 = _2197.z > 0.5;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    float4 _2219 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2223 = fast::normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    float4 _2228 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1709 + 5;\n                    float4 _2233 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_2205)\n                    {\n                        float3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5 / fast::max(dot(_2241, _2223) * (sqrt(fast::max(1.0 - (_2248 * _2248), 0.0)) / fast::max(_2248, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _2197.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2241, _2228.xyz) * _2264), 0.5 - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_2202.z > 0.5)\n                    {\n                        float2 param_55 = _2202.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2223;\n                        float3 param_58 = _2228.xyz;\n                        float3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17055 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17055 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5) && (_1725 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _17055, atten, 1.0, dist, _2333 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _3088)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = _3088.fa_shadow_split.z;\n            }\n            else\n            {\n                _3102 = _3088.fa_shadow_split.w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (int(_3088.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3544 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _3088);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _3088)\n{\n    float _3593 = 0.125 * exp2(float(level0));\n    float _3599 = exp2(float(got - level0));\n    float _3622 = _3593 * _3599;\n    return float4(_3088.fa_vsm_win[got].xy + (floor((page + floor(((_3088.fa_vsm_win[level0].xy - _3088.fa_vsm_win[got].xy) / float2(_3593)) + float2(0.5))) / float2(_3599)) * _3622), _3622, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    float _3641 = 0.125 * exp2(float(level0));\n    float2 _3650 = floor((at - _3088.fa_vsm_win[level0].xy) / float2(_3641));\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3690 = (int2(_3088.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3650)) & int2(63);\n    int param = level0;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _3088);\n    if (_3702 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3714 = (int(_3702 + 0.5) >> 14) & 15;\n    if (_3714 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3714;\n        float2 param_4 = _3650;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _3088).xyz, _3702);\n    }\n    return float4(_3088.fa_vsm_win[level0].xy + (_3650 * _3641), _3641, _3702);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    int _3751 = int(found.w + 0.5);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(_3088.fa_vsm_az.w + 0.5);\n    float _3769 = found.z * 0.0078125;\n    float _3774;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3774 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    float2 _3824 = float2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0;\n    uv = ((_3824 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3787)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_3824 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_3824 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _3858 = fast::max(_3088.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3863;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3863 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3787)) - _3088.fa_vsm_ax.w) * _3088.fa_vsm_ay.w, 0.0, 1.0) - ((_3863 * (1.0 + (0.5 * b.w))) / _3858), _3769, _3858, ((_3769 * fast::min(b.w, 3.0)) * 0.5) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _3088)\n{\n    float _3391 = fast::max(_3088.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3396 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3402 = sqrt(1.0 - (_3396 * _3396));\n    float _3410 = fast::min(_3402 / fast::max(_3396, 0.20000000298023223876953125), 4.0);\n    float _3415;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3415 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3415 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    float4 _3440 = _3088.fa_shadow_mat[ci] * float4(world + (n * (_3415 * _3402)), 1.0);\n    rect = _3088.fa_shadow_rect[ci];\n    uv = _3440.xy;\n    z = float4(0.0);\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3494 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3494 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    z = float4(_3440.z - ((_3494 * (1.0 + (0.5 * _3410))) / _3391), _3088.fa_shadow_info[ci].x, _3391, ((_3088.fa_shadow_info[ci].x * fast::min(_3410, 3.0)) * 0.5) / _3391);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _3139;\n    if (conv.x < 0.5)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float _3037;\n    if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n    {\n        _3037 = _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _3037 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_3037, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _3185 = fa_shadow_noise(_1277, gl_FragCoord) * 6.283185482025146484375;\n    float2 _3191 = float2(cos(_3185), sin(_3185));\n    float2 dir = _3191;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0)\n        {\n            _3200 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = fast::clamp((_3200 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5) * 0.0625) * _3222;\n            float2 param_3 = uv + (dir * (_3088.fa_shadow_bias.zw * _3240));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0)\n        {\n            _3292 = (-k) / fast::max(_3282, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3282, 0.0) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5) / float(_3326)) * radius;\n        float2 param_7 = uv + (dir * (_3088.fa_shadow_bias.zw * _3345));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (_1277.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4846 = int(_3088.fa_shadow_cfg.x + 0.5);\n    if (_4846 < 1)\n    {\n        return 1.0;\n    }\n    bool _4855 = _3088.fa_shadow_lcfg.y > 0.5;\n    float _4865 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param, _3088);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0;\n    }\n    int _4890 = int(_3088.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(_3088.fa_vsm_sel.w + 0.5);\n        float _4922 = log2(fast::max(((_3088.fa_vsm_sel.x * _4865) + _3088.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3088.fa_vsm_sel.z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((_3088.fa_shadow_cfg.y > 0.0) && (_4922 > 0.0)) && (_4927 < _4907))\n        {\n            t = fast::clamp((fract(_4922) - (1.0 - _3088.fa_shadow_cfg.y)) / _3088.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4855)\n    {\n        pa = float4(dot(world, _3088.fa_vsm_ax.xyz), dot(world, _3088.fa_vsm_ay.xyz), dot(n, _3088.fa_vsm_ax.xyz), dot(n, _3088.fa_vsm_ay.xyz));\n        float _5039 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _5045 = sqrt(1.0 - (_5039 * _5039));\n        pb = float4(dot(world, _3088.fa_vsm_az.xyz), dot(n, _3088.fa_vsm_az.xyz), _5045, fast::min(_5045 / fast::max(_5039, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5092 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _3088);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0;\n            has = _5095;\n            none = (_5094 > (-1.5)) && (!_5095);\n            if (_5095)\n            {\n                float4 param_3 = _5092;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _3088);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _3088);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5138 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4890;\n            float param_25 = _3088.fa_shadow_cfg.w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_3088.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27, _3088);\n                }\n                else\n                {\n                    _5237 = _3088.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5256 = _3088.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _3088) - _5237, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4865 - (fa_shadow_split_at(param_29, _3088) - _5256)) / _5256, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5305 = fast::max(_3088.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _3088.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4865 - (_3088.fa_shadow_split.x - _5305)) / _5305, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0;\n        }\n        s = mix(s, _5326, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5516 = _1277.fa_ct_b.y > 0.5;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(_1277.fa_ct_fwd.xyz, fa_world_pos) + _1277.fa_ct_fwd.w;\n        float4 _5544 = float4(fa_world_pos, 1.0);\n        float _5550 = dot(_1277.fa_ct_vpw, _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5569 = float2(dot(_1277.fa_ct_vpx, _5544), dot(_1277.fa_ct_vpy, _5544)) / float2(_5550);\n            float _5574 = (_5569.x * 0.5) + 0.5;\n            float _5578;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _5578 = (_5569.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5578 = 0.5 - (_5569.y * 0.5);\n            }\n            bool _5594 = _5574 >= 0.0;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                int2 _5628 = clamp(int2(float2(_5574, _5578) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1));\n                float4 _5635 = fa_screen_tex.read(uint2(_5628), 0);\n                bool _5638 = _5635.w > 0.5;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (_1277.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5674 = fa_screen_tex.read(uint2((_5628 + int2(int(_1277.fa_ct_a.z), 0))), 0);\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5688 = _1277.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5688)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5724 = clamp(p, int2(0), size - int2(1));\n    float4 _5731 = fa_screen_tex.read(uint2(_5724), 0);\n    bool _5734 = _5731.w > 0.5;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = fast::min(best, mod(floor(_5731.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3921 = int(face.y + 0.5);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    float2 _3947 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3959 = int2(fast::clamp(floor(_3947 * float(_3935)), float2(0.0), float2(float(_3935 - 1))));\n    int2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5) + (_3977 >> 2);\n    float4 _3987 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = int2(fast::clamp(floor(_3947 * _4038), float2(0.0), float2(float(_4035 - 1))));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(_3088.fa_vsm_az.w + 0.5);\n    float _4066 = ((2.0 * face.z) * q.z) / (_4038 * 128.0);\n    float _4071;\n    if (biases.y > 0.0)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5 * _4066;\n    }\n    float3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    float2 _4123 = float2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0;\n    uv = ((_4123 + float2(4.0)) + fast::clamp(((((_4085.xy / float2((2.0 * face.z) * fast::max(_4093, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_4123 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_4123 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _4153;\n    if (biases.x > 0.0)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5 * _4066;\n    }\n    z = float4(_4093 - (_4153 * (1.0 + (0.5 * biases.z))), _4066, (_4066 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool _4187 = _1277.fa_pbr.z < 0.5;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4207 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4217 = int(_4208 + 0.5);\n    int param_1 = _4217;\n    float4 _4221 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4217 + 1;\n    float4 _4226 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0)\n    {\n        float _4246 = 1.0 - smoothstep(0.75 * _4229, _4229, length(world - _3088.fa_shadow_eye.xyz));\n        fade = _4246;\n        if (_4246 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5;\n    int face = 0;\n    bool _4259 = _4254 > 3.5;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4291 = sqrt(1.0 - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        float4 _4315 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4217 + 3) + face;\n        float4 _4322 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4322.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4333 = world - lpos;\n        float3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            float3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            float3 _4363 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4217 + 5;\n            float3 _4369 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4217 + 6;\n            float3 _4375 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            float3 _4395 = float3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0;\n        }\n        float _4447 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4226.xy, fast::min(sqrt(1.0 - (_4447 * _4447)) / fast::max(abs(dot(n, _4333)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4322.xy, _4315.w, 0.0);\n        int _4520 = clamp(int(floor(log2(fast::max(fast::max((_3088.fa_vsm_sel.x * dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz)) + _3088.fa_vsm_sel.y, 0.0) / fast::max(_4315.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4226.z)), int(_4322.z + 0.5), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        float4 _4548 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4534 + 5;\n        float4 _4557 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4569 = _4557.x * fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4586 = fast::clamp(dot(n, _4548.xyz), -1.0, 1.0);\n        float _4605 = fast::min(sqrt(1.0 - (_4586 * _4586)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5 * _4569;\n        }\n        float4 _4630 = float4(world + (n * (_4610 * _4291)), 1.0);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0;\n        }\n        float2 _4651 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4630), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4630)) / float2(_4634);\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5 * _4569;\n        }\n        z = float4(_4634 - (_4691 * (1.0 + (0.5 * _4605))), _4569, (_4569 * fast::min(_4605, 3.0)) * 0.5, 0.0);\n        planes = _4557.yz;\n    }\n    float s = -1.0;\n    int _4731;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _3088);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4826;\n    if (s < 0.0)\n    {\n        _4826 = 1.0;\n    }\n    else\n    {\n        _4826 = mix(1.0, s, fade);\n    }\n    return _4826;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _6107 = _1277.fa_ct_b.w > 0.5;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _3088.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _6131 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5)\n        {\n            traced = true;\n            float _6145 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n            float _6151 = ((0.00200000009499490261077880859375 * _6145) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _6157 = float4(world, 1.0);\n            float _6162 = dot(_1277.fa_ct_vpw, _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _6179 = float2(dot(_1277.fa_ct_vpx, _6157), dot(_1277.fa_ct_vpy, _6157)) / float2(_6162);\n                float _6184 = (_6179.x * 0.5) + 0.5;\n                float _6188;\n                if (_1277.fa_ct_a.y > 0.5)\n                {\n                    _6188 = (_6179.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6188 = 0.5 - (_6179.y * 0.5);\n                }\n                bool _6204 = _6184 >= 0.0;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    int2 _6229 = int2(_1277.fa_ct_a.zw);\n                    int2 _6240 = clamp(int2(float2(_6184, _6188) * _1277.fa_ct_a.zw), int2(0), _6229 - int2(1));\n                    bool _6243 = _6132 < 1.5;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _6258 = fa_screen_tex.read(uint2(_6240), 0);\n                    bool _6261 = _6258.w > 0.5;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6240 + int2(-1);\n                        int2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6296;\n                        int2 param_7 = _6240 + int2(0, -1);\n                        int2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6310;\n                        int2 param_13 = _6240 + int2(1, -1);\n                        int2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6324;\n                        int2 param_19 = _6240 + int2(-1, 0);\n                        int2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6338;\n                        int2 param_25 = _6240 + int2(1, 0);\n                        int2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6352;\n                        int2 param_31 = _6240 + int2(-1, 1);\n                        int2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6366;\n                        int2 param_37 = _6240 + int2(0, 1);\n                        int2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6380;\n                        int2 param_43 = _6240 + int2(1);\n                        int2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6394;\n                    }\n                    if ((_1277.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _6413 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_6229.x, 0))), 0);\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = _1277.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088)\n{\n    bool _8595 = _1277.fa_ct_a.x < 0.5;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8615 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8626 = _1277.fa_stereo_px.x > 0.0;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    float4 _8635;\n    if (_8634)\n    {\n        _8635 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _8635 = _1277.fa_camera_pos;\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0 - smoothstep(0.5 * _1277.fa_ct_b.x, _1277.fa_ct_b.x, _8646);\n    if (_8655 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8661 = len;\n    float _8664 = fast::min(_8661, 0.89999997615814208984375 * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8646);\n    float _8674 = _8669 + (0.5 * _8664);\n    float3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise(_1277, gl_FragCoord);\n    float occ = 0.0;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375;\n        float3 _8705 = _8680 + (l * (_8697 * len));\n        float4 _8711 = float4(_8705, 1.0);\n        float _8716 = dot(_1277.fa_ct_vpw, _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8734 = float2(dot(_1277.fa_ct_vpx, _8711), dot(_1277.fa_ct_vpy, _8711)) / float2(_8716);\n        float _8738 = _8734.x * 0.5;\n        float _8739 = _8738 + 0.5;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _8743 = (_8734.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8734.y * 0.5);\n        }\n        bool _8759 = _8739 < 0.0;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        float4 _8804 = fa_screen_tex.read(uint2(clamp(int2(float2(_8739, _8743) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0);\n        if (_8804.w < 0.5)\n        {\n            continue;\n        }\n        float _8822 = (dot(_1277.fa_ct_fwd.xyz, _8705) + _1277.fa_ct_fwd.w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = fast::max(occ, (1.0 - (_8697 * _8697)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8739, 0.5 - _8738), fast::min(_8743, 1.0 - _8743))));\n        }\n    }\n    return 1.0 - (occ * _8655);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_lm);\n    if (_9520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1277, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _17138 = _9546.color;\n    float _17139 = _9546.attenuation;\n    float _17140 = _9546.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = _3088.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex, fa_world_pos);\n        _17140 = _9593;\n        _17138 = (_17138 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17139 > 0.0;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1277);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n            _17140 = _9635;\n            _17138 = (_17138 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = _1277.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17139 > 0.0;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088);\n        _17140 *= _9685;\n        _17138 *= _9685;\n    }\n    float _9698 = _17139;\n    float _9699 = _9698 * _9520;\n    _17139 = _9699;\n    float3 _9703 = _17138;\n    float3 _9704 = _9703 * _9520;\n    _17138 = _9704;\n    return LightSample{ _9546.direction, _9704, _9699, _17140, _9546._distance, _9546.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9775 = v - (n * dot(v, n));\n    float3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9789 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9789 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24) || (_9828 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9842 = a * rsqrt(_9824);\n    float3 _9847 = b * rsqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875 * _9854) - 0.1924748718738555908203125) * _9854) + 0.4179156124591827392578125) * _9854) - 0.616057217121124267578125) * _9854) + 0.777722418308258056640625) * _9854) - 0.999542415142059326171875) * _9854) + 1.570791721343994140625;\n    if (_9851 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9851 * _9851), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9911 = a.z > 0.0;\n    bool _9915 = b.z > 0.0;\n    if (_9911 && _9915)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            float3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0;\n            if (_9911)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9950;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9999 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10025 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10051 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10077 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9999;\n    float3 param_1 = _10025;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10025;\n    float3 param_7 = _10051;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10051;\n    float3 param_13 = _10077;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10077;\n    float3 param_19 = _9999;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _10245 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_10260));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            float2 _17493 = sum;\n            _17493.y = _17493.y + _10357;\n            sum = _17493;\n        }\n        else\n        {\n            float2 _17496 = sum;\n            _17496.x = _17496.x + _10357;\n            sum = _17496;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _10381 = fa_light_base(param, _1277);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    float4 _10403 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10381 + 5;\n    float4 _10408 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    int param_6 = _10381 + 6;\n    float4 _10413 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n    float _10414 = _10413.w;\n    float3 _10419 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz - world_pos;\n    bool _10421 = _10414 < 1.5;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(fast::normalize(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex).xyz), _10419) >= 0.0;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return float3(0.0);\n    }\n    bool _10437 = (_10414 > 0.5) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625 : 1.0;\n    float3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    float3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    float3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875 * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0 * _10446) * _10454;\n    }\n    if (_10414 > 1.5)\n    {\n        float3 _10486 = cross(_10444, -_10419);\n        float3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        float3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10)\n        {\n            _10493 = perp * rsqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = fast::max(_10460, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10524 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10524;\n    float3 param_10 = n;\n    float3 param_11 = _10419;\n    float3 param_12 = _10524;\n    float3 param_13 = n;\n    float3 param_14 = _10444 * (_10446 * _10441);\n    float3 param_15 = _10524;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10555;\n    float2 param_21 = _10555 + float2(64.0, 0.0);\n    float4 _10565 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10414;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((float3(f90) - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2, fa_shadow_smp, fa_light_tex).xyz) * ((((3.1415927410125732421875 * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _8206 = 1.0 / alpha;\n    return ((2.0 + _8206) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8206)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _8241 = fast::max(dot(L.nc, l), 0.0);\n    float _8247 = fast::max(dot(L.nc, h), 0.0);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8256) * _8256)) * (0.5 / fast::max(mix((2.0 * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8241)) * _8241;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float _10614;\n    if (bool(L.sheen_on))\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0;\n    }\n    float3 result = base * (L.keep * _10614);\n    float3 _10627 = fast::normalize(l + v);\n    int param = li;\n    float3 _10638 = fa_light_rgb(param, fa_shadow_smp, _1277, fa_light_tex) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10647 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10627), 0.0);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10627;\n        float param_8 = fast::max(dot(v, _10627), 0.0);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8125) * _8125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _8309 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8313 = fast::max(_8309 * 0.25, 1.0);\n    float _8335 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8335) * powr(sqrt(fast::max(1.0 - (_8335 * _8335), 0.0)), _8309)) * (_8309 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8339) * powr(sqrt(fast::max(1.0 - (_8339 * _8339), 0.0)), _8313)) * (_8313 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _8399 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8465) * _8465);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8386));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5765 = clamp(p, int2(0), size - int2(1));\n    float4 _5772 = fa_screen_tex.read(uint2(_5765), 0);\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float4 _5795 = float4(world, 1.0);\n    float2 _5814 = float2(dot(_1277.fa_ct_vpx, _5795), dot(_1277.fa_ct_vpy, _5795)) / float2(fast::max(dot(_1277.fa_ct_vpw, _5795), 9.9999997473787516355514526367188e-05));\n    float _5823;\n    if (_1277.fa_ct_a.y > 0.5)\n    {\n        _5823 = (_5814.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5823 = 0.5 - (_5814.y * 0.5);\n    }\n    int2 _5841 = int2(_1277.fa_ct_a.zw);\n    int2 _5852 = clamp(int2(float2((_5814.x * 0.5) + 0.5, _5823) * _1277.fa_ct_a.zw), int2(0), _5841 - int2(1));\n    float _5861 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5852;\n    int2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5861)))\n    {\n        int2 param_3 = _5852 + int2(-1, 0);\n        int2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_6 = _5852 + int2(1, 0);\n        int2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_9 = _5852 + int2(0, -1);\n        int2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_12 = _5852 + int2(0, 1);\n        int2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_15 = _5852 + int2(-1);\n        int2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_18 = _5852 + int2(1, -1);\n        int2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_21 = _5852 + int2(-1, 1);\n        int2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_24 = _5852 + int2(1);\n        int2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5852 + int2(-2, 0);\n        int2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_30 = _5852 + int2(2, 0);\n        int2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_33 = _5852 + int2(0, -2);\n        int2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_36 = _5852 + int2(0, 2);\n        int2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_39 = _5852 + int2(-2);\n        int2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_42 = _5852 + int2(2, -2);\n        int2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_45 = _5852 + int2(-2, 2);\n        int2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_48 = _5852 + int2(2);\n        int2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_51 = _5852 + int2(-3, 0);\n        int2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_54 = _5852 + int2(3, 0);\n        int2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_57 = _5852 + int2(0, -3);\n        int2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_60 = _5852 + int2(0, 3);\n        int2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _6075, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_6075, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _7374 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7377 = _7374.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_7377 * _7377, exp2((-9.27999973297119140625) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6857 = ((-1.0) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07)\n    {\n        _6874 = (1.0 - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6887 = ((-1.0) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07)\n    {\n        _6903 = (1.0 - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6916 = ((-1.0) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0) ? _6928 : 1000000015047466219876688855040.0;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0) ? _6932 : 1000000015047466219876688855040.0;\n    ty = _6935;\n    float _6945 = fast::min(_6931, fast::min(_6935, (_6903 > 0.0) ? _6903 : 1000000015047466219876688855040.0));\n    if (_6945 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    float3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10)\n    {\n        _6966 = fast::normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0;\n    }\n    else\n    {\n        _6642 = res + 2.0;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6642, _6652)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6698;\n    if (res > 64.5)\n    {\n        _6698 = 5.0;\n    }\n    else\n    {\n        _6698 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6713 = fast::clamp(rough, 0.0, 1.0) * (_6698 - 1.0);\n    int _6720 = int(fast::min(floor(_6713), _6698 - 2.0));\n    float _6725 = _6713 - float(_6720);\n    float3 param = d;\n    float2 _6729 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    float2 param_4 = _6729;\n    float3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6725 < 0.00200000009499490261077880859375)\n    {\n        return _6739;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    float2 param_8 = _6729;\n    return mix(_6739, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6725));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6992 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = _1277.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625 * _7008;\n        outc = mix(mix(_1277.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1277.fa_env_horizon.xyz, _1277.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _7008)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _7037, 0.0500000007450580596923828125 + _7037, d.y))), ((_1277.fa_env_sky.xyz + _1277.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_7008 * 0.60000002384185791015625)) * _6992;\n    }\n    float4 _7101;\n    float4 _7122;\n    float4 _7136;\n    float4 _7150;\n    float4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1277.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = _1277.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = _1277.fa_rpa_tile;\n            }\n            else\n            {\n                _7101 = _1277.fa_rpb_tile;\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0;\n            if (t == 1)\n            {\n                _7122 = _1277.fa_rpa_pos;\n            }\n            else\n            {\n                _7122 = _1277.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7136 = _1277.fa_rpa_bx;\n            }\n            else\n            {\n                _7136 = _1277.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7150 = _1277.fa_rpa_by;\n            }\n            else\n            {\n                _7150 = _1277.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7164 = _1277.fa_rpa_bz;\n            }\n            else\n            {\n                _7164 = _1277.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7122;\n                float4 param_2 = _7136;\n                float4 param_3 = _7150;\n                float4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7929), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7957;\n            if (L.aniso >= 0.0)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7957, v), _7957), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7988 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7988.x) + (float3(L.f90) * _7988.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8058 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _8058.x) + _8058.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1277, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14562 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14562 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14562);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    return fast::max(floor(_1277.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _1277).y;\n    }\n    return float2(_1277.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    int param = k;\n    float2 _8925 = fa_xm_size(param, _1277);\n    int param_1 = k;\n    float2 _8929 = fa_xm_origin(param_1, _1277);\n    float2 _8935 = (uv * _8925) - float2(0.5);\n    float2 _8938 = fract(_8935);\n    float2 _8941 = floor(_8935);\n    float2 param_2 = _8925;\n    float2 param_3 = _8929;\n    float2 param_4 = _8941;\n    float2 param_5 = _8925;\n    float2 param_6 = _8929;\n    float2 param_7 = _8941 + float2(1.0, 0.0);\n    float2 param_8 = _8925;\n    float2 param_9 = _8929;\n    float2 param_10 = _8941 + float2(0.0, 1.0);\n    float2 param_11 = _8925;\n    float2 param_12 = _8929;\n    float2 param_13 = _8941 + float2(1.0);\n    float3 _8983 = float3(_8938.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp), _8983), mix(fa_xm_texel(param_8, param_9, param_10, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_11, param_12, param_13, fa_screen_tex, fa_shadow_smp), _8983), float3(_8938.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float _9002 = fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    float _9006 = fast::clamp(lod, 0.0, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, fa_screen_tex, fa_shadow_smp, _1277);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, fa_screen_tex, fa_shadow_smp, _1277), float3(_9021));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float3& fa_world_pos)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _9056 = fa_env_brdf(param, param_1);\n    float3 _9080 = ((float3(1.0) - fast::clamp((f0 * _9056.x) + (float3(f90) * _9056.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _9080;\n    float _9086 = fast::max(s.thickness, 0.0);\n    bool _9091 = _9086 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9091)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _9086);\n    }\n    bool _9116 = _1277.fa_tr_a.w > 1.5;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = _1277.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = _1277.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _9144 = float4(fa_world_pos, 1.0);\n    float _9149 = dot(_1277.fa_ct_vpw, _9144);\n    float2 uv0 = float2(0.5);\n    if (_9149 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _9167 = float2(dot(_1277.fa_ct_vpx, _9144), dot(_1277.fa_ct_vpy, _9144)) / float2(_9149);\n        float _9175;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _9175 = (_9167.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9175 = 0.5 - (_9167.y * 0.5);\n        }\n        uv0 = float2((_9167.x * 0.5) + 0.5, _9175);\n    }\n    if (_1277.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _9196 = fa_xm_size(param_2, _1277);\n        float2 _9204 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _9196);\n        if (fa_screen_tex.read(uint2(int2(_9204)), 0).w > 0.5)\n        {\n            int _9224 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    float4 _9275 = fa_screen_tex.read(uint2(int2(fast::clamp(_9204 + float2(float(dx), float(dy)), float2(0.0), _9196 - float2(1.0)))), 0);\n                    if (_9275.w > 0.5)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9080 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_9091)\n    {\n        float4 _9323 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _9086), 1.0);\n        float _9328 = dot(_1277.fa_ct_vpw, _9323);\n        uv = float2(0.5);\n        if (_9328 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _9345 = float2(dot(_1277.fa_ct_vpx, _9323), dot(_1277.fa_ct_vpy, _9323)) / float2(_9328);\n            float _9353;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _9353 = (_9345.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9353 = 0.5 - (_9345.y * 0.5);\n            }\n            uv = float2((_9345.x * 0.5) + 0.5, _9353);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, fa_screen_tex, fa_shadow_smp, _1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    if (_3088.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_3088.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5397 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5370 == 4));\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = mix(_5373, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5429 = int(_3088.fa_shadow_cfg.x + 0.5);\n    float _5439 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param, _3088);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1277)\n{\n    if (_1277.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14614 = int(fa_pv_info.x + 0.5);\n    float3 _14618;\n    if (_14614 == 0)\n    {\n        _14618 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14625;\n        if (_14614 == 1)\n        {\n            _14625 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14625 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14614 == 2));\n        }\n        _14618 = _14625;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14618 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _800 = int(g0.w);\n    float2 _814 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _817 = int2(_814);\n    int2 _828 = min((_817 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _833 = _814 - float2(_817);\n    int2 _859 = int2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    float4 _890 = float4(_833.x);\n    return mix(mix(fa_screen_tex.read(uint2((_859 + _817)), 0), fa_screen_tex.read(uint2((_859 + int2(_828.x, _817.y))), 0), _890), mix(fa_screen_tex.read(uint2((_859 + int2(_817.x, _828.y))), 0), fa_screen_tex.read(uint2((_859 + _828)), 0), _890), float4(_833.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _936 = fast::clamp(r, 0.0, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0 + (((g0.z - 1.0) * log(_936 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _966 = g0.z - 1.0;\n    int _968 = int(fast::clamp(floor(_941), 0.0, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = fast::clamp((_936 - _972) / fast::max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_968 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _968 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _968;\n    float2 param_7 = s;\n    float4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _1039 = _1036.w;\n    float _1043 = fast::max(_1039 - lo.w, 0.0);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0 - exp(_1051 * _1010)) / (1.0 - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return float4(mix(lo.xyz, _1036.xyz, float3(_1047)), exp(-mix(lo.w, _1039, _1010)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _11155 = int2(frag) & int2(3);\n    int _11158 = _11155.x;\n    int _11161 = _11155.y;\n    int _11162 = _11161 & 1;\n    int _11175 = _11161 >> 1;\n    return (float((4 * ((2 * ((_11158 & 1) ^ _11162)) + _11162)) + ((2 * ((_11158 >> 1) ^ _11175)) + _11175)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _11198 = _1277.fa_retro.z > 0.5;\n    if (_11198)\n    {\n        float3 param = c;\n        float3 _11203 = fa_linear_to_srgb(param);\n        c = _11203;\n    }\n    float _11208 = exp2(_1277.fa_retro.x) - 1.0;\n    float _11213;\n    if (_1277.fa_retro.y > 0.5)\n    {\n        float _11223;\n        if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n        {\n            _11223 = _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _11223 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11223, 0.0);\n        _11213 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11213 = 0.5;\n    }\n    c = floor((c * _11208) + float3(_11213)) / float3(_11208);\n    if (_11198)\n    {\n        float3 param_2 = c;\n        float3 _11253 = fa_srgb_to_linear(param_2);\n        c = _11253;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1277 [[buffer(1)]], constant fa_shadows& _3088 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16606 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16606 = -_16606;\n    }\n    float2 param = in.fa_uv;\n    float2 _15521 = fa_retro_uv(param, _1277, gl_FragCoord);\n    float4 _16609 = in.fa_vertex_color;\n    bool _15529 = in.fa_vertex_color.w < (-0.5);\n    if (_15529)\n    {\n        _16609 = float4(1.0);\n    }\n    bool _15536 = _1277.fa_stereo_px.x > 0.0;\n    bool _15544;\n    if (_15536)\n    {\n        _15544 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _15544 = _15536;\n    }\n    float4 _15545;\n    if (_15544)\n    {\n        _15545 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _15545 = _1277.fa_camera_pos;\n    }\n    float3 _15557 = fast::normalize(_15545.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16606, in.fa_world_tangent, _15521, _16609, _15557, short(gl_FrontFacing) };\n    Surface _15565 = fa_standard_surface(param_2, fa_shadow_smp, _1277, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16637 = _15565.albedo;\n    float _16638 = _15565.alpha;\n    float3 _16639 = _15565.normal;\n    float _16640 = _15565.metallic;\n    float _16641 = _15565.roughness;\n    float _16642 = _15565.occlusion;\n    float3 _16643 = _15565.emission;\n    float _16644 = _15565.clearcoat;\n    float _16645 = _15565.clearcoat_roughness;\n    float3 _16646 = _15565.sheen_color;\n    float _16647 = _15565.sheen_roughness;\n    float _16648 = _15565.anisotropy;\n    float _16649 = _15565.anisotropy_rotation;\n    float _16650 = _15565.specular;\n    float _16651 = _15565.ior;\n    float3 _16652 = _15565.specular_color;\n    float _16653 = _15565.transmission;\n    float _16654 = _15565.thickness;\n    float3 _16655 = _15565.attenuation_color;\n    float _16656 = _15565.attenuation_distance;\n    float _16657 = _15565.hair;\n    float _16658 = _15565.hair_shift;\n    float _16659 = _15565.hair_secondary_shift;\n    float3 _16660 = _15565.hair_secondary_color;\n    float _16661 = _15565.hair_wrap;\n    float2 _16662 = _15565.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16606, in.fa_world_tangent, _15521, _16609, _15557, short(gl_FrontFacing) };\n    Surface param_4 = _15565;\n    surface(param_3, param_4);\n    _16637 = param_4.albedo;\n    _16638 = param_4.alpha;\n    _16639 = param_4.normal;\n    _16640 = param_4.metallic;\n    _16641 = param_4.roughness;\n    _16642 = param_4.occlusion;\n    _16643 = param_4.emission;\n    _16644 = param_4.clearcoat;\n    _16645 = param_4.clearcoat_roughness;\n    _16646 = param_4.sheen_color;\n    _16647 = param_4.sheen_roughness;\n    _16648 = param_4.anisotropy;\n    _16649 = param_4.anisotropy_rotation;\n    _16650 = param_4.specular;\n    _16651 = param_4.ior;\n    _16652 = param_4.specular_color;\n    _16653 = param_4.transmission;\n    _16654 = param_4.thickness;\n    _16655 = param_4.attenuation_color;\n    _16656 = param_4.attenuation_distance;\n    _16657 = param_4.hair;\n    _16658 = param_4.hair_shift;\n    _16659 = param_4.hair_secondary_shift;\n    _16660 = param_4.hair_secondary_color;\n    _16661 = param_4.hair_wrap;\n    _16662 = param_4.hair_flow;\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1277, fa_light_tex, fa_smp, fa_emissive_tex);\n        _16637 = param_6.albedo;\n        _16638 = param_6.alpha;\n        _16639 = param_6.normal;\n        _16640 = param_6.metallic;\n        _16641 = param_6.roughness;\n        _16642 = param_6.occlusion;\n        _16643 = param_6.emission;\n        _16644 = param_6.clearcoat;\n        _16645 = param_6.clearcoat_roughness;\n        _16646 = param_6.sheen_color;\n        _16647 = param_6.sheen_roughness;\n        _16648 = param_6.anisotropy;\n        _16649 = param_6.anisotropy_rotation;\n        _16650 = param_6.specular;\n        _16651 = param_6.ior;\n        _16652 = param_6.specular_color;\n        _16653 = param_6.transmission;\n        _16654 = param_6.thickness;\n        _16655 = param_6.attenuation_color;\n        _16656 = param_6.attenuation_distance;\n        _16657 = param_6.hair;\n        _16658 = param_6.hair_shift;\n        _16659 = param_6.hair_secondary_shift;\n        _16660 = param_6.hair_secondary_color;\n        _16661 = param_6.hair_wrap;\n        _16662 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16606;\n    float3 param_9 = _16637;\n    float3 param_10 = _16639;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _16637 = param_9;\n    _16639 = param_10;\n    if (_1277.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        float3 param_12 = _16606;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1277, fa_light_tex, in.fa_world_pos);\n        _16637 = param_11.albedo;\n        _16638 = param_11.alpha;\n        _16639 = param_11.normal;\n        _16640 = param_11.metallic;\n        _16641 = param_11.roughness;\n        _16642 = param_11.occlusion;\n        _16643 = param_11.emission;\n        _16644 = param_11.clearcoat;\n        _16645 = param_11.clearcoat_roughness;\n        _16646 = param_11.sheen_color;\n        _16647 = param_11.sheen_roughness;\n        _16648 = param_11.anisotropy;\n        _16649 = param_11.anisotropy_rotation;\n        _16650 = param_11.specular;\n        _16651 = param_11.ior;\n        _16652 = param_11.specular_color;\n        _16653 = param_11.transmission;\n        _16654 = param_11.thickness;\n        _16655 = param_11.attenuation_color;\n        _16656 = param_11.attenuation_distance;\n        _16657 = param_11.hair;\n        _16658 = param_11.hair_shift;\n        _16659 = param_11.hair_secondary_shift;\n        _16660 = param_11.hair_secondary_color;\n        _16661 = param_11.hair_wrap;\n        _16662 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_15529)\n    {\n        float3 _15621;\n        if (_1277.fa_retro.z > 0.5)\n        {\n            float3 param_13 = in.fa_vertex_color.xyz;\n            float3 _15627 = fa_srgb_to_linear(param_13);\n            _15621 = _15627;\n        }\n        else\n        {\n            _15621 = in.fa_vertex_color.xyz;\n        }\n        result = _15621;\n    }\n    else\n    {\n        if (_1277.fa_emissive.w > 0.5)\n        {\n            result = _16637;\n        }\n        else\n        {\n            float3 _15647 = fast::normalize(_16639);\n            bool _15653 = _1277.fa_pv.y > 0.5;\n            bool _15659;\n            if (_15653)\n            {\n                _15659 = in.fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _15659 = _15653;\n            }\n            if (_15659)\n            {\n                float3 param_14 = _15647;\n                float3 param_15 = _15557;\n                fa_pv_apply(param_14, param_15, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            }\n            float _15670 = fast::clamp(_16640, 0.0, 1.0);\n            float _15674 = fast::clamp(_16641, 0.0500000007450580596923828125, 1.0);\n            float _15678 = _15674 * _15674;\n            float _15682 = _15678 * _15678;\n            float _15687 = fast::max(dot(_15647, _15557), 9.9999997473787516355514526367188e-05);\n            float _15693 = 1.0 - _15670;\n            float _15694 = fast::clamp(_16653, 0.0, 1.0) * _15693;\n            float3 _15703 = (_16637 * _15693) * (1.0 - _15694);\n            float3 _15710 = mix(float3(0.039999999105930328369140625), _16637, float3(_15670));\n            float3 f0 = _15710;\n            SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _16606, in.fa_world_tangent, _15521, _16609, _15557, short(gl_FrontFacing) };\n            Surface param_17 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n            float3 param_18 = _15647;\n            float3 param_19 = _15557;\n            float param_20 = _15670;\n            float param_21 = _15674;\n            float3 param_22 = _15710;\n            FaLayers _15726 = fa_layers_setup(param_16, param_17, param_18, param_19, param_20, param_21, param_22);\n            f0 = param_22;\n            float3 param_23 = _15647;\n            float3 lit = (fa_indirect_diffuse(param_23, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15703) * _16642;\n            if (_15726.on)\n            {\n                lit *= _15726.base_scale;\n            }\n            int count = fa_cl_ndir + fa_cl_local;\n            if (_1277.fa_gi_px.z > 1.5)\n            {\n                count = fa_cl_ndir;\n            }\n            float3 _15824;\n            float _15895;\n            for (int ln = 0; ln < count; ln++)\n            {\n                int param_24 = ln;\n                int _15767 = fa_cl_light(param_24, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n                int param_25 = _15767;\n                if (fa_baked_keep(param_25, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, in.fa_lm) <= 0.0)\n                {\n                    continue;\n                }\n                bool _15781 = (_1277.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n                bool _15788;\n                if (_15781)\n                {\n                    int param_26 = _15767;\n                    _15788 = !fa_light_looped(param_26, fa_shadow_smp, _1277, fa_light_tex);\n                }\n                else\n                {\n                    _15788 = _15781;\n                }\n                if (_15788)\n                {\n                    continue;\n                }\n                float3 sgn = _16606;\n                bool _15797 = _1277.fa_leaf_a.x > 0.0;\n                bool _15804;\n                if (_15797)\n                {\n                    int param_27 = _15767;\n                    _15804 = fa_light_type(param_27, fa_shadow_smp, _1277, fa_light_tex) < 2.5;\n                }\n                else\n                {\n                    _15804 = _15797;\n                }\n                if (_15804)\n                {\n                    int param_28 = _15767;\n                    float3 param_29 = in.fa_world_pos;\n                    float3 param_30 = _16606;\n                    sgn = fa_leaf_shadow_normal(param_28, param_29, param_30, fa_shadow_smp, _1277, fa_light_tex);\n                }\n                bool _15823;\n                if (_15726.on)\n                {\n                    _15823 = _15726.coat > 0.0;\n                }\n                else\n                {\n                    _15823 = _15726.on;\n                }\n                if (_15823)\n                {\n                    _15824 = _15726.nc;\n                }\n                else\n                {\n                    _15824 = _15647;\n                }\n                bool _15844;\n                if (!_15797)\n                {\n                    _15844 = _15726.on && _15726.hair_on;\n                }\n                else\n                {\n                    _15844 = _15797;\n                }\n                int param_31 = _15767;\n                float3 param_32 = in.fa_world_pos;\n                float3 param_33 = sgn;\n                float3 param_34 = _15647;\n                float3 param_35 = _15824;\n                bool param_36 = _15844;\n                LightSample _15859 = fa_light_shadowed(param_31, param_32, param_33, param_34, param_35, param_36, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _3088, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n                float _15866 = dot(_15647, _15859.direction);\n                float _15867 = fast::max(_15866, 0.0);\n                float _15873 = _15859.attenuation * _15859.shadow;\n                float3 _15878 = fast::normalize(_15859.direction + _15557);\n                float _15883 = fast::max(dot(_15647, _15878), 0.0);\n                float _15888 = fast::max(dot(_15557, _15878), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_15726.on)\n                    {\n                        _15895 = _15726.f90;\n                    }\n                    else\n                    {\n                        _15895 = 1.0;\n                    }\n                    int param_37 = _15767;\n                    float3 param_38 = in.fa_world_pos;\n                    float3 param_39 = _15647;\n                    float3 param_40 = _15557;\n                    float3 param_41 = _15703;\n                    float3 param_42 = f0;\n                    float param_43 = _15895;\n                    float param_44 = _15674;\n                    float param_45 = _15687;\n                    float param_46 = _15873;\n                    float3 area = fa_area_shade(param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp);\n                    if (_15726.on)\n                    {\n                        FaLayers param_47 = _15726;\n                        float3 param_48 = area;\n                        int param_49 = _15767;\n                        float3 param_50 = _15647;\n                        float3 param_51 = _15557;\n                        float3 param_52 = _15859.direction;\n                        float param_53 = _15687;\n                        float param_54 = _15873;\n                        area = fa_area_layers(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, fa_shadow_smp, _1277, fa_light_tex);\n                    }\n                    lit += (area * fa_rt_tint);\n                }\n                else\n                {\n                    if (_15726.on)\n                    {\n                        FaLayers param_55 = _15726;\n                        float3 param_56 = _15703;\n                        float3 param_57 = f0;\n                        float3 param_58 = _15647;\n                        float3 param_59 = _15557;\n                        float3 param_60 = _15859.direction;\n                        float3 param_61 = _15878;\n                        float param_62 = _15867;\n                        float param_63 = _15687;\n                        float param_64 = _15883;\n                        float param_65 = _15888;\n                        float param_66 = _15678;\n                        float param_67 = _15682;\n                        int param_68 = _15767;\n                        lit += (fa_layers_light(param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67) * ((fa_light_rgb(param_68, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint) * _15873));\n                    }\n                    else\n                    {\n                        float _15999 = ((_15883 * _15883) * (_15682 - 1.0)) + 1.0;\n                        int param_69 = _15767;\n                        lit += (((_15703 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15888, 5.0))) * (((_15682 / ((3.1415927410125732421875 * _15999) * _15999)) * (0.5 / fast::max(mix((2.0 * _15867) * _15687, _15867 + _15687, _15678), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15867))) * (fa_light_rgb(param_69, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (_15867 * _15873));\n                    }\n                }\n                if (_15797 && (!fa_light_is_area))\n                {\n                    float _16067 = fast::clamp(-_15866, 0.0, 1.0);\n                    if (_16067 > 0.0)\n                    {\n                        int param_70 = _15767;\n                        lit += (((_15703 * _1277.fa_leaf_b.xyz) * (fa_light_rgb(param_70, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (((_15873 * _16067) * powr(fast::clamp(dot(_15557, -_15859.direction), 9.9999997473787516355514526367188e-05, 1.0), _1277.fa_leaf_a.y)) * _1277.fa_leaf_a.x));\n                    }\n                }\n            }\n            if (_1277.fa_gi_px.z > 0.5)\n            {\n                float3 param_71 = in.fa_world_pos;\n                float3 param_72 = _15703;\n                float3 param_73 = fast::max(f0, float3(0.039999999105930328369140625));\n                float3 _16118 = fa_rt_many(param_71, param_72, param_73, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp, _1277);\n                lit += _16118;\n            }\n            FaLayers param_74 = _15726;\n            float3 param_75 = _15647;\n            float3 param_76 = _15557;\n            float3 param_77 = f0;\n            float param_78 = _15674;\n            float param_79 = _16642;\n            float3 param_80 = _15647;\n            float param_81 = _15674;\n            lit += (fa_layers_ibl(param_74, param_75, param_76, param_77, param_78, param_79, _1277, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_80, param_81, fa_pv_light, fa_pv_cover, _1277, fa_env_smp, fa_probe_atlas));\n            if (_15694 > 0.0)\n            {\n                float _16150;\n                if (_15726.on)\n                {\n                    _16150 = _15726.f90;\n                }\n                else\n                {\n                    _16150 = 1.0;\n                }\n                float _16158;\n                if (_15726.on)\n                {\n                    _16158 = _15726.base_scale;\n                }\n                else\n                {\n                    _16158 = 1.0;\n                }\n                Surface param_82 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n                float3 param_83 = _15647;\n                float3 param_84 = _15557;\n                float param_85 = _15674;\n                float3 param_86 = f0;\n                float param_87 = _16150;\n                float param_88 = _16158;\n                float param_89 = _15694;\n                float param_90 = fa_tr_blend;\n                float3 _16182 = fa_transmitted(param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, param_90, fa_screen_tex, fa_shadow_smp, _1277, in.fa_world_pos);\n                fa_tr_blend = param_90;\n                lit += _16182;\n                fa_fog_behind += _16182;\n                fa_fog_behind_k = _15694 * dot(fast::clamp(_16637, float3(0.0), float3(1.0)), float3(0.3333333432674407958984375));\n            }\n            result = lit;\n        }\n    }\n    if (!_15529)\n    {\n        result += _16643;\n    }\n    float3 param_91 = result;\n    float3 param_92 = in.fa_world_pos;\n    float3 _16210 = fa_shadow_debug(param_91, param_92, fa_vsm_level, fa_vsm_fresh, _3088);\n    result = _16210;\n    float3 param_93 = _16210;\n    result = fa_pv_debug(param_93, fa_pv_cover, fa_pv_info, _1277);\n    bool _16216 = _1277.fa_fog.w > 0.0;\n    bool _16223;\n    if (!_16216)\n    {\n        _16223 = _1277.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _16223 = _16216;\n    }\n    if (_16223)\n    {\n        bool _16239;\n        if (_15536)\n        {\n            _16239 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16239 = _15536;\n        }\n        float4 _16240;\n        if (_16239)\n        {\n            _16240 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16240 = _1277.fa_camera_pos;\n        }\n        float3 _16250 = in.fa_world_pos - _16240.xyz;\n        float _16256 = dot(_16250, _1277.fa_fog_c.xyz);\n        bool _16260 = _1277.fa_fog_c.w > 0.5;\n        float _16261;\n        if (_16260)\n        {\n            _16261 = _16256;\n        }\n        else\n        {\n            _16261 = length(_16250);\n        }\n        float _16273 = _16261 - _1277.fa_fog_b.x;\n        if (_16273 > 0.0)\n        {\n            float _16282 = _1277.fa_fog.w * _16273;\n            float tau = _16282 * _16282;\n            if (_1277.fa_fog_b.y > 0.0)\n            {\n                float _16298;\n                if (_16260)\n                {\n                    _16298 = in.fa_world_pos.y - (_1277.fa_fog_c.y * _16256);\n                }\n                else\n                {\n                    bool _16318;\n                    if (_15536)\n                    {\n                        _16318 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16318 = _15536;\n                    }\n                    float4 _16319;\n                    if (_16318)\n                    {\n                        _16319 = _1277.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16319 = _1277.fa_camera_pos;\n                    }\n                    _16298 = _16319.y;\n                }\n                float _16338 = mix(_16298, in.fa_world_pos.y, fast::clamp(_1277.fa_fog_b.x / _16261, 0.0, 1.0));\n                float _16342 = in.fa_world_pos.y - _16338;\n                float _16347 = _16338 - _1277.fa_fog_b.z;\n                float _16352 = in.fa_world_pos.y - _1277.fa_fog_b.z;\n                bool _16355 = _16347 <= 0.0;\n                bool _16356 = !_16355;\n                bool _16362;\n                if (_16356)\n                {\n                    _16362 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16362 = _16355;\n                }\n                float _16363;\n                if (_16362)\n                {\n                    _16363 = _1277.fa_fog_b.y;\n                }\n                else\n                {\n                    _16363 = _1277.fa_fog_b.y * exp(-fast::min(_1277.fa_fog_b.w * _16347, 80.0));\n                }\n                bool _16390;\n                if (_16356)\n                {\n                    _16390 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16390 = _16355;\n                }\n                float _16391;\n                if (_16390)\n                {\n                    _16391 = _1277.fa_fog_b.y * _16347;\n                }\n                else\n                {\n                    _16391 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16347, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                bool _16416 = _16352 <= 0.0;\n                bool _16423;\n                if (!_16416)\n                {\n                    _16423 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16423 = _16416;\n                }\n                float _16424;\n                if (_16423)\n                {\n                    _16424 = _1277.fa_fog_b.y * _16352;\n                }\n                else\n                {\n                    _16424 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16352, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                float _16451;\n                if (abs(_16342) < 0.001000000047497451305389404296875)\n                {\n                    _16451 = _16363;\n                }\n                else\n                {\n                    _16451 = (_16424 - _16391) / _16342;\n                }\n                tau += (_16273 * fast::max(_16451, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1277.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_16261 - _1277.fa_retro_b.x) / fast::max(_1277.fa_retro_b.y - _1277.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1277.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16504 = 1.0 - fa_tr_blend;\n        result /= float3(_16504);\n        _16638 *= _16504;\n    }\n    if (_1277.fa_fg0.x > 0.0)\n    {\n        bool _16545;\n        if (_15536)\n        {\n            _16545 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16545 = _15536;\n        }\n        float4 _16546;\n        if (_16545)\n        {\n            _16546 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16546 = _1277.fa_camera_pos;\n        }\n        float4 param_94 = _1277.fa_fg0;\n        float4 param_95 = _1277.fa_fg1;\n        float2 param_96 = (gl_FragCoord.xy - _1277.fa_fg_rect.xy) * _1277.fa_fg_rect.zw;\n        float param_97 = length(in.fa_world_pos - _16546.xyz);\n        float4 _16566 = fa_fog_read(param_94, param_95, param_96, param_97, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _16566.w) + (_16566.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1277.fa_retro.x > 0.0)\n    {\n        float3 param_98 = result;\n        float3 _16589 = fa_retro_depth(param_98, _1277, gl_FragCoord);\n        result = _16589;\n    }\n    out.fa_frag_color = float4(result, _16638);\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _211 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_211 >> 16) & 255), float((_211 >> 8) & 255), float(_211 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _485;\n    if (h <= (-3))\n    {\n        _485 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _485 = h;\n    }\n    return _485;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _499)\n{\n    int param = int(_499.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex)\n{\n    int _508 = fa_morph_header(fa_anim_header, _499);\n    if (_508 < 0)\n    {\n        return;\n    }\n    int param = _508;\n    float4 _517 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _523 = min(int(_517.x), 64);\n    int _527 = int(_517.y);\n    int _532 = max(int(_517.z), 1);\n    int _536 = int(_517.w);\n    int _539 = _536 & 1;\n    int _540 = 1 + _539;\n    int _544 = _540 + ((_536 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _527)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _583;\n    for (int i = 0; i < _523; i++)\n    {\n        int param_1 = (_508 + 1) + (i >> 1);\n        float4 _578 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _583 = _578.xy;\n        }\n        else\n        {\n            _583 = _578.zw;\n        }\n        int _601 = ((int(_583.x) * _527) + int(gl_VertexIndex)) * _544;\n        int param_2 = _601;\n        int param_3 = _532;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _583.y);\n        if (shading)\n        {\n            if (_539 != 0)\n            {\n                int param_4 = _601 + 1;\n                int param_5 = _532;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _583.y);\n            }\n            if ((_536 & 2) != 0)\n            {\n                int param_6 = _601 + _540;\n                int param_7 = _532;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _583.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _660 = tangent;\n    float3 _662 = _660.xyz + dt;\n    tangent.x = _662.x;\n    tangent.y = _662.y;\n    tangent.z = _662.z;\n    bool _676;\n    if (shading)\n    {\n        _676 = int(_499.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _676 = shading;\n    }\n    if (_676)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_536 & 2) != 0)\n        {\n            float4 _692 = tangent;\n            float4 _694 = tangent;\n            float4 _699 = tangent;\n            float3 _701 = _699.xyz * rsqrt(fast::max(dot(_692.xyz, _694.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _701.x;\n            tangent.y = _701.y;\n            tangent.z = _701.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _499, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _104)\n{\n    float3 _259 = cross(model[1].xyz, model[2].xyz);\n    float _263 = (dot(model[0].xyz, _259) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_259 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _263, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _263), texcoord0 * _104.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex)\n{\n    bool _112 = _104.fa_stereo.x > 0.5;\n    bool _122;\n    if (_112)\n    {\n        _122 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _122 = _112;\n    }\n    float4x4 _124;\n    if (_122)\n    {\n        _124 = _104.fa_view_proj_r;\n    }\n    else\n    {\n        _124 = _104.fa_view_proj;\n    }\n    return _124;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex, constant fa_material_vs& _338, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _357 = fast::max(_338.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _361 = length(v.world_normal);\n    if ((_357 <= 0.0) || (_361 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _385 = fa_view_proj_eye(_104, gl_InstanceIndex) * float4(v.world_normal / float3(_361), 0.0);\n    float2 _397 = (_385.xy * clip.w) - (clip.xy * _385.w);\n    float _402 = fast::max(_104.fa_retro.y, 0.001000000047497451305389404296875);\n    _397.x = _397.x * _402;\n    float _410 = length(_397);\n    if (_410 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _424 = ((_397 / float2(_410)) * _357) * 2.0;\n        _424.x = _424.x / _402;\n        float _432 = clip.w;\n        float4 _434 = clip;\n        float2 _436 = _434.xy + (_424 * _432);\n        clip.x = _436.x;\n        clip.y = _436.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _104)\n{\n    bool _141 = _104.fa_retro.x > 0.0;\n    bool _148;\n    if (_141)\n    {\n        _148 = p.w > 0.0;\n    }\n    else\n    {\n        _148 = _141;\n    }\n    if (_148)\n    {\n        float2 _161 = float2(_104.fa_retro.x * _104.fa_retro.y, _104.fa_retro.x) * 0.5;\n        float4 _162 = p;\n        float _165 = p.w;\n        float _176 = p.w;\n        float2 _177 = (floor(((_162.xy / float2(_165)) * _161) + float2(0.5)) / _161) * _176;\n        p.x = _177.x;\n        p.y = _177.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _104)\n{\n    float2 _189;\n    if (_104.fa_retro.z > 0.5)\n    {\n        _189 = uv * p.w;\n    }\n    else\n    {\n        _189 = uv;\n    }\n    return _189;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex, constant fa_material_vs& _338, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _733 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _104);\n    float3 _945 = _733.world_pos;\n    fa_world_pos = _945;\n    fa_world_normal = _733.world_normal;\n    fa_world_tangent = _733.world_tangent;\n    fa_vertex_color = _733.color;\n    float4 clip = fa_view_proj_eye(_104, gl_InstanceIndex) * float4(_945, 1.0);\n    if (_104.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _733;\n        float4 param_7 = clip;\n        float3 param_8 = _945;\n        float4 _774 = fa_outline_hull(param_6, param_7, param_8, _104, gl_InstanceIndex, _338, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _774;\n        fa_vertex_color = float4(_338.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _785 = fa_retro_snap(param_9, _104);\n    clip = _785;\n    float2 param_10 = _733.uv;\n    float4 param_11 = _785;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _104);\n    float inside = 1.0;\n    if (_104.fa_stereo.x > 0.5)\n    {\n        float _804 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _973 = clip;\n        inside = _973.w + (_804 * _973.x);\n        _973.x = (0.5 * _973.x) + ((0.5 * _804) * _973.w);\n        clip = _973;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _104 [[buffer(0)]], constant fa_skin& _499 [[buffer(3)]], constant fa_material_vs& _338 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _499, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _104, gl_InstanceIndex, _338, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_100",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_308",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_472",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _747;\n    if (h <= (-3))\n    {\n        _747 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _747 = h;\n    }\n    return _747;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _515)\n{\n    int param = int(_515.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _515, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _767 = fa_morph_header(fa_anim_header, _515);\n    if (_767 < 0)\n    {\n        return;\n    }\n    int param = _767;\n    float4 _776 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _782 = min(int(_776.x), 64);\n    int _786 = int(_776.y);\n    int _791 = max(int(_776.z), 1);\n    int _795 = int(_776.w);\n    int _798 = _795 & 1;\n    int _799 = 1 + _798;\n    int _803 = _799 + ((_795 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _786)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _842;\n    for (int i = 0; i < _782; i++)\n    {\n        int param_1 = (_767 + 1) + (i >> 1);\n        float4 _837 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _842 = _837.xy;\n        }\n        else\n        {\n            _842 = _837.zw;\n        }\n        int _860 = ((int(_842.x) * _786) + int(gl_VertexIndex)) * _803;\n        int param_2 = _860;\n        int param_3 = _791;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _842.y);\n        if (shading)\n        {\n            if (_798 != 0)\n            {\n                int param_4 = _860 + 1;\n                int param_5 = _791;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _842.y);\n            }\n            if ((_795 & 2) != 0)\n            {\n                int param_6 = _860 + _799;\n                int param_7 = _791;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _842.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _919 = tangent;\n    float3 _921 = _919.xyz + dt;\n    tangent.x = _921.x;\n    tangent.y = _921.y;\n    tangent.z = _921.z;\n    bool _935;\n    if (shading)\n    {\n        _935 = int(_515.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _935 = shading;\n    }\n    if (_935)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_795 & 2) != 0)\n        {\n            float4 _951 = tangent;\n            float4 _953 = tangent;\n            float4 _958 = tangent;\n            float3 _960 = _958.xyz * rsqrt(fast::max(dot(_951.xyz, _953.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _960.x;\n            tangent.y = _960.y;\n            tangent.z = _960.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _515, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _515, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _481 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _481) & 65535u);\n    return float((weights[i >> 1] >> _481) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _515)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_515.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _528 = int(_515.fa_skin_layout.x);\n    if (_528 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _545 = as_type<float>(weights[i]);\n            int _558 = base + ((int(joints[i]) + ((_545 < 0.0) ? 256 : 0)) * 3);\n            float _561 = abs(_545);\n            int param = _558;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _561);\n            int param_1 = _558 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _561);\n            int param_2 = _558 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _561);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _528)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _612 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_612 == 0.0)\n            {\n                break;\n            }\n            int _623 = base + (param_6 * 3);\n            total += _612;\n            int param_7 = _623;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _612);\n            int param_8 = _623 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _612);\n            int param_9 = _623 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _612);\n        }\n        if ((_528 < 8) && (total > 0.0))\n        {\n            float4 _661 = float4(total);\n            r0 /= _661;\n            r1 /= _661;\n            r2 /= _661;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _120.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _120.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, constant fa_material_vs& _353, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _372 = fast::max(_353.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _376 = length(v.world_normal);\n    if ((_372 <= 0.0) || (_376 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _400 = fa_view_proj_eye(_120, gl_InstanceIndex) * float4(v.world_normal / float3(_376), 0.0);\n    float2 _412 = (_400.xy * clip.w) - (clip.xy * _400.w);\n    float _417 = fast::max(_120.fa_retro.y, 0.001000000047497451305389404296875);\n    _412.x = _412.x * _417;\n    float _425 = length(_412);\n    if (_425 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _439 = ((_412 / float2(_425)) * _372) * 2.0;\n        _439.x = _439.x / _417;\n        float _447 = clip.w;\n        float4 _449 = clip;\n        float2 _451 = _449.xy + (_439 * _447);\n        clip.x = _451.x;\n        clip.y = _451.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, constant fa_material_vs& _353, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _992 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float3 _1217 = _992.world_pos;\n    fa_world_pos = _1217;\n    fa_world_normal = _992.world_normal;\n    fa_world_tangent = _992.world_tangent;\n    fa_vertex_color = _992.color;\n    float4 clip = fa_view_proj_eye(_120, gl_InstanceIndex) * float4(_1217, 1.0);\n    if (_120.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _992;\n        float4 param_7 = clip;\n        float3 param_8 = _1217;\n        float4 _1033 = fa_outline_hull(param_6, param_7, param_8, _120, gl_InstanceIndex, _353, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _1033;\n        fa_vertex_color = float4(_353.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1044 = fa_retro_snap(param_9, _120);\n    clip = _1044;\n    float2 param_10 = _992.uv;\n    float4 param_11 = _1044;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _120);\n    float inside = 1.0;\n    if (_120.fa_stereo.x > 0.5)\n    {\n        float _1063 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1257 = clip;\n        inside = _1257.w + (_1063 * _1257.x);\n        _1257.x = (0.5 * _1257.x) + ((0.5 * _1063) * _1257.w);\n        clip = _1257;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_skin& _515 [[buffer(3)]], constant fa_material_vs& _353 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1100 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1100;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _515, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1100;\n    float4x4 _1180 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _515);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1180;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _120, gl_InstanceIndex, _353, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_323",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_488",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _85)\n{\n    return _85.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _85)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _85.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex)\n{\n    bool _94 = _85.fa_stereo.x > 0.5;\n    bool _104;\n    if (_94)\n    {\n        _104 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _104 = _94;\n    }\n    float4x4 _106;\n    if (_104)\n    {\n        _106 = _85.fa_view_proj_r;\n    }\n    else\n    {\n        _106 = _85.fa_view_proj;\n    }\n    return _106;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _343 = fast::max(_324.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0) || (_347 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _371 = fa_view_proj_eye(_85, gl_InstanceIndex) * float4(v.world_normal / float3(_347), 0.0);\n    float2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = fast::max(_85.fa_retro.y, 0.001000000047497451305389404296875);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _410 = ((_383 / float2(_396)) * _343) * 2.0;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        float4 _420 = clip;\n        float2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _85)\n{\n    bool _122 = _85.fa_retro.x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        float2 _142 = float2(_85.fa_retro.x * _85.fa_retro.y, _85.fa_retro.x) * 0.5;\n        float4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        float2 _158 = (floor(((_143.xy / float2(_146)) * _142) + float2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _85)\n{\n    float2 _170;\n    if (_85.fa_retro.z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, constant fa_vel_params& _487, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _491;\n    if (has_prev)\n    {\n        _491 = _487.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _491 = has_prev;\n    }\n    fa_vtime = fa_time_now(_85);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _506 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _85);\n    float3 _769 = _506.world_pos;\n    float4 _516 = float4(_769, 1.0);\n    fa_world_pos = _769;\n    fa_world_normal = _506.world_normal;\n    fa_world_tangent = _506.world_tangent;\n    fa_vertex_color = _506.color;\n    float4 clip = fa_view_proj_eye(_85, gl_InstanceIndex) * _516;\n    float3 seen = _769;\n    if (_85.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _506;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _550 = fa_outline_hull(param_6, param_7, param_8, _85, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _550;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _555 = fa_retro_snap(param_9, _85);\n    clip = _555;\n    float2 param_10 = _506.uv;\n    float4 param_11 = _555;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _85);\n    fa_pre_depth = -(_85.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_85.fa_light_vp[0].x, _85.fa_light_vp[1].x, _85.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_85.fa_light_vp[0].y, _85.fa_light_vp[1].y, _85.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_85.fa_light_vp[0].z, _85.fa_light_vp[1].z, _85.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_491)\n    {\n        float4 _619 = float4(position, 1.0);\n        fa_vel_cur = float3((_487.fa_vel_vp * _516).xyw);\n        fa_vel_prev = float3((_487.fa_vel_prev_vp * float4((_769 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _619).xyz) - (model * _619).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _85 [[buffer(0)]], constant fa_vel_params& _487 [[buffer(2)]], constant fa_material_vs& _324 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _85, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp, _487, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _655, thread float4& gl_FragCoord)\n{\n    float2 _661;\n    if (_655.fa_retro_b.z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level0 >> 1);\n    float4 _221 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _226;\n    if ((level0 & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    float2 _245 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _248 = fract(uv);\n    float2 _263 = fast::min(floor((_248 * _245) * float2(0.0078125)), ceil(_245 * float2(0.0078125)) - float2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    float4 _288 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = fast::max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    float2 _357 = fast::max(floor(info.yz * exp2(-_331)), float2(1.0));\n    return float4((((float2(_336 - (_341 * 64.0), _341) * 136.0) + float2(4.0)) + fast::clamp((_248 * _357) - (fast::min(floor(_263 * exp2(float(level0) - _331)), ceil(_357 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _357 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _414 = dx * info.yz;\n    float2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_423, _427), fast::max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _490 = dx * tap.zw;\n    float2 _495 = dy * tap.zw;\n    float _503 = fast::max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return float4(_490 * _507, _495 * _507);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _549 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _555 = fast::min(_549, float2(128.0) - _549);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_555.x, _555.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _655, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _688 = dfdx(i.uv);\n    float2 _692 = dfdy(i.uv);\n    float4 base_t;\n    if (_655.fa_vt[0].z > 0.5)\n    {\n        float4 param = _655.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _688;\n        float2 param_3 = _692;\n        float param_4 = _655.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _688;\n        float2 param_9 = _692;\n        float4 param_10 = param_5;\n        float param_11 = _655.fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _688;\n        float2 param_13 = _692;\n        float4 param_14 = param_6;\n        float param_15 = _655.fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_734.xy, _734.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_745.xy, _745.zw)), float4(param_7));\n        if (_655.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _655.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_19 = _655.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1917 = base_t;\n    _1917.x = _804.x;\n    _1917.y = _804.y;\n    _1917.z = _804.z;\n    base_t = _1917;\n    float4 _819 = (_1917 * _655.fa_base_color) * i.vertex_color;\n    float3 _1849 = i.world_normal;\n    float2 _1872 = float2(0.0);\n    if (_655.fa_maps.z > 0.5)\n    {\n        float2 _841 = dfdx(i.uv);\n        float2 _845 = dfdy(i.uv);\n        float4 normal_t;\n        if (_655.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _655.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _655.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _655.fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _655.fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_884.xy, _884.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_895.xy, _895.zw)), float4(param_30));\n            if (_655.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _655.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n        }\n        float param_42 = _655.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0) - float3(1.0);\n        bool _961 = _655.fa_layers_f.w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = _655.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1872 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _655.fa_maps.x;\n            float3 _1926 = _977;\n            _1926.x = _979.x;\n            _1926.y = _979.y;\n            m = _1926;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1926;\n            _1849 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = dfdx(i.uv);\n    float2 _997 = dfdy(i.uv);\n    float4 mrt;\n    if (_655.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _655.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _655.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _655.fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _655.fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1036.xy, _1036.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1047.xy, _1047.zw)), float4(param_55));\n        if (_655.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _655.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_67 = _655.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1930 = mrt;\n    _1930.x = _1105.x;\n    _1930.y = _1105.y;\n    _1930.z = _1105.z;\n    mrt = _1930;\n    float2 _1131 = dfdx(i.uv);\n    float2 _1135 = dfdy(i.uv);\n    float4 occ_t;\n    if (_655.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _655.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _655.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _655.fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _655.fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1174.xy, _1174.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1185.xy, _1185.zw)), float4(param_78));\n        if (_655.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _655.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_90 = _655.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = dfdx(i.uv);\n    float2 _1261 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_655.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _655.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _655.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _655.fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _655.fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1300.xy, _1300.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1311.xy, _1311.zw)), float4(param_101));\n        if (_655.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _655.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    if (_655.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _655.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1854 = _655.fa_layers_a.x;\n    float _1855 = _655.fa_layers_a.y;\n    float _1858 = _655.fa_layers_a.z;\n    float _1857 = _655.fa_layers_b.w;\n    float _1860 = _655.fa_layers_c.x;\n    if (_655.fa_layers_c.z > 0.5)\n    {\n        if (mod(_655.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1854 *= _1245.y;\n            _1855 *= _1245.z;\n            _1857 *= occ_t.w;\n        }\n        if (_655.fa_layers_c.z > 1.5)\n        {\n            _1858 *= mrt.x;\n            _1860 *= mrt.w;\n        }\n    }\n    return Surface{ _819.xyz, _819.w, _1849, fast::clamp(_655.fa_pbr.x * _1105.z, 0.0, 1.0), fast::clamp(_655.fa_pbr.y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_655.fa_maps.y * (_1245.x - 1.0)), _655.fa_emissive.xyz + (_655.fa_model_emissive.xyz * _1381), _1854, _1855, _655.fa_layers_b.xyz, _1857, _1858, _655.fa_layers_a.w, _1860, _655.fa_layers_c.y, _655.fa_layers_d.xyz, _655.fa_tr_a.x, _655.fa_tr_a.y, _655.fa_tr_b.xyz, _655.fa_tr_a.z, _655.fa_layers_e.x, _655.fa_layers_e.y, _655.fa_layers_e.z, _655.fa_layers_f.xyz, _655.fa_layers_e.w, _1872 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _655 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1720 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1720 = -_1720;\n    }\n    float2 param = in.fa_uv;\n    float2 _1549 = fa_retro_uv(param, _655, gl_FragCoord);\n    bool _1557 = _655.fa_stereo_px.x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= _655.fa_stereo_px.x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    float4 _1566;\n    if (_1565)\n    {\n        _1566 = _655.fa_camera_pos_r;\n    }\n    else\n    {\n        _1566 = _655.fa_camera_pos;\n    }\n    float3 _1579 = fast::normalize(_1566.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1720, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1720, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _655, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1594 = fast::normalize(param_3.normal);\n    float3 _1609 = fast::normalize(float3(dot(in.fa_pre_r0, _1594), dot(in.fa_pre_r1, _1594), dot(in.fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    float2 e = _1609.xy / float2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1664 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _232 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_232 >> 16) & 255), float((_232 >> 8) & 255), float(_232 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _510;\n    if (h <= (-3))\n    {\n        _510 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _510 = h;\n    }\n    return _510;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _524)\n{\n    int param = int(_524.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _524, thread uint& gl_VertexIndex)\n{\n    int _533 = fa_morph_header(fa_anim_header, _524);\n    if (_533 < 0)\n    {\n        return;\n    }\n    int param = _533;\n    float4 _542 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _548 = min(int(_542.x), 64);\n    int _552 = int(_542.y);\n    int _557 = max(int(_542.z), 1);\n    int _561 = int(_542.w);\n    int _564 = _561 & 1;\n    int _565 = 1 + _564;\n    int _569 = _565 + ((_561 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _552)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _608;\n    for (int i = 0; i < _548; i++)\n    {\n        int param_1 = (_533 + 1) + (i >> 1);\n        float4 _603 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _608 = _603.xy;\n        }\n        else\n        {\n            _608 = _603.zw;\n        }\n        int _626 = ((int(_608.x) * _552) + int(gl_VertexIndex)) * _569;\n        int param_2 = _626;\n        int param_3 = _557;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _608.y);\n        if (shading)\n        {\n            if (_564 != 0)\n            {\n                int param_4 = _626 + 1;\n                int param_5 = _557;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _608.y);\n            }\n            if ((_561 & 2) != 0)\n            {\n                int param_6 = _626 + _565;\n                int param_7 = _557;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _608.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _685 = tangent;\n    float3 _687 = _685.xyz + dt;\n    tangent.x = _687.x;\n    tangent.y = _687.y;\n    tangent.z = _687.z;\n    bool _701;\n    if (shading)\n    {\n        _701 = int(_524.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _701 = shading;\n    }\n    if (_701)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_561 & 2) != 0)\n        {\n            float4 _717 = tangent;\n            float4 _719 = tangent;\n            float4 _724 = tangent;\n            float3 _726 = _724.xyz * rsqrt(fast::max(dot(_717.xyz, _719.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _726.x;\n            tangent.y = _726.y;\n            tangent.z = _726.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _524, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _524, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _126)\n{\n    return _126.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _126)\n{\n    float3 _286 = cross(model[1].xyz, model[2].xyz);\n    float _290 = (dot(model[0].xyz, _286) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_286 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _290, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _290), texcoord0 * _126.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex)\n{\n    bool _134 = _126.fa_stereo.x > 0.5;\n    bool _144;\n    if (_134)\n    {\n        _144 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _144 = _134;\n    }\n    float4x4 _146;\n    if (_144)\n    {\n        _146 = _126.fa_view_proj_r;\n    }\n    else\n    {\n        _146 = _126.fa_view_proj;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex, constant fa_material_vs& _363, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _382 = fast::max(_363.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _386 = length(v.world_normal);\n    if ((_382 <= 0.0) || (_386 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _410 = fa_view_proj_eye(_126, gl_InstanceIndex) * float4(v.world_normal / float3(_386), 0.0);\n    float2 _422 = (_410.xy * clip.w) - (clip.xy * _410.w);\n    float _427 = fast::max(_126.fa_retro.y, 0.001000000047497451305389404296875);\n    _422.x = _422.x * _427;\n    float _435 = length(_422);\n    if (_435 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _449 = ((_422 / float2(_435)) * _382) * 2.0;\n        _449.x = _449.x / _427;\n        float _457 = clip.w;\n        float4 _459 = clip;\n        float2 _461 = _459.xy + (_449 * _457);\n        clip.x = _461.x;\n        clip.y = _461.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _126)\n{\n    bool _162 = _126.fa_retro.x > 0.0;\n    bool _169;\n    if (_162)\n    {\n        _169 = p.w > 0.0;\n    }\n    else\n    {\n        _169 = _162;\n    }\n    if (_169)\n    {\n        float2 _182 = float2(_126.fa_retro.x * _126.fa_retro.y, _126.fa_retro.x) * 0.5;\n        float4 _183 = p;\n        float _186 = p.w;\n        float _197 = p.w;\n        float2 _198 = (floor(((_183.xy / float2(_186)) * _182) + float2(0.5)) / _182) * _197;\n        p.x = _198.x;\n        p.y = _198.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _126)\n{\n    float2 _210;\n    if (_126.fa_retro.z > 0.5)\n    {\n        _210 = uv * p.w;\n    }\n    else\n    {\n        _210 = uv;\n    }\n    return _210;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _753 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _758 = min(int(_753.x), 64);\n    int _762 = int(_753.y);\n    int _767 = max(int(_753.z), 1);\n    int _771 = int(_753.w);\n    int _779 = (1 + (_771 & 1)) + ((_771 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _762)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _810;\n    for (int i = 0; i < _758; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _805 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _810 = _805.xy;\n        }\n        else\n        {\n            _810 = _805.zw;\n        }\n        int param_2 = ((int(_810.x) * _762) + int(gl_VertexIndex)) * _779;\n        int param_3 = _767;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _810.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _524, thread uint& gl_VertexIndex)\n{\n    int _846 = int(_524.fa_skin_info.z);\n    int hp = _846;\n    int _849;\n    if (_846 == (-2))\n    {\n        _849 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _849 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _849;\n    if (_849 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _524);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _524, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _524, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex, constant fa_material_vs& _363, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _524, thread uint& gl_VertexIndex, constant fa_vel_params& _961, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _965;\n    if (has_prev)\n    {\n        _965 = _961.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _965 = has_prev;\n    }\n    fa_vtime = fa_time_now(_126);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _980 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _126);\n    float3 _1265 = _980.world_pos;\n    float4 _990 = float4(_1265, 1.0);\n    fa_world_pos = _1265;\n    fa_world_normal = _980.world_normal;\n    fa_world_tangent = _980.world_tangent;\n    fa_vertex_color = _980.color;\n    float4 clip = fa_view_proj_eye(_126, gl_InstanceIndex) * _990;\n    float3 seen = _1265;\n    if (_126.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _980;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1024 = fa_outline_hull(param_6, param_7, param_8, _126, gl_InstanceIndex, _363, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1024;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1029 = fa_retro_snap(param_9, _126);\n    clip = _1029;\n    float2 param_10 = _980.uv;\n    float4 param_11 = _1029;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _126);\n    fa_pre_depth = -(_126.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_126.fa_light_vp[0].x, _126.fa_light_vp[1].x, _126.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_126.fa_light_vp[0].y, _126.fa_light_vp[1].y, _126.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_126.fa_light_vp[0].z, _126.fa_light_vp[1].z, _126.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_965)\n    {\n        float4 _1092 = float4(position, 1.0);\n        fa_vel_cur = float3((_961.fa_vel_vp * _990).xyw);\n        fa_vel_prev = float3((_961.fa_vel_prev_vp * float4((_1265 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _524, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1092).xyz) - (model * _1092).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _126 [[buffer(0)]], constant fa_vel_params& _961 [[buffer(2)]], constant fa_skin& _524 [[buffer(3)]], constant fa_material_vs& _363 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _524, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _126, gl_InstanceIndex, _363, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, fa_morph_tex, _524, gl_VertexIndex, _961, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_123",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_334",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_498",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_936",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _255 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_255 >> 16) & 255), float((_255 >> 8) & 255), float(_255 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _996;\n    if (h <= (-3))\n    {\n        _996 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _996 = h;\n    }\n    return _996;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _548)\n{\n    int param = int(_548.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _548, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1016 = fa_morph_header(fa_anim_header, _548);\n    if (_1016 < 0)\n    {\n        return;\n    }\n    int param = _1016;\n    float4 _1025 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1031 = min(int(_1025.x), 64);\n    int _1035 = int(_1025.y);\n    int _1040 = max(int(_1025.z), 1);\n    int _1044 = int(_1025.w);\n    int _1047 = _1044 & 1;\n    int _1048 = 1 + _1047;\n    int _1052 = _1048 + ((_1044 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1035)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1091;\n    for (int i = 0; i < _1031; i++)\n    {\n        int param_1 = (_1016 + 1) + (i >> 1);\n        float4 _1086 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1091 = _1086.xy;\n        }\n        else\n        {\n            _1091 = _1086.zw;\n        }\n        int _1109 = ((int(_1091.x) * _1035) + int(gl_VertexIndex)) * _1052;\n        int param_2 = _1109;\n        int param_3 = _1040;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1091.y);\n        if (shading)\n        {\n            if (_1047 != 0)\n            {\n                int param_4 = _1109 + 1;\n                int param_5 = _1040;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1091.y);\n            }\n            if ((_1044 & 2) != 0)\n            {\n                int param_6 = _1109 + _1048;\n                int param_7 = _1040;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1091.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1168 = tangent;\n    float3 _1170 = _1168.xyz + dt;\n    tangent.x = _1170.x;\n    tangent.y = _1170.y;\n    tangent.z = _1170.z;\n    bool _1184;\n    if (shading)\n    {\n        _1184 = int(_548.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1184 = shading;\n    }\n    if (_1184)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_1044 & 2) != 0)\n        {\n            float4 _1200 = tangent;\n            float4 _1202 = tangent;\n            float4 _1207 = tangent;\n            float3 _1209 = _1207.xyz * rsqrt(fast::max(dot(_1200.xyz, _1202.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1209.x;\n            tangent.y = _1209.y;\n            tangent.z = _1209.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _548, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _548, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _514 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _514) & 65535u);\n    return float((weights[i >> 1] >> _514) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _548)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_548.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _560 = int(_548.fa_skin_layout.x);\n    if (_560 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _577 = as_type<float>(weights[i]);\n            int _590 = base + ((int(joints[i]) + ((_577 < 0.0) ? 256 : 0)) * 3);\n            float _593 = abs(_577);\n            int param = _590;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _593);\n            int param_1 = _590 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _593);\n            int param_2 = _590 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _593);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _560)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _644 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_644 == 0.0)\n            {\n                break;\n            }\n            int _655 = base + (param_6 * 3);\n            total += _644;\n            int param_7 = _655;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _644);\n            int param_8 = _655 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _644);\n            int param_9 = _655 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _644);\n        }\n        if ((_560 < 8) && (total > 0.0))\n        {\n            float4 _693 = float4(total);\n            r0 /= _693;\n            r1 /= _693;\n            r2 /= _693;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _150)\n{\n    return _150.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _150)\n{\n    float3 _309 = cross(model[1].xyz, model[2].xyz);\n    float _313 = (dot(model[0].xyz, _309) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_309 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _313, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _313), texcoord0 * _150.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex)\n{\n    bool _157 = _150.fa_stereo.x > 0.5;\n    bool _167;\n    if (_157)\n    {\n        _167 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _167 = _157;\n    }\n    float4x4 _169;\n    if (_167)\n    {\n        _169 = _150.fa_view_proj_r;\n    }\n    else\n    {\n        _169 = _150.fa_view_proj;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex, constant fa_material_vs& _386, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _405 = fast::max(_386.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _409 = length(v.world_normal);\n    if ((_405 <= 0.0) || (_409 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _433 = fa_view_proj_eye(_150, gl_InstanceIndex) * float4(v.world_normal / float3(_409), 0.0);\n    float2 _445 = (_433.xy * clip.w) - (clip.xy * _433.w);\n    float _450 = fast::max(_150.fa_retro.y, 0.001000000047497451305389404296875);\n    _445.x = _445.x * _450;\n    float _458 = length(_445);\n    if (_458 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _472 = ((_445 / float2(_458)) * _405) * 2.0;\n        _472.x = _472.x / _450;\n        float _480 = clip.w;\n        float4 _482 = clip;\n        float2 _484 = _482.xy + (_472 * _480);\n        clip.x = _484.x;\n        clip.y = _484.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _150)\n{\n    bool _185 = _150.fa_retro.x > 0.0;\n    bool _192;\n    if (_185)\n    {\n        _192 = p.w > 0.0;\n    }\n    else\n    {\n        _192 = _185;\n    }\n    if (_192)\n    {\n        float2 _205 = float2(_150.fa_retro.x * _150.fa_retro.y, _150.fa_retro.x) * 0.5;\n        float4 _206 = p;\n        float _209 = p.w;\n        float _220 = p.w;\n        float2 _221 = (floor(((_206.xy / float2(_209)) * _205) + float2(0.5)) / _205) * _220;\n        p.x = _221.x;\n        p.y = _221.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _150)\n{\n    float2 _233;\n    if (_150.fa_retro.z > 0.5)\n    {\n        _233 = uv * p.w;\n    }\n    else\n    {\n        _233 = uv;\n    }\n    return _233;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _548, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_548.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _778 = int(_548.fa_skin_layout.x);\n    if (_778 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _795 = as_type<float>(weights[i]);\n            int _807 = base + ((int(joints[i]) + ((_795 < 0.0) ? 256 : 0)) * 3);\n            float _810 = abs(_795);\n            int param = _807;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _810);\n            int param_1 = _807 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _810);\n            int param_2 = _807 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _810);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _778)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _861 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_861 == 0.0)\n            {\n                break;\n            }\n            int _872 = base + (param_6 * 3);\n            total += _861;\n            int param_7 = _872;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _861);\n            int param_8 = _872 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _861);\n            int param_9 = _872 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _861);\n        }\n        if ((_778 < 8) && (total > 0.0))\n        {\n            float4 _910 = float4(total);\n            r0 /= _910;\n            r1 /= _910;\n            r2 /= _910;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1236 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1241 = min(int(_1236.x), 64);\n    int _1245 = int(_1236.y);\n    int _1250 = max(int(_1236.z), 1);\n    int _1254 = int(_1236.w);\n    int _1262 = (1 + (_1254 & 1)) + ((_1254 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1245)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1293;\n    for (int i = 0; i < _1241; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1288 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1293 = _1288.xy;\n        }\n        else\n        {\n            _1293 = _1288.zw;\n        }\n        int param_2 = ((int(_1293.x) * _1245) + int(gl_VertexIndex)) * _1262;\n        int param_3 = _1250;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1293.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _548, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1329 = int(_548.fa_skin_info.z);\n    int hp = _1329;\n    int _1332;\n    if (_1329 == (-2))\n    {\n        _1332 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1332 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1332;\n    if (_1332 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _548);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _548, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1641 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _548, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1641) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _548, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex, constant fa_material_vs& _386, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _548, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1439, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1443;\n    if (has_prev)\n    {\n        _1443 = _1439.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1443 = has_prev;\n    }\n    fa_vtime = fa_time_now(_150);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1458 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _150);\n    float3 _1767 = _1458.world_pos;\n    float4 _1468 = float4(_1767, 1.0);\n    fa_world_pos = _1767;\n    fa_world_normal = _1458.world_normal;\n    fa_world_tangent = _1458.world_tangent;\n    fa_vertex_color = _1458.color;\n    float4 clip = fa_view_proj_eye(_150, gl_InstanceIndex) * _1468;\n    float3 seen = _1767;\n    if (_150.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1458;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1502 = fa_outline_hull(param_6, param_7, param_8, _150, gl_InstanceIndex, _386, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1502;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1507 = fa_retro_snap(param_9, _150);\n    clip = _1507;\n    float2 param_10 = _1458.uv;\n    float4 param_11 = _1507;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _150);\n    fa_pre_depth = -(_150.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_150.fa_light_vp[0].x, _150.fa_light_vp[1].x, _150.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_150.fa_light_vp[0].y, _150.fa_light_vp[1].y, _150.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_150.fa_light_vp[0].z, _150.fa_light_vp[1].z, _150.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1443)\n    {\n        float4 _1570 = float4(position, 1.0);\n        fa_vel_cur = float3((_1439.fa_vel_vp * _1468).xyw);\n        fa_vel_prev = float3((_1439.fa_vel_prev_vp * float4((_1767 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _548, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1570).xyz) - (model * _1570).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _150 [[buffer(0)]], constant fa_vel_params& _1439 [[buffer(2)]], constant fa_skin& _548 [[buffer(3)]], constant fa_material_vs& _386 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1650 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1650;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _548, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1650;\n    float4x4 _1726 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _548);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1726;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _150, gl_InstanceIndex, _386, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, _548, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1439, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_147",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_357",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_522",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1414",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
