{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "e2b3fe2231edcaa25d5bb9a231293e35dfc9514abde64760b09195950b157c7d",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _178 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_178 >> 16) & 255), float((_178 >> 8) & 255), float(_178 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69)\n{\n    float3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _69.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _69, thread uint& gl_InstanceIndex)\n{\n    bool _78 = _69.fa_stereo.x > 0.5;\n    bool _88;\n    if (_78)\n    {\n        _88 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _88 = _78;\n    }\n    float4x4 _90;\n    if (_88)\n    {\n        _90 = _69.fa_view_proj_r;\n    }\n    else\n    {\n        _90 = _69.fa_view_proj;\n    }\n    return _90;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _69, thread uint& gl_InstanceIndex, constant fa_material_vs& _305, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _324 = fast::max(_305.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _328 = length(v.world_normal);\n    if ((_324 <= 0.0) || (_328 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_328)) * _324);\n    return fa_view_proj_eye(_69, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _69)\n{\n    bool _107 = _69.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _127 = float2(_69.fa_retro.x * _69.fa_retro.y, _69.fa_retro.x) * 0.5;\n        float4 _128 = p;\n        float _131 = p.w;\n        float _142 = p.w;\n        float2 _143 = (floor(((_128.xy / float2(_131)) * _127) + float2(0.5)) / _127) * _142;\n        p.x = _143.x;\n        p.y = _143.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _69)\n{\n    float2 _155;\n    if (_69.fa_retro.z > 0.5)\n    {\n        _155 = uv * p.w;\n    }\n    else\n    {\n        _155 = uv;\n    }\n    return _155;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69, thread uint& gl_InstanceIndex, constant fa_material_vs& _305, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69);\n    float3 _567 = _373.world_pos;\n    fa_world_pos = _567;\n    fa_world_normal = _373.world_normal;\n    fa_world_tangent = _373.world_tangent;\n    fa_vertex_color = _373.color;\n    float4 clip = fa_view_proj_eye(_69, gl_InstanceIndex) * float4(_567, 1.0);\n    if (_69.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _373;\n        float4 param_7 = clip;\n        float3 param_8 = _567;\n        float4 _414 = fa_outline_hull(param_6, param_7, param_8, _69, gl_InstanceIndex, _305, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _414;\n        fa_vertex_color = float4(_305.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _425 = fa_retro_snap(param_9, _69);\n    clip = _425;\n    float2 param_10 = _373.uv;\n    float4 param_11 = _425;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _69);\n    float inside = 1.0;\n    if (_69.fa_stereo.x > 0.5)\n    {\n        float _444 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _580 = clip;\n        inside = _580.w + (_444 * _580.x);\n        _580.x = (0.5 * _580.x) + ((0.5 * _444) * _580.w);\n        clip = _580;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _69 [[buffer(0)]], constant fa_material_vs& _305 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69, gl_InstanceIndex, _305, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _5125 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _725, thread float4& gl_FragCoord)\n{\n    float2 _8316;\n    if (_725.fa_retro_b.z > 0.5)\n    {\n        _8316 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8316 = uv;\n    }\n    return _8316;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1683 = _725.fa_cl_info.x < 0.0;\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = _725.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    bool _1698;\n    if (!_1690)\n    {\n        _1698 = _725.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1698 = _1690;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _725.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    bool _1712;\n    if (!_1705)\n    {\n        _1712 = _725.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1712 = _1705;\n    }\n    if (_1712)\n    {\n        return float4(0.0);\n    }\n    float4 _1722 = float4(world_pos, 1.0);\n    float _1728 = dot(_725.fa_cl_vpw, _1722);\n    if (!(_1728 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1750 = float2(dot(_725.fa_cl_vpx, _1722), dot(_725.fa_cl_vpy, _1722)) / float2(_1728);\n    int _1754 = int(_725.fa_cl_grid.x);\n    int _1758 = int(_725.fa_cl_grid.y);\n    int param = (int(_725.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_725.fa_cl_fwd.xyz, world_pos) + _725.fa_cl_fwd.w, _725.fa_cl_grid.w) / _725.fa_cl_grid.w) * _725.fa_cl_grid.z)), 0, int(_725.fa_cl_info.y) - 1) * _1758) + clamp(int(floor(((_1750.y * 0.5) + 0.5) * _725.fa_cl_grid.y)), 0, _1758 - 1)) * _1754)) + clamp(int(floor(((_1750.x * 0.5) + 0.5) * _725.fa_cl_grid.x)), 0, _1754 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1834 = fa_cluster_texel(param, _725, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1834.x), int(_1834.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7071 = dot(_725.fa_ct_fwd.xyz, world_pos) + _725.fa_ct_fwd.w;\n    float _7074 = fwidth(_7071);\n    bool _7077 = _725.fa_ct_b.y > 0.5;\n    bool _7084;\n    if (!_7077)\n    {\n        _7084 = _725.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7084 = _7077;\n    }\n    if (_7084)\n    {\n        fa_rt_slope = fast::min(1.5 * _7074, 0.100000001490116119384765625 * _7071);\n    }\n    fa_cl_ndir = int(_725.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7100 = fa_cluster_lookup(param, _725, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7100.x;\n    fa_cl_local = _7100.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8300 = fa_linear_to_srgb(param);\n        c = _8300;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8308 = fa_srgb_to_linear(param_1);\n            c = _8308;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _609;\n    if (bool(i.front_facing))\n    {\n        _609 = i.world_normal;\n    }\n    else\n    {\n        _609 = -i.world_normal;\n    }\n    float3 _633 = fast::normalize(i.world_tangent.xyz - (_609 * dot(_609, i.world_tangent.xyz)));\n    float3 _660 = fast::normalize(((_633 * m.x) + ((cross(_609, _633) * i.world_tangent.w) * m.y)) + (_609 * m.z));\n    float3 _663;\n    if (bool(i.front_facing))\n    {\n        _663 = _660;\n    }\n    else\n    {\n        _663 = -_660;\n    }\n    return _663;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _725, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_725.fa_env_horizon.w));\n    float param = _725.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8462 = fa_tex_fix(param_2, param_3);\n    float4 _11919 = base_t;\n    _11919.x = _8462.x;\n    _11919.y = _8462.y;\n    _11919.z = _8462.z;\n    base_t = _11919;\n    float4 _8476 = (_11919 * _725.fa_base_color) * i.vertex_color;\n    float3 _11641 = i.world_normal;\n    float2 _11664 = float2(0.0);\n    if (_725.fa_maps.z > 0.5)\n    {\n        float param_4 = _725.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_725.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8511 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8511 * 2.0) - float3(1.0);\n        bool _8518 = _725.fa_layers_f.w > 0.5;\n        bool _8525;\n        if (_8518)\n        {\n            _8525 = _725.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8525 = _8518;\n        }\n        if (_8525)\n        {\n            _11664 = m.xy;\n        }\n        else\n        {\n            float3 _8534 = m;\n            float2 _8536 = _8534.xy * _725.fa_maps.x;\n            float3 _11927 = _8534;\n            _11927.x = _8536.x;\n            _11927.y = _8536.y;\n            m = _11927;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11927;\n            _11641 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_725.fa_env_horizon.w));\n    float param_10 = _725.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8566 = fa_tex_fix(param_12, param_13);\n    float4 _11930 = mrt;\n    _11930.x = _8566.x;\n    _11930.y = _8566.y;\n    _11930.z = _8566.z;\n    mrt = _11930;\n    float4 _8596 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_725.fa_env_horizon.w));\n    float param_14 = _725.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8596.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8607 = fa_tex_fix(param_16, param_17);\n    float param_18 = _725.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_725.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8639 = fa_tex_fix(param_20, param_21);\n    float _11646 = _725.fa_layers_a.x;\n    float _11647 = _725.fa_layers_a.y;\n    float _11650 = _725.fa_layers_a.z;\n    float _11649 = _725.fa_layers_b.w;\n    float _11652 = _725.fa_layers_c.x;\n    if (_725.fa_layers_c.z > 0.5)\n    {\n        if (mod(_725.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11646 *= _8607.y;\n            _11647 *= _8607.z;\n            _11649 *= _8596.w;\n        }\n        if (_725.fa_layers_c.z > 1.5)\n        {\n            _11650 *= mrt.x;\n            _11652 *= mrt.w;\n        }\n    }\n    return Surface{ _8476.xyz, _8476.w, _11641, fast::clamp(_725.fa_pbr.x * _8566.z, 0.0, 1.0), fast::clamp(_725.fa_pbr.y * _8566.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_725.fa_maps.y * (_8607.x - 1.0)), _725.fa_emissive.xyz + (_725.fa_model_emissive.xyz * _8639), _11646, _11647, _725.fa_layers_b.xyz, _11649, _11650, _725.fa_layers_a.w, _11652, _725.fa_layers_c.y, _725.fa_layers_d.xyz, _725.fa_tr_a.x, _725.fa_tr_a.y, _725.fa_tr_b.xyz, _725.fa_tr_a.z, _725.fa_layers_e.x, _725.fa_layers_e.y, _725.fa_layers_e.z, _725.fa_layers_f.xyz, _725.fa_layers_e.w, _11664 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1914 = rect.zw - rect.xy;\n    float2 _1918 = _1914 * atlas;\n    float2 _1922 = ddx * _1918;\n    float2 _1926 = ddy * _1918;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1914)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1922, _1922), dot(_1926, _1926)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1959 = _725.fa_counts.y < 0.5;\n    bool _1966;\n    if (!_1959)\n    {\n        _1966 = _725.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1966 = _1959;\n    }\n    if (_1966)\n    {\n        return;\n    }\n    float3 _1972 = dfdx(world_pos);\n    float3 _1975 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1979 = fa_cluster_texel(param, _725, fa_light_tex, fa_shadow_smp);\n    int _1983 = int(_1979.w);\n    if (_1983 < 1)\n    {\n        return;\n    }\n    int _1993 = int(_725.fa_counts.y + 0.5);\n    int param_1 = _1993;\n    float4 _1997 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2000 = _1997.yz;\n    int _2004 = int(_1997.w);\n    int param_2 = _1993 + 1;\n    float4 _2009 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2010 = _2009.x;\n    int _2016 = int(_725.fa_counts.w + 0.5) - 1;\n    int _2020 = int(_1979.z);\n    float3 _2285;\n    for (int k = 0; k < _1983; k++)\n    {\n        int _2033 = _2020 + k;\n        int param_3 = _2004 + (_2033 >> 2);\n        int _2050 = (_1993 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2033 & 3]) * 7);\n        int param_4 = _2050 + 6;\n        float4 _2055 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2055.w + 0.5) >> _2016) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2050;\n        float4 _2070 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2050 + 1;\n        float4 _2075 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2050 + 2;\n        float4 _2080 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2083 = _2070.xyz;\n        float _2088 = dot(_2083, world_pos) + _2070.w;\n        float3 _2090 = _2075.xyz;\n        float _2095 = dot(_2090, world_pos) + _2075.w;\n        float3 _2097 = _2080.xyz;\n        float _2102 = dot(_2097, world_pos) + _2080.w;\n        bool _2107 = abs(_2088) > 0.5;\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        bool _2123;\n        if (!_2115)\n        {\n            _2123 = abs(_2102) > 0.5;\n        }\n        else\n        {\n            _2123 = _2115;\n        }\n        if (_2123)\n        {\n            continue;\n        }\n        float _2138 = fast::clamp(dot(geo_normal, fast::normalize(_2097)) * _2055.z, 0.0, 1.0);\n        if (_2138 <= 0.0)\n        {\n            continue;\n        }\n        float _2158 = (fast::clamp((0.5 - abs(_2102)) * 10.0, 0.0, 1.0) * _2138) * _2055.x;\n        float2 _2166 = float2(_2088 + 0.5, 0.5 - _2095);\n        float2 _2176 = float2(dot(_2083, _1972), dot(_2090, _1972));\n        float2 _2186 = float2(dot(_2083, _1975), dot(_2090, _1975));\n        int param_8 = _2050 + 5;\n        float4 _2191 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2050 + 3;\n        float4 _2196 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2050 + 4;\n        float4 _2201 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2191.xyz;\n        bool _2211 = _2196.z > _2196.x;\n        if (_2211)\n        {\n            float4 param_11 = _2196;\n            float2 param_12 = _2166;\n            float2 param_13 = _2000;\n            float2 param_14 = _2176;\n            float2 param_15 = _2186;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2010 > 0.5) && (_2010 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2237 = fa_dc_to_linear(param_16);\n                float4 _11742 = tx;\n                _11742.x = _2237.x;\n                _11742.y = _2237.y;\n                _11742.z = _2237.z;\n                tx = _11742;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2158 * tex_a) * _2191.w, 0.0, 1.0)));\n        if (_2201.z > _2201.x)\n        {\n            float4 param_17 = _2201;\n            float2 param_18 = _2166;\n            float2 param_19 = _2000;\n            float2 param_20 = _2176;\n            float2 param_21 = _2186;\n            float4 _2281 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2010 > 1.5)\n            {\n                float3 param_22 = _2281.xyz;\n                float3 _2291 = fa_dc_to_srgb(param_22);\n                _2285 = _2291;\n            }\n            else\n            {\n                _2285 = _2281.xyz;\n            }\n            float3 _2300 = (_2285 * 2.0) - float3(1.0);\n            float2 _2305 = _2300.xy * _2055.y;\n            float3 _2327 = (fast::normalize(_2083) * _2305.x) + (fast::normalize(_2090) * _2305.y);\n            float3 _2330 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2330, fast::normalize((_2330 * fast::max(_2300.z, 0.0500000007450580596923828125)) + (_2327 - (_2330 * dot(_2330, _2327)))), float3(fast::clamp(_2158 * (_2211 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8968 = ix < org.x;\n    bool _8977;\n    if (!_8968)\n    {\n        _8977 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8977 = _8968;\n    }\n    bool _8985;\n    if (!_8977)\n    {\n        _8985 = iz < org.y;\n    }\n    else\n    {\n        _8985 = _8977;\n    }\n    bool _8994;\n    if (!_8985)\n    {\n        _8994 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8994 = _8985;\n    }\n    if (_8994)\n    {\n        return 0.0;\n    }\n    int _9004 = ((ix & 31) * 32) + (iz & 31);\n    int _9009 = base + (_9004 >> 2);\n    float4 _9020 = fa_light_tex.read(uint2(int2(_9009 & 1023, _9009 >> 10)), 0);\n    int _9023 = _9004 & 3;\n    float _9027;\n    if (_9023 == 0)\n    {\n        _9027 = _9020.x;\n    }\n    else\n    {\n        float _9035;\n        if (_9023 == 1)\n        {\n            _9035 = _9020.y;\n        }\n        else\n        {\n            float _9043;\n            if (_9023 == 2)\n            {\n                _9043 = _9020.z;\n            }\n            else\n            {\n                _9043 = _9020.w;\n            }\n            _9035 = _9043;\n        }\n        _9027 = _9035;\n    }\n    return float(y < (_9027 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_725.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9073 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9078 = _9073.xz - float2(0.5);\n    float2 _9081 = floor(_9078);\n    float2 _9085 = _9078 - _9081;\n    int _9089 = int(_9081.x);\n    int _9093 = int(_9081.y);\n    int _9097 = int(_725.fa_weather3.x);\n    int2 _9105 = int2(int(_725.fa_weather3.y), int(_725.fa_weather3.z));\n    int param = _9089;\n    int param_1 = _9093;\n    float _9113 = _9073.y;\n    float param_2 = _9113;\n    int param_3 = _9097;\n    int2 param_4 = _9105;\n    int _9121 = _9089 + 1;\n    int param_5 = _9121;\n    int param_6 = _9093;\n    float param_7 = _9113;\n    int param_8 = _9097;\n    int2 param_9 = _9105;\n    int _9135 = _9093 + 1;\n    int param_10 = _9089;\n    int param_11 = _9135;\n    float param_12 = _9113;\n    int param_13 = _9097;\n    int2 param_14 = _9105;\n    int param_15 = _9121;\n    int param_16 = _9135;\n    float param_17 = _9113;\n    int param_18 = _9097;\n    int2 param_19 = _9105;\n    float _9165 = _9085.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9165), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9165), _9085.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _725)\n{\n    return _725.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8755 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8765 = _8755 + float3(dot(_8755, _8755.yzx + float3(33.3300018310546875)));\n    return fract((_8765.x + _8765.y) * _8765.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8779 = floor(p);\n    float2 _8782 = fract(p);\n    float2 _8790 = (_8782 * _8782) * (float2(3.0) - (_8782 * 2.0));\n    float2 _8795 = mod(_8779, float2(period));\n    float2 _8802 = mod(_8779 + float2(1.0), float2(period));\n    float2 param = _8795;\n    float2 param_1 = float2(_8802.x, _8795.y);\n    float _8814 = _8790.x;\n    float2 param_2 = float2(_8795.x, _8802.y);\n    float2 param_3 = _8802;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8814), mix(fa_hash21(param_2), fa_hash21(param_3), _8814), _8790.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _725)\n{\n    float _8857 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8857 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8865 = xz * 3.0;\n    float2 _8871 = mod(floor(_8865), float2(3840.0));\n    float2 param = _8871 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8889 = fract(_8865) - float2(0.5);\n    float2 param_1 = _8871 + float2(3.0);\n    float2 param_2 = _8871 + float2(29.0);\n    float2 _8907 = _8889 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8871 + float2(17.0);\n    float _8919 = fract((_725.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8922 = length(_8907);\n    float _8927 = _8922 - (_8919 * 0.3499999940395355224609375);\n    return (_8907 / float2(fast::max(_8922, 9.9999997473787516355514526367188e-05))) * ((sin(_8927 * 70.0) * (((1.0 - _8919) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8927)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8889.x), abs(_8889.y))))) * _8857);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9181 = fast::clamp(_725.fa_weather.x, 0.0, 1.0);\n    float wet = _9181;\n    float _9185 = fast::clamp(_725.fa_weather.y, 0.0, 1.0);\n    float snow = _9185;\n    float _9189 = fast::clamp(_725.fa_weather.w, 0.0, 1.0);\n    float pud = _9189;\n    if (((_9181 <= 0.0) && (_9185 <= 0.0)) && (_9189 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9207 = 1.0 - fa_shelter(param, _725, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9209 = wet;\n    float _9210 = _9209 * _9207;\n    wet = _9210;\n    float _9212 = snow;\n    float _9213 = _9212 * _9207;\n    snow = _9213;\n    float _9215 = pud;\n    float _9216 = _9215 * _9207;\n    pud = _9216;\n    if (((_9210 <= 0.0) && (_9213 <= 0.0)) && (_9216 <= 0.0))\n    {\n        return;\n    }\n    float3 _9231 = s.normal;\n    float _9235 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9231).y);\n    float _9238 = s.metallic;\n    float _9240 = 1.0 - fast::clamp(_9238, 0.0, 1.0);\n    float _9244 = 1.0 - _9235;\n    float _9245 = wet * _9244;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9245) * _9240));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9245);\n    float _9268 = (0.300000011920928955078125 * _9245) * _9240;\n    if (_9268 > s.clearcoat)\n    {\n        s.clearcoat = _9268;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9281;\n    if (pud > 0.0)\n    {\n        _9281 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9281 = 0.0;\n    }\n    if (_9281 > 0.0)\n    {\n        float2 _9299 = fa_world_pos.xz + fa_weather_origin(_725);\n        float2 param_1 = _9299 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9299 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9332 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9281) * _9244;\n        if (_9332 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9332));\n            float _9347 = fast::clamp(_725.fa_weather2.x, 0.0, 1.0);\n            if (_9347 > 0.0)\n            {\n                float2 param_5 = _9299;\n                float param_6 = _9347;\n                float param_7 = fa_footprint;\n                float2 _9359 = fa_ripples(param_5, param_6, param_7, _725);\n                n += (float3(_9359.x, 0.0, _9359.y) * _9332);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9332));\n            s.metallic *= (1.0 - _9332);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9332);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9332);\n            s.clearcoat = fast::max(s.clearcoat, _9332);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_725.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9235 * 0.949999988079071044921875));\n    s.metallic *= _9244;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9235);\n    s.clearcoat *= _9244;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5050 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5058 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5061 = int(_5050);\n    int _5064 = int(_5058);\n    float _5074 = _5058 - float(_5064);\n    int _5129 = (_5061 * 9) + _5064;\n    int _5149 = ((_5061 + 1) * 9) + _5064;\n    return mix(mix(_5125[_5129], _5125[_5129 + 1], _5074), mix(_5125[_5149], _5125[_5149 + 1], _5074), _5050 - float(_5061));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11550 = false;\n    float _11551 = 1.0;\n    float _11552 = 1.0;\n    float _11553 = 1.0;\n    float _11554 = 0.0;\n    float _11555 = 0.0;\n    float _11556 = 0.0;\n    float _11557 = 0.0;\n    float _11559 = 1.0;\n    bool _11560 = false;\n    float3 _11561 = float3(0.0);\n    float _11562 = 1.0;\n    float _11563 = 1.0;\n    float _11564 = 1.0;\n    float _11565 = 0.0;\n    float _11566 = 0.0;\n    float3 _11567 = float3(1.0, 0.0, 0.0);\n    float3 _11568 = float3(0.0, 0.0, 1.0);\n    float _11569 = 1.0;\n    float _11570 = 1.0;\n    bool _11571 = false;\n    float _11572 = 0.0;\n    float3 _11573 = float3(1.0, 0.0, 0.0);\n    float _11574 = 0.0;\n    float _11575 = 0.0;\n    float3 _11576 = float3(1.0);\n    float _11577 = 0.0;\n    float _5209 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5213 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5218 = (_5209 != 1.0) || (_5213 != 1.5);\n    bool _5227;\n    if (!_5218)\n    {\n        _5227 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5227 = _5218;\n    }\n    if (_5227)\n    {\n        float _5235 = (_5213 - 1.0) / (_5213 + 1.0);\n        f0 = mix(fast::min(float3(_5235 * _5235) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5209, s.albedo, float3(metallic));\n        _11551 = mix(_5209, 1.0, metallic);\n        _11550 = true;\n    }\n    float _5262 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5262 > 0.0)\n    {\n        float _5270 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11554 = _5262;\n        _11555 = _5270;\n        float _5277 = _5270 * _5270;\n        _11556 = _5277;\n        _11557 = _5277 * _5277;\n        float _5289 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11559 = _5289;\n        _11552 = 1.0 - (_5262 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5289, 0.0, 1.0), 5.0))));\n        _11550 = true;\n    }\n    float3 _5308 = fast::max(s.sheen_color, float3(0.0));\n    float _5317 = fast::max(_5308.x, fast::max(_5308.y, _5308.z));\n    if (_5317 > 0.0)\n    {\n        float _5325 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11560 = true;\n        _11561 = _5308;\n        _11562 = _5325;\n        _11563 = _5325 * _5325;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5325;\n        float _5342 = fa_sheen_albedo(param, param_1);\n        _11565 = _5342;\n        _11564 = 1.0 - fast::min(_5317 * _5342, 1.0);\n        _11550 = true;\n    }\n    _11553 = _11552 * _11564;\n    float _5361 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5361 != 0.0)\n    {\n        float3 _5376 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5376;\n        if (dot(_5376, _5376) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5392 = t;\n        float3 _5393 = fast::normalize(_5392);\n        t = _5393;\n        float3 _5418 = fast::normalize((_5393 * cos(s.anisotropy_rotation)) + ((cross(n, _5393) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11567 = _5418;\n        _11568 = cross(n, _5418);\n        float _5428 = roughness * roughness;\n        float _5434 = mix(_5428, 1.0, _5361 * _5361);\n        bool _5436 = _5361 > 0.0;\n        _11569 = _5436 ? _5434 : _5428;\n        _11570 = _5436 ? _5428 : _5434;\n        _11566 = _5361;\n        _11550 = true;\n    }\n    float _5453 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5453 > 0.0)\n    {\n        float3 _5468 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5468;\n        if (dot(_5468, _5468) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5483 = t_1;\n        float3 _5484 = fast::normalize(_5483);\n        t_1 = _5484;\n        float3 _5493 = cross(n, _5484) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11573 = fast::normalize((t_1 * s.hair_flow.x) + (_5493 * s.hair_flow.y));\n        }\n        else\n        {\n            _11573 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5493 * sin(s.anisotropy_rotation)));\n        }\n        _11571 = true;\n        _11572 = _5453;\n        _11574 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11575 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11576 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11577 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5453;\n        _11550 = true;\n    }\n    return FaLayers{ short(_11550), _11551, _11552, _11553, _11554, _11555, _11556, _11557, i.world_normal, _11559, short(_11560), _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, short(_11571), _11572, _11573, _11574, _11575, _11576, _11577 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _725, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_725.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4205 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _725)\n{\n    return 1.0 + (3.0 * fast::clamp(_725.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _725, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4861 = (1.0 - _725.fa_rpa_tile.w) - _725.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4866 = _725.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4861 > 0.0005000000237487256526947021484375)\n    {\n        if (_4866)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _725.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _725, fa_env_smp, fa_probe_atlas) * _4861;\n            }\n        }\n        else\n        {\n            amb = _725.fa_ambient.xyz * _4861;\n        }\n    }\n    bool _4917 = _725.fa_rpa_tile.w > 0.0;\n    if (_4917)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _725.fa_rpa_tile.xy;\n            float param_4 = _725.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _725, fa_env_smp, fa_probe_atlas) * _725.fa_rpa_tile.w);\n        }\n    }\n    bool _4948 = _725.fa_rpb_tile.w > 0.0;\n    if (_4948)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _725.fa_rpb_tile.xy;\n            float param_7 = _725.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _725, fa_env_smp, fa_probe_atlas) * _725.fa_rpb_tile.w);\n        }\n    }\n    if ((_4866 || _4917) || _4948)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_725);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4225 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4228 = _4225.x;\n    float _4230 = _4225.z;\n    float2 e = float2(_4228, _4230);\n    if (_4225.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4230)) * ((_4228 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4228)) * ((_4230 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9448 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9453 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9458 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9463 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9466 = _9463.z < 0.5;\n    bool _9474;\n    if (!_9466)\n    {\n        _9474 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9474 = _9466;\n    }\n    if (_9474)\n    {\n        return float3(0.0);\n    }\n    float _9481 = fast::max(_9448.w, 9.9999997473787516355514526367188e-05);\n    float3 _9484 = _9453.xyz;\n    float3 _9488 = _9448.xyz;\n    float3 _9492 = (fa_world_pos - _9488) / float3(_9481);\n    float3 _9501 = fast::min(_9492 + float3(0.5), (_9484 - float3(0.5)) - _9492);\n    float _9510 = fast::min(_9501.x, fast::min(_9501.y, _9501.z));\n    if (!(_9510 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9525 = _9484 - float3(1.0);\n    float3 _9526 = fast::clamp(_9492, float3(0.0), _9525);\n    float3 _9534 = fast::min(floor(_9526), fast::max(_9484 - float3(2.0), float3(0.0)));\n    float3 _9538 = _9526 - _9534;\n    float3 _9549 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9481));\n    int _9554 = int(_9458.y + 0.5);\n    float _9559 = 0.3257350027561187744140625 * n.y;\n    float _9563 = 0.3257350027561187744140625 * n.z;\n    float _9567 = 0.3257350027561187744140625 * n.x;\n    float _9574 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9581 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9590 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9597 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9610 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9617 = 8 + int(_9463.w);\n    float _9644;\n    float _9657;\n    float _9671;\n    for (int k = 0; k < _9617; k++)\n    {\n        float _9630 = float(k & 1);\n        float _9634 = float((k >> 1) & 1);\n        float _9638 = float((k >> 2) & 1);\n        if (_9630 > 0.5)\n        {\n            _9644 = _9538.x;\n        }\n        else\n        {\n            _9644 = 1.0 - _9538.x;\n        }\n        if (_9634 > 0.5)\n        {\n            _9657 = _9538.y;\n        }\n        else\n        {\n            _9657 = 1.0 - _9538.y;\n        }\n        if (_9638 > 0.5)\n        {\n            _9671 = _9538.z;\n        }\n        else\n        {\n            _9671 = 1.0 - _9538.z;\n        }\n        float _9681 = (_9644 * _9657) * _9671;\n        if (!(_9681 > 0.0))\n        {\n            continue;\n        }\n        float3 _9694 = fast::min(_9534 + float3(_9630, _9634, _9638), _9525);\n        int _9714 = int(((_9458.x + _9694.x) + (_9453.x * (_9694.y + (_9453.y * _9694.z)))) + 0.5);\n        float2 _9729 = float2(float(_9714 % _9554) * 10.0, 1024.0 + (float(_9714 / _9554) * 11.0));\n        float2 param_4 = _9729 + float2(9.5, 10.5);\n        float4 _9737 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9740 = _9737.y < 0.5;\n        bool _9749;\n        if (!_9740)\n        {\n            _9749 = _9737.x > _9463.y;\n        }\n        else\n        {\n            _9749 = _9740;\n        }\n        if (_9749)\n        {\n            continue;\n        }\n        float3 _9761 = _9549 - (_9488 + (_9694 * _9481));\n        float _9764 = length(_9761);\n        float3 _9770 = _9761 / float3(fast::max(_9764, 9.9999997473787516355514526367188e-05));\n        float _9780 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9770, n) + 1.0) * 0.5);\n        float w = _9681 * (_9780 * _9780);\n        float3 param_5 = _9770;\n        float2 param_6 = (_9729 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9799 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9806 = _9764 / fast::max(_9458.z, 9.9999997473787516355514526367188e-05);\n        float _9809 = _9799.x;\n        if (_9806 > _9809)\n        {\n            float _9822 = fast::max(_9799.y - (_9809 * _9809), 0.0);\n            float _9827 = _9806 - _9809;\n            float _9836 = _9822 / fast::max(_9822 + (_9827 * _9827), 9.9999999600419720025001879548654e-13);\n            w *= ((_9836 * _9836) * _9836);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9729 + float2(0.5, 10.5);\n        float2 param_8 = _9729 + float2(1.5, 10.5);\n        float2 param_9 = _9729 + float2(2.5, 10.5);\n        float2 param_10 = _9729 + float2(3.5, 10.5);\n        float2 param_11 = _9729 + float2(4.5, 10.5);\n        float2 param_12 = _9729 + float2(5.5, 10.5);\n        float2 param_13 = _9729 + float2(6.5, 10.5);\n        float2 param_14 = _9729 + float2(7.5, 10.5);\n        float2 param_15 = _9729 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9559)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9563)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9567)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9574)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9581)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9590)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9597)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9610)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9510 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9960;\n    if (_725.fa_gi.z > 0.5)\n    {\n        _9960 = _9463.x;\n    }\n    else\n    {\n        _9960 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9458.w * _9960);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _9981 = _725.fa_stereo_px.x > 0.0;\n    bool _9989;\n    if (_9981)\n    {\n        _9989 = gl_FragCoord.x >= _725.fa_stereo_px.x;\n    }\n    else\n    {\n        _9989 = _9981;\n    }\n    float4 _9990;\n    if (_9989)\n    {\n        _9990 = _725.fa_camera_pos_r;\n    }\n    else\n    {\n        _9990 = _725.fa_camera_pos;\n    }\n    float3 _10002 = fast::normalize(_9990.xyz - fa_world_pos);\n    int _10007 = int(_725.fa_gi.x + 0.5);\n    int _10012 = int(_725.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10012) && (k < 8); k++)\n    {\n        int param = _10007 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10002;\n        float3 _10037 = fa_gi_grid(param, param_1, param_2, param_3, _725, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10042 = param_3 * left;\n        acc += (_10037 * _10042);\n        left -= _10042;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_725.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10071 = fa_gi_light(param, param_1, _725, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _10071;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _725, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_725.fa_gi_px.x > 0.5)\n    {\n        float4 _10113 = float4(fa_world_pos, 1.0);\n        float2 _10132 = float2(dot(_725.fa_ct_vpx, _10113), dot(_725.fa_ct_vpy, _10113)) / float2(fast::max(dot(_725.fa_ct_vpw, _10113), 9.9999997473787516355514526367188e-05));\n        float _10141;\n        if (_725.fa_ct_a.y > 0.5)\n        {\n            _10141 = (_10132.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10141 = 0.5 - (_10132.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10132.x * 0.5) + 0.5, _10141) * _725.fa_ct_a.zw), int2(0), int2(_725.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_725.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _725.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _725, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_725.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _725, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_725.fa_cl_info.x) + int(_725.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _725, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _725)\n{\n    return li * ((_725.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _725) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7041;\n    if (fa_lm.z > 0.5)\n    {\n        _7041 = 0.0;\n    }\n    else\n    {\n        _7041 = 1.0 - fast::clamp(_725.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _7052 = _7041 < 1.0;\n    bool _7058;\n    if (_7052)\n    {\n        int param = li;\n        _7058 = fa_light_baked(param, _725, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _7058 = _7052;\n    }\n    return _7058 ? _7041 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _725) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _725);\n    float3 _7277 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7283;\n    if (fa_light_type(param_2, _725, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7283 = fast::normalize(_7277);\n    }\n    else\n    {\n        _7283 = fast::normalize(_7277 - world_pos);\n    }\n    float3 _7298;\n    if (dot(gn, _7283) < 0.0)\n    {\n        _7298 = -gn;\n    }\n    else\n    {\n        _7298 = gn;\n    }\n    return _7298;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _911 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _924 = (c - (ru * hx)) - p;\n        float3 _930 = ru * (2.0 * hx);\n        float _936 = fast::max(dot(_930, _930), 9.9999999392252902907785028219223e-09);\n        float _940 = dot(_924, _930);\n        float t = fast::clamp((-_940) / _936, 0.0, 1.0);\n        if (_911)\n        {\n            float _955 = dot(r, _930);\n            float _961 = _936 - (_955 * _955);\n            if (abs(_961) > (9.9999997473787516355514526367188e-06 * _936))\n            {\n                t = fast::clamp(((dot(r, _924) * _955) - _940) / _961, 0.0, 1.0);\n            }\n        }\n        return (p + _924) + (_930 * t);\n    }\n    float3 q = p;\n    float _993 = dot(r, axis);\n    bool _1001;\n    if (_911)\n    {\n        _1001 = abs(_993) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1001 = _911;\n    }\n    if (_1001)\n    {\n        float _1011 = dot(c - p, axis) / _993;\n        if (_1011 > 0.0)\n        {\n            q = p + (r * _1011);\n        }\n    }\n    float3 _1024 = q - c;\n    float2 xy = float2(dot(_1024, ru), dot(_1024, uu));\n    if (shape > 0.5)\n    {\n        float _1039 = length(xy);\n        if (_1039 > hx)\n        {\n            xy *= (hx / _1039);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _702;\n        if (_679 >= _675.z)\n        {\n            _702 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _702 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _702;\n    }\n    return _689;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _831 = dot(d, right);\n    float _835 = dot(d, up);\n    float _846;\n    if (((_831 * _831) + (_835 * _835)) > 1.0000000133514319600180897396058e-10)\n    {\n        _846 = precise::atan2(_835, _831) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _846 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_846 - floor(_846)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1077 = fa_light_base(param, _725);\n    bool _1081 = _725.fa_ambient.w > 4.5;\n    int param_1 = _1077;\n    float4 _1085 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1077 + 1;\n    float4 _1090 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1093 = _1090.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1103 = _1081 && (_1093 > 2.5);\n    fa_light_is_area = _1103;\n    bool _1105 = _1093 < 0.5;\n    float3 l;\n    if (_1105)\n    {\n        l = fast::normalize(_1085.xyz);\n        if (_1081)\n        {\n            int param_3 = _1077 + 6;\n            float4 _1119 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1119.z > 0.5)\n            {\n                int param_4 = _1077 + 4;\n                float4 _1129 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1077 + 5;\n                float4 _1134 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1119.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1129.xyz) * _1129.w, (-dot(world_pos, _1134.xyz)) * _1134.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1164 = _1085.xyz;\n        float3 _1166 = _1164 - world_pos;\n        float3 to_light = _1166;\n        float _1169 = length(_1166);\n        float reach = _1169;\n        bool front = true;\n        if (_1103)\n        {\n            int param_8 = _1077 + 7;\n            reach = fast::max(_1169 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1077 + 4;\n            float4 _1193 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1077 + 5;\n            float4 _1198 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1077 + 6;\n            float4 _1203 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1204 = _1203.w;\n            int param_12 = _1077 + 2;\n            float3 _1211 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1213 = _1204 > 1.5;\n            bool _1221;\n            if (!_1213)\n            {\n                _1221 = dot(_1211, to_light) < 0.0;\n            }\n            else\n            {\n                _1221 = _1213;\n            }\n            front = _1221;\n            float3 r = float3(0.0);\n            bool _1228 = _725.fa_stereo_px.x > 0.0;\n            bool _1239;\n            if (_1228)\n            {\n                _1239 = gl_FragCoord.x >= _725.fa_stereo_px.x;\n            }\n            else\n            {\n                _1239 = _1228;\n            }\n            float4 _1240;\n            if (_1239)\n            {\n                _1240 = _725.fa_camera_pos_r;\n            }\n            else\n            {\n                _1240 = _725.fa_camera_pos;\n            }\n            float3 _1253 = _1240.xyz - world_pos;\n            bool _1257 = dot(n, n) > 0.5;\n            bool _1265;\n            if (_1257)\n            {\n                _1265 = dot(_1253, _1253) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1265 = _1257;\n            }\n            if (_1265)\n            {\n                r = reflect(-fast::normalize(_1253), fast::normalize(n));\n            }\n            float3 param_13 = _1164;\n            float3 param_14 = _1211;\n            float3 param_15 = _1193.xyz;\n            float3 param_16 = _1198.xyz;\n            float param_17 = _1193.w;\n            float param_18 = _1198.w;\n            float param_19 = _1204;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1301 = length(to_light);\n        dist = _1301;\n        l = to_light / float3(fast::max(_1301, 9.9999997473787516355514526367188e-05));\n        float _1315 = reach / fast::max(_1085.w, 0.001000000047497451305389404296875);\n        float _1321 = fast::clamp(1.0 - (_1315 * _1315), 0.0, 1.0);\n        float _1323;\n        if (front)\n        {\n            _1323 = _1321 * _1321;\n        }\n        else\n        {\n            _1323 = 0.0;\n        }\n        atten = _1323;\n        bool _1334 = _1093 < 2.5;\n        if ((_1093 > 1.5) && _1334)\n        {\n            int param_22 = _1077 + 2;\n            float4 _1342 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1352 = _1342.w;\n            int param_23 = _1077 + 3;\n            float4 _1357 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1358 = _1357.x;\n            float cos_inner = _1358;\n            if (_1358 > 1.5)\n            {\n                cos_inner = mix(_1352, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1352, cos_inner, dot(-l, fast::normalize(_1342.xyz)));\n        }\n        if (_1081 && (_1093 < 1.5))\n        {\n            int param_24 = _1077 + 6;\n            float4 _1382 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1382.z > 0.5)\n            {\n                float3 _1390 = -to_light;\n                int param_25 = _1077 + 4;\n                int param_26 = _1077 + 5;\n                float3 _1404 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1408 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1417 = float3(dot(_1390, _1404), dot(_1390, _1408), dot(_1390, cross(_1404, _1408)));\n                float3 param_27 = _1417;\n                int _1421 = fa_cube_face(param_27);\n                int param_28 = _1421;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1448 = float2(dot(_1417, cross(param_29, param_30)), dot(_1417, param_30)) / float2(fast::max(dot(_1417, param_29), 9.9999997473787516355514526367188e-05));\n                int _1452 = _1421 / 3;\n                float2 param_31 = _1382.xy + (float2(float(_1421 - (_1452 * 3)), float(_1452)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1448.x), 0.5 - (0.5 * _1448.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1077 + 7;\n            float4 _1482 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1482.z > 0.5)\n            {\n                int param_34 = _1077 + 2;\n                int param_35 = _1077 + 4;\n                int param_36 = _1077 + 5;\n                float2 param_37 = _1482.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1081 && _1334)\n            {\n                int param_42 = _1077 + 6;\n                float4 _1529 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1077 + 7;\n                float4 _1534 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1537 = _1529.z > 0.5;\n                bool _1544;\n                if (!_1537)\n                {\n                    _1544 = _1534.z > 0.5;\n                }\n                else\n                {\n                    _1544 = _1537;\n                }\n                if (_1544)\n                {\n                    int param_44 = _1077 + 2;\n                    float4 _1551 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1555 = fast::normalize(_1551.xyz);\n                    int param_45 = _1077 + 4;\n                    float4 _1560 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1077 + 5;\n                    float4 _1565 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1537)\n                    {\n                        float3 _1573 = -to_light;\n                        float _1580 = _1551.w;\n                        float _1596 = 0.5 / fast::max(dot(_1573, _1555) * (sqrt(fast::max(1.0 - (_1580 * _1580), 0.0)) / fast::max(_1580, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1529.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1573, _1560.xyz) * _1596), 0.5 - (dot(_1573, _1565.xyz) * _1596));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1534.z > 0.5)\n                    {\n                        float2 param_49 = _1534.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1555;\n                        float3 param_52 = _1560.xyz;\n                        float3 param_53 = _1565.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11538 = _1090.xyz * atten;\n    if (_1081)\n    {\n        _11538 *= fa_light_tint;\n    }\n    int _1665;\n    if (_1105)\n    {\n        _1665 = 0;\n    }\n    else\n    {\n        _1665 = ((_1093 > 1.5) && (_1093 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11538, atten, 1.0, dist, _1665 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2419)\n{\n    float _2409;\n    if (i == 0)\n    {\n        _2409 = _2419.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = _2419.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = _2419.fa_shadow_split.z;\n            }\n            else\n            {\n                _2433 = _2419.fa_shadow_split.w;\n            }\n            _2425 = _2433;\n        }\n        _2409 = _2425;\n    }\n    return _2409;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2470;\n    if (conv.x < 0.5)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _725, thread float4& gl_FragCoord)\n{\n    float _2370;\n    if (gl_FragCoord.x >= _725.fa_stereo_px.x)\n    {\n        _2370 = _725.fa_stereo_px.x;\n    }\n    else\n    {\n        _2370 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2370, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2516 = fa_shadow_noise(_725, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2522 = float2(cos(_2516), sin(_2516));\n    float2 dir = _2522;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0)\n        {\n            _2531 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2550 = fast::clamp((_2531 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2569 = sqrt((float(i) + 0.5) * 0.0625) * _2550;\n            float2 param_3 = uv + (dir * (_2419.fa_shadow_bias.zw * _2569));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2583 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2583 < (zr - (_2569 * plane)))\n            {\n                sum += _2583;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2611 = sum / cnt;\n        float _2621;\n        if (k < 0.0)\n        {\n            _2621 = (-k) / fast::max(_2611, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2621 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2611, 0.0) * unit) * _2621) / texel_m, 1.5, 16.0);\n        dir = _2522;\n    }\n    float lit = 0.0;\n    int _2647 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2647; i_1++)\n    {\n        float _2666 = sqrt((float(i_1) + 0.5) / float(_2647)) * radius;\n        float2 param_7 = uv + (dir * (_2419.fa_shadow_bias.zw * _2666));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2666 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2647);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex)\n{\n    float _2712 = fast::max(_2419.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2717 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2723 = sqrt(1.0 - (_2717 * _2717));\n    float _2731 = fast::min(_2723 / fast::max(_2717, 0.20000000298023223876953125), 4.0);\n    float _2736;\n    if (_2419.fa_shadow_bias.y > 0.0)\n    {\n        _2736 = _2419.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2736 = 1.5 * _2419.fa_shadow_info[ci].x;\n    }\n    float4 _2761 = _2419.fa_shadow_mat[ci] * float4(world + (n * (_2736 * _2723)), 1.0);\n    float _2768 = _2761.x;\n    bool _2771 = _2768 < _2419.fa_shadow_rect[ci].x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2419.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2761.y < _2419.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2761.y > _2419.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2805;\n    if (!_2798)\n    {\n        _2805 = _2761.z > 1.0;\n    }\n    else\n    {\n        _2805 = _2798;\n    }\n    if (_2805)\n    {\n        return -1.0;\n    }\n    float _2813;\n    if (_2419.fa_shadow_bias.x > 0.0)\n    {\n        _2813 = _2419.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2813 = 1.5 * _2419.fa_shadow_info[ci].x;\n    }\n    float2 param = _2761.xy;\n    float4 param_1 = _2419.fa_shadow_rect[ci];\n    float param_2 = _2761.z - ((_2813 * (1.0 + (0.5 * _2731))) / _2712);\n    float param_3 = _2419.fa_shadow_info[ci].x;\n    float param_4 = _2712;\n    float param_5 = _2712 * 0.25;\n    float param_6 = ((_2419.fa_shadow_info[ci].x * fast::min(_2731, 3.0)) * 0.5) / _2712;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2419.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2419.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _725, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex)\n{\n    if (_725.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3191 = int(_2419.fa_shadow_cfg.x + 0.5);\n    if (_3191 < 1)\n    {\n        return 1.0;\n    }\n    float _3206 = dot(world - _2419.fa_shadow_eye.xyz, _2419.fa_shadow_fwd.xyz);\n    int param = _3191 - 1;\n    if (_3206 > fa_shadow_split_at(param, _2419))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3218 = _3191 > 1;\n    bool _3225;\n    if (_3218)\n    {\n        _3225 = _3206 > _2419.fa_shadow_split.x;\n    }\n    else\n    {\n        _3225 = _3218;\n    }\n    if (_3225)\n    {\n        ci = 1;\n    }\n    bool _3229 = _3191 > 2;\n    bool _3236;\n    if (_3229)\n    {\n        _3236 = _3206 > _2419.fa_shadow_split.y;\n    }\n    else\n    {\n        _3236 = _3229;\n    }\n    if (_3236)\n    {\n        ci = 2;\n    }\n    bool _3240 = _3191 > 3;\n    bool _3247;\n    if (_3240)\n    {\n        _3247 = _3206 > _2419.fa_shadow_split.z;\n    }\n    else\n    {\n        _3247 = _3240;\n    }\n    if (_3247)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3258 = min(_3191, 4);\n    float _3299;\n    for (int c = ci; c < _3258; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3278 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _725, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3278;\n            break;\n        }\n        if (_3278 < 0.0)\n        {\n            continue;\n        }\n        s = _3278;\n        ci = c;\n        if (_2419.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3299 = fa_shadow_split_at(param_5, _2419);\n            }\n            else\n            {\n                _3299 = _2419.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3318 = _2419.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2419) - _3299, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3206 - (fa_shadow_split_at(param_7, _2419) - _3318)) / _3318, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3350;\n        if ((ci + 1) < _3191)\n        {\n            _3350 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3350 = 1.0;\n        }\n        s = mix(s, _3350, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    bool tinted = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _3477 = _725.fa_ct_b.y > 0.5;\n    bool _3483;\n    if (_3477)\n    {\n        _3483 = _725.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3483 = _3477;\n    }\n    if (_3483)\n    {\n        float _3497 = dot(_725.fa_ct_fwd.xyz, fa_world_pos) + _725.fa_ct_fwd.w;\n        float4 _3505 = float4(fa_world_pos, 1.0);\n        float _3511 = dot(_725.fa_ct_vpw, _3505);\n        if (_3511 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3530 = float2(dot(_725.fa_ct_vpx, _3505), dot(_725.fa_ct_vpy, _3505)) / float2(_3511);\n            float _3535 = (_3530.x * 0.5) + 0.5;\n            float _3539;\n            if (_725.fa_ct_a.y > 0.5)\n            {\n                _3539 = (_3530.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3539 = 0.5 - (_3530.y * 0.5);\n            }\n            bool _3555 = _3535 >= 0.0;\n            bool _3561;\n            if (_3555)\n            {\n                _3561 = _3535 < 1.0;\n            }\n            else\n            {\n                _3561 = _3555;\n            }\n            bool _3567;\n            if (_3561)\n            {\n                _3567 = _3539 >= 0.0;\n            }\n            else\n            {\n                _3567 = _3561;\n            }\n            bool _3573;\n            if (_3567)\n            {\n                _3573 = _3539 < 1.0;\n            }\n            else\n            {\n                _3573 = _3567;\n            }\n            if (_3573)\n            {\n                int2 _3589 = clamp(int2(float2(_3535, _3539) * _725.fa_ct_a.zw), int2(0), int2(_725.fa_ct_a.zw) - int2(1));\n                float4 _3597 = fa_screen_tex.read(uint2(_3589), 0);\n                bool _3600 = _3597.w > 0.5;\n                bool _3616;\n                if (_3600)\n                {\n                    _3616 = abs(_3497 - _3597.x) <= (((0.00200000009499490261077880859375 * _3497) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3616 = _3600;\n                }\n                if (_3616)\n                {\n                    rt_hit = true;\n                    rt_vis = _3597.y;\n                    if (_725.fa_ct_b.y > 1.5)\n                    {\n                        float4 _3636 = fa_screen_tex.read(uint2((_3589 + int2(int(_725.fa_ct_a.z), 0))), 0);\n                        float _3637 = _3636.x;\n                        if (_3637 < 16777214.0)\n                        {\n                            tinted = true;\n                            float param = _3637;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3653 = (_725.fa_ct_b.z > 0.5) && (!tinted);\n    if ((!rt_hit) || _3653)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3, _725, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3671;\n        if (_3653)\n        {\n            _3671 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3671 = rt_vis;\n        }\n        return _3671;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3689 = clamp(p, int2(0), size - int2(1));\n    float4 _3696 = fa_screen_tex.read(uint2(_3689), 0);\n    bool _3699 = _3696.w > 0.5;\n    bool _3709;\n    if (_3699)\n    {\n        _3709 = abs(d - _3696.x) <= tol;\n    }\n    else\n    {\n        _3709 = _3699;\n    }\n    if (_3709)\n    {\n        best = fast::min(best, mod(floor(_3696.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3689;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex)\n{\n    bool _2871 = _725.fa_pbr.z < 0.5;\n    bool _2878;\n    if (!_2871)\n    {\n        _2878 = _2419.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2878 = _2871;\n    }\n    if (_2878)\n    {\n        return 1.0;\n    }\n    int param = (int(_2419.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2891 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2892 = _2891.x;\n    if (_2892 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2901 = int(_2892 + 0.5);\n    int param_1 = _2901;\n    float4 _2905 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2901 + 1;\n    float4 _2910 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2913 = _2905.y;\n    if (_2913 > 0.0)\n    {\n        float _2930 = 1.0 - smoothstep(0.75 * _2913, _2913, length(world - _2419.fa_shadow_eye.xyz));\n        fade = _2930;\n        if (_2930 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2905.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2954 = (_2901 + 2) + (face * 6);\n    int param_4 = _2954;\n    int param_5 = _2954 + 1;\n    int param_6 = _2954 + 3;\n    float4 _2968 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2954 + 4;\n    float4 _2973 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2954 + 5;\n    float4 _2978 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2990 = _2978.x * fast::max(dot(_2968, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2995 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3018 = fast::clamp(dot(n, _2968.xyz), -1.0, 1.0);\n    float _3037 = fast::min(sqrt(1.0 - (_3018 * _3018)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2968, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3040 = _2910.y;\n    float _3042;\n    if (_3040 > 0.0)\n    {\n        _3042 = _3040;\n    }\n    else\n    {\n        _3042 = 1.5 * _2990;\n    }\n    float4 _3062 = float4(world + (n * (_3042 * sqrt(1.0 - (_2995 * _2995)))), 1.0);\n    float _3066 = dot(_2968, _3062);\n    float _3069 = _2978.y;\n    if (_3066 < _3069)\n    {\n        return 1.0;\n    }\n    float2 _3084 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3062), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3062)) / float2(_3066);\n    float _3086 = _3084.x;\n    bool _3089 = _3086 < _2973.x;\n    bool _3098;\n    if (!_3089)\n    {\n        _3098 = _3086 > _2973.z;\n    }\n    else\n    {\n        _3098 = _3089;\n    }\n    bool _3107;\n    if (!_3098)\n    {\n        _3107 = _3084.y < _2973.y;\n    }\n    else\n    {\n        _3107 = _3098;\n    }\n    bool _3116;\n    if (!_3107)\n    {\n        _3116 = _3084.y > _2973.w;\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        return 1.0;\n    }\n    float _3122 = _2910.x;\n    float _3124;\n    if (_3122 > 0.0)\n    {\n        _3124 = _3122;\n    }\n    else\n    {\n        _3124 = 1.5 * _2990;\n    }\n    float2 param_9 = _3084;\n    float4 param_10 = _2973;\n    float param_11 = _3066 - (_3124 * (1.0 + (0.5 * _3037)));\n    float param_12 = _2990;\n    float param_13 = 1.0;\n    float param_14 = _2978.z * 0.25;\n    float param_15 = (_2990 * fast::min(_3037, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3069, _2978.z);\n    int param_17 = int(_2905.z + 0.5);\n    float param_18 = _2905.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _725, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool tinted = false;\n    fa_rt_tint = float3(1.0);\n    bool _3730 = _725.fa_ct_b.w > 0.5;\n    bool _3736;\n    if (_3730)\n    {\n        _3736 = _725.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3736 = _3730;\n    }\n    bool _3742;\n    if (_3736)\n    {\n        _3742 = _2419.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3742 = _3736;\n    }\n    if (_3742)\n    {\n        int param = (int(_2419.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3754 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3755 = _3754.z;\n        if (_3755 > 0.5)\n        {\n            traced = true;\n            float _3768 = dot(_725.fa_ct_fwd.xyz, world) + _725.fa_ct_fwd.w;\n            float _3774 = ((0.00200000009499490261077880859375 * _3768) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3780 = float4(world, 1.0);\n            float _3785 = dot(_725.fa_ct_vpw, _3780);\n            if (_3785 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3802 = float2(dot(_725.fa_ct_vpx, _3780), dot(_725.fa_ct_vpy, _3780)) / float2(_3785);\n                float _3807 = (_3802.x * 0.5) + 0.5;\n                float _3811;\n                if (_725.fa_ct_a.y > 0.5)\n                {\n                    _3811 = (_3802.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3811 = 0.5 - (_3802.y * 0.5);\n                }\n                bool _3827 = _3807 >= 0.0;\n                bool _3833;\n                if (_3827)\n                {\n                    _3833 = _3807 < 1.0;\n                }\n                else\n                {\n                    _3833 = _3827;\n                }\n                bool _3839;\n                if (_3833)\n                {\n                    _3839 = _3811 >= 0.0;\n                }\n                else\n                {\n                    _3839 = _3833;\n                }\n                bool _3845;\n                if (_3839)\n                {\n                    _3845 = _3811 < 1.0;\n                }\n                else\n                {\n                    _3845 = _3839;\n                }\n                if (_3845)\n                {\n                    int2 _3852 = int2(_725.fa_ct_a.zw);\n                    int2 _3863 = clamp(int2(float2(_3807, _3811) * _725.fa_ct_a.zw), int2(0), _3852 - int2(1));\n                    bool _3866 = _3755 < 1.5;\n                    float _3867;\n                    if (_3866)\n                    {\n                        _3867 = 1.0;\n                    }\n                    else\n                    {\n                        _3867 = (_3755 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3881 = fa_screen_tex.read(uint2(_3863), 0);\n                    bool _3884 = _3881.w > 0.5;\n                    bool _3894;\n                    if (_3884)\n                    {\n                        _3894 = abs(_3768 - _3881.x) <= _3774;\n                    }\n                    else\n                    {\n                        _3894 = _3884;\n                    }\n                    if (_3894)\n                    {\n                        best = mod(floor(_3881.z / _3867), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _3863;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3863 + int2(-1);\n                        int2 param_2 = _3852;\n                        float param_3 = _3768;\n                        float param_4 = _3774;\n                        float param_5 = _3867;\n                        float param_6 = best;\n                        float _3921 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3921;\n                        int2 param_7 = _3863 + int2(0, -1);\n                        int2 param_8 = _3852;\n                        float param_9 = _3768;\n                        float param_10 = _3774;\n                        float param_11 = _3867;\n                        float param_12 = _3921;\n                        float _3936 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3936;\n                        int2 param_13 = _3863 + int2(1, -1);\n                        int2 param_14 = _3852;\n                        float param_15 = _3768;\n                        float param_16 = _3774;\n                        float param_17 = _3867;\n                        float param_18 = _3936;\n                        float _3951 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3951;\n                        int2 param_19 = _3863 + int2(-1, 0);\n                        int2 param_20 = _3852;\n                        float param_21 = _3768;\n                        float param_22 = _3774;\n                        float param_23 = _3867;\n                        float param_24 = _3951;\n                        float _3966 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3966;\n                        int2 param_25 = _3863 + int2(1, 0);\n                        int2 param_26 = _3852;\n                        float param_27 = _3768;\n                        float param_28 = _3774;\n                        float param_29 = _3867;\n                        float param_30 = _3966;\n                        float _3981 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3981;\n                        int2 param_31 = _3863 + int2(-1, 1);\n                        int2 param_32 = _3852;\n                        float param_33 = _3768;\n                        float param_34 = _3774;\n                        float param_35 = _3867;\n                        float param_36 = _3981;\n                        float _3996 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3996;\n                        int2 param_37 = _3863 + int2(0, 1);\n                        int2 param_38 = _3852;\n                        float param_39 = _3768;\n                        float param_40 = _3774;\n                        float param_41 = _3867;\n                        float param_42 = _3996;\n                        float _4011 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4011;\n                        int2 param_43 = _3863 + int2(1);\n                        int2 param_44 = _3852;\n                        float param_45 = _3768;\n                        float param_46 = _3774;\n                        float param_47 = _3867;\n                        float param_48 = _4011;\n                        float _4026 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4026;\n                    }\n                    if ((_725.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _4045 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_3852.x, 0))), 0);\n                        float _4049;\n                        if (_3866)\n                        {\n                            _4049 = _4045.y;\n                        }\n                        else\n                        {\n                            float _4057;\n                            if (_3755 < 2.5)\n                            {\n                                _4057 = _4045.z;\n                            }\n                            else\n                            {\n                                _4057 = _4045.w;\n                            }\n                            _4049 = _4057;\n                        }\n                        if (_4049 < 16777214.0)\n                        {\n                            tinted = true;\n                            float param_49 = _4049;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4076 = !traced;\n    bool _4086;\n    if (!_4076)\n    {\n        _4086 = (_725.fa_ct_b.z > 0.5) && (!tinted);\n    }\n    else\n    {\n        _4086 = _4076;\n    }\n    if (_4086)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, _725, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_screen_tex)\n{\n    bool _6238 = _725.fa_ct_a.x < 0.5;\n    bool _6245;\n    if (!_6238)\n    {\n        _6245 = _2419.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6245 = _6238;\n    }\n    if (_6245)\n    {\n        return 1.0;\n    }\n    int param = (int(_2419.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6258 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6259 = _6258.y;\n    float len = _6259;\n    if (_6259 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6269 = _725.fa_stereo_px.x > 0.0;\n    bool _6277;\n    if (_6269)\n    {\n        _6277 = gl_FragCoord.x >= _725.fa_stereo_px.x;\n    }\n    else\n    {\n        _6277 = _6269;\n    }\n    float4 _6278;\n    if (_6277)\n    {\n        _6278 = _725.fa_camera_pos_r;\n    }\n    else\n    {\n        _6278 = _725.fa_camera_pos;\n    }\n    float _6289 = length(world - _6278.xyz);\n    float _6298 = 1.0 - smoothstep(0.5 * _725.fa_ct_b.x, _725.fa_ct_b.x, _6289);\n    if (_6298 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6304 = len;\n    float _6307 = fast::min(_6304, 0.89999997615814208984375 * dist);\n    len = _6307;\n    float _6312 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6289);\n    float _6317 = _6312 + (0.5 * _6307);\n    float3 _6323 = world + (gn * _6312);\n    float _6325 = fa_shadow_noise(_725, gl_FragCoord);\n    float occ = 0.0;\n    float _6386;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6340 = (float(k) + _6325) * 0.083333335816860198974609375;\n        float3 _6348 = _6323 + (l * (_6340 * len));\n        float4 _6354 = float4(_6348, 1.0);\n        float _6359 = dot(_725.fa_ct_vpw, _6354);\n        if (_6359 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6377 = float2(dot(_725.fa_ct_vpx, _6354), dot(_725.fa_ct_vpy, _6354)) / float2(_6359);\n        float _6381 = _6377.x * 0.5;\n        float _6382 = _6381 + 0.5;\n        if (_725.fa_ct_a.y > 0.5)\n        {\n            _6386 = (_6377.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6386 = 0.5 - (_6377.y * 0.5);\n        }\n        bool _6402 = _6382 < 0.0;\n        bool _6409;\n        if (!_6402)\n        {\n            _6409 = _6382 >= 1.0;\n        }\n        else\n        {\n            _6409 = _6402;\n        }\n        bool _6416;\n        if (!_6409)\n        {\n            _6416 = _6386 < 0.0;\n        }\n        else\n        {\n            _6416 = _6409;\n        }\n        bool _6423;\n        if (!_6416)\n        {\n            _6423 = _6386 >= 1.0;\n        }\n        else\n        {\n            _6423 = _6416;\n        }\n        if (_6423)\n        {\n            break;\n        }\n        float4 _6447 = fa_screen_tex.read(uint2(clamp(int2(float2(_6382, _6386) * _725.fa_ct_a.zw), int2(0), int2(_725.fa_ct_a.zw) - int2(1))), 0);\n        if (_6447.w < 0.5)\n        {\n            continue;\n        }\n        float _6465 = (dot(_725.fa_ct_fwd.xyz, _6348) + _725.fa_ct_fwd.w) - _6447.x;\n        if ((_6465 > _6312) && (_6465 < _6317))\n        {\n            occ = fast::max(occ, (1.0 - (_6340 * _6340)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6382, 0.5 - _6381), fast::min(_6386, 1.0 - _6386))));\n        }\n    }\n    return 1.0 - (occ * _6298);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2419, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7126 = fa_baked_keep(param, _725, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7126 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _725, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7152 = fa_light_sample_n(param_2, param_3, param_4, _725, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11621 = _7152.color;\n    float _11622 = _7152.attenuation;\n    float _11623 = _7152.shadow;\n    bool _7155 = _7152.type == 0;\n    if (_7155 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7152.direction;\n        float _7166 = fa_shadow_factor(param_5, param_6, fa_rt_slope, fa_rt_tint, _725, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11623 = _7166;\n        _11621 = (_11621 * _7166) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7179 = _7152.type != 0;\n        bool _7185;\n        if (_7179)\n        {\n            _7185 = _11622 > 0.0;\n        }\n        else\n        {\n            _7185 = _7179;\n        }\n        if (_7185)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _725);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7152.direction;\n            float _7204 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _725, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2419, fa_shadow_tex, fa_screen_tex);\n            _11623 = _7204;\n            _11621 = (_11621 * _7204) * fa_rt_tint;\n        }\n    }\n    bool _7216 = _725.fa_ct_a.x > 0.5;\n    bool _7222;\n    if (_7216)\n    {\n        _7222 = _11622 > 0.0;\n    }\n    else\n    {\n        _7222 = _7216;\n    }\n    if (_7222)\n    {\n        float _7229;\n        if (_7155)\n        {\n            _7229 = 1000000000.0;\n        }\n        else\n        {\n            _7229 = _7152._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7152.direction;\n        float param_18 = _7229;\n        float _7247 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _725, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2419, fa_screen_tex);\n        _11623 *= _7247;\n        _11621 *= _7247;\n    }\n    float _7260 = _11622;\n    float _7261 = _7260 * _7126;\n    _11622 = _7261;\n    float3 _7265 = _11621;\n    float3 _7266 = _7265 * _7126;\n    _11621 = _7266;\n    return LightSample{ _7152.direction, _7266, _7261, _11623, _7152._distance, _7152.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7337 = v - (n * dot(v, n));\n    float3 t = _7337;\n    float _7341 = dot(_7337, _7337);\n    float l2 = _7341;\n    if (_7341 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7351;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7351 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7351 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7351;\n        l2 = dot(_7351, _7351);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7738;\n    if ((j == 0) || (j == 7))\n    {\n        _7738 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7748;\n        if ((j == 3) || (j == 4))\n        {\n            _7748 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7748 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7738 = _7748;\n    }\n    float _7769;\n    if ((j == 1) || (j == 2))\n    {\n        _7769 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7778;\n        if ((j == 5) || (j == 6))\n        {\n            _7778 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7778 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7769 = _7778;\n    }\n    return (pc + (ex * _7738)) + (ey * _7769);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7386 = dot(a, a);\n    float _7390 = dot(b, b);\n    if ((_7386 < 1.0000000195414813782625560981111e-24) || (_7390 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7404 = a * rsqrt(_7386);\n    float3 _7409 = b * rsqrt(_7390);\n    float _7413 = dot(_7404, _7409);\n    float _7416 = abs(_7413);\n    float g = (((((((((((0.0416471660137176513671875 * _7416) - 0.1924748718738555908203125) * _7416) + 0.4179156124591827392578125) * _7416) - 0.616057217121124267578125) * _7416) + 0.777722418308258056640625) * _7416) - 0.999542415142059326171875) * _7416) + 1.570791721343994140625;\n    if (_7413 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7413 * _7413), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7404, _7409) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7473 = a.z > 0.0;\n    bool _7477 = b.z > 0.0;\n    if (_7473 && _7477)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7473 != _7477)\n        {\n            float3 _7512 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7512.z = 0.0;\n            if (_7473)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7512;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7512;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7512;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7512;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7561 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7587 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7613 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7639 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7561;\n    float3 param_1 = _7587;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7587;\n    float3 param_7 = _7613;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7613;\n    float3 param_13 = _7639;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7639;\n    float3 param_19 = _7561;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7807 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7825;\n    for (int k = 0; k < (2 * _7807); k++)\n    {\n        bool _7822 = k >= _7807;\n        if (_7822)\n        {\n            _7825 = k - _7807;\n        }\n        else\n        {\n            _7825 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7807 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7871 = 2 * _7825;\n            int param_4 = _7871 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7871 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7871 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7822));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7919 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7822)\n        {\n            float2 _11896 = sum;\n            _11896.y = _11896.y + _7919;\n            sum = _11896;\n        }\n        else\n        {\n            float2 _11899 = sum;\n            _11899.x = _11899.x + _7919;\n            sum = _11899;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7943 = fa_light_base(param, _725);\n    int param_1 = _7943;\n    int param_2 = _7943 + 1;\n    int param_3 = _7943 + 2;\n    int param_4 = _7943 + 4;\n    float4 _7965 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7943 + 5;\n    float4 _7970 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7943 + 6;\n    float4 _7975 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7976 = _7975.w;\n    float3 _7981 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7983 = _7976 < 1.5;\n    bool _7990;\n    if (_7983)\n    {\n        _7990 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7981) >= 0.0;\n    }\n    else\n    {\n        _7990 = _7983;\n    }\n    if (_7990)\n    {\n        return float3(0.0);\n    }\n    bool _7999 = (_7976 > 0.5) && _7983;\n    float _8003 = _7999 ? 1.0539000034332275390625 : 1.0;\n    float3 _8006 = _7965.xyz;\n    float _8008 = _7965.w;\n    float3 _8014 = _7970.xyz;\n    float _8016 = _7970.w;\n    float3 up = _8014 * (_8016 * _8003);\n    float _8022;\n    if (_7999)\n    {\n        _8022 = (3.1415927410125732421875 * _8008) * _8008;\n    }\n    else\n    {\n        _8022 = (4.0 * _8008) * _8016;\n    }\n    if (_7976 > 1.5)\n    {\n        float3 _8048 = cross(_8006, -_7981);\n        float3 perp = _8048;\n        float _8052 = dot(_8048, _8048);\n        float3 _8055;\n        if (_8052 > 1.0000000133514319600180897396058e-10)\n        {\n            _8055 = perp * rsqrt(_8052);\n        }\n        else\n        {\n            _8055 = _8014;\n        }\n        perp = _8055;\n        up = _8055 * _8016;\n    }\n    float _8076 = fast::max(_8022, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8086 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8086;\n    float3 param_10 = n;\n    float3 param_11 = _7981;\n    float3 param_12 = _8086;\n    float3 param_13 = n;\n    float3 param_14 = _8006 * (_8008 * _8003);\n    float3 param_15 = _8086;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8117 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8117;\n    float2 param_21 = _8117 + float2(64.0, 0.0);\n    float4 _8127 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7976;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8139 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8139.x) + (((f0 * _8127.x) + ((float3(f90) - f0) * _8127.y)) * _8139.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7981, _7981)) + _8076) / _8076) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _725) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5849 = 1.0 / alpha;\n    return ((2.0 + _5849) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5849)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5884 = fast::max(dot(L.nc, l), 0.0);\n    float _5890 = fast::max(dot(L.nc, h), 0.0);\n    float _5899 = ((_5890 * _5890) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5899) * _5899)) * (0.5 / fast::max(mix((2.0 * _5884) * L.coat_ndv, _5884 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5884)) * _5884;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _725, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8176;\n    if (bool(L.sheen_on))\n    {\n        _8176 = L.sheen_scale;\n    }\n    else\n    {\n        _8176 = 1.0;\n    }\n    float3 result = base * (L.keep * _8176);\n    float3 _8189 = fast::normalize(l + v);\n    int param = li;\n    float3 _8200 = fa_light_rgb(param, _725, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8209 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8189), 0.0);\n        float param_3 = _8209;\n        float param_4 = ndv;\n        result += ((L.sheen * _8200) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8209)) * _8209) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8189;\n        float param_8 = fast::max(dot(v, _8189), 0.0);\n        result += (_8200 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5752 = tdh / at;\n    float _5756 = bdh / ab;\n    float _5768 = ((_5752 * _5752) + (_5756 * _5756)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5768) * _5768);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5952 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5956 = fast::max(_5952 * 0.25, 1.0);\n    float _5978 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5982 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5978) * powr(sqrt(fast::max(1.0 - (_5978 * _5978), 0.0)), _5952)) * (_5952 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5982) * powr(sqrt(fast::max(1.0 - (_5982 * _5982), 0.0)), _5956)) * (_5956 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _6029 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _6042 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6108 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6108) * _6108);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_6042 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6029);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6042;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6042 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6029, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6029));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5014 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5017 = _5014.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5017 * _5017, exp2((-9.27999973297119140625) * ndv)) * _5017) + _5014.y)) + _5014.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4445 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4452 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4459 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4465 = dot(bx.xyz, d);\n    float _4469 = dot(by.xyz, d);\n    float _4473 = dot(bz.xyz, d);\n    float _4479;\n    if (_4465 > 9.9999999747524270787835121154785e-07)\n    {\n        _4479 = (1.0 - _4445) / _4465;\n    }\n    else\n    {\n        float _4493;\n        if (_4465 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4493 = ((-1.0) - _4445) / _4465;\n        }\n        else\n        {\n            _4493 = 1000000015047466219876688855040.0;\n        }\n        _4479 = _4493;\n    }\n    float tx = _4479;\n    float _4510;\n    if (_4469 > 9.9999999747524270787835121154785e-07)\n    {\n        _4510 = (1.0 - _4452) / _4469;\n    }\n    else\n    {\n        float _4523;\n        if (_4469 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4523 = ((-1.0) - _4452) / _4469;\n        }\n        else\n        {\n            _4523 = 1000000015047466219876688855040.0;\n        }\n        _4510 = _4523;\n    }\n    float ty = _4510;\n    float _4539;\n    if (_4473 > 9.9999999747524270787835121154785e-07)\n    {\n        _4539 = (1.0 - _4459) / _4473;\n    }\n    else\n    {\n        float _4552;\n        if (_4473 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4552 = ((-1.0) - _4459) / _4473;\n        }\n        else\n        {\n            _4552 = 1000000015047466219876688855040.0;\n        }\n        _4539 = _4552;\n    }\n    float _4564 = tx;\n    float _4567 = (_4564 > 0.0) ? _4564 : 1000000015047466219876688855040.0;\n    tx = _4567;\n    float _4568 = ty;\n    float _4571 = (_4568 > 0.0) ? _4568 : 1000000015047466219876688855040.0;\n    ty = _4571;\n    float _4581 = fast::min(_4567, fast::min(_4571, (_4539 > 0.0) ? _4539 : 1000000015047466219876688855040.0));\n    if (_4581 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4597 = (fa_world_pos + (d * _4581)) - posw.xyz;\n    float3 _4602;\n    if (dot(_4597, _4597) > 1.0000000133514319600180897396058e-10)\n    {\n        _4602 = fast::normalize(_4597);\n    }\n    else\n    {\n        _4602 = d;\n    }\n    return _4602;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4277;\n    if (lv == 0)\n    {\n        _4277 = 0.0;\n    }\n    else\n    {\n        _4277 = res + 2.0;\n    }\n    float _4287;\n    if (lv == 0)\n    {\n        _4287 = 0.0;\n    }\n    else\n    {\n        _4287 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4277, _4287)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4333;\n    if (res > 64.5)\n    {\n        _4333 = 5.0;\n    }\n    else\n    {\n        _4333 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4348 = fast::clamp(rough, 0.0, 1.0) * (_4333 - 1.0);\n    int _4355 = int(fast::min(floor(_4348), _4333 - 2.0));\n    float _4360 = _4348 - float(_4355);\n    float3 param = d;\n    float2 _4364 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4355;\n    float2 param_4 = _4364;\n    float3 _4374 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4360 < 0.00200000009499490261077880859375)\n    {\n        return _4374;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4355 + 1;\n    float2 param_8 = _4364;\n    return mix(_4374, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4360));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _725, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4628 = (1.0 - _725.fa_rpa_tile.w) - _725.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4632 = _4628 > 0.0005000000237487256526947021484375;\n    bool _4639;\n    if (_4632)\n    {\n        _4639 = _725.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4639 = _4632;\n    }\n    if (_4639)\n    {\n        float _4645 = rough * rough;\n        float _4676 = 0.60000002384185791015625 * _4645;\n        outc = mix(mix(_725.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_725.fa_env_horizon.xyz, _725.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4645)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4676, 0.0500000007450580596923828125 + _4676, d.y))), ((_725.fa_env_sky.xyz + _725.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4645 * 0.60000002384185791015625)) * _4628;\n    }\n    float4 _4740;\n    float4 _4761;\n    float4 _4775;\n    float4 _4789;\n    float4 _4803;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _725.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4628;\n        bool _4730;\n        if (_4632)\n        {\n            _4730 = _725.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4730 = _4632;\n        }\n        bool run = _4730;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4740 = _725.fa_rpa_tile;\n            }\n            else\n            {\n                _4740 = _725.fa_rpb_tile;\n            }\n            origin = _4740.xy;\n            res = _4740.z;\n            wgt = _4740.w;\n            run = _4740.w > 0.0;\n            if (t == 1)\n            {\n                _4761 = _725.fa_rpa_pos;\n            }\n            else\n            {\n                _4761 = _725.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4775 = _725.fa_rpa_bx;\n            }\n            else\n            {\n                _4775 = _725.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4789 = _725.fa_rpa_by;\n            }\n            else\n            {\n                _4789 = _725.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4803 = _725.fa_rpa_bz;\n            }\n            else\n            {\n                _4803 = _725.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4761;\n                float4 param_2 = _4775;\n                float4 param_3 = _4789;\n                float4 param_4 = _4803;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_725);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _725, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5572 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5572, _5572) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5572), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5600;\n            if (L.aniso >= 0.0)\n            {\n                _5600 = L.b;\n            }\n            else\n            {\n                _5600 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5600, v), _5600), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5631 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5631.x) + (float3(L.f90) * _5631.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5701 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5701.x) + _5701.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _725, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _725)\n{\n    return fast::max(floor(_725.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _725)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _725).y;\n    }\n    return float2(_725.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6569 = fa_xm_size(param, _725);\n    int param_1 = k;\n    float2 _6573 = fa_xm_origin(param_1, _725);\n    float2 _6579 = (uv * _6569) - float2(0.5);\n    float2 _6582 = fract(_6579);\n    float2 _6585 = floor(_6579);\n    float2 param_2 = _6569;\n    float2 param_3 = _6573;\n    float2 param_4 = _6585;\n    float2 param_5 = _6569;\n    float2 param_6 = _6573;\n    float2 param_7 = _6585 + float2(1.0, 0.0);\n    float2 param_8 = _6569;\n    float2 param_9 = _6573;\n    float2 param_10 = _6585 + float2(0.0, 1.0);\n    float2 param_11 = _6569;\n    float2 param_12 = _6573;\n    float2 param_13 = _6585 + float2(1.0);\n    float3 _6627 = float3(_6582.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6627), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6627), float3(_6582.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6646 = fast::max(_725.fa_tr_b.w - 1.0, 0.0);\n    float _6650 = fast::clamp(lod, 0.0, _6646);\n    int _6654 = int(floor(_6650));\n    int param = _6654;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _725, fa_shadow_smp, fa_screen_tex);\n    float _6664 = float(_6654);\n    float _6665 = _6650 - _6664;\n    bool _6667 = _6665 > 0.001000000047497451305389404296875;\n    bool _6674;\n    if (_6667)\n    {\n        _6674 = _6664 < _6646;\n    }\n    else\n    {\n        _6674 = _6667;\n    }\n    if (_6674)\n    {\n        int param_2 = _6654 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _725, fa_shadow_smp, fa_screen_tex), float3(_6665));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _725, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6700 = fa_env_brdf(param, param_1);\n    float3 _6724 = ((float3(1.0) - fast::clamp((f0 * _6700.x) + (float3(f90) * _6700.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6724;\n    float _6730 = fast::max(s.thickness, 0.0);\n    bool _6735 = _6730 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6735)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6730);\n    }\n    bool _6760 = _725.fa_tr_a.w > 1.5;\n    bool _6766;\n    if (_6760)\n    {\n        _6766 = _725.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6766 = _6760;\n    }\n    bool _6773;\n    if (!_6766)\n    {\n        _6773 = _725.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6773 = _6766;\n    }\n    if (_6773)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6788 = float4(fa_world_pos, 1.0);\n    float _6793 = dot(_725.fa_ct_vpw, _6788);\n    float2 uv0 = float2(0.5);\n    if (_6793 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6811 = float2(dot(_725.fa_ct_vpx, _6788), dot(_725.fa_ct_vpy, _6788)) / float2(_6793);\n        float _6819;\n        if (_725.fa_ct_a.y > 0.5)\n        {\n            _6819 = (_6811.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6819 = 0.5 - (_6811.y * 0.5);\n        }\n        uv0 = float2((_6811.x * 0.5) + 0.5, _6819);\n    }\n    if (_725.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6840 = fa_xm_size(param_2, _725);\n        float2 _6848 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6840);\n        if (fa_screen_tex.read(uint2(int2(_6848)), 0).w > 0.5)\n        {\n            int _6868 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6891 = abs(dx) > _6868;\n                    bool _6899;\n                    if (!_6891)\n                    {\n                        _6899 = abs(dy) > _6868;\n                    }\n                    else\n                    {\n                        _6899 = _6891;\n                    }\n                    if (_6899)\n                    {\n                        continue;\n                    }\n                    float4 _6920 = fa_screen_tex.read(uint2(int2(fast::clamp(_6848 + float2(float(dx), float(dy)), float2(0.0), _6840 - float2(1.0)))), 0);\n                    if (_6920.w > 0.5)\n                    {\n                        acc += _6920.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6724 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6735)\n    {\n        float4 _6968 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6730), 1.0);\n        float _6973 = dot(_725.fa_ct_vpw, _6968);\n        uv = float2(0.5);\n        if (_6973 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6990 = float2(dot(_725.fa_ct_vpx, _6968), dot(_725.fa_ct_vpy, _6968)) / float2(_6973);\n            float _6998;\n            if (_725.fa_ct_a.y > 0.5)\n            {\n                _6998 = (_6990.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6998 = 0.5 - (_6990.y * 0.5);\n            }\n            uv = float2((_6990.x * 0.5) + 0.5, _6998);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_725.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _725, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2419)\n{\n    if (_2419.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3378 = int(_2419.fa_shadow_cfg.x + 0.5);\n    float _3388 = dot(world - _2419.fa_shadow_eye.xyz, _2419.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3393 = _3378 > 0;\n    bool _3402;\n    if (_3393)\n    {\n        int param = _3378 - 1;\n        _3402 = _3388 <= fa_shadow_split_at(param, _2419);\n    }\n    else\n    {\n        _3402 = _3393;\n    }\n    if (_3402)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3408 = _3378 > 1;\n        bool _3415;\n        if (_3408)\n        {\n            _3415 = _3388 > _2419.fa_shadow_split.x;\n        }\n        else\n        {\n            _3415 = _3408;\n        }\n        if (_3415)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3421 = _3378 > 2;\n        bool _3428;\n        if (_3421)\n        {\n            _3428 = _3388 > _2419.fa_shadow_split.y;\n        }\n        else\n        {\n            _3428 = _3421;\n        }\n        if (_3428)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3434 = _3378 > 3;\n        bool _3441;\n        if (_3434)\n        {\n            _3441 = _3388 > _2419.fa_shadow_split.z;\n        }\n        else\n        {\n            _3441 = _3434;\n        }\n        if (_3441)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8332 = int2(frag) & int2(3);\n    int _8335 = _8332.x;\n    int _8338 = _8332.y;\n    int _8339 = _8338 & 1;\n    int _8352 = _8338 >> 1;\n    return (float((4 * ((2 * ((_8335 & 1) ^ _8339)) + _8339)) + ((2 * ((_8335 >> 1) ^ _8352)) + _8352)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _725, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8375 = _725.fa_retro.z > 0.5;\n    if (_8375)\n    {\n        float3 param = c;\n        float3 _8380 = fa_linear_to_srgb(param);\n        c = _8380;\n    }\n    float _8385 = exp2(_725.fa_retro.x) - 1.0;\n    float _8390;\n    if (_725.fa_retro.y > 0.5)\n    {\n        float _8400;\n        if (gl_FragCoord.x >= _725.fa_stereo_px.x)\n        {\n            _8400 = _725.fa_stereo_px.x;\n        }\n        else\n        {\n            _8400 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8400, 0.0);\n        _8390 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8390 = 0.5;\n    }\n    c = floor((c * _8385) + float3(_8390)) / float3(_8385);\n    if (_8375)\n    {\n        float3 param_2 = c;\n        float3 _8430 = fa_srgb_to_linear(param_2);\n        c = _8430;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _725 [[buffer(1)]], constant fa_shadows& _2419 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11142 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11142 = -_11142;\n    }\n    float2 param = in.fa_uv;\n    float2 _10247 = fa_retro_uv(param, _725, gl_FragCoord);\n    float4 _11145 = in.fa_vertex_color;\n    bool _10256 = in.fa_vertex_color.w < (-0.5);\n    if (_10256)\n    {\n        _11145 = float4(1.0);\n    }\n    bool _10264 = _725.fa_stereo_px.x > 0.0;\n    bool _10272;\n    if (_10264)\n    {\n        _10272 = gl_FragCoord.x >= _725.fa_stereo_px.x;\n    }\n    else\n    {\n        _10272 = _10264;\n    }\n    float4 _10273;\n    if (_10272)\n    {\n        _10273 = _725.fa_camera_pos_r;\n    }\n    else\n    {\n        _10273 = _725.fa_camera_pos;\n    }\n    float3 _10285 = fast::normalize(_10273.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _725, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11142, in.fa_world_tangent, _10247, _11145, _10285, short(gl_FrontFacing) };\n    Surface _10293 = fa_standard_surface(param_2, _725, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11173 = _10293.albedo;\n    float _11174 = _10293.alpha;\n    float3 _11175 = _10293.normal;\n    float _11176 = _10293.metallic;\n    float _11177 = _10293.roughness;\n    float _11178 = _10293.occlusion;\n    float3 _11179 = _10293.emission;\n    float _11180 = _10293.clearcoat;\n    float _11181 = _10293.clearcoat_roughness;\n    float3 _11182 = _10293.sheen_color;\n    float _11183 = _10293.sheen_roughness;\n    float _11184 = _10293.anisotropy;\n    float _11185 = _10293.anisotropy_rotation;\n    float _11186 = _10293.specular;\n    float _11187 = _10293.ior;\n    float3 _11188 = _10293.specular_color;\n    float _11189 = _10293.transmission;\n    float _11190 = _10293.thickness;\n    float3 _11191 = _10293.attenuation_color;\n    float _11192 = _10293.attenuation_distance;\n    float _11193 = _10293.hair;\n    float _11194 = _10293.hair_shift;\n    float _11195 = _10293.hair_secondary_shift;\n    float3 _11196 = _10293.hair_secondary_color;\n    float _11197 = _10293.hair_wrap;\n    float2 _11198 = _10293.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11142, in.fa_world_tangent, _10247, _11145, _10285, short(gl_FrontFacing) };\n    Surface param_4 = _10293;\n    surface(param_3, param_4);\n    _11173 = param_4.albedo;\n    _11174 = param_4.alpha;\n    _11175 = param_4.normal;\n    _11176 = param_4.metallic;\n    _11177 = param_4.roughness;\n    _11178 = param_4.occlusion;\n    _11179 = param_4.emission;\n    _11180 = param_4.clearcoat;\n    _11181 = param_4.clearcoat_roughness;\n    _11182 = param_4.sheen_color;\n    _11183 = param_4.sheen_roughness;\n    _11184 = param_4.anisotropy;\n    _11185 = param_4.anisotropy_rotation;\n    _11186 = param_4.specular;\n    _11187 = param_4.ior;\n    _11188 = param_4.specular_color;\n    _11189 = param_4.transmission;\n    _11190 = param_4.thickness;\n    _11191 = param_4.attenuation_color;\n    _11192 = param_4.attenuation_distance;\n    _11193 = param_4.hair;\n    _11194 = param_4.hair_shift;\n    _11195 = param_4.hair_secondary_shift;\n    _11196 = param_4.hair_secondary_color;\n    _11197 = param_4.hair_wrap;\n    _11198 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11142;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _725, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11173 = param_7;\n    _11175 = param_8;\n    if (_725.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197, _11198 };\n        float3 param_10 = _11142;\n        fa_apply_weather(param_9, param_10, fa_footprint, _725, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11173 = param_9.albedo;\n        _11174 = param_9.alpha;\n        _11175 = param_9.normal;\n        _11176 = param_9.metallic;\n        _11177 = param_9.roughness;\n        _11178 = param_9.occlusion;\n        _11179 = param_9.emission;\n        _11180 = param_9.clearcoat;\n        _11181 = param_9.clearcoat_roughness;\n        _11182 = param_9.sheen_color;\n        _11183 = param_9.sheen_roughness;\n        _11184 = param_9.anisotropy;\n        _11185 = param_9.anisotropy_rotation;\n        _11186 = param_9.specular;\n        _11187 = param_9.ior;\n        _11188 = param_9.specular_color;\n        _11189 = param_9.transmission;\n        _11190 = param_9.thickness;\n        _11191 = param_9.attenuation_color;\n        _11192 = param_9.attenuation_distance;\n        _11193 = param_9.hair;\n        _11194 = param_9.hair_shift;\n        _11195 = param_9.hair_secondary_shift;\n        _11196 = param_9.hair_secondary_color;\n        _11197 = param_9.hair_wrap;\n        _11198 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_10256)\n    {\n        float3 _10337;\n        if (_725.fa_retro.z > 0.5)\n        {\n            float3 param_11 = in.fa_vertex_color.xyz;\n            float3 _10343 = fa_srgb_to_linear(param_11);\n            _10337 = _10343;\n        }\n        else\n        {\n            _10337 = in.fa_vertex_color.xyz;\n        }\n        result = _10337;\n    }\n    else\n    {\n        if (_725.fa_emissive.w > 0.5)\n        {\n            result = _11173;\n        }\n        else\n        {\n            float3 _10363 = fast::normalize(_11175);\n            float _10370 = fast::clamp(_11176, 0.0, 1.0);\n            float _10374 = fast::clamp(_11177, 0.0500000007450580596923828125, 1.0);\n            float _10378 = _10374 * _10374;\n            float _10382 = _10378 * _10378;\n            float _10387 = fast::max(dot(_10363, _10285), 9.9999997473787516355514526367188e-05);\n            float _10393 = 1.0 - _10370;\n            float _10394 = fast::clamp(_11189, 0.0, 1.0) * _10393;\n            float3 _10403 = (_11173 * _10393) * (1.0 - _10394);\n            float3 _10410 = mix(float3(0.039999999105930328369140625), _11173, float3(_10370));\n            float3 f0 = _10410;\n            SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _11142, in.fa_world_tangent, _10247, _11145, _10285, short(gl_FrontFacing) };\n            Surface param_13 = Surface{ _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197, _11198 };\n            float3 param_14 = _10363;\n            float3 param_15 = _10285;\n            float param_16 = _10370;\n            float param_17 = _10374;\n            float3 param_18 = _10410;\n            FaLayers _10426 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _10363;\n            float3 lit = (fa_indirect_diffuse(param_19, _725, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10403) * _11178;\n            if (_10426.on)\n            {\n                lit *= _10426.base_scale;\n            }\n            int _10448 = fa_cl_ndir + fa_cl_local;\n            float _10536;\n            for (int ln = 0; ln < _10448; ln++)\n            {\n                int param_20 = ln;\n                int _10461 = fa_cl_light(param_20, _725, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n                int param_21 = _10461;\n                if (fa_baked_keep(param_21, _725, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n                {\n                    continue;\n                }\n                float3 sgn = _11142;\n                bool _10474 = _725.fa_leaf_a.x > 0.0;\n                bool _10481;\n                if (_10474)\n                {\n                    int param_22 = _10461;\n                    _10481 = fa_light_type(param_22, _725, fa_light_tex, fa_shadow_smp) < 2.5;\n                }\n                else\n                {\n                    _10481 = _10474;\n                }\n                if (_10481)\n                {\n                    int param_23 = _10461;\n                    float3 param_24 = in.fa_world_pos;\n                    float3 param_25 = _11142;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _725, fa_light_tex, fa_shadow_smp);\n                }\n                int param_26 = _10461;\n                float3 param_27 = in.fa_world_pos;\n                float3 param_28 = sgn;\n                LightSample _10500 = fa_light_shadowed(param_26, param_27, param_28, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _725, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2419, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n                float _10507 = dot(_10363, _10500.direction);\n                float _10508 = fast::max(_10507, 0.0);\n                float _10514 = _10500.attenuation * _10500.shadow;\n                float3 _10519 = fast::normalize(_10500.direction + _10285);\n                float _10524 = fast::max(dot(_10363, _10519), 0.0);\n                float _10529 = fast::max(dot(_10285, _10519), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_10426.on)\n                    {\n                        _10536 = _10426.f90;\n                    }\n                    else\n                    {\n                        _10536 = 1.0;\n                    }\n                    int param_29 = _10461;\n                    float3 param_30 = in.fa_world_pos;\n                    float3 param_31 = _10363;\n                    float3 param_32 = _10285;\n                    float3 param_33 = _10403;\n                    float3 param_34 = f0;\n                    float param_35 = _10536;\n                    float param_36 = _10374;\n                    float param_37 = _10387;\n                    float param_38 = _10514;\n                    float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, _725, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                    if (_10426.on)\n                    {\n                        FaLayers param_39 = _10426;\n                        float3 param_40 = area;\n                        int param_41 = _10461;\n                        float3 param_42 = _10363;\n                        float3 param_43 = _10285;\n                        float3 param_44 = _10500.direction;\n                        float param_45 = _10387;\n                        float param_46 = _10514;\n                        area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, _725, fa_light_tex, fa_shadow_smp);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_10426.on)\n                    {\n                        FaLayers param_47 = _10426;\n                        float3 param_48 = _10403;\n                        float3 param_49 = f0;\n                        float3 param_50 = _10363;\n                        float3 param_51 = _10285;\n                        float3 param_52 = _10500.direction;\n                        float3 param_53 = _10519;\n                        float param_54 = _10508;\n                        float param_55 = _10387;\n                        float param_56 = _10524;\n                        float param_57 = _10529;\n                        float param_58 = _10378;\n                        float param_59 = _10382;\n                        int param_60 = _10461;\n                        lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60, _725, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10514));\n                    }\n                    else\n                    {\n                        float _10638 = ((_10524 * _10524) * (_10382 - 1.0)) + 1.0;\n                        int param_61 = _10461;\n                        lit += (((_10403 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10529, 5.0))) * (((_10382 / ((3.1415927410125732421875 * _10638) * _10638)) * (0.5 / fast::max(mix((2.0 * _10508) * _10387, _10508 + _10387, _10378), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10508))) * (fa_light_rgb(param_61, _725, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10508 * _10514));\n                    }\n                }\n                if (_10474 && (!fa_light_is_area))\n                {\n                    float _10706 = fast::clamp(-_10507, 0.0, 1.0);\n                    if (_10706 > 0.0)\n                    {\n                        int param_62 = _10461;\n                        lit += (((_10403 * _725.fa_leaf_b.xyz) * (fa_light_rgb(param_62, _725, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10514 * _10706) * powr(fast::clamp(dot(_10285, -_10500.direction), 9.9999997473787516355514526367188e-05, 1.0), _725.fa_leaf_a.y)) * _725.fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_63 = _10426;\n            float3 param_64 = _10363;\n            float3 param_65 = _10285;\n            float3 param_66 = f0;\n            float param_67 = _10374;\n            float param_68 = _11178;\n            lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68, _725, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            if (_10394 > 0.0)\n            {\n                float _10767;\n                if (_10426.on)\n                {\n                    _10767 = _10426.f90;\n                }\n                else\n                {\n                    _10767 = 1.0;\n                }\n                float _10775;\n                if (_10426.on)\n                {\n                    _10775 = _10426.base_scale;\n                }\n                else\n                {\n                    _10775 = 1.0;\n                }\n                Surface param_69 = Surface{ _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193, _11194, _11195, _11196, _11197, _11198 };\n                float3 param_70 = _10363;\n                float3 param_71 = _10285;\n                float param_72 = _10374;\n                float3 param_73 = f0;\n                float param_74 = _10767;\n                float param_75 = _10775;\n                float param_76 = _10394;\n                float param_77 = fa_tr_blend;\n                float3 _10799 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77, _725, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n                fa_tr_blend = param_77;\n                lit += _10799;\n            }\n            result = lit;\n        }\n    }\n    if (!_10256)\n    {\n        result += _11179;\n    }\n    float3 param_78 = result;\n    float3 param_79 = in.fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79, _2419);\n    bool _10820 = _725.fa_fog.w > 0.0;\n    bool _10827;\n    if (!_10820)\n    {\n        _10827 = _725.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10827 = _10820;\n    }\n    if (_10827)\n    {\n        bool _10843;\n        if (_10264)\n        {\n            _10843 = gl_FragCoord.x >= _725.fa_stereo_px.x;\n        }\n        else\n        {\n            _10843 = _10264;\n        }\n        float4 _10844;\n        if (_10843)\n        {\n            _10844 = _725.fa_camera_pos_r;\n        }\n        else\n        {\n            _10844 = _725.fa_camera_pos;\n        }\n        float3 _10854 = in.fa_world_pos - _10844.xyz;\n        float _10860 = dot(_10854, _725.fa_fog_c.xyz);\n        bool _10864 = _725.fa_fog_c.w > 0.5;\n        float _10865;\n        if (_10864)\n        {\n            _10865 = _10860;\n        }\n        else\n        {\n            _10865 = length(_10854);\n        }\n        float _10877 = _10865 - _725.fa_fog_b.x;\n        if (_10877 > 0.0)\n        {\n            float _10886 = _725.fa_fog.w * _10877;\n            float tau = _10886 * _10886;\n            if (_725.fa_fog_b.y > 0.0)\n            {\n                float _10902;\n                if (_10864)\n                {\n                    _10902 = in.fa_world_pos.y - (_725.fa_fog_c.y * _10860);\n                }\n                else\n                {\n                    bool _10922;\n                    if (_10264)\n                    {\n                        _10922 = gl_FragCoord.x >= _725.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10922 = _10264;\n                    }\n                    float4 _10923;\n                    if (_10922)\n                    {\n                        _10923 = _725.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10923 = _725.fa_camera_pos;\n                    }\n                    _10902 = _10923.y;\n                }\n                float _10942 = mix(_10902, in.fa_world_pos.y, fast::clamp(_725.fa_fog_b.x / _10865, 0.0, 1.0));\n                float _10946 = in.fa_world_pos.y - _10942;\n                float _10951 = _10942 - _725.fa_fog_b.z;\n                float _10956 = in.fa_world_pos.y - _725.fa_fog_b.z;\n                bool _10959 = _10951 <= 0.0;\n                bool _10960 = !_10959;\n                bool _10966;\n                if (_10960)\n                {\n                    _10966 = _725.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10966 = _10959;\n                }\n                float _10967;\n                if (_10966)\n                {\n                    _10967 = _725.fa_fog_b.y;\n                }\n                else\n                {\n                    _10967 = _725.fa_fog_b.y * exp(-fast::min(_725.fa_fog_b.w * _10951, 80.0));\n                }\n                bool _10994;\n                if (_10960)\n                {\n                    _10994 = _725.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10994 = _10959;\n                }\n                float _10995;\n                if (_10994)\n                {\n                    _10995 = _725.fa_fog_b.y * _10951;\n                }\n                else\n                {\n                    _10995 = (_725.fa_fog_b.y * (1.0 - exp(-fast::min(_725.fa_fog_b.w * _10951, 80.0)))) / _725.fa_fog_b.w;\n                }\n                bool _11020 = _10956 <= 0.0;\n                bool _11027;\n                if (!_11020)\n                {\n                    _11027 = _725.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11027 = _11020;\n                }\n                float _11028;\n                if (_11027)\n                {\n                    _11028 = _725.fa_fog_b.y * _10956;\n                }\n                else\n                {\n                    _11028 = (_725.fa_fog_b.y * (1.0 - exp(-fast::min(_725.fa_fog_b.w * _10956, 80.0)))) / _725.fa_fog_b.w;\n                }\n                float _11055;\n                if (abs(_10946) < 0.001000000047497451305389404296875)\n                {\n                    _11055 = _10967;\n                }\n                else\n                {\n                    _11055 = (_11028 - _10995) / _10946;\n                }\n                tau += (_10877 * fast::max(_11055, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_725.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10865 - _725.fa_retro_b.x) / fast::max(_725.fa_retro_b.y - _725.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _725.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11108 = 1.0 - fa_tr_blend;\n        result /= float3(_11108);\n        _11174 *= _11108;\n    }\n    if (_725.fa_retro.x > 0.0)\n    {\n        float3 param_80 = result;\n        float3 _11125 = fa_retro_depth(param_80, _725, gl_FragCoord);\n        result = _11125;\n    }\n    out.fa_frag_color = float4(result, _11174);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_725",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _207 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_207 >> 16) & 255), float((_207 >> 8) & 255), float(_207 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _423)\n{\n    int _426 = int(_423.fa_skin_info.y);\n    return (_426 == (-2)) ? fa_anim_header : _426;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _423, thread uint& gl_VertexIndex)\n{\n    int _436 = fa_morph_header(fa_anim_header, _423);\n    if (_436 < 0)\n    {\n        return;\n    }\n    int param = _436;\n    float4 _445 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _451 = min(int(_445.x), 64);\n    int _455 = int(_445.y);\n    int _460 = max(int(_445.z), 1);\n    int _464 = int(_445.w);\n    int _467 = _464 & 1;\n    int _468 = 1 + _467;\n    int _472 = _468 + ((_464 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _455)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _511;\n    for (int i = 0; i < _451; i++)\n    {\n        int param_1 = (_436 + 1) + (i >> 1);\n        float4 _506 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _511 = _506.xy;\n        }\n        else\n        {\n            _511 = _506.zw;\n        }\n        int _529 = ((int(_511.x) * _455) + int(gl_VertexIndex)) * _472;\n        int param_2 = _529;\n        int param_3 = _460;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _511.y);\n        if (shading)\n        {\n            if (_467 != 0)\n            {\n                int param_4 = _529 + 1;\n                int param_5 = _460;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _511.y);\n            }\n            if ((_464 & 2) != 0)\n            {\n                int param_6 = _529 + _468;\n                int param_7 = _460;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _511.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _588 = tangent;\n    float3 _590 = _588.xyz + dt;\n    tangent.x = _590.x;\n    tangent.y = _590.y;\n    tangent.z = _590.z;\n    bool _604;\n    if (shading)\n    {\n        _604 = int(_423.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _604 = shading;\n    }\n    if (_604)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_464 & 2) != 0)\n        {\n            float4 _620 = tangent;\n            float4 _622 = tangent;\n            float4 _627 = tangent;\n            float3 _629 = _627.xyz * rsqrt(fast::max(dot(_620.xyz, _622.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _629.x;\n            tangent.y = _629.y;\n            tangent.z = _629.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _423, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _423, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100)\n{\n    float3 _255 = cross(model[1].xyz, model[2].xyz);\n    float _259 = (dot(model[0].xyz, _255) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_255 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _259, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _259), texcoord0 * _100.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _100, thread uint& gl_InstanceIndex)\n{\n    bool _108 = _100.fa_stereo.x > 0.5;\n    bool _118;\n    if (_108)\n    {\n        _118 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _118 = _108;\n    }\n    float4x4 _120;\n    if (_118)\n    {\n        _120 = _100.fa_view_proj_r;\n    }\n    else\n    {\n        _120 = _100.fa_view_proj;\n    }\n    return _120;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _100, thread uint& gl_InstanceIndex, constant fa_material_vs& _334, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _353 = fast::max(_334.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _357 = length(v.world_normal);\n    if ((_353 <= 0.0) || (_357 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_357)) * _353);\n    return fa_view_proj_eye(_100, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _100)\n{\n    bool _137 = _100.fa_retro.x > 0.0;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        float2 _157 = float2(_100.fa_retro.x * _100.fa_retro.y, _100.fa_retro.x) * 0.5;\n        float4 _158 = p;\n        float _161 = p.w;\n        float _172 = p.w;\n        float2 _173 = (floor(((_158.xy / float2(_161)) * _157) + float2(0.5)) / _157) * _172;\n        p.x = _173.x;\n        p.y = _173.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _100)\n{\n    float2 _185;\n    if (_100.fa_retro.z > 0.5)\n    {\n        _185 = uv * p.w;\n    }\n    else\n    {\n        _185 = uv;\n    }\n    return _185;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100, thread uint& gl_InstanceIndex, constant fa_material_vs& _334, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _661 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _100);\n    float3 _873 = _661.world_pos;\n    fa_world_pos = _873;\n    fa_world_normal = _661.world_normal;\n    fa_world_tangent = _661.world_tangent;\n    fa_vertex_color = _661.color;\n    float4 clip = fa_view_proj_eye(_100, gl_InstanceIndex) * float4(_873, 1.0);\n    if (_100.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _661;\n        float4 param_7 = clip;\n        float3 param_8 = _873;\n        float4 _702 = fa_outline_hull(param_6, param_7, param_8, _100, gl_InstanceIndex, _334, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _702;\n        fa_vertex_color = float4(_334.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _713 = fa_retro_snap(param_9, _100);\n    clip = _713;\n    float2 param_10 = _661.uv;\n    float4 param_11 = _713;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _100);\n    float inside = 1.0;\n    if (_100.fa_stereo.x > 0.5)\n    {\n        float _732 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _894 = clip;\n        inside = _894.w + (_732 * _894.x);\n        _894.x = (0.5 * _894.x) + ((0.5 * _732) * _894.w);\n        clip = _894;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _100 [[buffer(0)]], constant fa_skin& _423 [[buffer(3)]], constant fa_material_vs& _334 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _423, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _100, gl_InstanceIndex, _334, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_396",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_725",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _401 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _401) & 65535u);\n    return float((weights[i >> 1] >> _401) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _435)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_435.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _448 = int(_435.fa_skin_layout.x);\n    if (_448 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _465 = as_type<float>(weights[i]);\n            int _478 = base + ((int(joints[i]) + ((_465 < 0.0) ? 256 : 0)) * 3);\n            float _481 = abs(_465);\n            int param = _478;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _481);\n            int param_1 = _478 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _481);\n            int param_2 = _478 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _481);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _448)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _532 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_532 == 0.0)\n            {\n                break;\n            }\n            int _543 = base + (param_6 * 3);\n            total += _532;\n            int param_7 = _543;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _532);\n            int param_8 = _543 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _532);\n            int param_9 = _543 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _532);\n        }\n        if ((_448 < 8) && (total > 0.0))\n        {\n            float4 _581 = float4(total);\n            r0 /= _581;\n            r1 /= _581;\n            r2 /= _581;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _91)\n{\n    float3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * _91.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _91, thread uint& gl_InstanceIndex)\n{\n    bool _98 = _91.fa_stereo.x > 0.5;\n    bool _108;\n    if (_98)\n    {\n        _108 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _91.fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _91.fa_view_proj;\n    }\n    return _110;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _91, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _343 = fast::max(_324.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0) || (_347 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_347)) * _343);\n    return fa_view_proj_eye(_91, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _91)\n{\n    bool _127 = _91.fa_retro.x > 0.0;\n    bool _134;\n    if (_127)\n    {\n        _134 = p.w > 0.0;\n    }\n    else\n    {\n        _134 = _127;\n    }\n    if (_134)\n    {\n        float2 _147 = float2(_91.fa_retro.x * _91.fa_retro.y, _91.fa_retro.x) * 0.5;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / float2(_151)) * _147) + float2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _91)\n{\n    float2 _175;\n    if (_91.fa_retro.z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _91, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _91);\n    float3 _862 = _655.world_pos;\n    fa_world_pos = _862;\n    fa_world_normal = _655.world_normal;\n    fa_world_tangent = _655.world_tangent;\n    fa_vertex_color = _655.color;\n    float4 clip = fa_view_proj_eye(_91, gl_InstanceIndex) * float4(_862, 1.0);\n    if (_91.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _655;\n        float4 param_7 = clip;\n        float3 param_8 = _862;\n        float4 _696 = fa_outline_hull(param_6, param_7, param_8, _91, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _696;\n        fa_vertex_color = float4(_324.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _707 = fa_retro_snap(param_9, _91);\n    clip = _707;\n    float2 param_10 = _655.uv;\n    float4 param_11 = _707;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _91);\n    float inside = 1.0;\n    if (_91.fa_stereo.x > 0.5)\n    {\n        float _726 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _887 = clip;\n        inside = _887.w + (_726 * _887.x);\n        _887.x = (0.5 * _887.x) + ((0.5 * _726) * _887.w);\n        clip = _887;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _91 [[buffer(0)]], constant fa_skin& _435 [[buffer(3)]], constant fa_material_vs& _324 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _820 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _435);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _820;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _91, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_407",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_725",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _222 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_222 >> 16) & 255), float((_222 >> 8) & 255), float(_222 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _460)\n{\n    int _685 = int(_460.fa_skin_info.y);\n    return (_685 == (-2)) ? fa_anim_header : _685;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _460, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _695 = fa_morph_header(fa_anim_header, _460);\n    if (_695 < 0)\n    {\n        return;\n    }\n    int param = _695;\n    float4 _704 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _710 = min(int(_704.x), 64);\n    int _714 = int(_704.y);\n    int _719 = max(int(_704.z), 1);\n    int _723 = int(_704.w);\n    int _726 = _723 & 1;\n    int _727 = 1 + _726;\n    int _731 = _727 + ((_723 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _714)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _770;\n    for (int i = 0; i < _710; i++)\n    {\n        int param_1 = (_695 + 1) + (i >> 1);\n        float4 _765 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _770 = _765.xy;\n        }\n        else\n        {\n            _770 = _765.zw;\n        }\n        int _788 = ((int(_770.x) * _714) + int(gl_VertexIndex)) * _731;\n        int param_2 = _788;\n        int param_3 = _719;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _770.y);\n        if (shading)\n        {\n            if (_726 != 0)\n            {\n                int param_4 = _788 + 1;\n                int param_5 = _719;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _770.y);\n            }\n            if ((_723 & 2) != 0)\n            {\n                int param_6 = _788 + _727;\n                int param_7 = _719;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _770.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _847 = tangent;\n    float3 _849 = _847.xyz + dt;\n    tangent.x = _849.x;\n    tangent.y = _849.y;\n    tangent.z = _849.z;\n    bool _863;\n    if (shading)\n    {\n        _863 = int(_460.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _863 = shading;\n    }\n    if (_863)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_723 & 2) != 0)\n        {\n            float4 _879 = tangent;\n            float4 _881 = tangent;\n            float4 _886 = tangent;\n            float3 _888 = _886.xyz * rsqrt(fast::max(dot(_879.xyz, _881.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _888.x;\n            tangent.y = _888.y;\n            tangent.z = _888.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _460, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _460, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _426 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _426) & 65535u);\n    return float((weights[i >> 1] >> _426) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _460)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_460.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _473 = int(_460.fa_skin_layout.x);\n    if (_473 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _490 = as_type<float>(weights[i]);\n            int _503 = base + ((int(joints[i]) + ((_490 < 0.0) ? 256 : 0)) * 3);\n            float _506 = abs(_490);\n            int param = _503;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _506);\n            int param_1 = _503 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _506);\n            int param_2 = _503 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _506);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _473)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _557 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_557 == 0.0)\n            {\n                break;\n            }\n            int _568 = base + (param_6 * 3);\n            total += _557;\n            int param_7 = _568;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _557);\n            int param_8 = _568 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _557);\n            int param_9 = _568 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _557);\n        }\n        if ((_473 < 8) && (total > 0.0))\n        {\n            float4 _606 = float4(total);\n            r0 /= _606;\n            r1 /= _606;\n            r2 /= _606;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _116)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _116.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _116, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _116.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _116.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _116.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _116, thread uint& gl_InstanceIndex, constant fa_material_vs& _349, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _368 = fast::max(_349.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _372 = length(v.world_normal);\n    if ((_368 <= 0.0) || (_372 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_372)) * _368);\n    return fa_view_proj_eye(_116, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _116)\n{\n    bool _152 = _116.fa_retro.x > 0.0;\n    bool _159;\n    if (_152)\n    {\n        _159 = p.w > 0.0;\n    }\n    else\n    {\n        _159 = _152;\n    }\n    if (_159)\n    {\n        float2 _172 = float2(_116.fa_retro.x * _116.fa_retro.y, _116.fa_retro.x) * 0.5;\n        float4 _173 = p;\n        float _176 = p.w;\n        float _187 = p.w;\n        float2 _188 = (floor(((_173.xy / float2(_176)) * _172) + float2(0.5)) / _172) * _187;\n        p.x = _188.x;\n        p.y = _188.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _116)\n{\n    float2 _200;\n    if (_116.fa_retro.z > 0.5)\n    {\n        _200 = uv * p.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _116, thread uint& gl_InstanceIndex, constant fa_material_vs& _349, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _920 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _116);\n    float3 _1142 = _920.world_pos;\n    fa_world_pos = _1142;\n    fa_world_normal = _920.world_normal;\n    fa_world_tangent = _920.world_tangent;\n    fa_vertex_color = _920.color;\n    float4 clip = fa_view_proj_eye(_116, gl_InstanceIndex) * float4(_1142, 1.0);\n    if (_116.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _920;\n        float4 param_7 = clip;\n        float3 param_8 = _1142;\n        float4 _961 = fa_outline_hull(param_6, param_7, param_8, _116, gl_InstanceIndex, _349, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _961;\n        fa_vertex_color = float4(_349.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _972 = fa_retro_snap(param_9, _116);\n    clip = _972;\n    float2 param_10 = _920.uv;\n    float4 param_11 = _972;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _116);\n    float inside = 1.0;\n    if (_116.fa_stereo.x > 0.5)\n    {\n        float _991 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1175 = clip;\n        inside = _1175.w + (_991 * _1175.x);\n        _1175.x = (0.5 * _1175.x) + ((0.5 * _991) * _1175.w);\n        clip = _1175;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _116 [[buffer(0)]], constant fa_skin& _460 [[buffer(3)]], constant fa_material_vs& _349 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _460, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1105 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _460);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1105;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _116, gl_InstanceIndex, _349, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_433",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_725",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _85)\n{\n    return _85.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _85)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _85.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex)\n{\n    bool _94 = _85.fa_stereo.x > 0.5;\n    bool _104;\n    if (_94)\n    {\n        _104 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _104 = _94;\n    }\n    float4x4 _106;\n    if (_104)\n    {\n        _106 = _85.fa_view_proj_r;\n    }\n    else\n    {\n        _106 = _85.fa_view_proj;\n    }\n    return _106;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _343 = fast::max(_324.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _347 = length(v.world_normal);\n    if ((_343 <= 0.0) || (_347 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_347)) * _343);\n    return fa_view_proj_eye(_85, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _85)\n{\n    bool _122 = _85.fa_retro.x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        float2 _142 = float2(_85.fa_retro.x * _85.fa_retro.y, _85.fa_retro.x) * 0.5;\n        float4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        float2 _158 = (floor(((_143.xy / float2(_146)) * _142) + float2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _85)\n{\n    float2 _170;\n    if (_85.fa_retro.z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _85, thread uint& gl_InstanceIndex, constant fa_material_vs& _324, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, constant fa_vel_params& _436, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _440;\n    if (has_prev)\n    {\n        _440 = _436.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _440 = has_prev;\n    }\n    fa_vtime = fa_time_now(_85);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _455 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _85);\n    float3 _718 = _455.world_pos;\n    float4 _465 = float4(_718, 1.0);\n    fa_world_pos = _718;\n    fa_world_normal = _455.world_normal;\n    fa_world_tangent = _455.world_tangent;\n    fa_vertex_color = _455.color;\n    float4 clip = fa_view_proj_eye(_85, gl_InstanceIndex) * _465;\n    float3 seen = _718;\n    if (_85.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _455;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _499 = fa_outline_hull(param_6, param_7, param_8, _85, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _499;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _504 = fa_retro_snap(param_9, _85);\n    clip = _504;\n    float2 param_10 = _455.uv;\n    float4 param_11 = _504;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _85);\n    fa_pre_depth = -(_85.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_85.fa_light_vp[0].x, _85.fa_light_vp[1].x, _85.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_85.fa_light_vp[0].y, _85.fa_light_vp[1].y, _85.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_85.fa_light_vp[0].z, _85.fa_light_vp[1].z, _85.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_440)\n    {\n        float4 _568 = float4(position, 1.0);\n        fa_vel_cur = float3((_436.fa_vel_vp * _465).xyw);\n        fa_vel_prev = float3((_436.fa_vel_prev_vp * float4((_718 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _568).xyz) - (model * _568).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _85 [[buffer(0)]], constant fa_vel_params& _436 [[buffer(2)]], constant fa_material_vs& _324 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _85, gl_InstanceIndex, _324, fa_vs_outlineMask, fa_vs_outlineMask_smp, _436, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _975 = base_t;\n    _975.x = _258.x;\n    _975.y = _258.y;\n    _975.z = _258.z;\n    base_t = _975;\n    float4 _274 = (_975 * _199.fa_base_color) * i.vertex_color;\n    float3 _918 = i.world_normal;\n    float2 _941 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _941 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _983 = _337;\n            _983.x = _339.x;\n            _983.y = _339.y;\n            m = _983;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _983;\n            _918 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _986 = mrt;\n    _986.x = _370.x;\n    _986.y = _370.y;\n    _986.z = _370.z;\n    mrt = _986;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _923 = _199.fa_layers_a.x;\n    float _924 = _199.fa_layers_a.y;\n    float _927 = _199.fa_layers_a.z;\n    float _926 = _199.fa_layers_b.w;\n    float _929 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _923 *= _414.y;\n            _924 *= _414.z;\n            _926 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _927 *= mrt.x;\n            _929 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _918, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _923, _924, _199.fa_layers_b.xyz, _926, _927, _199.fa_layers_a.w, _929, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _941 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _789 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _789 = -_789;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _789, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _789, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_409",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _228 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_228 >> 16) & 255), float((_228 >> 8) & 255), float(_228 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _448)\n{\n    int _451 = int(_448.fa_skin_info.y);\n    return (_451 == (-2)) ? fa_anim_header : _451;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _448, thread uint& gl_VertexIndex)\n{\n    int _461 = fa_morph_header(fa_anim_header, _448);\n    if (_461 < 0)\n    {\n        return;\n    }\n    int param = _461;\n    float4 _470 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _476 = min(int(_470.x), 64);\n    int _480 = int(_470.y);\n    int _485 = max(int(_470.z), 1);\n    int _489 = int(_470.w);\n    int _492 = _489 & 1;\n    int _493 = 1 + _492;\n    int _497 = _493 + ((_489 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _480)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _536;\n    for (int i = 0; i < _476; i++)\n    {\n        int param_1 = (_461 + 1) + (i >> 1);\n        float4 _531 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _536 = _531.xy;\n        }\n        else\n        {\n            _536 = _531.zw;\n        }\n        int _554 = ((int(_536.x) * _480) + int(gl_VertexIndex)) * _497;\n        int param_2 = _554;\n        int param_3 = _485;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _536.y);\n        if (shading)\n        {\n            if (_492 != 0)\n            {\n                int param_4 = _554 + 1;\n                int param_5 = _485;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _536.y);\n            }\n            if ((_489 & 2) != 0)\n            {\n                int param_6 = _554 + _493;\n                int param_7 = _485;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _536.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _613 = tangent;\n    float3 _615 = _613.xyz + dt;\n    tangent.x = _615.x;\n    tangent.y = _615.y;\n    tangent.z = _615.z;\n    bool _629;\n    if (shading)\n    {\n        _629 = int(_448.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _629 = shading;\n    }\n    if (_629)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_489 & 2) != 0)\n        {\n            float4 _645 = tangent;\n            float4 _647 = tangent;\n            float4 _652 = tangent;\n            float3 _654 = _652.xyz * rsqrt(fast::max(dot(_645.xyz, _647.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _654.x;\n            tangent.y = _654.y;\n            tangent.z = _654.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _448, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _448, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _122)\n{\n    return _122.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _122)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _122.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _122, thread uint& gl_InstanceIndex)\n{\n    bool _130 = _122.fa_stereo.x > 0.5;\n    bool _140;\n    if (_130)\n    {\n        _140 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _122.fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _122.fa_view_proj;\n    }\n    return _142;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _122, thread uint& gl_InstanceIndex, constant fa_material_vs& _359, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _378 = fast::max(_359.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _382 = length(v.world_normal);\n    if ((_378 <= 0.0) || (_382 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_382)) * _378);\n    return fa_view_proj_eye(_122, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _122)\n{\n    bool _158 = _122.fa_retro.x > 0.0;\n    bool _165;\n    if (_158)\n    {\n        _165 = p.w > 0.0;\n    }\n    else\n    {\n        _165 = _158;\n    }\n    if (_165)\n    {\n        float2 _178 = float2(_122.fa_retro.x * _122.fa_retro.y, _122.fa_retro.x) * 0.5;\n        float4 _179 = p;\n        float _182 = p.w;\n        float _193 = p.w;\n        float2 _194 = (floor(((_179.xy / float2(_182)) * _178) + float2(0.5)) / _178) * _193;\n        p.x = _194.x;\n        p.y = _194.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _122)\n{\n    float2 _206;\n    if (_122.fa_retro.z > 0.5)\n    {\n        _206 = uv * p.w;\n    }\n    else\n    {\n        _206 = uv;\n    }\n    return _206;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _681 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _686 = min(int(_681.x), 64);\n    int _690 = int(_681.y);\n    int _695 = max(int(_681.z), 1);\n    int _699 = int(_681.w);\n    int _707 = (1 + (_699 & 1)) + ((_699 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _690)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _738;\n    for (int i = 0; i < _686; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _733 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _738 = _733.xy;\n        }\n        else\n        {\n            _738 = _733.zw;\n        }\n        int param_2 = ((int(_738.x) * _690) + int(gl_VertexIndex)) * _707;\n        int param_3 = _695;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _738.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _448, thread uint& gl_VertexIndex)\n{\n    int _774 = int(_448.fa_skin_info.z);\n    int hp = _774;\n    if (_774 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _448);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _448, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _448, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _122, thread uint& gl_InstanceIndex, constant fa_material_vs& _359, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _448, thread uint& gl_VertexIndex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_122);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _122);\n    float3 _1187 = _902.world_pos;\n    float4 _912 = float4(_1187, 1.0);\n    fa_world_pos = _1187;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 clip = fa_view_proj_eye(_122, gl_InstanceIndex) * _912;\n    float3 seen = _1187;\n    if (_122.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _902;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _946 = fa_outline_hull(param_6, param_7, param_8, _122, gl_InstanceIndex, _359, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _946;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _951 = fa_retro_snap(param_9, _122);\n    clip = _951;\n    float2 param_10 = _902.uv;\n    float4 param_11 = _951;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _122);\n    fa_pre_depth = -(_122.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_122.fa_light_vp[0].x, _122.fa_light_vp[1].x, _122.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_122.fa_light_vp[0].y, _122.fa_light_vp[1].y, _122.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_122.fa_light_vp[0].z, _122.fa_light_vp[1].z, _122.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1014 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1187 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _448, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1014).xyz) - (model * _1014).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _122 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _448 [[buffer(3)]], constant fa_material_vs& _359 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _448, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _122, gl_InstanceIndex, _359, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, fa_morph_tex, _448, gl_VertexIndex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_422",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_858",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _428 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _428) & 65535u);\n    return float((weights[i >> 1] >> _428) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _462)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_462.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _474 = int(_462.fa_skin_layout.x);\n    if (_474 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _491 = as_type<float>(weights[i]);\n            int _504 = base + ((int(joints[i]) + ((_491 < 0.0) ? 256 : 0)) * 3);\n            float _507 = abs(_491);\n            int param = _504;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _507);\n            int param_1 = _504 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _507);\n            int param_2 = _504 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _507);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _474)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _558 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_558 == 0.0)\n            {\n                break;\n            }\n            int _569 = base + (param_6 * 3);\n            total += _558;\n            int param_7 = _569;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _558);\n            int param_8 = _569 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _558);\n            int param_9 = _569 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _558);\n        }\n        if ((_474 < 8) && (total > 0.0))\n        {\n            float4 _607 = float4(total);\n            r0 /= _607;\n            r1 /= _607;\n            r2 /= _607;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _122 = _115.fa_stereo.x > 0.5;\n    bool _132;\n    if (_122)\n    {\n        _132 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _132 = _122;\n    }\n    float4x4 _134;\n    if (_132)\n    {\n        _134 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _134 = _115.fa_view_proj;\n    }\n    return _134;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, constant fa_material_vs& _351, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _370 = fast::max(_351.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _374 = length(v.world_normal);\n    if ((_370 <= 0.0) || (_374 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_374)) * _370);\n    return fa_view_proj_eye(_115, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _150 = _115.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _198;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _462, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_462.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _692 = int(_462.fa_skin_layout.x);\n    if (_692 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _709 = as_type<float>(weights[i]);\n            int _721 = base + ((int(joints[i]) + ((_709 < 0.0) ? 256 : 0)) * 3);\n            float _724 = abs(_709);\n            int param = _721;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _724);\n            int param_1 = _721 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _724);\n            int param_2 = _721 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _724);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _692)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _775 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_775 == 0.0)\n            {\n                break;\n            }\n            int _786 = base + (param_6 * 3);\n            total += _775;\n            int param_7 = _786;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _775);\n            int param_8 = _786 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _775);\n            int param_9 = _786 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _775);\n        }\n        if ((_692 < 8) && (total > 0.0))\n        {\n            float4 _824 = float4(total);\n            r0 /= _824;\n            r1 /= _824;\n            r2 /= _824;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _462, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1145 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _462, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1145;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, constant fa_material_vs& _351, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, sampler fa_pal_smp, constant fa_skin& _462, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _942, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _946;\n    if (has_prev)\n    {\n        _946 = _942.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _946 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _961 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1250 = _961.world_pos;\n    float4 _971 = float4(_1250, 1.0);\n    fa_world_pos = _1250;\n    fa_world_normal = _961.world_normal;\n    fa_world_tangent = _961.world_tangent;\n    fa_vertex_color = _961.color;\n    float4 clip = fa_view_proj_eye(_115, gl_InstanceIndex) * _971;\n    float3 seen = _1250;\n    if (_115.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _961;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1005 = fa_outline_hull(param_6, param_7, param_8, _115, gl_InstanceIndex, _351, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1005;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1010 = fa_retro_snap(param_9, _115);\n    clip = _1010;\n    float2 param_10 = _961.uv;\n    float4 param_11 = _1010;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _115);\n    fa_pre_depth = -(_115.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_946)\n    {\n        float4 _1074 = float4(position, 1.0);\n        fa_vel_cur = float3((_942.fa_vel_vp * _971).xyw);\n        fa_vel_prev = float3((_942.fa_vel_prev_vp * float4((_1250 + (fa_prev_model(fa_pal_smp, _462, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1074).xyz) - (model * _1074).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _942 [[buffer(2)]], constant fa_skin& _462 [[buffer(3)]], constant fa_material_vs& _351 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1205 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _462);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1205;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _115, gl_InstanceIndex, _351, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_smp, _462, fa_prev_pal_tex, _942, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_436",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_916",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _251 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_251 >> 16) & 255), float((_251 >> 8) & 255), float(_251 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _493)\n{\n    int _934 = int(_493.fa_skin_info.y);\n    return (_934 == (-2)) ? fa_anim_header : _934;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _493, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _944 = fa_morph_header(fa_anim_header, _493);\n    if (_944 < 0)\n    {\n        return;\n    }\n    int param = _944;\n    float4 _953 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _959 = min(int(_953.x), 64);\n    int _963 = int(_953.y);\n    int _968 = max(int(_953.z), 1);\n    int _972 = int(_953.w);\n    int _975 = _972 & 1;\n    int _976 = 1 + _975;\n    int _980 = _976 + ((_972 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _963)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1019;\n    for (int i = 0; i < _959; i++)\n    {\n        int param_1 = (_944 + 1) + (i >> 1);\n        float4 _1014 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1019 = _1014.xy;\n        }\n        else\n        {\n            _1019 = _1014.zw;\n        }\n        int _1037 = ((int(_1019.x) * _963) + int(gl_VertexIndex)) * _980;\n        int param_2 = _1037;\n        int param_3 = _968;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1019.y);\n        if (shading)\n        {\n            if (_975 != 0)\n            {\n                int param_4 = _1037 + 1;\n                int param_5 = _968;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1019.y);\n            }\n            if ((_972 & 2) != 0)\n            {\n                int param_6 = _1037 + _976;\n                int param_7 = _968;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1019.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1096 = tangent;\n    float3 _1098 = _1096.xyz + dt;\n    tangent.x = _1098.x;\n    tangent.y = _1098.y;\n    tangent.z = _1098.z;\n    bool _1112;\n    if (shading)\n    {\n        _1112 = int(_493.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1112 = shading;\n    }\n    if (_1112)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_972 & 2) != 0)\n        {\n            float4 _1128 = tangent;\n            float4 _1130 = tangent;\n            float4 _1135 = tangent;\n            float3 _1137 = _1135.xyz * rsqrt(fast::max(dot(_1128.xyz, _1130.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1137.x;\n            tangent.y = _1137.y;\n            tangent.z = _1137.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _493, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _493, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _459 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _459) & 65535u);\n    return float((weights[i >> 1] >> _459) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _493)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_493.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _505 = int(_493.fa_skin_layout.x);\n    if (_505 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _522 = as_type<float>(weights[i]);\n            int _535 = base + ((int(joints[i]) + ((_522 < 0.0) ? 256 : 0)) * 3);\n            float _538 = abs(_522);\n            int param = _535;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _538);\n            int param_1 = _535 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _538);\n            int param_2 = _535 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _538);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _505)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _589 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_589 == 0.0)\n            {\n                break;\n            }\n            int _600 = base + (param_6 * 3);\n            total += _589;\n            int param_7 = _600;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _589);\n            int param_8 = _600 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _589);\n            int param_9 = _600 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _589);\n        }\n        if ((_505 < 8) && (total > 0.0))\n        {\n            float4 _638 = float4(total);\n            r0 /= _638;\n            r1 /= _638;\n            r2 /= _638;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _146)\n{\n    return _146.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _146)\n{\n    float3 _305 = cross(model[1].xyz, model[2].xyz);\n    float _309 = (dot(model[0].xyz, _305) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_305 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _309, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _309), texcoord0 * _146.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _146, thread uint& gl_InstanceIndex)\n{\n    bool _153 = _146.fa_stereo.x > 0.5;\n    bool _163;\n    if (_153)\n    {\n        _163 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _163 = _153;\n    }\n    float4x4 _165;\n    if (_163)\n    {\n        _165 = _146.fa_view_proj_r;\n    }\n    else\n    {\n        _165 = _146.fa_view_proj;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _146, thread uint& gl_InstanceIndex, constant fa_material_vs& _382, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _401 = fast::max(_382.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _405 = length(v.world_normal);\n    if ((_401 <= 0.0) || (_405 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_405)) * _401);\n    return fa_view_proj_eye(_146, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _146)\n{\n    bool _181 = _146.fa_retro.x > 0.0;\n    bool _188;\n    if (_181)\n    {\n        _188 = p.w > 0.0;\n    }\n    else\n    {\n        _188 = _181;\n    }\n    if (_188)\n    {\n        float2 _201 = float2(_146.fa_retro.x * _146.fa_retro.y, _146.fa_retro.x) * 0.5;\n        float4 _202 = p;\n        float _205 = p.w;\n        float _216 = p.w;\n        float2 _217 = (floor(((_202.xy / float2(_205)) * _201) + float2(0.5)) / _201) * _216;\n        p.x = _217.x;\n        p.y = _217.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _146)\n{\n    float2 _229;\n    if (_146.fa_retro.z > 0.5)\n    {\n        _229 = uv * p.w;\n    }\n    else\n    {\n        _229 = uv;\n    }\n    return _229;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _493, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_493.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _723 = int(_493.fa_skin_layout.x);\n    if (_723 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _740 = as_type<float>(weights[i]);\n            int _752 = base + ((int(joints[i]) + ((_740 < 0.0) ? 256 : 0)) * 3);\n            float _755 = abs(_740);\n            int param = _752;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _755);\n            int param_1 = _752 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _755);\n            int param_2 = _752 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _755);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _723)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _806 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_806 == 0.0)\n            {\n                break;\n            }\n            int _817 = base + (param_6 * 3);\n            total += _806;\n            int param_7 = _817;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _806);\n            int param_8 = _817 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _806);\n            int param_9 = _817 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _806);\n        }\n        if ((_723 < 8) && (total > 0.0))\n        {\n            float4 _855 = float4(total);\n            r0 /= _855;\n            r1 /= _855;\n            r2 /= _855;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1164 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1169 = min(int(_1164.x), 64);\n    int _1173 = int(_1164.y);\n    int _1178 = max(int(_1164.z), 1);\n    int _1182 = int(_1164.w);\n    int _1190 = (1 + (_1182 & 1)) + ((_1182 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1173)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1221;\n    for (int i = 0; i < _1169; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1216 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1221 = _1216.xy;\n        }\n        else\n        {\n            _1221 = _1216.zw;\n        }\n        int param_2 = ((int(_1221.x) * _1173) + int(gl_VertexIndex)) * _1190;\n        int param_3 = _1178;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1221.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _493, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1257 = int(_493.fa_skin_info.z);\n    int hp = _1257;\n    if (_1257 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _493);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _493, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1563 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _493, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1563) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _493, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _146, thread uint& gl_InstanceIndex, constant fa_material_vs& _382, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _493, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1361, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1365;\n    if (has_prev)\n    {\n        _1365 = _1361.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1365 = has_prev;\n    }\n    fa_vtime = fa_time_now(_146);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1380 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _146);\n    float3 _1686 = _1380.world_pos;\n    float4 _1390 = float4(_1686, 1.0);\n    fa_world_pos = _1686;\n    fa_world_normal = _1380.world_normal;\n    fa_world_tangent = _1380.world_tangent;\n    fa_vertex_color = _1380.color;\n    float4 clip = fa_view_proj_eye(_146, gl_InstanceIndex) * _1390;\n    float3 seen = _1686;\n    if (_146.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1380;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1424 = fa_outline_hull(param_6, param_7, param_8, _146, gl_InstanceIndex, _382, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1424;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1429 = fa_retro_snap(param_9, _146);\n    clip = _1429;\n    float2 param_10 = _1380.uv;\n    float4 param_11 = _1429;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _146);\n    fa_pre_depth = -(_146.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_146.fa_light_vp[0].x, _146.fa_light_vp[1].x, _146.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_146.fa_light_vp[0].y, _146.fa_light_vp[1].y, _146.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_146.fa_light_vp[0].z, _146.fa_light_vp[1].z, _146.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1365)\n    {\n        float4 _1492 = float4(position, 1.0);\n        fa_vel_cur = float3((_1361.fa_vel_vp * _1390).xyw);\n        fa_vel_prev = float3((_1361.fa_vel_prev_vp * float4((_1686 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _493, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1492).xyz) - (model * _1492).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _146 [[buffer(0)]], constant fa_vel_params& _1361 [[buffer(2)]], constant fa_skin& _493 [[buffer(3)]], constant fa_material_vs& _382 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _493, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1645 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _493);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1645;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _146, gl_InstanceIndex, _382, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, _493, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1361, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_467",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1336",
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
  },
  "outline": true
}
