{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6524 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _848, thread float4& gl_FragCoord)\n{\n    float2 _9747;\n    if (_848.fa_retro_b.z > 0.5)\n    {\n        _9747 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9747 = uv;\n    }\n    return _9747;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1809 = _848.fa_cl_info.x < 0.0;\n    bool _1816;\n    if (!_1809)\n    {\n        _1816 = _848.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1816 = _1809;\n    }\n    bool _1824;\n    if (!_1816)\n    {\n        _1824 = _848.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1824 = _1816;\n    }\n    bool _1831;\n    if (!_1824)\n    {\n        _1831 = _848.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1831 = _1824;\n    }\n    bool _1838;\n    if (!_1831)\n    {\n        _1838 = _848.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1838 = _1831;\n    }\n    if (_1838)\n    {\n        return float4(0.0);\n    }\n    float4 _1848 = float4(world_pos, 1.0);\n    float _1854 = dot(_848.fa_cl_vpw, _1848);\n    if (!(_1854 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1876 = float2(dot(_848.fa_cl_vpx, _1848), dot(_848.fa_cl_vpy, _1848)) / float2(_1854);\n    int _1880 = int(_848.fa_cl_grid.x);\n    int _1884 = int(_848.fa_cl_grid.y);\n    int param = (int(_848.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_848.fa_cl_fwd.xyz, world_pos) + _848.fa_cl_fwd.w, _848.fa_cl_grid.w) / _848.fa_cl_grid.w) * _848.fa_cl_grid.z)), 0, int(_848.fa_cl_info.y) - 1) * _1884) + clamp(int(floor(((_1876.y * 0.5) + 0.5) * _848.fa_cl_grid.y)), 0, _1884 - 1)) * _1880)) + clamp(int(floor(((_1876.x * 0.5) + 0.5) * _848.fa_cl_grid.x)), 0, _1880 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1960 = fa_cluster_texel(param, _848, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1960.x), int(_1960.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8466 = dot(_848.fa_ct_fwd.xyz, world_pos) + _848.fa_ct_fwd.w;\n    float _8469 = fwidth(_8466);\n    bool _8472 = _848.fa_ct_b.y > 0.5;\n    bool _8479;\n    if (!_8472)\n    {\n        _8479 = _848.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8479 = _8472;\n    }\n    if (_8479)\n    {\n        fa_rt_slope = fast::min(1.5 * _8469, 0.100000001490116119384765625 * _8466);\n    }\n    fa_cl_ndir = int(_848.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8494 = fa_cluster_lookup(param, _848, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8494.x;\n    fa_cl_local = _8494.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9731 = fa_linear_to_srgb(param);\n        c = _9731;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9739 = fa_srgb_to_linear(param_1);\n            c = _9739;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _656;\n    if (bool(i.front_facing))\n    {\n        _656 = i.world_normal;\n    }\n    else\n    {\n        _656 = -i.world_normal;\n    }\n    float3 _680 = fast::normalize(i.world_tangent.xyz - (_656 * dot(_656, i.world_tangent.xyz)));\n    float3 _707 = fast::normalize(((_680 * m.x) + ((cross(_656, _680) * i.world_tangent.w) * m.y)) + (_656 * m.z));\n    float3 _710;\n    if (bool(i.front_facing))\n    {\n        _710 = _707;\n    }\n    else\n    {\n        _710 = -_707;\n    }\n    return _710;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _848, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_848.fa_env_horizon.w));\n    float param = _848.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9893 = fa_tex_fix(param_2, param_3);\n    float4 _13432 = base_t;\n    _13432.x = _9893.x;\n    _13432.y = _9893.y;\n    _13432.z = _9893.z;\n    base_t = _13432;\n    float4 _9907 = (_13432 * _848.fa_base_color) * i.vertex_color;\n    float3 _13105 = i.world_normal;\n    float2 _13128 = float2(0.0);\n    if (_848.fa_maps.z > 0.5)\n    {\n        float param_4 = _848.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_848.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9942 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9942 * 2.0) - float3(1.0);\n        bool _9949 = _848.fa_layers_f.w > 0.5;\n        bool _9956;\n        if (_9949)\n        {\n            _9956 = _848.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _9956 = _9949;\n        }\n        if (_9956)\n        {\n            _13128 = m.xy;\n        }\n        else\n        {\n            float3 _9965 = m;\n            float2 _9967 = _9965.xy * _848.fa_maps.x;\n            float3 _13440 = _9965;\n            _13440.x = _9967.x;\n            _13440.y = _9967.y;\n            m = _13440;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13440;\n            _13105 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_848.fa_env_horizon.w));\n    float param_10 = _848.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9997 = fa_tex_fix(param_12, param_13);\n    float4 _13443 = mrt;\n    _13443.x = _9997.x;\n    _13443.y = _9997.y;\n    _13443.z = _9997.z;\n    mrt = _13443;\n    float4 _10027 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_848.fa_env_horizon.w));\n    float param_14 = _848.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10027.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10038 = fa_tex_fix(param_16, param_17);\n    float param_18 = _848.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_848.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10070 = fa_tex_fix(param_20, param_21);\n    float _13110 = _848.fa_layers_a.x;\n    float _13111 = _848.fa_layers_a.y;\n    float _13114 = _848.fa_layers_a.z;\n    float _13113 = _848.fa_layers_b.w;\n    float _13116 = _848.fa_layers_c.x;\n    if (_848.fa_layers_c.z > 0.5)\n    {\n        if (mod(_848.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13110 *= _10038.y;\n            _13111 *= _10038.z;\n            _13113 *= _10027.w;\n        }\n        if (_848.fa_layers_c.z > 1.5)\n        {\n            _13114 *= mrt.x;\n            _13116 *= mrt.w;\n        }\n    }\n    return Surface{ _9907.xyz, _9907.w, _13105, fast::clamp(_848.fa_pbr.x * _9997.z, 0.0, 1.0), fast::clamp(_848.fa_pbr.y * _9997.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_848.fa_maps.y * (_10038.x - 1.0)), _848.fa_emissive.xyz + (_848.fa_model_emissive.xyz * _10070), _13110, _13111, _848.fa_layers_b.xyz, _13113, _13114, _848.fa_layers_a.w, _13116, _848.fa_layers_c.y, _848.fa_layers_d.xyz, _848.fa_tr_a.x, _848.fa_tr_a.y, _848.fa_tr_b.xyz, _848.fa_tr_a.z, _848.fa_layers_e.x, _848.fa_layers_e.y, _848.fa_layers_e.z, _848.fa_layers_f.xyz, _848.fa_layers_e.w, _13128 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2040 = rect.zw - rect.xy;\n    float2 _2044 = _2040 * atlas;\n    float2 _2048 = ddx * _2044;\n    float2 _2052 = ddy * _2044;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2040)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2048, _2048), dot(_2052, _2052)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2085 = _848.fa_counts.y < 0.5;\n    bool _2092;\n    if (!_2085)\n    {\n        _2092 = _848.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2092 = _2085;\n    }\n    if (_2092)\n    {\n        return;\n    }\n    float3 _2098 = dfdx(world_pos);\n    float3 _2101 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2105 = fa_cluster_texel(param, _848, fa_light_tex, fa_shadow_smp);\n    int _2109 = int(_2105.w);\n    if (_2109 < 1)\n    {\n        return;\n    }\n    int _2119 = int(_848.fa_counts.y + 0.5);\n    int param_1 = _2119;\n    float4 _2123 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2126 = _2123.yz;\n    int _2130 = int(_2123.w);\n    int param_2 = _2119 + 1;\n    float4 _2135 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2136 = _2135.x;\n    int _2142 = int(_848.fa_counts.w + 0.5) - 1;\n    int _2146 = int(_2105.z);\n    float3 _2411;\n    for (int k = 0; k < _2109; k++)\n    {\n        int _2159 = _2146 + k;\n        int param_3 = _2130 + (_2159 >> 2);\n        int _2176 = (_2119 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2159 & 3]) * 7);\n        int param_4 = _2176 + 6;\n        float4 _2181 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2181.w + 0.5) >> _2142) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2176;\n        float4 _2196 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2176 + 1;\n        float4 _2201 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2176 + 2;\n        float4 _2206 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2209 = _2196.xyz;\n        float _2214 = dot(_2209, world_pos) + _2196.w;\n        float3 _2216 = _2201.xyz;\n        float _2221 = dot(_2216, world_pos) + _2201.w;\n        float3 _2223 = _2206.xyz;\n        float _2228 = dot(_2223, world_pos) + _2206.w;\n        bool _2233 = abs(_2214) > 0.5;\n        bool _2241;\n        if (!_2233)\n        {\n            _2241 = abs(_2221) > 0.5;\n        }\n        else\n        {\n            _2241 = _2233;\n        }\n        bool _2249;\n        if (!_2241)\n        {\n            _2249 = abs(_2228) > 0.5;\n        }\n        else\n        {\n            _2249 = _2241;\n        }\n        if (_2249)\n        {\n            continue;\n        }\n        float _2264 = fast::clamp(dot(geo_normal, fast::normalize(_2223)) * _2181.z, 0.0, 1.0);\n        if (_2264 <= 0.0)\n        {\n            continue;\n        }\n        float _2284 = (fast::clamp((0.5 - abs(_2228)) * 10.0, 0.0, 1.0) * _2264) * _2181.x;\n        float2 _2292 = float2(_2214 + 0.5, 0.5 - _2221);\n        float2 _2302 = float2(dot(_2209, _2098), dot(_2216, _2098));\n        float2 _2312 = float2(dot(_2209, _2101), dot(_2216, _2101));\n        int param_8 = _2176 + 5;\n        float4 _2317 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2176 + 3;\n        float4 _2322 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2176 + 4;\n        float4 _2327 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2317.xyz;\n        bool _2337 = _2322.z > _2322.x;\n        if (_2337)\n        {\n            float4 param_11 = _2322;\n            float2 param_12 = _2292;\n            float2 param_13 = _2126;\n            float2 param_14 = _2302;\n            float2 param_15 = _2312;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2136 > 0.5) && (_2136 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2363 = fa_dc_to_linear(param_16);\n                float4 _13206 = tx;\n                _13206.x = _2363.x;\n                _13206.y = _2363.y;\n                _13206.z = _2363.z;\n                tx = _13206;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2284 * tex_a) * _2317.w, 0.0, 1.0)));\n        if (_2327.z > _2327.x)\n        {\n            float4 param_17 = _2327;\n            float2 param_18 = _2292;\n            float2 param_19 = _2126;\n            float2 param_20 = _2302;\n            float2 param_21 = _2312;\n            float4 _2407 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2136 > 1.5)\n            {\n                float3 param_22 = _2407.xyz;\n                float3 _2417 = fa_dc_to_srgb(param_22);\n                _2411 = _2417;\n            }\n            else\n            {\n                _2411 = _2407.xyz;\n            }\n            float3 _2426 = (_2411 * 2.0) - float3(1.0);\n            float2 _2431 = _2426.xy * _2181.y;\n            float3 _2453 = (fast::normalize(_2209) * _2431.x) + (fast::normalize(_2216) * _2431.y);\n            float3 _2456 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2456, fast::normalize((_2456 * fast::max(_2426.z, 0.0500000007450580596923828125)) + (_2453 - (_2456 * dot(_2456, _2453)))), float3(fast::clamp(_2284 * (_2337 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10399 = ix < org.x;\n    bool _10408;\n    if (!_10399)\n    {\n        _10408 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10408 = _10399;\n    }\n    bool _10416;\n    if (!_10408)\n    {\n        _10416 = iz < org.y;\n    }\n    else\n    {\n        _10416 = _10408;\n    }\n    bool _10425;\n    if (!_10416)\n    {\n        _10425 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10425 = _10416;\n    }\n    if (_10425)\n    {\n        return 0.0;\n    }\n    int _10435 = ((ix & 31) * 32) + (iz & 31);\n    int _10440 = base + (_10435 >> 2);\n    float4 _10451 = fa_light_tex.read(uint2(int2(_10440 & 1023, _10440 >> 10)), 0);\n    int _10454 = _10435 & 3;\n    float _10458;\n    if (_10454 == 0)\n    {\n        _10458 = _10451.x;\n    }\n    else\n    {\n        float _10466;\n        if (_10454 == 1)\n        {\n            _10466 = _10451.y;\n        }\n        else\n        {\n            float _10474;\n            if (_10454 == 2)\n            {\n                _10474 = _10451.z;\n            }\n            else\n            {\n                _10474 = _10451.w;\n            }\n            _10466 = _10474;\n        }\n        _10458 = _10466;\n    }\n    return float(y < (_10458 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_848.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10504 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10509 = _10504.xz - float2(0.5);\n    float2 _10512 = floor(_10509);\n    float2 _10516 = _10509 - _10512;\n    int _10520 = int(_10512.x);\n    int _10524 = int(_10512.y);\n    int _10528 = int(_848.fa_weather3.x);\n    int2 _10536 = int2(int(_848.fa_weather3.y), int(_848.fa_weather3.z));\n    int param = _10520;\n    int param_1 = _10524;\n    float _10544 = _10504.y;\n    float param_2 = _10544;\n    int param_3 = _10528;\n    int2 param_4 = _10536;\n    int _10552 = _10520 + 1;\n    int param_5 = _10552;\n    int param_6 = _10524;\n    float param_7 = _10544;\n    int param_8 = _10528;\n    int2 param_9 = _10536;\n    int _10566 = _10524 + 1;\n    int param_10 = _10520;\n    int param_11 = _10566;\n    float param_12 = _10544;\n    int param_13 = _10528;\n    int2 param_14 = _10536;\n    int param_15 = _10552;\n    int param_16 = _10566;\n    float param_17 = _10544;\n    int param_18 = _10528;\n    int2 param_19 = _10536;\n    float _10596 = _10516.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10596), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10596), _10516.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _848)\n{\n    return _848.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10186 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10196 = _10186 + float3(dot(_10186, _10186.yzx + float3(33.3300018310546875)));\n    return fract((_10196.x + _10196.y) * _10196.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10210 = floor(p);\n    float2 _10213 = fract(p);\n    float2 _10221 = (_10213 * _10213) * (float2(3.0) - (_10213 * 2.0));\n    float2 _10226 = mod(_10210, float2(period));\n    float2 _10233 = mod(_10210 + float2(1.0), float2(period));\n    float2 param = _10226;\n    float2 param_1 = float2(_10233.x, _10226.y);\n    float _10245 = _10221.x;\n    float2 param_2 = float2(_10226.x, _10233.y);\n    float2 param_3 = _10233;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10245), mix(fa_hash21(param_2), fa_hash21(param_3), _10245), _10221.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _848)\n{\n    float _10288 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10288 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10296 = xz * 3.0;\n    float2 _10302 = mod(floor(_10296), float2(3840.0));\n    float2 param = _10302 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10320 = fract(_10296) - float2(0.5);\n    float2 param_1 = _10302 + float2(3.0);\n    float2 param_2 = _10302 + float2(29.0);\n    float2 _10338 = _10320 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10302 + float2(17.0);\n    float _10350 = fract((_848.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10353 = length(_10338);\n    float _10358 = _10353 - (_10350 * 0.3499999940395355224609375);\n    return (_10338 / float2(fast::max(_10353, 9.9999997473787516355514526367188e-05))) * ((sin(_10358 * 70.0) * (((1.0 - _10350) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10358)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10320.x), abs(_10320.y))))) * _10288);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10612 = fast::clamp(_848.fa_weather.x, 0.0, 1.0);\n    float wet = _10612;\n    float _10616 = fast::clamp(_848.fa_weather.y, 0.0, 1.0);\n    float snow = _10616;\n    float _10620 = fast::clamp(_848.fa_weather.w, 0.0, 1.0);\n    float pud = _10620;\n    if (((_10612 <= 0.0) && (_10616 <= 0.0)) && (_10620 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10638 = 1.0 - fa_shelter(param, _848, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10640 = wet;\n    float _10641 = _10640 * _10638;\n    wet = _10641;\n    float _10643 = snow;\n    float _10644 = _10643 * _10638;\n    snow = _10644;\n    float _10646 = pud;\n    float _10647 = _10646 * _10638;\n    pud = _10647;\n    if (((_10641 <= 0.0) && (_10644 <= 0.0)) && (_10647 <= 0.0))\n    {\n        return;\n    }\n    float3 _10662 = s.normal;\n    float _10666 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10662).y);\n    float _10669 = s.metallic;\n    float _10671 = 1.0 - fast::clamp(_10669, 0.0, 1.0);\n    float _10675 = 1.0 - _10666;\n    float _10676 = wet * _10675;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10676) * _10671));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10676);\n    float _10699 = (0.300000011920928955078125 * _10676) * _10671;\n    if (_10699 > s.clearcoat)\n    {\n        s.clearcoat = _10699;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10712;\n    if (pud > 0.0)\n    {\n        _10712 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10712 = 0.0;\n    }\n    if (_10712 > 0.0)\n    {\n        float2 _10730 = fa_world_pos.xz + fa_weather_origin(_848);\n        float2 param_1 = _10730 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10730 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10763 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10712) * _10675;\n        if (_10763 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10763));\n            float _10778 = fast::clamp(_848.fa_weather2.x, 0.0, 1.0);\n            if (_10778 > 0.0)\n            {\n                float2 param_5 = _10730;\n                float param_6 = _10778;\n                float param_7 = fa_footprint;\n                float2 _10790 = fa_ripples(param_5, param_6, param_7, _848);\n                n += (float3(_10790.x, 0.0, _10790.y) * _10763);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10763));\n            s.metallic *= (1.0 - _10763);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10763);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10763);\n            s.clearcoat = fast::max(s.clearcoat, _10763);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_848.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10666 * 0.949999988079071044921875));\n    s.metallic *= _10675;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10666);\n    s.clearcoat *= _10675;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6449 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6457 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6460 = int(_6449);\n    int _6463 = int(_6457);\n    float _6473 = _6457 - float(_6463);\n    int _6528 = (_6460 * 9) + _6463;\n    int _6548 = ((_6460 + 1) * 9) + _6463;\n    return mix(mix(_6524[_6528], _6524[_6528 + 1], _6473), mix(_6524[_6548], _6524[_6548 + 1], _6473), _6449 - float(_6460));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13014 = false;\n    float _13015 = 1.0;\n    float _13016 = 1.0;\n    float _13017 = 1.0;\n    float _13018 = 0.0;\n    float _13019 = 0.0;\n    float _13020 = 0.0;\n    float _13021 = 0.0;\n    float _13023 = 1.0;\n    bool _13024 = false;\n    float3 _13025 = float3(0.0);\n    float _13026 = 1.0;\n    float _13027 = 1.0;\n    float _13028 = 1.0;\n    float _13029 = 0.0;\n    float _13030 = 0.0;\n    float3 _13031 = float3(1.0, 0.0, 0.0);\n    float3 _13032 = float3(0.0, 0.0, 1.0);\n    float _13033 = 1.0;\n    float _13034 = 1.0;\n    bool _13035 = false;\n    float _13036 = 0.0;\n    float3 _13037 = float3(1.0, 0.0, 0.0);\n    float _13038 = 0.0;\n    float _13039 = 0.0;\n    float3 _13040 = float3(1.0);\n    float _13041 = 0.0;\n    float _6607 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6611 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6616 = (_6607 != 1.0) || (_6611 != 1.5);\n    bool _6624;\n    if (!_6616)\n    {\n        _6624 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6624 = _6616;\n    }\n    if (_6624)\n    {\n        float _6632 = (_6611 - 1.0) / (_6611 + 1.0);\n        f0 = mix(fast::min(float3(_6632 * _6632) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6607, s.albedo, float3(metallic));\n        _13015 = mix(_6607, 1.0, metallic);\n        _13014 = true;\n    }\n    float _6659 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6659 > 0.0)\n    {\n        float _6667 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13018 = _6659;\n        _13019 = _6667;\n        float _6674 = _6667 * _6667;\n        _13020 = _6674;\n        _13021 = _6674 * _6674;\n        float _6686 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13023 = _6686;\n        _13016 = 1.0 - (_6659 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6686, 0.0, 1.0), 5.0))));\n        _13014 = true;\n    }\n    float3 _6705 = fast::max(s.sheen_color, float3(0.0));\n    float _6714 = fast::max(_6705.x, fast::max(_6705.y, _6705.z));\n    if (_6714 > 0.0)\n    {\n        float _6722 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13024 = true;\n        _13025 = _6705;\n        _13026 = _6722;\n        _13027 = _6722 * _6722;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6722;\n        float _6739 = fa_sheen_albedo(param, param_1);\n        _13029 = _6739;\n        _13028 = 1.0 - fast::min(_6714 * _6739, 1.0);\n        _13014 = true;\n    }\n    _13017 = _13016 * _13028;\n    float _6758 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6758 != 0.0)\n    {\n        float3 _6773 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6773;\n        if (dot(_6773, _6773) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6789 = t;\n        float3 _6790 = fast::normalize(_6789);\n        t = _6790;\n        float3 _6815 = fast::normalize((_6790 * cos(s.anisotropy_rotation)) + ((cross(n, _6790) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13031 = _6815;\n        _13032 = cross(n, _6815);\n        float _6825 = roughness * roughness;\n        float _6831 = mix(_6825, 1.0, _6758 * _6758);\n        bool _6833 = _6758 > 0.0;\n        _13033 = _6833 ? _6831 : _6825;\n        _13034 = _6833 ? _6825 : _6831;\n        _13030 = _6758;\n        _13014 = true;\n    }\n    float _6850 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6850 > 0.0)\n    {\n        float3 _6865 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6865;\n        if (dot(_6865, _6865) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6880 = t_1;\n        float3 _6881 = fast::normalize(_6880);\n        t_1 = _6881;\n        float3 _6890 = cross(n, _6881) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13037 = fast::normalize((t_1 * s.hair_flow.x) + (_6890 * s.hair_flow.y));\n        }\n        else\n        {\n            _13037 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6890 * sin(s.anisotropy_rotation)));\n        }\n        _13035 = true;\n        _13036 = _6850;\n        _13038 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13039 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13040 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13041 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6850;\n        _13014 = true;\n    }\n    return FaLayers{ short(_13014), _13015, _13016, _13017, _13018, _13019, _13020, _13021, i.world_normal, _13023, short(_13024), _13025, _13026, _13027, _13028, _13029, _13030, _13031, _13032, _13033, _13034, short(_13035), _13036, _13037, _13038, _13039, _13040, _13041 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _848, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_848.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5609 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5609;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _848)\n{\n    return 1.0 + (3.0 * fast::clamp(_848.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _848, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6261 = (1.0 - _848.fa_rpa_tile.w) - _848.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6266 = _848.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6261 > 0.0005000000237487256526947021484375)\n    {\n        if (_6266)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _848.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _848, fa_env_smp, fa_probe_atlas) * _6261;\n            }\n        }\n        else\n        {\n            amb = _848.fa_ambient.xyz * _6261;\n        }\n    }\n    bool _6316 = _848.fa_rpa_tile.w > 0.0;\n    if (_6316)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _848.fa_rpa_tile.xy;\n            float param_4 = _848.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _848, fa_env_smp, fa_probe_atlas) * _848.fa_rpa_tile.w);\n        }\n    }\n    bool _6347 = _848.fa_rpb_tile.w > 0.0;\n    if (_6347)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _848.fa_rpb_tile.xy;\n            float param_7 = _848.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _848, fa_env_smp, fa_probe_atlas) * _848.fa_rpb_tile.w);\n        }\n    }\n    if ((_6266 || _6316) || _6347)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_848);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5629 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5632 = _5629.x;\n    float _5634 = _5629.z;\n    float2 e = float2(_5632, _5634);\n    if (_5629.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5634)) * ((_5632 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5632)) * ((_5634 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10878 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10883 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10888 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10893 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10896 = _10893.z < 0.5;\n    bool _10904;\n    if (!_10896)\n    {\n        _10904 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10904 = _10896;\n    }\n    if (_10904)\n    {\n        return float3(0.0);\n    }\n    float _10911 = fast::max(_10878.w, 9.9999997473787516355514526367188e-05);\n    float3 _10914 = _10883.xyz;\n    float3 _10918 = _10878.xyz;\n    float3 _10922 = (fa_world_pos - _10918) / float3(_10911);\n    float3 _10931 = fast::min(_10922 + float3(0.5), (_10914 - float3(0.5)) - _10922);\n    float _10940 = fast::min(_10931.x, fast::min(_10931.y, _10931.z));\n    if (!(_10940 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _10955 = _10914 - float3(1.0);\n    float3 _10956 = fast::clamp(_10922, float3(0.0), _10955);\n    float3 _10964 = fast::min(floor(_10956), fast::max(_10914 - float3(2.0), float3(0.0)));\n    float3 _10968 = _10956 - _10964;\n    float3 _10979 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10911));\n    int _10984 = int(_10888.y + 0.5);\n    float _10989 = 0.3257350027561187744140625 * n.y;\n    float _10993 = 0.3257350027561187744140625 * n.z;\n    float _10997 = 0.3257350027561187744140625 * n.x;\n    float _11004 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11011 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11020 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11027 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11040 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11047 = 8 + int(_10893.w);\n    float _11074;\n    float _11087;\n    float _11101;\n    for (int k = 0; k < _11047; k++)\n    {\n        float _11060 = float(k & 1);\n        float _11064 = float((k >> 1) & 1);\n        float _11068 = float((k >> 2) & 1);\n        if (_11060 > 0.5)\n        {\n            _11074 = _10968.x;\n        }\n        else\n        {\n            _11074 = 1.0 - _10968.x;\n        }\n        if (_11064 > 0.5)\n        {\n            _11087 = _10968.y;\n        }\n        else\n        {\n            _11087 = 1.0 - _10968.y;\n        }\n        if (_11068 > 0.5)\n        {\n            _11101 = _10968.z;\n        }\n        else\n        {\n            _11101 = 1.0 - _10968.z;\n        }\n        float _11111 = (_11074 * _11087) * _11101;\n        if (!(_11111 > 0.0))\n        {\n            continue;\n        }\n        float3 _11124 = fast::min(_10964 + float3(_11060, _11064, _11068), _10955);\n        int _11144 = int(((_10888.x + _11124.x) + (_10883.x * (_11124.y + (_10883.y * _11124.z)))) + 0.5);\n        float2 _11158 = float2(float(_11144 % _10984) * 10.0, 1024.0 + (float(_11144 / _10984) * 11.0));\n        float2 param_4 = _11158 + float2(9.5, 10.5);\n        float4 _11166 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11169 = _11166.y < 0.5;\n        bool _11178;\n        if (!_11169)\n        {\n            _11178 = _11166.x > _10893.y;\n        }\n        else\n        {\n            _11178 = _11169;\n        }\n        if (_11178)\n        {\n            continue;\n        }\n        float3 _11190 = _10979 - (_10918 + (_11124 * _10911));\n        float _11193 = length(_11190);\n        float3 _11199 = _11190 / float3(fast::max(_11193, 9.9999997473787516355514526367188e-05));\n        float _11209 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11199, n) + 1.0) * 0.5);\n        float w = _11111 * (_11209 * _11209);\n        float3 param_5 = _11199;\n        float2 param_6 = (_11158 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11228 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11235 = _11193 / fast::max(_10888.z, 9.9999997473787516355514526367188e-05);\n        float _11238 = _11228.x;\n        if (_11235 > _11238)\n        {\n            float _11251 = fast::max(_11228.y - (_11238 * _11238), 0.0);\n            float _11256 = _11235 - _11238;\n            float _11265 = _11251 / fast::max(_11251 + (_11256 * _11256), 9.9999999600419720025001879548654e-13);\n            w *= ((_11265 * _11265) * _11265);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11158 + float2(0.5, 10.5);\n        float2 param_8 = _11158 + float2(1.5, 10.5);\n        float2 param_9 = _11158 + float2(2.5, 10.5);\n        float2 param_10 = _11158 + float2(3.5, 10.5);\n        float2 param_11 = _11158 + float2(4.5, 10.5);\n        float2 param_12 = _11158 + float2(5.5, 10.5);\n        float2 param_13 = _11158 + float2(6.5, 10.5);\n        float2 param_14 = _11158 + float2(7.5, 10.5);\n        float2 param_15 = _11158 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _10989)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _10993)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _10997)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11004)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11011)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11020)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11027)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11040)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_10940 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11389;\n    if (_848.fa_gi.z > 0.5)\n    {\n        _11389 = _10893.x;\n    }\n    else\n    {\n        _11389 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10888.w * _11389);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _11410 = _848.fa_stereo_px.x > 0.0;\n    bool _11418;\n    if (_11410)\n    {\n        _11418 = gl_FragCoord.x >= _848.fa_stereo_px.x;\n    }\n    else\n    {\n        _11418 = _11410;\n    }\n    float4 _11419;\n    if (_11418)\n    {\n        _11419 = _848.fa_camera_pos_r;\n    }\n    else\n    {\n        _11419 = _848.fa_camera_pos;\n    }\n    float3 _11431 = fast::normalize(_11419.xyz - fa_world_pos);\n    int _11436 = int(_848.fa_gi.x + 0.5);\n    int _11441 = int(_848.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11441) && (k < 8); k++)\n    {\n        int param = _11436 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11431;\n        float3 _11466 = fa_gi_grid(param, param_1, param_2, param_3, _848, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11471 = param_3 * left;\n        acc += (_11466 * _11471);\n        left -= _11471;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_848.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11500 = fa_gi_light(param, param_1, _848, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _11500;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _848, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_848.fa_gi_px.x > 0.5)\n    {\n        float4 _11542 = float4(fa_world_pos, 1.0);\n        float2 _11561 = float2(dot(_848.fa_ct_vpx, _11542), dot(_848.fa_ct_vpy, _11542)) / float2(fast::max(dot(_848.fa_ct_vpw, _11542), 9.9999997473787516355514526367188e-05));\n        float _11570;\n        if (_848.fa_ct_a.y > 0.5)\n        {\n            _11570 = (_11561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11570 = 0.5 - (_11561.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_11561.x * 0.5) + 0.5, _11570) * _848.fa_ct_a.zw), int2(0), int2(_848.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_848.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _848.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _848, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_848.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _848, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_848.fa_cl_info.x) + int(_848.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _848, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _848)\n{\n    return li * ((_848.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _848) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8437;\n    if (fa_lm.z > 0.5)\n    {\n        _8437 = 0.0;\n    }\n    else\n    {\n        _8437 = 1.0 - fast::clamp(_848.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8447 = _8437 < 1.0;\n    bool _8453;\n    if (_8447)\n    {\n        int param = li;\n        _8453 = fa_light_baked(param, _848, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _8453 = _8447;\n    }\n    return _8453 ? _8437 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _848) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _848);\n    float3 _8708 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8714;\n    if (fa_light_type(param_2, _848, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8714 = fast::normalize(_8708);\n    }\n    else\n    {\n        _8714 = fast::normalize(_8708 - world_pos);\n    }\n    float3 _8729;\n    if (dot(gn, _8714) < 0.0)\n    {\n        _8729 = -gn;\n    }\n    else\n    {\n        _8729 = gn;\n    }\n    return _8729;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1035 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1048 = (c - (ru * hx)) - p;\n        float3 _1054 = ru * (2.0 * hx);\n        float _1060 = fast::max(dot(_1054, _1054), 9.9999999392252902907785028219223e-09);\n        float _1064 = dot(_1048, _1054);\n        float t = fast::clamp((-_1064) / _1060, 0.0, 1.0);\n        if (_1035)\n        {\n            float _1079 = dot(r, _1054);\n            float _1085 = _1060 - (_1079 * _1079);\n            if (abs(_1085) > (9.9999997473787516355514526367188e-06 * _1060))\n            {\n                t = fast::clamp(((dot(r, _1048) * _1079) - _1064) / _1085, 0.0, 1.0);\n            }\n        }\n        return (p + _1048) + (_1054 * t);\n    }\n    float3 q = p;\n    float _1117 = dot(r, axis);\n    bool _1125;\n    if (_1035)\n    {\n        _1125 = abs(_1117) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1125 = _1035;\n    }\n    if (_1125)\n    {\n        float _1135 = dot(c - p, axis) / _1117;\n        if (_1135 > 0.0)\n        {\n            q = p + (r * _1135);\n        }\n    }\n    float3 _1148 = q - c;\n    float2 xy = float2(dot(_1148, ru), dot(_1148, uu));\n    if (shape > 0.5)\n    {\n        float _1163 = length(xy);\n        if (_1163 > hx)\n        {\n            xy *= (hx / _1163);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _722 = abs(d);\n    float _724 = _722.x;\n    float _726 = _722.y;\n    bool _727 = _724 >= _726;\n    bool _735;\n    if (_727)\n    {\n        _735 = _724 >= _722.z;\n    }\n    else\n    {\n        _735 = _727;\n    }\n    int _736;\n    if (_735)\n    {\n        _736 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _750;\n        if (_726 >= _722.z)\n        {\n            _750 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _750 = (d.z > 0.0) ? 4 : 5;\n        }\n        _736 = _750;\n    }\n    return _736;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _955 = dot(d, right);\n    float _959 = dot(d, up);\n    float _970;\n    if (((_955 * _955) + (_959 * _959)) > 1.0000000133514319600180897396058e-10)\n    {\n        _970 = precise::atan2(_959, _955) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _970 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_970 - floor(_970)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1201 = fa_light_base(param, _848);\n    bool _1205 = _848.fa_ambient.w > 4.5;\n    int param_1 = _1201;\n    float4 _1209 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1201 + 1;\n    float4 _1214 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1217 = _1214.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1229 = _1205 && (_1217 > 2.5);\n    fa_light_is_area = _1229;\n    bool _1231 = _1217 < 0.5;\n    float3 l;\n    if (_1231)\n    {\n        l = fast::normalize(_1209.xyz);\n        if (_1205)\n        {\n            int param_3 = _1201 + 6;\n            float4 _1245 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1245.z > 0.5)\n            {\n                int param_4 = _1201 + 4;\n                float4 _1255 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1201 + 5;\n                float4 _1260 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1245.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1255.xyz) * _1255.w, (-dot(world_pos, _1260.xyz)) * _1260.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1290 = _1209.xyz;\n        float3 _1292 = _1290 - world_pos;\n        float3 to_light = _1292;\n        float _1295 = length(_1292);\n        float reach = _1295;\n        bool front = true;\n        if (_1229)\n        {\n            int param_8 = _1201 + 7;\n            reach = fast::max(_1295 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1201 + 4;\n            float4 _1319 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1201 + 5;\n            float4 _1324 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1201 + 6;\n            float4 _1329 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1330 = _1329.w;\n            int param_12 = _1201 + 2;\n            float3 _1337 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1339 = _1330 > 1.5;\n            bool _1347;\n            if (!_1339)\n            {\n                _1347 = dot(_1337, to_light) < 0.0;\n            }\n            else\n            {\n                _1347 = _1339;\n            }\n            front = _1347;\n            float3 r = float3(0.0);\n            bool _1354 = _848.fa_stereo_px.x > 0.0;\n            bool _1365;\n            if (_1354)\n            {\n                _1365 = gl_FragCoord.x >= _848.fa_stereo_px.x;\n            }\n            else\n            {\n                _1365 = _1354;\n            }\n            float4 _1366;\n            if (_1365)\n            {\n                _1366 = _848.fa_camera_pos_r;\n            }\n            else\n            {\n                _1366 = _848.fa_camera_pos;\n            }\n            float3 _1379 = _1366.xyz - world_pos;\n            bool _1383 = dot(n, n) > 0.5;\n            bool _1391;\n            if (_1383)\n            {\n                _1391 = dot(_1379, _1379) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1391 = _1383;\n            }\n            if (_1391)\n            {\n                r = reflect(-fast::normalize(_1379), fast::normalize(n));\n            }\n            float3 param_13 = _1290;\n            float3 param_14 = _1337;\n            float3 param_15 = _1319.xyz;\n            float3 param_16 = _1324.xyz;\n            float param_17 = _1319.w;\n            float param_18 = _1324.w;\n            float param_19 = _1330;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1427 = length(to_light);\n        dist = _1427;\n        l = to_light / float3(fast::max(_1427, 9.9999997473787516355514526367188e-05));\n        float _1441 = reach / fast::max(_1209.w, 0.001000000047497451305389404296875);\n        float _1447 = fast::clamp(1.0 - (_1441 * _1441), 0.0, 1.0);\n        float _1449;\n        if (front)\n        {\n            _1449 = _1447 * _1447;\n        }\n        else\n        {\n            _1449 = 0.0;\n        }\n        atten = _1449;\n        bool _1460 = _1217 < 2.5;\n        if ((_1217 > 1.5) && _1460)\n        {\n            int param_22 = _1201 + 2;\n            float4 _1468 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1478 = _1468.w;\n            int param_23 = _1201 + 3;\n            float4 _1483 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1484 = _1483.x;\n            float cos_inner = _1484;\n            if (_1484 > 1.5)\n            {\n                cos_inner = mix(_1478, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1478, cos_inner, dot(-l, fast::normalize(_1468.xyz)));\n        }\n        if (_1205 && (_1217 < 1.5))\n        {\n            int param_24 = _1201 + 6;\n            float4 _1508 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1508.z > 0.5)\n            {\n                float3 _1516 = -to_light;\n                int param_25 = _1201 + 4;\n                int param_26 = _1201 + 5;\n                float3 _1530 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1534 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1543 = float3(dot(_1516, _1530), dot(_1516, _1534), dot(_1516, cross(_1530, _1534)));\n                float3 param_27 = _1543;\n                int _1547 = fa_cube_face(param_27);\n                int param_28 = _1547;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1574 = float2(dot(_1543, cross(param_29, param_30)), dot(_1543, param_30)) / float2(fast::max(dot(_1543, param_29), 9.9999997473787516355514526367188e-05));\n                int _1578 = _1547 / 3;\n                float2 param_31 = _1508.xy + (float2(float(_1547 - (_1578 * 3)), float(_1578)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1574.x), 0.5 - (0.5 * _1574.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1201 + 7;\n            float4 _1608 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1608.z > 0.5)\n            {\n                int param_34 = _1201 + 2;\n                int param_35 = _1201 + 4;\n                int param_36 = _1201 + 5;\n                float2 param_37 = _1608.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1205 && _1460)\n            {\n                int param_42 = _1201 + 6;\n                float4 _1655 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1201 + 7;\n                float4 _1660 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1663 = _1655.z > 0.5;\n                bool _1670;\n                if (!_1663)\n                {\n                    _1670 = _1660.z > 0.5;\n                }\n                else\n                {\n                    _1670 = _1663;\n                }\n                if (_1670)\n                {\n                    int param_44 = _1201 + 2;\n                    float4 _1677 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1681 = fast::normalize(_1677.xyz);\n                    int param_45 = _1201 + 4;\n                    float4 _1686 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1201 + 5;\n                    float4 _1691 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1663)\n                    {\n                        float3 _1699 = -to_light;\n                        float _1706 = _1677.w;\n                        float _1722 = 0.5 / fast::max(dot(_1699, _1681) * (sqrt(fast::max(1.0 - (_1706 * _1706), 0.0)) / fast::max(_1706, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1655.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1699, _1686.xyz) * _1722), 0.5 - (dot(_1699, _1691.xyz) * _1722));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1660.z > 0.5)\n                    {\n                        float2 param_49 = _1660.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1681;\n                        float3 param_52 = _1686.xyz;\n                        float3 param_53 = _1691.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13002 = _1214.xyz * atten;\n    if (_1205)\n    {\n        _13002 *= fa_light_tint;\n    }\n    int _1791;\n    if (_1231)\n    {\n        _1791 = 0;\n    }\n    else\n    {\n        _1791 = ((_1217 > 1.5) && (_1217 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13002, atten, 1.0, dist, _1791 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2547)\n{\n    float _2535;\n    if (i == 0)\n    {\n        _2535 = _2547.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2553;\n        if (i == 1)\n        {\n            _2553 = _2547.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2561;\n            if (i == 2)\n            {\n                _2561 = _2547.fa_shadow_split.z;\n            }\n            else\n            {\n                _2561 = _2547.fa_shadow_split.w;\n            }\n            _2553 = _2561;\n        }\n        _2535 = _2553;\n    }\n    return _2535;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2547)\n{\n    int param = (int(_2547.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2547)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3004 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2547);\n    int _3007 = entry & 3;\n    float _3010;\n    if (_3007 == 0)\n    {\n        _3010 = _3004.x;\n    }\n    else\n    {\n        float _3018;\n        if (_3007 == 1)\n        {\n            _3018 = _3004.y;\n        }\n        else\n        {\n            float _3026;\n            if (_3007 == 2)\n            {\n                _3026 = _3004.z;\n            }\n            else\n            {\n                _3026 = _3004.w;\n            }\n            _3018 = _3026;\n        }\n        _3010 = _3018;\n    }\n    return _3010;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2547)\n{\n    float _3053 = 0.125 * exp2(float(level0));\n    float _3059 = exp2(float(got - level0));\n    float _3082 = _3053 * _3059;\n    return float4(_2547.fa_vsm_win[got].xy + (floor((page + floor(((_2547.fa_vsm_win[level0].xy - _2547.fa_vsm_win[got].xy) / float2(_3053)) + float2(0.5))) / float2(_3059)) * _3082), _3082, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2547)\n{\n    float _3101 = 0.125 * exp2(float(level0));\n    float2 _3110 = floor((at - _2547.fa_vsm_win[level0].xy) / float2(_3101));\n    float _3112 = _3110.x;\n    bool _3113 = _3112 < 0.0;\n    bool _3120;\n    if (!_3113)\n    {\n        _3120 = _3110.y < 0.0;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    bool _3127;\n    if (!_3120)\n    {\n        _3127 = _3112 >= 64.0;\n    }\n    else\n    {\n        _3127 = _3120;\n    }\n    bool _3134;\n    if (!_3127)\n    {\n        _3134 = _3110.y >= 64.0;\n    }\n    else\n    {\n        _3134 = _3127;\n    }\n    if (_3134)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3150 = (int2(_2547.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3110)) & int2(63);\n    int param = level0;\n    int param_1 = (_3150.y * 64) + _3150.x;\n    float _3162 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2547);\n    if (_3162 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3174 = (int(_3162 + 0.5) >> 14) & 15;\n    if (_3174 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3174;\n        float2 param_4 = _3110;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2547).xyz, _3162);\n    }\n    return float4(_2547.fa_vsm_win[level0].xy + (_3110 * _3101), _3101, _3162);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2547)\n{\n    int _3211 = int(found.w + 0.5);\n    int _3219 = (_3211 & 16383) - 1;\n    int _3225 = int(_2547.fa_vsm_az.w + 0.5);\n    float _3229 = found.z * 0.0078125;\n    float _3234;\n    if (_2547.fa_shadow_bias.y > 0.0)\n    {\n        _3234 = _2547.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3234 = found.z * 0.01171875;\n    }\n    float _3247 = _3234 * b.z;\n    int _3273 = _3219 / _3225;\n    float2 _3284 = float2(float(_3219 - (_3273 * _3225)), float(_3273)) * 136.0;\n    uv = ((_3284 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3247)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2547.fa_vsm_atlas.xy;\n    rect = float4((_3284 + float2(0.5)) / _2547.fa_vsm_atlas.xy, (_3284 + float2(135.5)) / _2547.fa_vsm_atlas.xy);\n    float _3318 = fast::max(_2547.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3323;\n    if (_2547.fa_shadow_bias.x > 0.0)\n    {\n        _3323 = _2547.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3323 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3247)) - _2547.fa_vsm_ax.w) * _2547.fa_vsm_ay.w, 0.0, 1.0) - ((_3323 * (1.0 + (0.5 * b.w))) / _3318), _3229, _3318, ((_3229 * fast::min(b.w, 3.0)) * 0.5) / _3318);\n    fa_vsm_fresh = float(_3211 >> 18);\n    return (_3211 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2547)\n{\n    float _2851 = fast::max(_2547.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2856 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2862 = sqrt(1.0 - (_2856 * _2856));\n    float _2870 = fast::min(_2862 / fast::max(_2856, 0.20000000298023223876953125), 4.0);\n    float _2875;\n    if (_2547.fa_shadow_bias.y > 0.0)\n    {\n        _2875 = _2547.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2875 = 1.5 * _2547.fa_shadow_info[ci].x;\n    }\n    float4 _2900 = _2547.fa_shadow_mat[ci] * float4(world + (n * (_2875 * _2862)), 1.0);\n    rect = _2547.fa_shadow_rect[ci];\n    uv = _2900.xy;\n    z = float4(0.0);\n    float _2908 = _2900.x;\n    bool _2911 = _2908 < rect.x;\n    bool _2920;\n    if (!_2911)\n    {\n        _2920 = _2908 > rect.z;\n    }\n    else\n    {\n        _2920 = _2911;\n    }\n    bool _2929;\n    if (!_2920)\n    {\n        _2929 = _2900.y < rect.y;\n    }\n    else\n    {\n        _2929 = _2920;\n    }\n    bool _2938;\n    if (!_2929)\n    {\n        _2938 = _2900.y > rect.w;\n    }\n    else\n    {\n        _2938 = _2929;\n    }\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2900.z > 1.0;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    if (_2945)\n    {\n        return false;\n    }\n    float _2954;\n    if (_2547.fa_shadow_bias.x > 0.0)\n    {\n        _2954 = _2547.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2954 = 1.5 * _2547.fa_shadow_info[ci].x;\n    }\n    z = float4(_2900.z - ((_2954 * (1.0 + (0.5 * _2870))) / _2851), _2547.fa_shadow_info[ci].x, _2851, ((_2547.fa_shadow_info[ci].x * fast::min(_2870, 3.0)) * 0.5) / _2851);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2594 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2598;\n    if (conv.x < 0.5)\n    {\n        _2598 = _2594;\n    }\n    else\n    {\n        _2598 = (conv.y * conv.z) / (conv.z - (_2594 * (conv.z - conv.y)));\n    }\n    return _2598;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _848, thread float4& gl_FragCoord)\n{\n    float _2496;\n    if (gl_FragCoord.x >= _848.fa_stereo_px.x)\n    {\n        _2496 = _848.fa_stereo_px.x;\n    }\n    else\n    {\n        _2496 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2496, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _848, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2644 = fa_shadow_noise(_848, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2650 = float2(cos(_2644), sin(_2644));\n    float2 dir = _2650;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2659;\n        if (k < 0.0)\n        {\n            _2659 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2659 = k;\n        }\n        float _2682 = fast::clamp((_2659 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2700 = sqrt((float(i) + 0.5) * 0.0625) * _2682;\n            float2 param_3 = uv + (dir * (_2547.fa_shadow_bias.zw * _2700));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2714 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2714 < (zr - (_2700 * plane)))\n            {\n                sum += _2714;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2742 = sum / cnt;\n        float _2752;\n        if (k < 0.0)\n        {\n            _2752 = (-k) / fast::max(_2742, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2752 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2742, 0.0) * unit) * _2752) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2650;\n    }\n    float lit = 0.0;\n    int _2786 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2786; i_1++)\n    {\n        float _2805 = sqrt((float(i_1) + 0.5) / float(_2786)) * radius;\n        float2 param_7 = uv + (dir * (_2547.fa_shadow_bias.zw * _2805));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2805 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2786);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_shadow_tex)\n{\n    if (_848.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4307 = int(_2547.fa_shadow_cfg.x + 0.5);\n    if (_4307 < 1)\n    {\n        return 1.0;\n    }\n    bool _4316 = _2547.fa_shadow_lcfg.y > 0.5;\n    float _4326 = dot(world - _2547.fa_shadow_eye.xyz, _2547.fa_shadow_fwd.xyz);\n    float _4329;\n    if (_4316)\n    {\n        _4329 = _2547.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4307 - 1;\n        _4329 = fa_shadow_split_at(param, _2547);\n    }\n    if (_4326 > _4329)\n    {\n        return 1.0;\n    }\n    int _4351 = int(_2547.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4316)\n    {\n        int _4368 = int(_2547.fa_vsm_sel.w + 0.5);\n        float _4383 = log2(fast::max(((_2547.fa_vsm_sel.x * _4326) + _2547.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2547.fa_vsm_sel.z;\n        int _4388 = clamp(int(floor(_4383)), 0, _4368);\n        own = _4388;\n        if (((_2547.fa_shadow_cfg.y > 0.0) && (_4383 > 0.0)) && (_4388 < _4368))\n        {\n            t = fast::clamp((fract(_4383) - (1.0 - _2547.fa_shadow_cfg.y)) / _2547.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4413 = (_4351 == 2) && (own < _4368);\n        wide = _4413;\n        int _4415;\n        if (_4413)\n        {\n            _4415 = min((own + 2), _4368);\n        }\n        else\n        {\n            _4415 = own;\n        }\n        m = _4415;\n        end = _4368 + 1;\n        tries = _4368 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4431 = _4307 > 1;\n        bool _4438;\n        if (_4431)\n        {\n            _4438 = _4326 > _2547.fa_shadow_split.x;\n        }\n        else\n        {\n            _4438 = _4431;\n        }\n        if (_4438)\n        {\n            m = 1;\n        }\n        bool _4442 = _4307 > 2;\n        bool _4449;\n        if (_4442)\n        {\n            _4449 = _4326 > _2547.fa_shadow_split.y;\n        }\n        else\n        {\n            _4449 = _4442;\n        }\n        if (_4449)\n        {\n            m = 2;\n        }\n        bool _4453 = _4307 > 3;\n        bool _4460;\n        if (_4453)\n        {\n            _4460 = _4326 > _2547.fa_shadow_split.z;\n        }\n        else\n        {\n            _4460 = _4453;\n        }\n        if (_4460)\n        {\n            m = 3;\n        }\n        int _4464 = min(_4307, 4);\n        end = _4464;\n        tries = _4464;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4316)\n    {\n        pa = float4(dot(world, _2547.fa_vsm_ax.xyz), dot(world, _2547.fa_vsm_ay.xyz), dot(n, _2547.fa_vsm_ax.xyz), dot(n, _2547.fa_vsm_ay.xyz));\n        float _4500 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4506 = sqrt(1.0 - (_4500 * _4500));\n        pb = float4(dot(world, _2547.fa_vsm_az.xyz), dot(n, _2547.fa_vsm_az.xyz), _4506, fast::min(_4506 / fast::max(_4500, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4599;\n    int _4670;\n    float _4698;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4316)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4553 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2547);\n            float _4555 = _4553.w;\n            bool _4556 = _4555 >= 0.0;\n            has = _4556;\n            none = (_4555 > (-1.5)) && (!_4556);\n            if (_4556)\n            {\n                float4 param_3 = _4553;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4576 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2547);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4576;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4592 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2547);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4592;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4599 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4599 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4351;\n            float param_25 = _2547.fa_shadow_cfg.w;\n            float param_26 = _4599;\n            float _4641 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _848, fa_shadow_smp, gl_FragCoord, _2547, fa_shadow_tex);\n            v = _4641;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4670 = end;\n            }\n            else\n            {\n                _4670 = m + 1;\n            }\n            m = _4670;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4316)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2547.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4698 = fa_shadow_split_at(param_27, _2547);\n                }\n                else\n                {\n                    _4698 = _2547.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4717 = _2547.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2547) - _4698, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4326 - (fa_shadow_split_at(param_29, _2547) - _4717)) / _4717, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4316)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4316)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4766 = fast::max(_2547.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2547.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4326 - (_2547.fa_shadow_split.x - _4766)) / _4766, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4787;\n        if ((found + 1) < _4307)\n        {\n            _4787 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4787 = 1.0;\n        }\n        s = mix(s, _4787, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4959 = _848.fa_ct_b.y > 0.5;\n    bool _4965;\n    if (_4959)\n    {\n        _4965 = _848.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4965 = _4959;\n    }\n    if (_4965)\n    {\n        float _4979 = dot(_848.fa_ct_fwd.xyz, fa_world_pos) + _848.fa_ct_fwd.w;\n        float4 _4987 = float4(fa_world_pos, 1.0);\n        float _4993 = dot(_848.fa_ct_vpw, _4987);\n        if (_4993 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5012 = float2(dot(_848.fa_ct_vpx, _4987), dot(_848.fa_ct_vpy, _4987)) / float2(_4993);\n            float _5017 = (_5012.x * 0.5) + 0.5;\n            float _5021;\n            if (_848.fa_ct_a.y > 0.5)\n            {\n                _5021 = (_5012.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5021 = 0.5 - (_5012.y * 0.5);\n            }\n            bool _5037 = _5017 >= 0.0;\n            bool _5043;\n            if (_5037)\n            {\n                _5043 = _5017 < 1.0;\n            }\n            else\n            {\n                _5043 = _5037;\n            }\n            bool _5049;\n            if (_5043)\n            {\n                _5049 = _5021 >= 0.0;\n            }\n            else\n            {\n                _5049 = _5043;\n            }\n            bool _5055;\n            if (_5049)\n            {\n                _5055 = _5021 < 1.0;\n            }\n            else\n            {\n                _5055 = _5049;\n            }\n            if (_5055)\n            {\n                float4 _5080 = fa_screen_tex.read(uint2(clamp(int2(float2(_5017, _5021) * _848.fa_ct_a.zw), int2(0), int2(_848.fa_ct_a.zw) - int2(1))), 0);\n                bool _5083 = _5080.w > 0.5;\n                bool _5099;\n                if (_5083)\n                {\n                    _5099 = abs(_4979 - _5080.x) <= (((0.00200000009499490261077880859375 * _4979) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5099 = _5083;\n                }\n                if (_5099)\n                {\n                    rt_hit = true;\n                    rt_vis = _5080.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5106 = !rt_hit;\n    bool _5113;\n    if (!_5106)\n    {\n        _5113 = _848.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5113 = _5106;\n    }\n    if (_5113)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5122 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _848, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2547, fa_shadow_tex);\n        sun = _5122;\n    }\n    if (rt_hit)\n    {\n        float _5129;\n        if (_848.fa_ct_b.z > 0.5)\n        {\n            _5129 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5129 = rt_vis;\n        }\n        return _5129;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5152 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5155 = _5152.w > 0.5;\n    bool _5165;\n    if (_5155)\n    {\n        _5165 = abs(d - _5152.x) <= tol;\n    }\n    else\n    {\n        _5165 = _5155;\n    }\n    if (_5165)\n    {\n        best = fast::min(best, mod(floor(_5152.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2547)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3382 = int(face.y + 0.5);\n    int _3393 = 32 >> _3382;\n    int _3396 = 32 >> ((want < _3382) ? _3382 : want);\n    int n = _3396;\n    float2 _3408 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3420 = int2(fast::clamp(floor(_3408 * float(_3396)), float2(0.0), float2(float(_3396 - 1))));\n    int2 page = _3420;\n    int _3438 = (((((_3393 * _3393) - (_3396 * _3396)) * 4) / 3) + (_3420.y * _3396)) + _3420.x;\n    int param = int(face.x + 0.5) + (_3438 >> 2);\n    float4 _3448 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3451 = _3438 & 3;\n    float _3455;\n    if (_3451 == 0)\n    {\n        _3455 = _3448.x;\n    }\n    else\n    {\n        float _3463;\n        if (_3451 == 1)\n        {\n            _3463 = _3448.y;\n        }\n        else\n        {\n            float _3471;\n            if (_3451 == 2)\n            {\n                _3471 = _3448.z;\n            }\n            else\n            {\n                _3471 = _3448.w;\n            }\n            _3463 = _3471;\n        }\n        _3455 = _3463;\n    }\n    if (_3455 < 0.5)\n    {\n        return -1;\n    }\n    int _3490 = int(_3455 + 0.5);\n    int _3494 = (_3490 >> 14) & 15;\n    int _3496 = 32 >> _3494;\n    n = _3496;\n    float _3499 = float(_3496);\n    page = int2(fast::clamp(floor(_3408 * _3499), float2(0.0), float2(float(_3496 - 1))));\n    int _3511 = (_3490 & 16383) - 1;\n    int _3516 = int(_2547.fa_vsm_az.w + 0.5);\n    float _3527 = ((2.0 * face.z) * q.z) / (_3499 * 128.0);\n    float _3532;\n    if (biases.y > 0.0)\n    {\n        _3532 = biases.y;\n    }\n    else\n    {\n        _3532 = 1.5 * _3527;\n    }\n    float3 _3546 = q + (dq * _3532);\n    float _3554 = _3546.z;\n    int _3574 = _3511 / _3516;\n    float2 _3584 = float2(float(_3511 - (_3574 * _3516)), float(_3574)) * 136.0;\n    uv = ((_3584 + float2(4.0)) + fast::clamp(((((_3546.xy / float2((2.0 * face.z) * fast::max(_3554, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2547.fa_vsm_atlas.xy;\n    rect = float4((_3584 + float2(0.5)) / _2547.fa_vsm_atlas.xy, (_3584 + float2(135.5)) / _2547.fa_vsm_atlas.xy);\n    float _3614;\n    if (biases.x > 0.0)\n    {\n        _3614 = biases.x;\n    }\n    else\n    {\n        _3614 = 1.5 * _3527;\n    }\n    z = float4(_3554 - (_3614 * (1.0 + (0.5 * biases.z))), _3527, (_3527 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3490 >> 18);\n    return _3494;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_shadow_tex)\n{\n    bool _3648 = _848.fa_pbr.z < 0.5;\n    bool _3655;\n    if (!_3648)\n    {\n        _3655 = _2547.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3655 = _3648;\n    }\n    if (_3655)\n    {\n        return 1.0;\n    }\n    int param = (int(_2547.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3668 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3669 = _3668.x;\n    if (_3669 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3678 = int(_3669 + 0.5);\n    int param_1 = _3678;\n    float4 _3682 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3678 + 1;\n    float4 _3687 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3690 = _3682.y;\n    if (_3690 > 0.0)\n    {\n        float _3707 = 1.0 - smoothstep(0.75 * _3690, _3690, length(world - _2547.fa_shadow_eye.xyz));\n        fade = _3707;\n        if (_3707 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3715 = _3682.x;\n    bool _3716 = _3715 > 2.5;\n    int face = 0;\n    bool _3720 = _3715 > 3.5;\n    bool _3732;\n    if (!_3720)\n    {\n        bool _3725 = !_3716;\n        bool _3731;\n        if (_3725)\n        {\n            _3731 = _3715 > 1.5;\n        }\n        else\n        {\n            _3731 = _3725;\n        }\n        _3732 = _3731;\n    }\n    else\n    {\n        _3732 = _3720;\n    }\n    if (_3732)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3746 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3752 = sqrt(1.0 - (_3746 * _3746));\n    int _3757 = int(_3682.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3716)\n    {\n        int param_4 = _3678 + 2;\n        float4 _3776 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3678 + 3) + face;\n        float4 _3783 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3783.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3794 = world - lpos;\n        float3 axis;\n        if (_3720)\n        {\n            int param_6 = face;\n            float3 param_7 = _3794;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3752;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3678 + 4;\n            float3 _3824 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3678 + 5;\n            float3 _3830 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3678 + 6;\n            float3 _3836 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3794, _3824), dot(_3794, _3830), dot(_3794, _3836));\n            float3 _3856 = float3(dot(n, _3824), dot(n, _3830), dot(n, _3836));\n            axis = _3856;\n            dq = _3856 * _3752;\n        }\n        planes = _3776.xy;\n        bool _3866 = q.z < _3776.x;\n        bool _3875;\n        if (!_3866)\n        {\n            _3875 = q.z > planes.y;\n        }\n        else\n        {\n            _3875 = _3866;\n        }\n        bool _3888;\n        if (!_3875)\n        {\n            _3888 = abs(q.x) > (_3776.w * q.z);\n        }\n        else\n        {\n            _3888 = _3875;\n        }\n        bool _3901;\n        if (!_3888)\n        {\n            _3901 = abs(q.y) > (_3776.w * q.z);\n        }\n        else\n        {\n            _3901 = _3888;\n        }\n        if (_3901)\n        {\n            return 1.0;\n        }\n        float _3908 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3687.xy, fast::min(sqrt(1.0 - (_3908 * _3908)) / fast::max(abs(dot(n, _3794)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3783.xy, _3776.w, 0.0);\n        int _3981 = clamp(int(floor(log2(fast::max(fast::max((_2547.fa_vsm_sel.x * dot(world - _2547.fa_shadow_eye.xyz, _2547.fa_shadow_fwd.xyz)) + _2547.fa_vsm_sel.y, 0.0) / fast::max(_3776.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3687.z)), int(_3783.z + 0.5), 5);\n        own = _3981;\n        bool _3986 = (_3757 == 2) && (_3981 < 5);\n        wide = _3986;\n        tries = _3986 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3995 = (_3678 + 2) + (face * 6);\n        int param_15 = _3995;\n        int param_16 = _3995 + 1;\n        int param_17 = _3995 + 3;\n        float4 _4009 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3995 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3995 + 5;\n        float4 _4018 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4030 = _4018.x * fast::max(dot(_4009, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4047 = fast::clamp(dot(n, _4009.xyz), -1.0, 1.0);\n        float _4066 = fast::min(sqrt(1.0 - (_4047 * _4047)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4009, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4069 = _3687.y;\n        float _4071;\n        if (_4069 > 0.0)\n        {\n            _4071 = _4069;\n        }\n        else\n        {\n            _4071 = 1.5 * _4030;\n        }\n        float4 _4091 = float4(world + (n * (_4071 * _3752)), 1.0);\n        float _4095 = dot(_4009, _4091);\n        if (_4095 < _4018.y)\n        {\n            return 1.0;\n        }\n        float2 _4112 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4091), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4091)) / float2(_4095);\n        uv = _4112;\n        bool _4117 = _4112.x < rect.x;\n        bool _4126;\n        if (!_4117)\n        {\n            _4126 = uv.x > rect.z;\n        }\n        else\n        {\n            _4126 = _4117;\n        }\n        bool _4135;\n        if (!_4126)\n        {\n            _4135 = uv.y < rect.y;\n        }\n        else\n        {\n            _4135 = _4126;\n        }\n        bool _4144;\n        if (!_4135)\n        {\n            _4144 = uv.y > rect.w;\n        }\n        else\n        {\n            _4144 = _4135;\n        }\n        if (_4144)\n        {\n            return 1.0;\n        }\n        float _4150 = _3687.x;\n        float _4152;\n        if (_4150 > 0.0)\n        {\n            _4152 = _4150;\n        }\n        else\n        {\n            _4152 = 1.5 * _4030;\n        }\n        z = float4(_4095 - (_4152 * (1.0 + (0.5 * _4066))), _4030, (_4030 * fast::min(_4066, 3.0)) * 0.5, 0.0);\n        planes = _4018.yz;\n    }\n    float s = -1.0;\n    int _4192;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4224;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3716)\n        {\n            if (wide)\n            {\n                _4192 = min((own + 2), 5);\n            }\n            else\n            {\n                _4192 = own;\n            }\n            int param_20 = _4192;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4213 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2547);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4213;\n            if (_4213 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4224 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4224 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3757;\n        float param_37 = _3682.w;\n        float param_38 = _4224;\n        float _4267 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _848, fa_shadow_smp, gl_FragCoord, _2547, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4267 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4267;\n        if (_3716)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4287;\n    if (s < 0.0)\n    {\n        _4287 = 1.0;\n    }\n    else\n    {\n        _4287 = mix(1.0, s, fade);\n    }\n    return _4287;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5185 = _848.fa_ct_b.w > 0.5;\n    bool _5191;\n    if (_5185)\n    {\n        _5191 = _848.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5191 = _5185;\n    }\n    bool _5197;\n    if (_5191)\n    {\n        _5197 = _2547.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5197 = _5191;\n    }\n    if (_5197)\n    {\n        int param = (int(_2547.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5209 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5210 = _5209.z;\n        if (_5210 > 0.5)\n        {\n            traced = true;\n            float _5223 = dot(_848.fa_ct_fwd.xyz, world) + _848.fa_ct_fwd.w;\n            float _5229 = ((0.00200000009499490261077880859375 * _5223) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5235 = float4(world, 1.0);\n            float _5240 = dot(_848.fa_ct_vpw, _5235);\n            if (_5240 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5257 = float2(dot(_848.fa_ct_vpx, _5235), dot(_848.fa_ct_vpy, _5235)) / float2(_5240);\n                float _5262 = (_5257.x * 0.5) + 0.5;\n                float _5266;\n                if (_848.fa_ct_a.y > 0.5)\n                {\n                    _5266 = (_5257.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5266 = 0.5 - (_5257.y * 0.5);\n                }\n                bool _5282 = _5262 >= 0.0;\n                bool _5288;\n                if (_5282)\n                {\n                    _5288 = _5262 < 1.0;\n                }\n                else\n                {\n                    _5288 = _5282;\n                }\n                bool _5294;\n                if (_5288)\n                {\n                    _5294 = _5266 >= 0.0;\n                }\n                else\n                {\n                    _5294 = _5288;\n                }\n                bool _5300;\n                if (_5294)\n                {\n                    _5300 = _5266 < 1.0;\n                }\n                else\n                {\n                    _5300 = _5294;\n                }\n                if (_5300)\n                {\n                    int2 _5307 = int2(_848.fa_ct_a.zw);\n                    int2 _5318 = clamp(int2(float2(_5262, _5266) * _848.fa_ct_a.zw), int2(0), _5307 - int2(1));\n                    float _5322;\n                    if (_5210 < 1.5)\n                    {\n                        _5322 = 1.0;\n                    }\n                    else\n                    {\n                        _5322 = (_5210 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5337 = fa_screen_tex.read(uint2(_5318), 0);\n                    bool _5340 = _5337.w > 0.5;\n                    bool _5350;\n                    if (_5340)\n                    {\n                        _5350 = abs(_5223 - _5337.x) <= _5229;\n                    }\n                    else\n                    {\n                        _5350 = _5340;\n                    }\n                    if (_5350)\n                    {\n                        best = mod(floor(_5337.z / _5322), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5318 + int2(-1);\n                        int2 param_2 = _5307;\n                        float param_3 = _5223;\n                        float param_4 = _5229;\n                        float param_5 = _5322;\n                        float param_6 = best;\n                        float _5375 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5375;\n                        int2 param_7 = _5318 + int2(0, -1);\n                        int2 param_8 = _5307;\n                        float param_9 = _5223;\n                        float param_10 = _5229;\n                        float param_11 = _5322;\n                        float param_12 = _5375;\n                        float _5390 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5390;\n                        int2 param_13 = _5318 + int2(1, -1);\n                        int2 param_14 = _5307;\n                        float param_15 = _5223;\n                        float param_16 = _5229;\n                        float param_17 = _5322;\n                        float param_18 = _5390;\n                        float _5405 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5405;\n                        int2 param_19 = _5318 + int2(-1, 0);\n                        int2 param_20 = _5307;\n                        float param_21 = _5223;\n                        float param_22 = _5229;\n                        float param_23 = _5322;\n                        float param_24 = _5405;\n                        float _5420 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5420;\n                        int2 param_25 = _5318 + int2(1, 0);\n                        int2 param_26 = _5307;\n                        float param_27 = _5223;\n                        float param_28 = _5229;\n                        float param_29 = _5322;\n                        float param_30 = _5420;\n                        float _5435 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5435;\n                        int2 param_31 = _5318 + int2(-1, 1);\n                        int2 param_32 = _5307;\n                        float param_33 = _5223;\n                        float param_34 = _5229;\n                        float param_35 = _5322;\n                        float param_36 = _5435;\n                        float _5450 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5450;\n                        int2 param_37 = _5318 + int2(0, 1);\n                        int2 param_38 = _5307;\n                        float param_39 = _5223;\n                        float param_40 = _5229;\n                        float param_41 = _5322;\n                        float param_42 = _5450;\n                        float _5465 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5465;\n                        int2 param_43 = _5318 + int2(1);\n                        int2 param_44 = _5307;\n                        float param_45 = _5223;\n                        float param_46 = _5229;\n                        float param_47 = _5322;\n                        float param_48 = _5465;\n                        float _5480 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5480;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5483 = !traced;\n    bool _5490;\n    if (!_5483)\n    {\n        _5490 = _848.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5490 = _5483;\n    }\n    if (_5490)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5503 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _848, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2547, fa_shadow_tex);\n        m = _5503;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_screen_tex)\n{\n    bool _7635 = _848.fa_ct_a.x < 0.5;\n    bool _7642;\n    if (!_7635)\n    {\n        _7642 = _2547.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7642 = _7635;\n    }\n    if (_7642)\n    {\n        return 1.0;\n    }\n    int param = (int(_2547.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7655 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7656 = _7655.y;\n    float len = _7656;\n    if (_7656 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7666 = _848.fa_stereo_px.x > 0.0;\n    bool _7674;\n    if (_7666)\n    {\n        _7674 = gl_FragCoord.x >= _848.fa_stereo_px.x;\n    }\n    else\n    {\n        _7674 = _7666;\n    }\n    float4 _7675;\n    if (_7674)\n    {\n        _7675 = _848.fa_camera_pos_r;\n    }\n    else\n    {\n        _7675 = _848.fa_camera_pos;\n    }\n    float _7686 = length(world - _7675.xyz);\n    float _7695 = 1.0 - smoothstep(0.5 * _848.fa_ct_b.x, _848.fa_ct_b.x, _7686);\n    if (_7695 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7701 = len;\n    float _7704 = fast::min(_7701, 0.89999997615814208984375 * dist);\n    len = _7704;\n    float _7709 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7686);\n    float _7714 = _7709 + (0.5 * _7704);\n    float3 _7720 = world + (gn * _7709);\n    float _7722 = fa_shadow_noise(_848, gl_FragCoord);\n    float occ = 0.0;\n    float _7783;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7737 = (float(k) + _7722) * 0.083333335816860198974609375;\n        float3 _7745 = _7720 + (l * (_7737 * len));\n        float4 _7751 = float4(_7745, 1.0);\n        float _7756 = dot(_848.fa_ct_vpw, _7751);\n        if (_7756 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7774 = float2(dot(_848.fa_ct_vpx, _7751), dot(_848.fa_ct_vpy, _7751)) / float2(_7756);\n        float _7778 = _7774.x * 0.5;\n        float _7779 = _7778 + 0.5;\n        if (_848.fa_ct_a.y > 0.5)\n        {\n            _7783 = (_7774.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7783 = 0.5 - (_7774.y * 0.5);\n        }\n        bool _7799 = _7779 < 0.0;\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7779 >= 1.0;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        bool _7813;\n        if (!_7806)\n        {\n            _7813 = _7783 < 0.0;\n        }\n        else\n        {\n            _7813 = _7806;\n        }\n        bool _7820;\n        if (!_7813)\n        {\n            _7820 = _7783 >= 1.0;\n        }\n        else\n        {\n            _7820 = _7813;\n        }\n        if (_7820)\n        {\n            break;\n        }\n        float4 _7844 = fa_screen_tex.read(uint2(clamp(int2(float2(_7779, _7783) * _848.fa_ct_a.zw), int2(0), int2(_848.fa_ct_a.zw) - int2(1))), 0);\n        if (_7844.w < 0.5)\n        {\n            continue;\n        }\n        float _7862 = (dot(_848.fa_ct_fwd.xyz, _7745) + _848.fa_ct_fwd.w) - _7844.x;\n        if ((_7862 > _7709) && (_7862 < _7714))\n        {\n            occ = fast::max(occ, (1.0 - (_7737 * _7737)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7779, 0.5 - _7778), fast::min(_7783, 1.0 - _7783))));\n        }\n    }\n    return 1.0 - (occ * _7695);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2547, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8520 = fa_baked_keep(param, _848, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _848, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8546 = fa_light_sample_n(param_2, param_3, param_4, _848, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _13085 = _8546.color;\n    float _13086 = _8546.attenuation;\n    float _13087 = _8546.shadow;\n    bool _8550 = shadow_always || fa_light_is_area;\n    bool _8557;\n    if (!_8550)\n    {\n        _8557 = _2547.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8557 = _8550;\n    }\n    bool _8566;\n    if (!_8557)\n    {\n        _8566 = dot(seen, _8546.direction) > 0.0;\n    }\n    else\n    {\n        _8566 = _8557;\n    }\n    bool _8575;\n    if (!_8566)\n    {\n        _8575 = dot(coat, _8546.direction) > 0.0;\n    }\n    else\n    {\n        _8575 = _8566;\n    }\n    bool _8582;\n    if (_8575)\n    {\n        _8582 = _8546.type == 0;\n    }\n    else\n    {\n        _8582 = _8575;\n    }\n    if (_8582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8546.direction;\n        float _8593 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _848, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2547, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13087 = _8593;\n        _13085 *= _8593;\n    }\n    else\n    {\n        bool _8608;\n        if (_8575)\n        {\n            _8608 = _8546.type != 0;\n        }\n        else\n        {\n            _8608 = _8575;\n        }\n        bool _8614;\n        if (_8608)\n        {\n            _8614 = _13086 > 0.0;\n        }\n        else\n        {\n            _8614 = _8608;\n        }\n        if (_8614)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _848);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8546.direction;\n            float _8633 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _848, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2547, fa_shadow_tex, fa_screen_tex);\n            _13087 = _8633;\n            _13085 *= _8633;\n        }\n    }\n    bool _8647;\n    if (_8575)\n    {\n        _8647 = _848.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8647 = _8575;\n    }\n    bool _8653;\n    if (_8647)\n    {\n        _8653 = _13086 > 0.0;\n    }\n    else\n    {\n        _8653 = _8647;\n    }\n    if (_8653)\n    {\n        float _8660;\n        if (_8546.type == 0)\n        {\n            _8660 = 1000000000.0;\n        }\n        else\n        {\n            _8660 = _8546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8546.direction;\n        float param_18 = _8660;\n        float _8678 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _848, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2547, fa_screen_tex);\n        _13087 *= _8678;\n        _13085 *= _8678;\n    }\n    float _8691 = _13086;\n    float _8692 = _8691 * _8520;\n    _13086 = _8692;\n    float3 _8696 = _13085;\n    float3 _8697 = _8696 * _8520;\n    _13085 = _8697;\n    return LightSample{ _8546.direction, _8697, _8692, _13087, _8546._distance, _8546.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8768 = v - (n * dot(v, n));\n    float3 t = _8768;\n    float _8772 = dot(_8768, _8768);\n    float l2 = _8772;\n    if (_8772 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8782;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8782 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8782 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8782;\n        l2 = dot(_8782, _8782);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9169;\n    if ((j == 0) || (j == 7))\n    {\n        _9169 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9179;\n        if ((j == 3) || (j == 4))\n        {\n            _9179 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9179 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9169 = _9179;\n    }\n    float _9200;\n    if ((j == 1) || (j == 2))\n    {\n        _9200 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9209;\n        if ((j == 5) || (j == 6))\n        {\n            _9209 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9209 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9200 = _9209;\n    }\n    return (pc + (ex * _9169)) + (ey * _9200);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8817 = dot(a, a);\n    float _8821 = dot(b, b);\n    if ((_8817 < 1.0000000195414813782625560981111e-24) || (_8821 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8835 = a * rsqrt(_8817);\n    float3 _8840 = b * rsqrt(_8821);\n    float _8844 = dot(_8835, _8840);\n    float _8847 = abs(_8844);\n    float g = (((((((((((0.0416471660137176513671875 * _8847) - 0.1924748718738555908203125) * _8847) + 0.4179156124591827392578125) * _8847) - 0.616057217121124267578125) * _8847) + 0.777722418308258056640625) * _8847) - 0.999542415142059326171875) * _8847) + 1.570791721343994140625;\n    if (_8844 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8844 * _8844), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8835, _8840) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8904 = a.z > 0.0;\n    bool _8908 = b.z > 0.0;\n    if (_8904 && _8908)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8904 != _8908)\n        {\n            float3 _8943 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8943.z = 0.0;\n            if (_8904)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8943;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8943;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8943;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8943;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _8992 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9018 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9044 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9070 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _8992;\n    float3 param_1 = _9018;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9018;\n    float3 param_7 = _9044;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9044;\n    float3 param_13 = _9070;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9070;\n    float3 param_19 = _8992;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9238 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9256;\n    for (int k = 0; k < (2 * _9238); k++)\n    {\n        bool _9253 = k >= _9238;\n        if (_9253)\n        {\n            _9256 = k - _9238;\n        }\n        else\n        {\n            _9256 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9238 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9302 = 2 * _9256;\n            int param_4 = _9302 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9302 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9302 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9253));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9350 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9253)\n        {\n            float2 _13409 = sum;\n            _13409.y = _13409.y + _9350;\n            sum = _13409;\n        }\n        else\n        {\n            float2 _13412 = sum;\n            _13412.x = _13412.x + _9350;\n            sum = _13412;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9374 = fa_light_base(param, _848);\n    int param_1 = _9374;\n    int param_2 = _9374 + 1;\n    int param_3 = _9374 + 2;\n    int param_4 = _9374 + 4;\n    float4 _9396 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9374 + 5;\n    float4 _9401 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9374 + 6;\n    float4 _9406 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9407 = _9406.w;\n    float3 _9412 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9414 = _9407 < 1.5;\n    bool _9421;\n    if (_9414)\n    {\n        _9421 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9412) >= 0.0;\n    }\n    else\n    {\n        _9421 = _9414;\n    }\n    if (_9421)\n    {\n        return float3(0.0);\n    }\n    bool _9430 = (_9407 > 0.5) && _9414;\n    float _9434 = _9430 ? 1.0539000034332275390625 : 1.0;\n    float3 _9437 = _9396.xyz;\n    float _9439 = _9396.w;\n    float3 _9445 = _9401.xyz;\n    float _9447 = _9401.w;\n    float3 up = _9445 * (_9447 * _9434);\n    float _9453;\n    if (_9430)\n    {\n        _9453 = (3.1415927410125732421875 * _9439) * _9439;\n    }\n    else\n    {\n        _9453 = (4.0 * _9439) * _9447;\n    }\n    if (_9407 > 1.5)\n    {\n        float3 _9479 = cross(_9437, -_9412);\n        float3 perp = _9479;\n        float _9483 = dot(_9479, _9479);\n        float3 _9486;\n        if (_9483 > 1.0000000133514319600180897396058e-10)\n        {\n            _9486 = perp * rsqrt(_9483);\n        }\n        else\n        {\n            _9486 = _9445;\n        }\n        perp = _9486;\n        up = _9486 * _9447;\n    }\n    float _9507 = fast::max(_9453, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9517 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9517;\n    float3 param_10 = n;\n    float3 param_11 = _9412;\n    float3 param_12 = _9517;\n    float3 param_13 = n;\n    float3 param_14 = _9437 * (_9439 * _9434);\n    float3 param_15 = _9517;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9548 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9548;\n    float2 param_21 = _9548 + float2(64.0, 0.0);\n    float4 _9558 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9407;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9570 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9570.x) + (((f0 * _9558.x) + ((float3(f90) - f0) * _9558.y)) * _9570.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9412, _9412)) + _9507) / _9507) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _848) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7246 = 1.0 / alpha;\n    return ((2.0 + _7246) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7246)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7281 = fast::max(dot(L.nc, l), 0.0);\n    float _7287 = fast::max(dot(L.nc, h), 0.0);\n    float _7296 = ((_7287 * _7287) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7296) * _7296)) * (0.5 / fast::max(mix((2.0 * _7281) * L.coat_ndv, _7281 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7281)) * _7281;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _848, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9607;\n    if (bool(L.sheen_on))\n    {\n        _9607 = L.sheen_scale;\n    }\n    else\n    {\n        _9607 = 1.0;\n    }\n    float3 result = base * (L.keep * _9607);\n    float3 _9620 = fast::normalize(l + v);\n    int param = li;\n    float3 _9631 = fa_light_rgb(param, _848, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9640 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9620), 0.0);\n        float param_3 = _9640;\n        float param_4 = ndv;\n        result += ((L.sheen * _9631) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9640)) * _9640) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9620;\n        float param_8 = fast::max(dot(v, _9620), 0.0);\n        result += (_9631 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7149 = tdh / at;\n    float _7153 = bdh / ab;\n    float _7165 = ((_7149 * _7149) + (_7153 * _7153)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7165) * _7165);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7349 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7353 = fast::max(_7349 * 0.25, 1.0);\n    float _7375 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7379 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7375) * powr(sqrt(fast::max(1.0 - (_7375 * _7375), 0.0)), _7349)) * (_7349 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7379) * powr(sqrt(fast::max(1.0 - (_7379 * _7379), 0.0)), _7353)) * (_7353 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7426 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7439 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7505 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7505) * _7505);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7439 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7426);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7439;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7439 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7426, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7426));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6413 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6416 = _6413.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6416 * _6416, exp2((-9.27999973297119140625) * ndv)) * _6416) + _6413.y)) + _6413.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5848 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5855 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5862 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5868 = dot(bx.xyz, d);\n    float _5872 = dot(by.xyz, d);\n    float _5876 = dot(bz.xyz, d);\n    float _5882;\n    if (_5868 > 9.9999999747524270787835121154785e-07)\n    {\n        _5882 = (1.0 - _5848) / _5868;\n    }\n    else\n    {\n        float _5896;\n        if (_5868 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5896 = ((-1.0) - _5848) / _5868;\n        }\n        else\n        {\n            _5896 = 1000000015047466219876688855040.0;\n        }\n        _5882 = _5896;\n    }\n    float tx = _5882;\n    float _5913;\n    if (_5872 > 9.9999999747524270787835121154785e-07)\n    {\n        _5913 = (1.0 - _5855) / _5872;\n    }\n    else\n    {\n        float _5926;\n        if (_5872 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5926 = ((-1.0) - _5855) / _5872;\n        }\n        else\n        {\n            _5926 = 1000000015047466219876688855040.0;\n        }\n        _5913 = _5926;\n    }\n    float ty = _5913;\n    float _5942;\n    if (_5876 > 9.9999999747524270787835121154785e-07)\n    {\n        _5942 = (1.0 - _5862) / _5876;\n    }\n    else\n    {\n        float _5955;\n        if (_5876 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5955 = ((-1.0) - _5862) / _5876;\n        }\n        else\n        {\n            _5955 = 1000000015047466219876688855040.0;\n        }\n        _5942 = _5955;\n    }\n    float _5967 = tx;\n    float _5970 = (_5967 > 0.0) ? _5967 : 1000000015047466219876688855040.0;\n    tx = _5970;\n    float _5971 = ty;\n    float _5974 = (_5971 > 0.0) ? _5971 : 1000000015047466219876688855040.0;\n    ty = _5974;\n    float _5984 = fast::min(_5970, fast::min(_5974, (_5942 > 0.0) ? _5942 : 1000000015047466219876688855040.0));\n    if (_5984 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6000 = (fa_world_pos + (d * _5984)) - posw.xyz;\n    float3 _6005;\n    if (dot(_6000, _6000) > 1.0000000133514319600180897396058e-10)\n    {\n        _6005 = fast::normalize(_6000);\n    }\n    else\n    {\n        _6005 = d;\n    }\n    return _6005;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5681;\n    if (lv == 0)\n    {\n        _5681 = 0.0;\n    }\n    else\n    {\n        _5681 = res + 2.0;\n    }\n    float _5691;\n    if (lv == 0)\n    {\n        _5691 = 0.0;\n    }\n    else\n    {\n        _5691 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5681, _5691)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5737;\n    if (res > 64.5)\n    {\n        _5737 = 5.0;\n    }\n    else\n    {\n        _5737 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5752 = fast::clamp(rough, 0.0, 1.0) * (_5737 - 1.0);\n    int _5759 = int(fast::min(floor(_5752), _5737 - 2.0));\n    float _5764 = _5752 - float(_5759);\n    float3 param = d;\n    float2 _5768 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5759;\n    float2 param_4 = _5768;\n    float3 _5778 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5764 < 0.00200000009499490261077880859375)\n    {\n        return _5778;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5759 + 1;\n    float2 param_8 = _5768;\n    return mix(_5778, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5764));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _848, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6031 = (1.0 - _848.fa_rpa_tile.w) - _848.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6035 = _6031 > 0.0005000000237487256526947021484375;\n    bool _6041;\n    if (_6035)\n    {\n        _6041 = _848.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6041 = _6035;\n    }\n    if (_6041)\n    {\n        float _6047 = rough * rough;\n        float _6076 = 0.60000002384185791015625 * _6047;\n        outc = mix(mix(_848.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_848.fa_env_horizon.xyz, _848.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6047)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6076, 0.0500000007450580596923828125 + _6076, d.y))), ((_848.fa_env_sky.xyz + _848.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6047 * 0.60000002384185791015625)) * _6031;\n    }\n    float4 _6140;\n    float4 _6161;\n    float4 _6175;\n    float4 _6189;\n    float4 _6203;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _848.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6031;\n        bool _6130;\n        if (_6035)\n        {\n            _6130 = _848.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6130 = _6035;\n        }\n        bool run = _6130;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6140 = _848.fa_rpa_tile;\n            }\n            else\n            {\n                _6140 = _848.fa_rpb_tile;\n            }\n            origin = _6140.xy;\n            res = _6140.z;\n            wgt = _6140.w;\n            run = _6140.w > 0.0;\n            if (t == 1)\n            {\n                _6161 = _848.fa_rpa_pos;\n            }\n            else\n            {\n                _6161 = _848.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6175 = _848.fa_rpa_bx;\n            }\n            else\n            {\n                _6175 = _848.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6189 = _848.fa_rpa_by;\n            }\n            else\n            {\n                _6189 = _848.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6203 = _848.fa_rpa_bz;\n            }\n            else\n            {\n                _6203 = _848.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6161;\n                float4 param_2 = _6175;\n                float4 param_3 = _6189;\n                float4 param_4 = _6203;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_848);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _848, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6969 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6969, _6969) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6969), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _6997;\n            if (L.aniso >= 0.0)\n            {\n                _6997 = L.b;\n            }\n            else\n            {\n                _6997 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_6997, v), _6997), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7028 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7028.x) + (float3(L.f90) * _7028.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7098 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7098.x) + _7098.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _848, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _848)\n{\n    return fast::max(floor(_848.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _848)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _848).y;\n    }\n    return float2(_848.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _848, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7965 = fa_xm_size(param, _848);\n    int param_1 = k;\n    float2 _7969 = fa_xm_origin(param_1, _848);\n    float2 _7975 = (uv * _7965) - float2(0.5);\n    float2 _7978 = fract(_7975);\n    float2 _7981 = floor(_7975);\n    float2 param_2 = _7965;\n    float2 param_3 = _7969;\n    float2 param_4 = _7981;\n    float2 param_5 = _7965;\n    float2 param_6 = _7969;\n    float2 param_7 = _7981 + float2(1.0, 0.0);\n    float2 param_8 = _7965;\n    float2 param_9 = _7969;\n    float2 param_10 = _7981 + float2(0.0, 1.0);\n    float2 param_11 = _7965;\n    float2 param_12 = _7969;\n    float2 param_13 = _7981 + float2(1.0);\n    float3 _8023 = float3(_7978.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8023), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8023), float3(_7978.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _848, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8042 = fast::max(_848.fa_tr_b.w - 1.0, 0.0);\n    float _8046 = fast::clamp(lod, 0.0, _8042);\n    int _8050 = int(floor(_8046));\n    int param = _8050;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _848, fa_shadow_smp, fa_screen_tex);\n    float _8060 = float(_8050);\n    float _8061 = _8046 - _8060;\n    bool _8063 = _8061 > 0.001000000047497451305389404296875;\n    bool _8070;\n    if (_8063)\n    {\n        _8070 = _8060 < _8042;\n    }\n    else\n    {\n        _8070 = _8063;\n    }\n    if (_8070)\n    {\n        int param_2 = _8050 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _848, fa_shadow_smp, fa_screen_tex), float3(_8061));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _848, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8096 = fa_env_brdf(param, param_1);\n    float3 _8120 = ((float3(1.0) - fast::clamp((f0 * _8096.x) + (float3(f90) * _8096.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8120;\n    float _8126 = fast::max(s.thickness, 0.0);\n    bool _8131 = _8126 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8131)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8126);\n    }\n    bool _8156 = _848.fa_tr_a.w > 1.5;\n    bool _8162;\n    if (_8156)\n    {\n        _8162 = _848.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8162 = _8156;\n    }\n    bool _8169;\n    if (!_8162)\n    {\n        _8169 = _848.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8169 = _8162;\n    }\n    if (_8169)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8184 = float4(fa_world_pos, 1.0);\n    float _8189 = dot(_848.fa_ct_vpw, _8184);\n    float2 uv0 = float2(0.5);\n    if (_8189 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8207 = float2(dot(_848.fa_ct_vpx, _8184), dot(_848.fa_ct_vpy, _8184)) / float2(_8189);\n        float _8215;\n        if (_848.fa_ct_a.y > 0.5)\n        {\n            _8215 = (_8207.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8215 = 0.5 - (_8207.y * 0.5);\n        }\n        uv0 = float2((_8207.x * 0.5) + 0.5, _8215);\n    }\n    if (_848.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8236 = fa_xm_size(param_2, _848);\n        float2 _8244 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8236);\n        if (fa_screen_tex.read(uint2(int2(_8244)), 0).w > 0.5)\n        {\n            int _8264 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8287 = abs(dx) > _8264;\n                    bool _8295;\n                    if (!_8287)\n                    {\n                        _8295 = abs(dy) > _8264;\n                    }\n                    else\n                    {\n                        _8295 = _8287;\n                    }\n                    if (_8295)\n                    {\n                        continue;\n                    }\n                    float4 _8316 = fa_screen_tex.read(uint2(int2(fast::clamp(_8244 + float2(float(dx), float(dy)), float2(0.0), _8236 - float2(1.0)))), 0);\n                    if (_8316.w > 0.5)\n                    {\n                        acc += _8316.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8120 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8131)\n    {\n        float4 _8364 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8126), 1.0);\n        float _8369 = dot(_848.fa_ct_vpw, _8364);\n        uv = float2(0.5);\n        if (_8369 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8386 = float2(dot(_848.fa_ct_vpx, _8364), dot(_848.fa_ct_vpy, _8364)) / float2(_8369);\n            float _8394;\n            if (_848.fa_ct_a.y > 0.5)\n            {\n                _8394 = (_8386.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8394 = 0.5 - (_8386.y * 0.5);\n            }\n            uv = float2((_8386.x * 0.5) + 0.5, _8394);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_848.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _848, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2547)\n{\n    if (_2547.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2547.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4831 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4834;\n            if (_4831 == 0)\n            {\n                _4834 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4842;\n                if (_4831 == 1)\n                {\n                    _4842 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4850;\n                    if (_4831 == 2)\n                    {\n                        _4850 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4858;\n                        if (_4831 == 3)\n                        {\n                            _4858 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4858 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4831 == 4));\n                        }\n                        _4850 = _4858;\n                    }\n                    _4842 = _4850;\n                }\n                _4834 = _4842;\n            }\n            paint = mix(_4834, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4890 = int(_2547.fa_shadow_cfg.x + 0.5);\n    float _4900 = dot(world - _2547.fa_shadow_eye.xyz, _2547.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4903 = _4890 > 0;\n    bool _4912;\n    if (_4903)\n    {\n        int param = _4890 - 1;\n        _4912 = _4900 <= fa_shadow_split_at(param, _2547);\n    }\n    else\n    {\n        _4912 = _4903;\n    }\n    if (_4912)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4916 = _4890 > 1;\n        bool _4923;\n        if (_4916)\n        {\n            _4923 = _4900 > _2547.fa_shadow_split.x;\n        }\n        else\n        {\n            _4923 = _4916;\n        }\n        if (_4923)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4927 = _4890 > 2;\n        bool _4934;\n        if (_4927)\n        {\n            _4934 = _4900 > _2547.fa_shadow_split.y;\n        }\n        else\n        {\n            _4934 = _4927;\n        }\n        if (_4934)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4938 = _4890 > 3;\n        bool _4945;\n        if (_4938)\n        {\n            _4945 = _4900 > _2547.fa_shadow_split.z;\n        }\n        else\n        {\n            _4945 = _4938;\n        }\n        if (_4945)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9763 = int2(frag) & int2(3);\n    int _9766 = _9763.x;\n    int _9769 = _9763.y;\n    int _9770 = _9769 & 1;\n    int _9783 = _9769 >> 1;\n    return (float((4 * ((2 * ((_9766 & 1) ^ _9770)) + _9770)) + ((2 * ((_9766 >> 1) ^ _9783)) + _9783)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _848, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9806 = _848.fa_retro.z > 0.5;\n    if (_9806)\n    {\n        float3 param = c;\n        float3 _9811 = fa_linear_to_srgb(param);\n        c = _9811;\n    }\n    float _9816 = exp2(_848.fa_retro.x) - 1.0;\n    float _9821;\n    if (_848.fa_retro.y > 0.5)\n    {\n        float _9831;\n        if (gl_FragCoord.x >= _848.fa_stereo_px.x)\n        {\n            _9831 = _848.fa_stereo_px.x;\n        }\n        else\n        {\n            _9831 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9831, 0.0);\n        _9821 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9821 = 0.5;\n    }\n    c = floor((c * _9816) + float3(_9821)) / float3(_9816);\n    if (_9806)\n    {\n        float3 param_2 = c;\n        float3 _9861 = fa_srgb_to_linear(param_2);\n        c = _9861;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _848 [[buffer(1)]], constant fa_shadows& _2547 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12606 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12606 = -_12606;\n    }\n    float2 param = in.fa_uv;\n    float2 _11676 = fa_retro_uv(param, _848, gl_FragCoord);\n    float4 _12609 = in.fa_vertex_color;\n    bool _11684 = in.fa_vertex_color.w < (-0.5);\n    if (_11684)\n    {\n        _12609 = float4(1.0);\n    }\n    bool _11692 = _848.fa_stereo_px.x > 0.0;\n    bool _11700;\n    if (_11692)\n    {\n        _11700 = gl_FragCoord.x >= _848.fa_stereo_px.x;\n    }\n    else\n    {\n        _11700 = _11692;\n    }\n    float4 _11701;\n    if (_11700)\n    {\n        _11701 = _848.fa_camera_pos_r;\n    }\n    else\n    {\n        _11701 = _848.fa_camera_pos;\n    }\n    float3 _11713 = fast::normalize(_11701.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _848, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12606, in.fa_world_tangent, _11676, _12609, _11713, short(gl_FrontFacing) };\n    Surface _11721 = fa_standard_surface(param_2, _848, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12637 = _11721.albedo;\n    float _12638 = _11721.alpha;\n    float3 _12639 = _11721.normal;\n    float _12640 = _11721.metallic;\n    float _12641 = _11721.roughness;\n    float _12642 = _11721.occlusion;\n    float3 _12643 = _11721.emission;\n    float _12644 = _11721.clearcoat;\n    float _12645 = _11721.clearcoat_roughness;\n    float3 _12646 = _11721.sheen_color;\n    float _12647 = _11721.sheen_roughness;\n    float _12648 = _11721.anisotropy;\n    float _12649 = _11721.anisotropy_rotation;\n    float _12650 = _11721.specular;\n    float _12651 = _11721.ior;\n    float3 _12652 = _11721.specular_color;\n    float _12653 = _11721.transmission;\n    float _12654 = _11721.thickness;\n    float3 _12655 = _11721.attenuation_color;\n    float _12656 = _11721.attenuation_distance;\n    float _12657 = _11721.hair;\n    float _12658 = _11721.hair_shift;\n    float _12659 = _11721.hair_secondary_shift;\n    float3 _12660 = _11721.hair_secondary_color;\n    float _12661 = _11721.hair_wrap;\n    float2 _12662 = _11721.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12606, in.fa_world_tangent, _11676, _12609, _11713, short(gl_FrontFacing) };\n    Surface param_4 = _11721;\n    surface(param_3, param_4);\n    _12637 = param_4.albedo;\n    _12638 = param_4.alpha;\n    _12639 = param_4.normal;\n    _12640 = param_4.metallic;\n    _12641 = param_4.roughness;\n    _12642 = param_4.occlusion;\n    _12643 = param_4.emission;\n    _12644 = param_4.clearcoat;\n    _12645 = param_4.clearcoat_roughness;\n    _12646 = param_4.sheen_color;\n    _12647 = param_4.sheen_roughness;\n    _12648 = param_4.anisotropy;\n    _12649 = param_4.anisotropy_rotation;\n    _12650 = param_4.specular;\n    _12651 = param_4.ior;\n    _12652 = param_4.specular_color;\n    _12653 = param_4.transmission;\n    _12654 = param_4.thickness;\n    _12655 = param_4.attenuation_color;\n    _12656 = param_4.attenuation_distance;\n    _12657 = param_4.hair;\n    _12658 = param_4.hair_shift;\n    _12659 = param_4.hair_secondary_shift;\n    _12660 = param_4.hair_secondary_color;\n    _12661 = param_4.hair_wrap;\n    _12662 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _12606;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _848, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _12637 = param_7;\n    _12639 = param_8;\n    if (_848.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _12637, _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662 };\n        float3 param_10 = _12606;\n        fa_apply_weather(param_9, param_10, fa_footprint, _848, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _12637 = param_9.albedo;\n        _12638 = param_9.alpha;\n        _12639 = param_9.normal;\n        _12640 = param_9.metallic;\n        _12641 = param_9.roughness;\n        _12642 = param_9.occlusion;\n        _12643 = param_9.emission;\n        _12644 = param_9.clearcoat;\n        _12645 = param_9.clearcoat_roughness;\n        _12646 = param_9.sheen_color;\n        _12647 = param_9.sheen_roughness;\n        _12648 = param_9.anisotropy;\n        _12649 = param_9.anisotropy_rotation;\n        _12650 = param_9.specular;\n        _12651 = param_9.ior;\n        _12652 = param_9.specular_color;\n        _12653 = param_9.transmission;\n        _12654 = param_9.thickness;\n        _12655 = param_9.attenuation_color;\n        _12656 = param_9.attenuation_distance;\n        _12657 = param_9.hair;\n        _12658 = param_9.hair_shift;\n        _12659 = param_9.hair_secondary_shift;\n        _12660 = param_9.hair_secondary_color;\n        _12661 = param_9.hair_wrap;\n        _12662 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_11684)\n    {\n        float3 _11765;\n        if (_848.fa_retro.z > 0.5)\n        {\n            float3 param_11 = in.fa_vertex_color.xyz;\n            float3 _11771 = fa_srgb_to_linear(param_11);\n            _11765 = _11771;\n        }\n        else\n        {\n            _11765 = in.fa_vertex_color.xyz;\n        }\n        result = _11765;\n    }\n    else\n    {\n        if (_848.fa_emissive.w > 0.5)\n        {\n            result = _12637;\n        }\n        else\n        {\n            float3 _11791 = fast::normalize(_12639);\n            float _11798 = fast::clamp(_12640, 0.0, 1.0);\n            float _11802 = fast::clamp(_12641, 0.0500000007450580596923828125, 1.0);\n            float _11806 = _11802 * _11802;\n            float _11810 = _11806 * _11806;\n            float _11815 = fast::max(dot(_11791, _11713), 9.9999997473787516355514526367188e-05);\n            float _11821 = 1.0 - _11798;\n            float _11822 = fast::clamp(_12653, 0.0, 1.0) * _11821;\n            float3 _11831 = (_12637 * _11821) * (1.0 - _11822);\n            float3 _11838 = mix(float3(0.039999999105930328369140625), _12637, float3(_11798));\n            float3 f0 = _11838;\n            SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _12606, in.fa_world_tangent, _11676, _12609, _11713, short(gl_FrontFacing) };\n            Surface param_13 = Surface{ _12637, _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662 };\n            float3 param_14 = _11791;\n            float3 param_15 = _11713;\n            float param_16 = _11798;\n            float param_17 = _11802;\n            float3 param_18 = _11838;\n            FaLayers _11854 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _11791;\n            float3 lit = (fa_indirect_diffuse(param_19, _848, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _11831) * _12642;\n            if (_11854.on)\n            {\n                lit *= _11854.base_scale;\n            }\n            int _11876 = fa_cl_ndir + fa_cl_local;\n            float3 _11929;\n            float _12000;\n            for (int ln = 0; ln < _11876; ln++)\n            {\n                int param_20 = ln;\n                int _11889 = fa_cl_light(param_20, _848, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n                int param_21 = _11889;\n                if (fa_baked_keep(param_21, _848, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n                {\n                    continue;\n                }\n                float3 sgn = _12606;\n                bool _11902 = _848.fa_leaf_a.x > 0.0;\n                bool _11909;\n                if (_11902)\n                {\n                    int param_22 = _11889;\n                    _11909 = fa_light_type(param_22, _848, fa_light_tex, fa_shadow_smp) < 2.5;\n                }\n                else\n                {\n                    _11909 = _11902;\n                }\n                if (_11909)\n                {\n                    int param_23 = _11889;\n                    float3 param_24 = in.fa_world_pos;\n                    float3 param_25 = _12606;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _848, fa_light_tex, fa_shadow_smp);\n                }\n                bool _11928;\n                if (_11854.on)\n                {\n                    _11928 = _11854.coat > 0.0;\n                }\n                else\n                {\n                    _11928 = _11854.on;\n                }\n                if (_11928)\n                {\n                    _11929 = _11854.nc;\n                }\n                else\n                {\n                    _11929 = _11791;\n                }\n                bool _11949;\n                if (!_11902)\n                {\n                    _11949 = _11854.on && _11854.hair_on;\n                }\n                else\n                {\n                    _11949 = _11902;\n                }\n                int param_26 = _11889;\n                float3 param_27 = in.fa_world_pos;\n                float3 param_28 = sgn;\n                float3 param_29 = _11791;\n                float3 param_30 = _11929;\n                bool param_31 = _11949;\n                LightSample _11964 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _848, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2547, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n                float _11971 = dot(_11791, _11964.direction);\n                float _11972 = fast::max(_11971, 0.0);\n                float _11978 = _11964.attenuation * _11964.shadow;\n                float3 _11983 = fast::normalize(_11964.direction + _11713);\n                float _11988 = fast::max(dot(_11791, _11983), 0.0);\n                float _11993 = fast::max(dot(_11713, _11983), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_11854.on)\n                    {\n                        _12000 = _11854.f90;\n                    }\n                    else\n                    {\n                        _12000 = 1.0;\n                    }\n                    int param_32 = _11889;\n                    float3 param_33 = in.fa_world_pos;\n                    float3 param_34 = _11791;\n                    float3 param_35 = _11713;\n                    float3 param_36 = _11831;\n                    float3 param_37 = f0;\n                    float param_38 = _12000;\n                    float param_39 = _11802;\n                    float param_40 = _11815;\n                    float param_41 = _11978;\n                    float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _848, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                    if (_11854.on)\n                    {\n                        FaLayers param_42 = _11854;\n                        float3 param_43 = area;\n                        int param_44 = _11889;\n                        float3 param_45 = _11791;\n                        float3 param_46 = _11713;\n                        float3 param_47 = _11964.direction;\n                        float param_48 = _11815;\n                        float param_49 = _11978;\n                        area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, _848, fa_light_tex, fa_shadow_smp);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_11854.on)\n                    {\n                        FaLayers param_50 = _11854;\n                        float3 param_51 = _11831;\n                        float3 param_52 = f0;\n                        float3 param_53 = _11791;\n                        float3 param_54 = _11713;\n                        float3 param_55 = _11964.direction;\n                        float3 param_56 = _11983;\n                        float param_57 = _11972;\n                        float param_58 = _11815;\n                        float param_59 = _11988;\n                        float param_60 = _11993;\n                        float param_61 = _11806;\n                        float param_62 = _11810;\n                        int param_63 = _11889;\n                        lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63, _848, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _11978));\n                    }\n                    else\n                    {\n                        float _12102 = ((_11988 * _11988) * (_11810 - 1.0)) + 1.0;\n                        int param_64 = _11889;\n                        lit += (((_11831 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _11993, 5.0))) * (((_11810 / ((3.1415927410125732421875 * _12102) * _12102)) * (0.5 / fast::max(mix((2.0 * _11972) * _11815, _11972 + _11815, _11806), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11972))) * (fa_light_rgb(param_64, _848, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_11972 * _11978));\n                    }\n                }\n                if (_11902 && (!fa_light_is_area))\n                {\n                    float _12170 = fast::clamp(-_11971, 0.0, 1.0);\n                    if (_12170 > 0.0)\n                    {\n                        int param_65 = _11889;\n                        lit += (((_11831 * _848.fa_leaf_b.xyz) * (fa_light_rgb(param_65, _848, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_11978 * _12170) * powr(fast::clamp(dot(_11713, -_11964.direction), 9.9999997473787516355514526367188e-05, 1.0), _848.fa_leaf_a.y)) * _848.fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_66 = _11854;\n            float3 param_67 = _11791;\n            float3 param_68 = _11713;\n            float3 param_69 = f0;\n            float param_70 = _11802;\n            float param_71 = _12642;\n            lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _848, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            if (_11822 > 0.0)\n            {\n                float _12231;\n                if (_11854.on)\n                {\n                    _12231 = _11854.f90;\n                }\n                else\n                {\n                    _12231 = 1.0;\n                }\n                float _12239;\n                if (_11854.on)\n                {\n                    _12239 = _11854.base_scale;\n                }\n                else\n                {\n                    _12239 = 1.0;\n                }\n                Surface param_72 = Surface{ _12637, _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662 };\n                float3 param_73 = _11791;\n                float3 param_74 = _11713;\n                float param_75 = _11802;\n                float3 param_76 = f0;\n                float param_77 = _12231;\n                float param_78 = _12239;\n                float param_79 = _11822;\n                float param_80 = fa_tr_blend;\n                float3 _12263 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _848, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n                fa_tr_blend = param_80;\n                lit += _12263;\n            }\n            result = lit;\n        }\n    }\n    if (!_11684)\n    {\n        result += _12643;\n    }\n    float3 param_81 = result;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, fa_vsm_level, fa_vsm_fresh, _2547);\n    bool _12284 = _848.fa_fog.w > 0.0;\n    bool _12291;\n    if (!_12284)\n    {\n        _12291 = _848.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12291 = _12284;\n    }\n    if (_12291)\n    {\n        bool _12307;\n        if (_11692)\n        {\n            _12307 = gl_FragCoord.x >= _848.fa_stereo_px.x;\n        }\n        else\n        {\n            _12307 = _11692;\n        }\n        float4 _12308;\n        if (_12307)\n        {\n            _12308 = _848.fa_camera_pos_r;\n        }\n        else\n        {\n            _12308 = _848.fa_camera_pos;\n        }\n        float3 _12318 = in.fa_world_pos - _12308.xyz;\n        float _12324 = dot(_12318, _848.fa_fog_c.xyz);\n        bool _12328 = _848.fa_fog_c.w > 0.5;\n        float _12329;\n        if (_12328)\n        {\n            _12329 = _12324;\n        }\n        else\n        {\n            _12329 = length(_12318);\n        }\n        float _12341 = _12329 - _848.fa_fog_b.x;\n        if (_12341 > 0.0)\n        {\n            float _12350 = _848.fa_fog.w * _12341;\n            float tau = _12350 * _12350;\n            if (_848.fa_fog_b.y > 0.0)\n            {\n                float _12366;\n                if (_12328)\n                {\n                    _12366 = in.fa_world_pos.y - (_848.fa_fog_c.y * _12324);\n                }\n                else\n                {\n                    bool _12386;\n                    if (_11692)\n                    {\n                        _12386 = gl_FragCoord.x >= _848.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12386 = _11692;\n                    }\n                    float4 _12387;\n                    if (_12386)\n                    {\n                        _12387 = _848.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12387 = _848.fa_camera_pos;\n                    }\n                    _12366 = _12387.y;\n                }\n                float _12406 = mix(_12366, in.fa_world_pos.y, fast::clamp(_848.fa_fog_b.x / _12329, 0.0, 1.0));\n                float _12410 = in.fa_world_pos.y - _12406;\n                float _12415 = _12406 - _848.fa_fog_b.z;\n                float _12420 = in.fa_world_pos.y - _848.fa_fog_b.z;\n                bool _12423 = _12415 <= 0.0;\n                bool _12424 = !_12423;\n                bool _12430;\n                if (_12424)\n                {\n                    _12430 = _848.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12430 = _12423;\n                }\n                float _12431;\n                if (_12430)\n                {\n                    _12431 = _848.fa_fog_b.y;\n                }\n                else\n                {\n                    _12431 = _848.fa_fog_b.y * exp(-fast::min(_848.fa_fog_b.w * _12415, 80.0));\n                }\n                bool _12458;\n                if (_12424)\n                {\n                    _12458 = _848.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12458 = _12423;\n                }\n                float _12459;\n                if (_12458)\n                {\n                    _12459 = _848.fa_fog_b.y * _12415;\n                }\n                else\n                {\n                    _12459 = (_848.fa_fog_b.y * (1.0 - exp(-fast::min(_848.fa_fog_b.w * _12415, 80.0)))) / _848.fa_fog_b.w;\n                }\n                bool _12484 = _12420 <= 0.0;\n                bool _12491;\n                if (!_12484)\n                {\n                    _12491 = _848.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12491 = _12484;\n                }\n                float _12492;\n                if (_12491)\n                {\n                    _12492 = _848.fa_fog_b.y * _12420;\n                }\n                else\n                {\n                    _12492 = (_848.fa_fog_b.y * (1.0 - exp(-fast::min(_848.fa_fog_b.w * _12420, 80.0)))) / _848.fa_fog_b.w;\n                }\n                float _12519;\n                if (abs(_12410) < 0.001000000047497451305389404296875)\n                {\n                    _12519 = _12431;\n                }\n                else\n                {\n                    _12519 = (_12492 - _12459) / _12410;\n                }\n                tau += (_12341 * fast::max(_12519, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_848.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12329 - _848.fa_retro_b.x) / fast::max(_848.fa_retro_b.y - _848.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _848.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12572 = 1.0 - fa_tr_blend;\n        result /= float3(_12572);\n        _12638 *= _12572;\n    }\n    if (_848.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _12589 = fa_retro_depth(param_83, _848, gl_FragCoord);\n        result = _12589;\n    }\n    out.fa_frag_color = float4(result, _12638);\n    return out;\n}\n\n",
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
            "inst_name": "_848",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2547",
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
            "inst_name": "_848",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2547",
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
            "inst_name": "_848",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2547",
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
            "inst_name": "_848",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2547",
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
