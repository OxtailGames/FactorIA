{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "metal_macos",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _182 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_182 >> 16) & 255), float((_182 >> 8) & 255), float(_182 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _73)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _246 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _246, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _246), texcoord0 * _73.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _73, thread uint& gl_InstanceIndex)\n{\n    bool _82 = _73.fa_stereo.x > 0.5;\n    bool _92;\n    if (_82)\n    {\n        _92 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _92 = _82;\n    }\n    float4x4 _94;\n    if (_92)\n    {\n        _94 = _73.fa_view_proj_r;\n    }\n    else\n    {\n        _94 = _73.fa_view_proj;\n    }\n    return _94;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _73)\n{\n    bool _111 = _73.fa_retro.x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _131 = float2(_73.fa_retro.x * _73.fa_retro.y, _73.fa_retro.x) * 0.5;\n        float4 _132 = p;\n        float _135 = p.w;\n        float _146 = p.w;\n        float2 _147 = (floor(((_132.xy / float2(_135)) * _131) + float2(0.5)) / _131) * _146;\n        p.x = _147.x;\n        p.y = _147.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _73)\n{\n    float2 _159;\n    if (_73.fa_retro.z > 0.5)\n    {\n        _159 = uv * p.w;\n    }\n    else\n    {\n        _159 = uv;\n    }\n    return _159;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _73, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _331 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _73);\n    float2 _518 = _331.uv;\n    VertexData param_6 = _331;\n    vertex0(param_6, raise);\n    _518 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _360 = fa_view_proj_eye(_73, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _360;\n    float4 param_7 = _360;\n    float4 _363 = fa_retro_snap(param_7, _73);\n    clip = _363;\n    float2 param_8 = _518;\n    float4 param_9 = _363;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _73);\n    float inside = 1.0;\n    if (_73.fa_stereo.x > 0.5)\n    {\n        float _382 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _540 = clip;\n        inside = _540.w + (_382 * _540.x);\n        _540.x = (0.5 * _540.x) + ((0.5 * _382) * _540.w);\n        clip = _540;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _73 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _73, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _7490 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1283, thread float4& gl_FragCoord)\n{\n    float2 _11174;\n    if (_1283.fa_retro_b.z > 0.5)\n    {\n        _11174 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11174 = uv;\n    }\n    return _11174;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    bool _2357 = _1283.fa_cl_info.x < 0.0;\n    bool _2364;\n    if (!_2357)\n    {\n        _2364 = _1283.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2364 = _2357;\n    }\n    bool _2372;\n    if (!_2364)\n    {\n        _2372 = _1283.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2372 = _2364;\n    }\n    bool _2379;\n    if (!_2372)\n    {\n        _2379 = _1283.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2379 = _2372;\n    }\n    bool _2386;\n    if (!_2379)\n    {\n        _2386 = _1283.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2386 = _2379;\n    }\n    if (_2386)\n    {\n        return float4(0.0);\n    }\n    float4 _2395 = float4(world_pos, 1.0);\n    float _2401 = dot(_1283.fa_cl_vpw, _2395);\n    if (!(_2401 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2423 = float2(dot(_1283.fa_cl_vpx, _2395), dot(_1283.fa_cl_vpy, _2395)) / float2(_2401);\n    int _2427 = int(_1283.fa_cl_grid.x);\n    int _2431 = int(_1283.fa_cl_grid.y);\n    int param = (int(_1283.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1283.fa_cl_fwd.xyz, world_pos) + _1283.fa_cl_fwd.w, _1283.fa_cl_grid.w) / _1283.fa_cl_grid.w) * _1283.fa_cl_grid.z)), 0, int(_1283.fa_cl_info.y) - 1) * _2431) + clamp(int(floor(((_2423.y * 0.5) + 0.5) * _1283.fa_cl_grid.y)), 0, _2431 - 1)) * _2427)) + clamp(int(floor(((_2423.x * 0.5) + 0.5) * _1283.fa_cl_grid.x)), 0, _2427 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2507 = fa_cluster_texel(param, fa_shadow_smp, _1283, fa_light_tex);\n    return int2(int(_2507.x), int(_2507.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9472 = dot(_1283.fa_ct_fwd.xyz, world_pos) + _1283.fa_ct_fwd.w;\n    float _9475 = fwidth(_9472);\n    bool _9478 = _1283.fa_ct_b.y > 0.5;\n    bool _9485;\n    if (!_9478)\n    {\n        _9485 = _1283.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9485 = _9478;\n    }\n    if (_9485)\n    {\n        fa_rt_slope = fast::min(1.5 * _9475, 0.100000001490116119384765625 * _9472);\n    }\n    fa_cl_ndir = int(_1283.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9500 = fa_cluster_lookup(param, fa_shadow_smp, _1283, fa_light_tex);\n    fa_cl_slot = _9500.x;\n    fa_cl_local = _9500.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10745;\n    if (info.x < 0.0)\n    {\n        _10745 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10745 = info.x;\n    }\n    int _10756 = int(_10745);\n    int param = _10756 + (level0 >> 1);\n    float4 _10763 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10768;\n    if ((level0 & 1) == 0)\n    {\n        _10768 = _10763.xy;\n    }\n    else\n    {\n        _10768 = _10763.zw;\n    }\n    float2 _10786 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10789 = fract(uv);\n    float2 _10803 = fast::min(floor((_10789 * _10786) * float2(0.0078125)), ceil(_10786 * float2(0.0078125)) - float2(1.0));\n    int _10819 = (int(_10768.x) + (int(_10803.y) * int(_10768.y))) + int(_10803.x);\n    int param_1 = (_10756 + 8) + (_10819 >> 2);\n    float4 _10827 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10830 = _10819 & 3;\n    float _10834;\n    if (_10830 == 0)\n    {\n        _10834 = _10827.x;\n    }\n    else\n    {\n        float _10842;\n        if (_10830 == 1)\n        {\n            _10842 = _10827.y;\n        }\n        else\n        {\n            float _10850;\n            if (_10830 == 2)\n            {\n                _10850 = _10827.z;\n            }\n            else\n            {\n                _10850 = _10827.w;\n            }\n            _10842 = _10850;\n        }\n        _10834 = _10842;\n    }\n    float _10864 = fast::max(_10834 - 1.0, 0.0);\n    float _10868 = floor(_10864 * 0.000244140625);\n    float _10873 = _10864 - (_10868 * 4096.0);\n    float _10877 = floor(_10873 * 0.015625);\n    float2 _10893 = fast::max(floor(info.yz * exp2(-_10868)), float2(1.0));\n    return float4((((float2(_10873 - (_10877 * 64.0), _10877) * 136.0) + float2(4.0)) + fast::clamp((_10789 * _10893) - (fast::min(floor(_10803 * exp2(float(level0) - _10868)), ceil(_10893 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10893 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _10946 = dx * info.yz;\n    float2 _10951 = dy * info.yz;\n    float _10955 = dot(_10946, _10946);\n    float _10959 = dot(_10951, _10951);\n    float _10980 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10989 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10955, _10959), fast::max(_10955, _10959) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10980);\n    float _10992 = floor(_10989);\n    weight = _10989 - _10992;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10992);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10992 + 1.0, _10980));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _11019 = dx * tap.zw;\n    float2 _11024 = dy * tap.zw;\n    float _11032 = fast::max(length(_11019), length(_11024)) * side;\n    float _11036;\n    if (_11032 > 4.0)\n    {\n        _11036 = 4.0 / _11032;\n    }\n    else\n    {\n        _11036 = 1.0;\n    }\n    return float4(_11019 * _11036, _11024 * _11036);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _11078 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _11084 = fast::min(_11078, float2(128.0) - _11078);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_11084.x, _11084.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _11158 = fa_linear_to_srgb(param);\n        c = _11158;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _11166 = fa_srgb_to_linear(param_1);\n            c = _11166;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _1095;\n    if (bool(i.front_facing))\n    {\n        _1095 = i.world_normal;\n    }\n    else\n    {\n        _1095 = -i.world_normal;\n    }\n    float3 _1118 = fast::normalize(i.world_tangent.xyz - (_1095 * dot(_1095, i.world_tangent.xyz)));\n    float3 _1141 = fast::normalize(((_1118 * m.x) + ((cross(_1095, _1118) * i.world_tangent.w) * m.y)) + (_1095 * m.z));\n    float3 _1144;\n    if (bool(i.front_facing))\n    {\n        _1144 = _1141;\n    }\n    else\n    {\n        _1144 = -_1141;\n    }\n    return _1144;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _11303 = dfdx(i.uv);\n    float2 _11307 = dfdy(i.uv);\n    float4 base_t;\n    if (_1283.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1283.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11303;\n        float2 param_3 = _11307;\n        float param_4 = _1283.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _11303;\n        float2 param_9 = _11307;\n        float4 param_10 = param_5;\n        float param_11 = _1283.fa_vt[0].w;\n        float4 _11347 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11303;\n        float2 param_13 = _11307;\n        float4 param_14 = param_6;\n        float param_15 = _1283.fa_vt[0].w;\n        float4 _11358 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_11347.xy, _11347.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_11358.xy, _11358.zw)), float4(param_7));\n        if (_1283.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1283.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1283.fa_env_horizon.w));\n    }\n    float param_19 = _1283.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11417 = fa_tex_fix(param_21, param_22);\n    float4 _17527 = base_t;\n    _17527.x = _11417.x;\n    _17527.y = _11417.y;\n    _17527.z = _11417.z;\n    base_t = _17527;\n    float4 _11431 = (_17527 * _1283.fa_base_color) * i.vertex_color;\n    float3 _17158 = i.world_normal;\n    float2 _17181 = float2(0.0);\n    if (_1283.fa_maps.z > 0.5)\n    {\n        float2 _11451 = dfdx(i.uv);\n        float2 _11455 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1283.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1283.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11451;\n            float2 param_26 = _11455;\n            float param_27 = _1283.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _11451;\n            float2 param_32 = _11455;\n            float4 param_33 = param_28;\n            float param_34 = _1283.fa_vt[1].w;\n            float4 _11494 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11451;\n            float2 param_36 = _11455;\n            float4 param_37 = param_29;\n            float param_38 = _1283.fa_vt[1].w;\n            float4 _11505 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11494.xy, _11494.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11505.xy, _11505.zw)), float4(param_30));\n            if (_1283.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1283.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1283.fa_env_horizon.w));\n        }\n        float param_42 = _1283.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11564 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11564 * 2.0) - float3(1.0);\n        bool _11571 = _1283.fa_layers_f.w > 0.5;\n        bool _11578;\n        if (_11571)\n        {\n            _11578 = _1283.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11578 = _11571;\n        }\n        if (_11578)\n        {\n            _17181 = m.xy;\n        }\n        else\n        {\n            float3 _11587 = m;\n            float2 _11589 = _11587.xy * _1283.fa_maps.x;\n            float3 _17536 = _11587;\n            _17536.x = _11589.x;\n            _17536.y = _11589.y;\n            m = _17536;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17536;\n            _17158 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11603 = dfdx(i.uv);\n    float2 _11607 = dfdy(i.uv);\n    float4 mrt;\n    if (_1283.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1283.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11603;\n        float2 param_51 = _11607;\n        float param_52 = _1283.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _11603;\n        float2 param_57 = _11607;\n        float4 param_58 = param_53;\n        float param_59 = _1283.fa_vt[2].w;\n        float4 _11646 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11603;\n        float2 param_61 = _11607;\n        float4 param_62 = param_54;\n        float param_63 = _1283.fa_vt[2].w;\n        float4 _11657 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11646.xy, _11646.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11657.xy, _11657.zw)), float4(param_55));\n        if (_1283.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1283.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1283.fa_env_horizon.w));\n    }\n    float param_67 = _1283.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11715 = fa_tex_fix(param_69, param_70);\n    float4 _17540 = mrt;\n    _17540.x = _11715.x;\n    _17540.y = _11715.y;\n    _17540.z = _11715.z;\n    mrt = _17540;\n    float2 _11739 = dfdx(i.uv);\n    float2 _11743 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1283.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1283.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11739;\n        float2 param_74 = _11743;\n        float param_75 = _1283.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _11739;\n        float2 param_80 = _11743;\n        float4 param_81 = param_76;\n        float param_82 = _1283.fa_vt[3].w;\n        float4 _11782 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11739;\n        float2 param_84 = _11743;\n        float4 param_85 = param_77;\n        float param_86 = _1283.fa_vt[3].w;\n        float4 _11793 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11782.xy, _11782.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11793.xy, _11793.zw)), float4(param_78));\n        if (_1283.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1283.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1283.fa_env_horizon.w));\n    }\n    float param_90 = _1283.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11852 = fa_tex_fix(param_92, param_93);\n    float2 _11864 = dfdx(i.uv);\n    float2 _11868 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1283.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1283.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11864;\n        float2 param_97 = _11868;\n        float param_98 = _1283.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _11864;\n        float2 param_103 = _11868;\n        float4 param_104 = param_99;\n        float param_105 = _1283.fa_vt[4].w;\n        float4 _11907 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11864;\n        float2 param_107 = _11868;\n        float4 param_108 = param_100;\n        float param_109 = _1283.fa_vt[4].w;\n        float4 _11918 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11907.xy, _11907.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11918.xy, _11918.zw)), float4(param_101));\n        if (_1283.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1283.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1283.fa_env_horizon.w));\n    }\n    if (_1283.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1283.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11988 = fa_tex_fix(param_115, param_116);\n    float _17163 = _1283.fa_layers_a.x;\n    float _17164 = _1283.fa_layers_a.y;\n    float _17167 = _1283.fa_layers_a.z;\n    float _17166 = _1283.fa_layers_b.w;\n    float _17169 = _1283.fa_layers_c.x;\n    if (_1283.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1283.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _17163 *= _11852.y;\n            _17164 *= _11852.z;\n            _17166 *= occ_t.w;\n        }\n        if (_1283.fa_layers_c.z > 1.5)\n        {\n            _17167 *= mrt.x;\n            _17169 *= mrt.w;\n        }\n    }\n    return Surface{ _11431.xyz, _11431.w, _17158, fast::clamp(_1283.fa_pbr.x * _11715.z, 0.0, 1.0), fast::clamp(_1283.fa_pbr.y * _11715.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1283.fa_maps.y * (_11852.x - 1.0)), _1283.fa_emissive.xyz + (_1283.fa_model_emissive.xyz * _11988), _17163, _17164, _1283.fa_layers_b.xyz, _17166, _17167, _1283.fa_layers_a.w, _17169, _1283.fa_layers_c.y, _1283.fa_layers_d.xyz, _1283.fa_tr_a.x, _1283.fa_tr_a.y, _1283.fa_tr_b.xyz, _1283.fa_tr_a.z, _1283.fa_layers_e.x, _1283.fa_layers_e.y, _1283.fa_layers_e.z, _1283.fa_layers_f.xyz, _1283.fa_layers_e.w, _17181 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _10721)\n{\n    s.emission += ((tint.xyz * tint.w) * _10721.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14881 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _14886;\n    if ((level0 & 1) == 0)\n    {\n        _14886 = _14881.xy;\n    }\n    else\n    {\n        _14886 = _14881.zw;\n    }\n    float2 _14904 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14918 = fast::min(floor((uv * _14904) * float2(0.0078125)), ceil(_14904 * float2(0.0078125)) - float2(1.0));\n    int _14934 = (int(_14886.x) + (int(_14918.y) * int(_14886.y))) + int(_14918.x);\n    int param_1 = (base_levels + 8) + (_14934 >> 2);\n    float4 _14942 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _14945 = _14934 & 3;\n    float _14949;\n    if (_14945 == 0)\n    {\n        _14949 = _14942.x;\n    }\n    else\n    {\n        float _14957;\n        if (_14945 == 1)\n        {\n            _14957 = _14942.y;\n        }\n        else\n        {\n            float _14965;\n            if (_14945 == 2)\n            {\n                _14965 = _14942.z;\n            }\n            else\n            {\n                _14965 = _14942.w;\n            }\n            _14957 = _14965;\n        }\n        _14949 = _14957;\n    }\n    float _14979 = fast::max(_14949 - 1.0, 0.0);\n    float _14983 = floor(_14979 * 0.000244140625);\n    float _14988 = _14979 - (_14983 * 4096.0);\n    float _14992 = floor(_14988 * 0.015625);\n    float2 _15008 = fast::max(floor(g0.yz * exp2(-_14983)), float2(1.0));\n    return float4(((float2(_14988 - (_14992 * 64.0), _14992) * 136.0) + float2(4.0)) + fast::clamp((uv * _15008) - (fast::min(floor(_14918 * exp2(float(level0) - _14983)), ceil(_15008 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _15008);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _15055 = int(_1283.fa_retro_b.w + 0.5);\n    int param = _15055 - 1;\n    float4 _15060 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _15055;\n    float4 _15065 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _15055 + 1;\n    float4 _15070 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _15055 + 2;\n    float4 _15075 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _15055 + 3;\n    float4 _15080 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _15055 + 4;\n    float4 _15085 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _15091 = float4(world, 1.0);\n    float _15098 = dot(_15065, _15091);\n    float3 _15105 = dfdx(world);\n    float3 _15108 = dfdy(world);\n    float2 _15113 = _15080.xy;\n    float2 _15116 = (float3(dot(_15060, _15091), _15098, dot(_15070, _15091)).xz * _15113) + float2(0.5);\n    bool _15120 = any(_15116 < float2(0.0));\n    bool _15127;\n    if (!_15120)\n    {\n        _15127 = any(_15116 > float2(1.0));\n    }\n    else\n    {\n        _15127 = _15120;\n    }\n    if (_15127)\n    {\n        return;\n    }\n    float3 _15133 = _15060.xyz;\n    float3 _15137 = _15070.xyz;\n    float2 _15145 = _15075.yz;\n    float2 _15146 = (float2(dot(_15133, _15105), dot(_15137, _15105)) * _15113) * _15145;\n    float2 _15162 = (float2(dot(_15133, _15108), dot(_15137, _15108)) * _15113) * _15145;\n    float _15166 = dot(_15146, _15146);\n    float _15170 = dot(_15162, _15162);\n    float4 param_6 = _15075;\n    int param_7 = int(_15075.x + 0.5);\n    float2 param_8 = _15116;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_15166, _15170), fast::max(_15166, _15170) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15080.z - 1.0));\n    float4 _15203 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _15208 = _15203.xy - float2(0.5);\n    float2 _15211 = floor(_15208);\n    int2 _15212 = int2(_15211);\n    float2 _15223 = _15208 - _15211;\n    float4 _15230 = fa_emissive_tex.read(uint2(_15212), 0);\n    float4 _15238 = fa_emissive_tex.read(uint2((_15212 + int2(1, 0))), 0);\n    float4 _15246 = fa_emissive_tex.read(uint2((_15212 + int2(0, 1))), 0);\n    float4 _15254 = fa_emissive_tex.read(uint2((_15212 + int2(1))), 0);\n    int2 _15261 = _15212 + int2(int(_15075.w + 0.5), 0);\n    float4 _15263 = fa_emissive_tex.read(uint2(_15261), 0);\n    float4 _15273 = fa_emissive_tex.read(uint2((_15261 + int2(1, 0))), 0);\n    float4 _15283 = fa_emissive_tex.read(uint2((_15261 + int2(0, 1))), 0);\n    float4 _15293 = fa_emissive_tex.read(uint2((_15261 + int2(1))), 0);\n    float _15304 = ((_15230.w * 65280.0) + (_15263.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15313 = ((_15238.w * 65280.0) + (_15273.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15322 = ((_15246.w * 65280.0) + (_15283.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15331 = ((_15254.w * 65280.0) + (_15293.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15338 = _15223.x;\n    float _15346 = _15223.y;\n    float _15349 = _15085.y;\n    float _15364 = 1.0 - smoothstep(0.0, _1283.fa_leaf_b.w, (_15098 - (_15085.x + (mix(mix(_15304, _15313, _15338), mix(_15322, _15331, _15338), _15346) * _15349))) * _15085.z);\n    if (_15364 <= 0.0)\n    {\n        return;\n    }\n    float4 _15375 = float4(_15338);\n    float4 _15385 = float4(_15346);\n    float4 _15386 = mix(mix(_15230, _15238, _15375), mix(_15246, _15254, _15375), _15385);\n    float4 _15403 = mix(mix(_15263, _15273, _15375), mix(_15283, _15293, _15375), _15385);\n    float2 _15413 = float2(1.0) / fast::max(_15113 * _15203.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15451 = (_15403.xy * 2.0) - float2(1.0);\n    float3 _15471 = (fast::normalize(float3(-((mix(_15313 - _15304, _15331 - _15322, _15346) * _15349) / _15413.x), 1.0, -((mix(_15322 - _15304, _15331 - _15313, _15338) * _15349) / _15413.y))) * sqrt(fast::max(1.0 - dot(_15451, _15451), 0.0))) + float3(_15451.x, 0.0, _15451.y);\n    float3 _15496;\n    if (_15080.w > 0.5)\n    {\n        float3 param_10 = _15386.xyz;\n        float param_11 = 1.0;\n        float3 _15503 = fa_tex_fix(param_10, param_11);\n        _15496 = _15503;\n    }\n    else\n    {\n        _15496 = _15386.xyz;\n    }\n    float3 _15509 = float3(_15364);\n    s.albedo = mix(s.albedo, _15496, _15509);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_15133 * _15471.x) + (_15065.xyz * _15471.y)) + (_15137 * _15471.z)), _15509));\n    s.roughness = mix(s.roughness, _15403.z, _15364);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2587 = rect.zw - rect.xy;\n    float2 _2591 = _2587 * atlas;\n    float2 _2595 = ddx * _2591;\n    float2 _2599 = ddy * _2591;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2587)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2595, _2595), dot(_2599, _2599)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2632 = _1283.fa_counts.y < 0.5;\n    bool _2639;\n    if (!_2632)\n    {\n        _2639 = _1283.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2639 = _2632;\n    }\n    if (_2639)\n    {\n        return;\n    }\n    float3 _2645 = dfdx(world_pos);\n    float3 _2648 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2652 = fa_cluster_texel(param, fa_shadow_smp, _1283, fa_light_tex);\n    int _2656 = int(_2652.w);\n    if (_2656 < 1)\n    {\n        return;\n    }\n    int _2666 = int(_1283.fa_counts.y + 0.5);\n    int param_1 = _2666;\n    float4 _2670 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2673 = _2670.yz;\n    int _2677 = int(_2670.w);\n    int param_2 = _2666 + 1;\n    float4 _2682 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2683 = _2682.x;\n    int _2689 = int(_1283.fa_counts.w + 0.5) - 1;\n    int _2693 = int(_2652.z);\n    float3 _2958;\n    for (int k = 0; k < _2656; k++)\n    {\n        int _2706 = _2693 + k;\n        int param_3 = _2677 + (_2706 >> 2);\n        int _2723 = (_2666 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2706 & 3]) * 7);\n        int param_4 = _2723 + 6;\n        float4 _2728 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2728.w + 0.5) >> _2689) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2723;\n        float4 _2743 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2723 + 1;\n        float4 _2748 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2723 + 2;\n        float4 _2753 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2756 = _2743.xyz;\n        float _2761 = dot(_2756, world_pos) + _2743.w;\n        float3 _2763 = _2748.xyz;\n        float _2768 = dot(_2763, world_pos) + _2748.w;\n        float3 _2770 = _2753.xyz;\n        float _2775 = dot(_2770, world_pos) + _2753.w;\n        bool _2780 = abs(_2761) > 0.5;\n        bool _2788;\n        if (!_2780)\n        {\n            _2788 = abs(_2768) > 0.5;\n        }\n        else\n        {\n            _2788 = _2780;\n        }\n        bool _2796;\n        if (!_2788)\n        {\n            _2796 = abs(_2775) > 0.5;\n        }\n        else\n        {\n            _2796 = _2788;\n        }\n        if (_2796)\n        {\n            continue;\n        }\n        float _2811 = fast::clamp(dot(geo_normal, fast::normalize(_2770)) * _2728.z, 0.0, 1.0);\n        if (_2811 <= 0.0)\n        {\n            continue;\n        }\n        float _2831 = (fast::clamp((0.5 - abs(_2775)) * 10.0, 0.0, 1.0) * _2811) * _2728.x;\n        float2 _2839 = float2(_2761 + 0.5, 0.5 - _2768);\n        float2 _2849 = float2(dot(_2756, _2645), dot(_2763, _2645));\n        float2 _2859 = float2(dot(_2756, _2648), dot(_2763, _2648));\n        int param_8 = _2723 + 5;\n        float4 _2864 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2723 + 3;\n        float4 _2869 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2723 + 4;\n        float4 _2874 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2864.xyz;\n        bool _2884 = _2869.z > _2869.x;\n        if (_2884)\n        {\n            float4 param_11 = _2869;\n            float2 param_12 = _2839;\n            float2 param_13 = _2673;\n            float2 param_14 = _2849;\n            float2 param_15 = _2859;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2683 > 0.5) && (_2683 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2910 = fa_dc_to_linear(param_16);\n                float4 _17277 = tx;\n                _17277.x = _2910.x;\n                _17277.y = _2910.y;\n                _17277.z = _2910.z;\n                tx = _17277;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2831 * tex_a) * _2864.w, 0.0, 1.0)));\n        if (_2874.z > _2874.x)\n        {\n            float4 param_17 = _2874;\n            float2 param_18 = _2839;\n            float2 param_19 = _2673;\n            float2 param_20 = _2849;\n            float2 param_21 = _2859;\n            float4 _2954 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2683 > 1.5)\n            {\n                float3 param_22 = _2954.xyz;\n                float3 _2964 = fa_dc_to_srgb(param_22);\n                _2958 = _2964;\n            }\n            else\n            {\n                _2958 = _2954.xyz;\n            }\n            float3 _2973 = (_2958 * 2.0) - float3(1.0);\n            float2 _2978 = _2973.xy * _2728.y;\n            float3 _3000 = (fast::normalize(_2756) * _2978.x) + (fast::normalize(_2763) * _2978.y);\n            float3 _3003 = fast::normalize(normal);\n            normal = fast::normalize(mix(_3003, fast::normalize((_3003 * fast::max(_2973.z, 0.0500000007450580596923828125)) + (_3000 - (_3003 * dot(_3003, _3000)))), float3(fast::clamp(_2831 * (_2884 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _12317 = ix < org.x;\n    bool _12326;\n    if (!_12317)\n    {\n        _12326 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12326 = _12317;\n    }\n    bool _12334;\n    if (!_12326)\n    {\n        _12334 = iz < org.y;\n    }\n    else\n    {\n        _12334 = _12326;\n    }\n    bool _12343;\n    if (!_12334)\n    {\n        _12343 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12343 = _12334;\n    }\n    if (_12343)\n    {\n        return 0.0;\n    }\n    int _12353 = ((ix & 31) * 32) + (iz & 31);\n    int _12358 = base + (_12353 >> 2);\n    float4 _12369 = fa_light_tex.read(uint2(int2(_12358 & 1023, _12358 >> 10)), 0);\n    int _12372 = _12353 & 3;\n    float _12376;\n    if (_12372 == 0)\n    {\n        _12376 = _12369.x;\n    }\n    else\n    {\n        float _12384;\n        if (_12372 == 1)\n        {\n            _12384 = _12369.y;\n        }\n        else\n        {\n            float _12392;\n            if (_12372 == 2)\n            {\n                _12392 = _12369.z;\n            }\n            else\n            {\n                _12392 = _12369.w;\n            }\n            _12384 = _12392;\n        }\n        _12376 = _12384;\n    }\n    return float(y < (_12376 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1283.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12422 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12427 = _12422.xz - float2(0.5);\n    float2 _12430 = floor(_12427);\n    float2 _12434 = _12427 - _12430;\n    int _12438 = int(_12430.x);\n    int _12442 = int(_12430.y);\n    int _12446 = int(_1283.fa_weather3.x);\n    int2 _12454 = int2(int(_1283.fa_weather3.y), int(_1283.fa_weather3.z));\n    int param = _12438;\n    int param_1 = _12442;\n    float _12462 = _12422.y;\n    float param_2 = _12462;\n    int param_3 = _12446;\n    int2 param_4 = _12454;\n    int _12470 = _12438 + 1;\n    int param_5 = _12470;\n    int param_6 = _12442;\n    float param_7 = _12462;\n    int param_8 = _12446;\n    int2 param_9 = _12454;\n    int _12484 = _12442 + 1;\n    int param_10 = _12438;\n    int param_11 = _12484;\n    float param_12 = _12462;\n    int param_13 = _12446;\n    int2 param_14 = _12454;\n    int param_15 = _12470;\n    int param_16 = _12484;\n    float param_17 = _12462;\n    int param_18 = _12446;\n    int2 param_19 = _12454;\n    float _12514 = _12434.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _12514), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _12514), _12434.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1283)\n{\n    return _1283.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _12104 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _12114 = _12104 + float3(dot(_12104, _12104.yzx + float3(33.3300018310546875)));\n    return fract((_12114.x + _12114.y) * _12114.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _12128 = floor(p);\n    float2 _12131 = fract(p);\n    float2 _12139 = (_12131 * _12131) * (float2(3.0) - (_12131 * 2.0));\n    float2 _12144 = mod(_12128, float2(period));\n    float2 _12151 = mod(_12128 + float2(1.0), float2(period));\n    float2 param = _12144;\n    float2 param_1 = float2(_12151.x, _12144.y);\n    float _12163 = _12139.x;\n    float2 param_2 = float2(_12144.x, _12151.y);\n    float2 param_3 = _12151;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12163), mix(fa_hash21(param_2), fa_hash21(param_3), _12163), _12139.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1283)\n{\n    float _12206 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12206 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _12214 = xz * 3.0;\n    float2 _12220 = mod(floor(_12214), float2(3840.0));\n    float2 param = _12220 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _12238 = fract(_12214) - float2(0.5);\n    float2 param_1 = _12220 + float2(3.0);\n    float2 param_2 = _12220 + float2(29.0);\n    float2 _12256 = _12238 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _12220 + float2(17.0);\n    float _12268 = fract((_1283.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _12271 = length(_12256);\n    float _12276 = _12271 - (_12268 * 0.3499999940395355224609375);\n    return (_12256 / float2(fast::max(_12271, 9.9999997473787516355514526367188e-05))) * ((sin(_12276 * 70.0) * (((1.0 - _12268) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12276)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_12238.x), abs(_12238.y))))) * _12206);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _12530 = fast::clamp(_1283.fa_weather.x, 0.0, 1.0);\n    float wet = _12530;\n    float _12534 = fast::clamp(_1283.fa_weather.y, 0.0, 1.0);\n    float snow = _12534;\n    float _12538 = fast::clamp(_1283.fa_weather.w, 0.0, 1.0);\n    float pud = _12538;\n    if (((_12530 <= 0.0) && (_12534 <= 0.0)) && (_12538 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12556 = 1.0 - fa_shelter(param, fa_shadow_smp, _1283, fa_light_tex, fa_world_pos);\n    float _12558 = wet;\n    float _12559 = _12558 * _12556;\n    wet = _12559;\n    float _12561 = snow;\n    float _12562 = _12561 * _12556;\n    snow = _12562;\n    float _12564 = pud;\n    float _12565 = _12564 * _12556;\n    pud = _12565;\n    if (((_12559 <= 0.0) && (_12562 <= 0.0)) && (_12565 <= 0.0))\n    {\n        return;\n    }\n    float3 _12580 = s.normal;\n    float _12584 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12580).y);\n    float _12587 = s.metallic;\n    float _12589 = 1.0 - fast::clamp(_12587, 0.0, 1.0);\n    float _12593 = 1.0 - _12584;\n    float _12594 = wet * _12593;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12594) * _12589));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12594);\n    float _12617 = (0.300000011920928955078125 * _12594) * _12589;\n    if (_12617 > s.clearcoat)\n    {\n        s.clearcoat = _12617;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12630;\n    if (pud > 0.0)\n    {\n        _12630 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12630 = 0.0;\n    }\n    if (_12630 > 0.0)\n    {\n        float2 _12648 = fa_world_pos.xz + fa_weather_origin(_1283);\n        float2 param_1 = _12648 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12648 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12680 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12630) * _12593;\n        if (_12680 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12680));\n            float _12695 = fast::clamp(_1283.fa_weather2.x, 0.0, 1.0);\n            if (_12695 > 0.0)\n            {\n                float2 param_5 = _12648;\n                float param_6 = _12695;\n                float param_7 = fa_footprint;\n                float2 _12707 = fa_ripples(param_5, param_6, param_7, _1283);\n                n += (float3(_12707.x, 0.0, _12707.y) * _12680);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12680));\n            s.metallic *= (1.0 - _12680);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12680);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12680);\n            s.clearcoat = fast::max(s.clearcoat, _12680);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1283.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12584 * 0.949999988079071044921875));\n    s.metallic *= _12593;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12584);\n    s.clearcoat *= _12593;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _13409 = float(3 << rootLevel);\n    float span = _13409;\n    float3 _13415 = floor(rel / float3(_13409));\n    bool _13418 = any(_13415 < float3(0.0));\n    bool _13426;\n    if (!_13418)\n    {\n        _13426 = any(_13415 >= dims);\n    }\n    else\n    {\n        _13426 = _13418;\n    }\n    if (_13426)\n    {\n        return 0;\n    }\n    int _13446 = int((_13415.x + (dims.x * (_13415.y + (dims.y * _13415.z)))) + 0.5);\n    int param = base + (_13446 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_13446 & 3]);\n    float3 org = _13415 * span;\n    int _13464 = rootLevel + 2;\n    for (int k = 0; (k < _13464) && (code > 0); k++)\n    {\n        float _13477 = span;\n        float _13478 = _13477 * 0.5;\n        span = _13478;\n        float3 _13480 = org;\n        float3 _13485 = step(_13480 + float3(_13478), rel);\n        org = _13480 + (_13485 * _13478);\n        int _13503 = int(((_13485.x + (2.0 * _13485.y)) + (4.0 * _13485.z)) + 0.5);\n        int param_1 = (base + code) + (_13503 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_13503 & 3]);\n    }\n    int _13520;\n    if (code < 0)\n    {\n        _13520 = -code;\n    }\n    else\n    {\n        _13520 = 0;\n    }\n    return _13520;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6596 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6599 = _6596.x;\n    float _6601 = _6596.z;\n    float2 e = float2(_6599, _6601);\n    if (_6596.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6601)) * ((_6599 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6599)) * ((_6601 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13535 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13543 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13551 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _13555 = fast::max(_13535.w, 9.9999997473787516355514526367188e-05);\n    float3 _13563 = (fa_world_pos - _13535.xyz) / float3(_13555);\n    int _13570 = region + int(_13551.x + 0.5);\n    int param_3 = _13570;\n    float3 param_4 = _13563;\n    float3 param_5 = _13543.xyz;\n    int param_6 = int(_13543.w + 0.5);\n    int _13584 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_13584 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13598 = _13563 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13602 = _13570 + _13584;\n    int param_7 = _13602;\n    float4 _13604 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _13608 = _13604.x < 0.0;\n    int _13611;\n    if (_13608)\n    {\n        _13611 = min(int(_13604.y + 0.5), 8);\n    }\n    else\n    {\n        _13611 = 1;\n    }\n    float _13625 = 0.3257350027561187744140625 * n.y;\n    float _13629 = 0.3257350027561187744140625 * n.z;\n    float _13633 = 0.3257350027561187744140625 * n.x;\n    float _13640 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13647 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13656 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13663 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13676 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13686 = 8 + int(_13551.w);\n    int _13698;\n    float _13854;\n    float _13867;\n    float _13881;\n    for (int i = 0; i < _13611; i++)\n    {\n        if (_13608)\n        {\n            int param_8 = (_13602 + 1) + (i / 4);\n            _13698 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _13698 = _13584;\n        }\n        float4 brick = _13604;\n        if (_13608)\n        {\n            int param_9 = _13570 + _13698;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _13731 = int(brick.x + 0.5);\n        int _13734 = _13731 & 15;\n        float _13738 = float(1 << _13734);\n        bool _13741 = !_13608;\n        bool _13747;\n        if (_13741)\n        {\n            _13747 = (_13731 & 16) != 0;\n        }\n        else\n        {\n            _13747 = _13741;\n        }\n        bool _13751 = (_13731 & 32) != 0;\n        float3 spot = _13563;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13608)\n        {\n            float3 _13760 = spot;\n            float3 _13769 = fast::clamp(_13760, brick.yzw, brick.yzw + float3(3.0 * _13738));\n            float _13776 = 1.0 - (length(_13760 - _13769) / _13738);\n            within = _13776;\n            spot = _13769;\n            if (!(_13776 > 0.0))\n            {\n                continue;\n            }\n            float _13786 = 1.0 - within;\n            pull = within / fast::max(_13786 * _13786, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13555 * _13738;\n            info.x = float(_13734);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13813 = (spot - brick.yzw) / float3(_13738);\n        float3 _13816 = floor(_13813);\n        float3 _13817 = fast::clamp(_13816, float3(0.0), float3(2.0));\n        float3 _13822 = fast::clamp(_13813 - _13817, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13686; k++)\n        {\n            float _13840 = float(k & 1);\n            float _13844 = float((k >> 1) & 1);\n            float _13848 = float((k >> 2) & 1);\n            if (_13840 > 0.5)\n            {\n                _13854 = _13822.x;\n            }\n            else\n            {\n                _13854 = 1.0 - _13822.x;\n            }\n            if (_13844 > 0.5)\n            {\n                _13867 = _13822.y;\n            }\n            else\n            {\n                _13867 = 1.0 - _13822.y;\n            }\n            if (_13848 > 0.5)\n            {\n                _13881 = _13822.z;\n            }\n            else\n            {\n                _13881 = 1.0 - _13822.z;\n            }\n            float w = (_13854 * _13867) * _13881;\n            float3 _13895 = _13817 + float3(_13840, _13844, _13848);\n            int _13908 = int(((_13895.x + (4.0 * _13895.y)) + (16.0 * _13895.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13570 + _13698) + 1) + (_13908 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _13928 = int(blocks[_13908 & 3]);\n            if (_13928 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13928 < 0))\n            {\n                continue;\n            }\n            float2 _13955 = float2(float(_13928 % 102) * 10.0, 1024.0 + (float(_13928 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13751)\n            {\n                float2 param_11 = _13955 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13978 = ((_13598 - (brick.yzw + (_13895 * _13738))) * _13555) - moved;\n            float _13981 = length(_13978);\n            if (_13981 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13990 = _13978 / float3(_13981);\n                float _13997 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13990, n)) * 0.5);\n                w *= (_13997 * _13997);\n                if (!_13747)\n                {\n                    float3 param_12 = _13990;\n                    float2 param_13 = (_13955 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _14018 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _14025 = fast::min(_13981 / _13551.y, 1.0);\n                    float _14028 = _14018.x;\n                    if (_14025 > _14028)\n                    {\n                        float _14041 = fast::max(_14018.y - (_14028 * _14028), 0.0);\n                        float _14046 = _14025 - _14028;\n                        float _14055 = _14041 / fast::max(_14041 + (_14046 * _14046), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14055 * _14055) * _14055);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13955 + float2(0.5, 10.5);\n            float4 _14075 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13955 + float2(1.5, 10.5);\n            float4 _14080 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13955 + float2(2.5, 10.5);\n            float4 _14085 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13955 + float2(3.5, 10.5);\n            float4 _14090 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13955 + float2(4.5, 10.5);\n            float4 _14095 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13955 + float2(5.5, 10.5);\n            float4 _14100 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13955 + float2(6.5, 10.5);\n            here += ((((((((((_14075.xyz * 0.2820948064327239990234375) + (float3(_14075.w, _14080.xy) * _13625)) + (float3(_14080.zw, _14085.x) * _13629)) + (_14085.yzw * _13633)) + (_14090.xyz * _13640)) + (float3(_14090.w, _14095.xy) * _13647)) + (float3(_14095.zw, _14100.x) * _13656)) + (_14100.yzw * _13663)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13676)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14191 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14191 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14191 / total));\n        weights += _14191;\n        if (_13741 || (_14191 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13816, float3(1.0)), 2.0);\n        }\n        if (_13608 && (_14191 > strongest))\n        {\n            strongest = _14191;\n            spacing = _13555 * _13738;\n            info.x = float(_13734);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13551.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _14265 = !moving;\n    bool _14272;\n    if (_14265)\n    {\n        _14272 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14272 = _14265;\n    }\n    if (_14272)\n    {\n        return;\n    }\n    float4 _14277 = slot;\n    float _14279 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14277;\n    spacing = _14279;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _14288 = left * layer.w;\n    bool _14291 = !(left > 0.001000000047497451305389404296875);\n    bool _14298;\n    if (!_14291)\n    {\n        _14298 = !(_14288 > 0.0);\n    }\n    else\n    {\n        _14298 = _14291;\n    }\n    if (_14298)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14288);\n    left -= _14288;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _14316 = int(_1283.fa_pv.x + 0.5);\n    int _14321 = int(_1283.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14321) && (i < 8); i++)\n    {\n        int param = _14316;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14363 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _14363;\n        if (!(_14363.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14321 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _7416 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7424 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7427 = int(_7416);\n    int _7430 = int(_7424);\n    float _7440 = _7424 - float(_7430);\n    int _7494 = (_7427 * 9) + _7430;\n    int _7514 = ((_7427 + 1) * 9) + _7430;\n    return mix(mix(_7490[_7494], _7490[_7494 + 1], _7440), mix(_7490[_7514], _7490[_7514 + 1], _7440), _7416 - float(_7427));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _17067 = false;\n    float _17068 = 1.0;\n    float _17069 = 1.0;\n    float _17070 = 1.0;\n    float _17071 = 0.0;\n    float _17072 = 0.0;\n    float _17073 = 0.0;\n    float _17074 = 0.0;\n    float _17076 = 1.0;\n    bool _17077 = false;\n    float3 _17078 = float3(0.0);\n    float _17079 = 1.0;\n    float _17080 = 1.0;\n    float _17081 = 1.0;\n    float _17082 = 0.0;\n    float _17083 = 0.0;\n    float3 _17084 = float3(1.0, 0.0, 0.0);\n    float3 _17085 = float3(0.0, 0.0, 1.0);\n    float _17086 = 1.0;\n    float _17087 = 1.0;\n    bool _17088 = false;\n    float _17089 = 0.0;\n    float3 _17090 = float3(1.0, 0.0, 0.0);\n    float _17091 = 0.0;\n    float _17092 = 0.0;\n    float3 _17093 = float3(1.0);\n    float _17094 = 0.0;\n    float _7573 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7577 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7582 = (_7573 != 1.0) || (_7577 != 1.5);\n    bool _7590;\n    if (!_7582)\n    {\n        _7590 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7590 = _7582;\n    }\n    if (_7590)\n    {\n        float _7598 = (_7577 - 1.0) / (_7577 + 1.0);\n        f0 = mix(fast::min(float3(_7598 * _7598) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7573, s.albedo, float3(metallic));\n        _17068 = mix(_7573, 1.0, metallic);\n        _17067 = true;\n    }\n    float _7625 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7625 > 0.0)\n    {\n        float _7633 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17071 = _7625;\n        _17072 = _7633;\n        float _7640 = _7633 * _7633;\n        _17073 = _7640;\n        _17074 = _7640 * _7640;\n        float _7652 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17076 = _7652;\n        _17069 = 1.0 - (_7625 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7652, 0.0, 1.0), 5.0))));\n        _17067 = true;\n    }\n    float3 _7671 = fast::max(s.sheen_color, float3(0.0));\n    float _7680 = fast::max(_7671.x, fast::max(_7671.y, _7671.z));\n    if (_7680 > 0.0)\n    {\n        float _7688 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17077 = true;\n        _17078 = _7671;\n        _17079 = _7688;\n        _17080 = _7688 * _7688;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7688;\n        float _7705 = fa_sheen_albedo(param, param_1);\n        _17082 = _7705;\n        _17081 = 1.0 - fast::min(_7680 * _7705, 1.0);\n        _17067 = true;\n    }\n    _17070 = _17069 * _17081;\n    float _7724 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7724 != 0.0)\n    {\n        float3 _7739 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7739;\n        if (dot(_7739, _7739) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7755 = t;\n        float3 _7756 = fast::normalize(_7755);\n        t = _7756;\n        float3 _7781 = fast::normalize((_7756 * cos(s.anisotropy_rotation)) + ((cross(n, _7756) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17084 = _7781;\n        _17085 = cross(n, _7781);\n        float _7791 = roughness * roughness;\n        float _7797 = mix(_7791, 1.0, _7724 * _7724);\n        bool _7799 = _7724 > 0.0;\n        _17086 = _7799 ? _7797 : _7791;\n        _17087 = _7799 ? _7791 : _7797;\n        _17083 = _7724;\n        _17067 = true;\n    }\n    float _7816 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7816 > 0.0)\n    {\n        float3 _7831 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7831;\n        if (dot(_7831, _7831) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7846 = t_1;\n        float3 _7847 = fast::normalize(_7846);\n        t_1 = _7847;\n        float3 _7856 = cross(n, _7847) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17090 = fast::normalize((t_1 * s.hair_flow.x) + (_7856 * s.hair_flow.y));\n        }\n        else\n        {\n            _17090 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7856 * sin(s.anisotropy_rotation)));\n        }\n        _17088 = true;\n        _17089 = _7816;\n        _17091 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _17092 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17093 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _17094 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7816;\n        _17067 = true;\n    }\n    return FaLayers{ short(_17067), _17068, _17069, _17070, _17071, _17072, _17073, _17074, i.world_normal, _17076, short(_17077), _17078, _17079, _17080, _17081, _17082, _17083, _17084, _17085, _17086, _17087, short(_17088), _17089, _17090, _17091, _17092, _17093, _17094 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1283, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1283.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6576 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6576;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1283)\n{\n    return 1.0 + (3.0 * fast::clamp(_1283.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1283, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _7228 = (1.0 - _1283.fa_rpa_tile.w) - _1283.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _7233 = _1283.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_7228 > 0.0005000000237487256526947021484375)\n    {\n        if (_7233)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1283.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1283, fa_env_smp, fa_probe_atlas) * _7228;\n            }\n        }\n        else\n        {\n            amb = _1283.fa_ambient.xyz * _7228;\n        }\n    }\n    bool _7283 = _1283.fa_rpa_tile.w > 0.0;\n    if (_7283)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1283.fa_rpa_tile.xy;\n            float param_4 = _1283.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1283, fa_env_smp, fa_probe_atlas) * _1283.fa_rpa_tile.w);\n        }\n    }\n    bool _7314 = _1283.fa_rpb_tile.w > 0.0;\n    if (_7314)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1283.fa_rpb_tile.xy;\n            float param_7 = _1283.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1283, fa_env_smp, fa_probe_atlas) * _1283.fa_rpb_tile.w);\n        }\n    }\n    if ((_7233 || _7283) || _7314)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1283);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12795 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _12800 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _12805 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _12810 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _12813 = _12810.z < 0.5;\n    bool _12821;\n    if (!_12813)\n    {\n        _12821 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12821 = _12813;\n    }\n    if (_12821)\n    {\n        return float3(0.0);\n    }\n    float _12828 = fast::max(_12795.w, 9.9999997473787516355514526367188e-05);\n    float3 _12831 = _12800.xyz;\n    float3 _12835 = _12795.xyz;\n    float3 _12839 = (fa_world_pos - _12835) / float3(_12828);\n    float3 _12848 = fast::min(_12839 + float3(0.5), (_12831 - float3(0.5)) - _12839);\n    float _12857 = fast::min(_12848.x, fast::min(_12848.y, _12848.z));\n    if (!(_12857 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12872 = _12831 - float3(1.0);\n    float3 _12873 = fast::clamp(_12839, float3(0.0), _12872);\n    float3 _12881 = fast::min(floor(_12873), fast::max(_12831 - float3(2.0), float3(0.0)));\n    float3 _12885 = _12873 - _12881;\n    float3 _12896 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12828));\n    int _12901 = int(_12805.y + 0.5);\n    float _12906 = 0.3257350027561187744140625 * n.y;\n    float _12910 = 0.3257350027561187744140625 * n.z;\n    float _12914 = 0.3257350027561187744140625 * n.x;\n    float _12921 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12928 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12937 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12944 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12957 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12964 = 8 + int(_12810.w);\n    float _12991;\n    float _13004;\n    float _13018;\n    for (int k = 0; k < _12964; k++)\n    {\n        float _12977 = float(k & 1);\n        float _12981 = float((k >> 1) & 1);\n        float _12985 = float((k >> 2) & 1);\n        if (_12977 > 0.5)\n        {\n            _12991 = _12885.x;\n        }\n        else\n        {\n            _12991 = 1.0 - _12885.x;\n        }\n        if (_12981 > 0.5)\n        {\n            _13004 = _12885.y;\n        }\n        else\n        {\n            _13004 = 1.0 - _12885.y;\n        }\n        if (_12985 > 0.5)\n        {\n            _13018 = _12885.z;\n        }\n        else\n        {\n            _13018 = 1.0 - _12885.z;\n        }\n        float _13028 = (_12991 * _13004) * _13018;\n        if (!(_13028 > 0.0))\n        {\n            continue;\n        }\n        float3 _13041 = fast::min(_12881 + float3(_12977, _12981, _12985), _12872);\n        int _13061 = int(((_12805.x + _13041.x) + (_12800.x * (_13041.y + (_12800.y * _13041.z)))) + 0.5);\n        float2 _13075 = float2(float(_13061 % _12901) * 10.0, 1024.0 + (float(_13061 / _12901) * 11.0));\n        float2 param_4 = _13075 + float2(9.5, 10.5);\n        float4 _13083 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _13086 = _13083.y < 0.5;\n        bool _13095;\n        if (!_13086)\n        {\n            _13095 = _13083.x > _12810.y;\n        }\n        else\n        {\n            _13095 = _13086;\n        }\n        if (_13095)\n        {\n            continue;\n        }\n        float3 _13107 = _12896 - (_12835 + (_13041 * _12828));\n        float _13110 = length(_13107);\n        float3 _13116 = _13107 / float3(fast::max(_13110, 9.9999997473787516355514526367188e-05));\n        float _13126 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_13116, n) + 1.0) * 0.5);\n        float w = _13028 * (_13126 * _13126);\n        float3 param_5 = _13116;\n        float2 param_6 = (_13075 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _13145 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _13152 = _13110 / fast::max(_12805.z, 9.9999997473787516355514526367188e-05);\n        float _13155 = _13145.x;\n        if (_13152 > _13155)\n        {\n            float _13168 = fast::max(_13145.y - (_13155 * _13155), 0.0);\n            float _13173 = _13152 - _13155;\n            float _13182 = _13168 / fast::max(_13168 + (_13173 * _13173), 9.9999999600419720025001879548654e-13);\n            w *= ((_13182 * _13182) * _13182);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _13075 + float2(0.5, 10.5);\n        float2 param_8 = _13075 + float2(1.5, 10.5);\n        float2 param_9 = _13075 + float2(2.5, 10.5);\n        float2 param_10 = _13075 + float2(3.5, 10.5);\n        float2 param_11 = _13075 + float2(4.5, 10.5);\n        float2 param_12 = _13075 + float2(5.5, 10.5);\n        float2 param_13 = _13075 + float2(6.5, 10.5);\n        float2 param_14 = _13075 + float2(7.5, 10.5);\n        float2 param_15 = _13075 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12906)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12910)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12914)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12921)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12928)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12937)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12944)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12957)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12857 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13306;\n    if (_1283.fa_gi.z > 0.5)\n    {\n        _13306 = _12810.x;\n    }\n    else\n    {\n        _13306 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12805.w * _13306);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _13326 = _1283.fa_stereo_px.x > 0.0;\n    bool _13334;\n    if (_13326)\n    {\n        _13334 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n    }\n    else\n    {\n        _13334 = _13326;\n    }\n    float4 _13335;\n    if (_13334)\n    {\n        _13335 = _1283.fa_camera_pos_r;\n    }\n    else\n    {\n        _13335 = _1283.fa_camera_pos;\n    }\n    float3 _13347 = fast::normalize(_13335.xyz - fa_world_pos);\n    int _13352 = int(_1283.fa_gi.x + 0.5);\n    int _13357 = int(_1283.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13357) && (k < 8); k++)\n    {\n        int param = _13352 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13347;\n        float3 _13382 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1283, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _13387 = param_3 * left;\n        acc += (_13382 * _13387);\n        left -= _13387;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14700 = 1.0 - fa_pv_cover;\n    float left = _14700;\n    if ((_1283.fa_gi.y > 0.5) && (_14700 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14715 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1283, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14715;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1283, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1283.fa_gi_px.x > 0.5)\n    {\n        float4 _14756 = float4(fa_world_pos, 1.0);\n        float2 _14775 = float2(dot(_1283.fa_ct_vpx, _14756), dot(_1283.fa_ct_vpy, _14756)) / float2(fast::max(dot(_1283.fa_ct_vpw, _14756), 9.9999997473787516355514526367188e-05));\n        float _14784;\n        if (_1283.fa_ct_a.y > 0.5)\n        {\n            _14784 = (_14775.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14784 = 0.5 - (_14775.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14775.x * 0.5) + 0.5, _14784) * _1283.fa_ct_a.zw), int2(0), int2(_1283.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1283.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1283.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1283, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1283.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1283, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1283.fa_cl_info.x) + int(_1283.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1283, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1283)\n{\n    return li * ((_1283.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _9402;\n    if (fa_lm.z > 0.5)\n    {\n        _9402 = 0.0;\n    }\n    else\n    {\n        _9402 = (1.0 - fast::clamp(_1283.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9418 = _1283.fa_gi_px.y > 0.5;\n    if ((_9402 >= 1.0) && (!_9418))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1283) + 3;\n    float4 _9433 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _9448;\n    if (_9418)\n    {\n        _9448 = (int(_9433.y + 0.5) & (int(_1283.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9448 = _9418;\n    }\n    if (_9448)\n    {\n        return 0.0;\n    }\n    bool _9453 = _9402 < 1.0;\n    bool _9459;\n    if (_9453)\n    {\n        _9459 = _9433.w > 0.5;\n    }\n    else\n    {\n        _9459 = _9453;\n    }\n    return _9459 ? _9402 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1283) + 3;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1283) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1283);\n    float3 _9721 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n    int param_2 = li;\n    float3 _9727;\n    if (fa_light_type(param_2, fa_shadow_smp, _1283, fa_light_tex) < 0.5)\n    {\n        _9727 = fast::normalize(_9721);\n    }\n    else\n    {\n        _9727 = fast::normalize(_9721 - world_pos);\n    }\n    float3 _9742;\n    if (dot(gn, _9727) < 0.0)\n    {\n        _9742 = -gn;\n    }\n    else\n    {\n        _9742 = gn;\n    }\n    return _9742;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1396 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1409 = abs(_1396 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1415 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1415 * 4096.0), _1415);\n    float2 param_1 = fract(_1396);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1409.x, _1409.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1550 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1563 = (c - (ru * hx)) - p;\n        float3 _1569 = ru * (2.0 * hx);\n        float _1575 = fast::max(dot(_1569, _1569), 9.9999999392252902907785028219223e-09);\n        float _1579 = dot(_1563, _1569);\n        float t = fast::clamp((-_1579) / _1575, 0.0, 1.0);\n        if (_1550)\n        {\n            float _1594 = dot(r, _1569);\n            float _1600 = _1575 - (_1594 * _1594);\n            if (abs(_1600) > (9.9999997473787516355514526367188e-06 * _1575))\n            {\n                t = fast::clamp(((dot(r, _1563) * _1594) - _1579) / _1600, 0.0, 1.0);\n            }\n        }\n        return (p + _1563) + (_1569 * t);\n    }\n    float3 q = p;\n    float _1632 = dot(r, axis);\n    bool _1639;\n    if (_1550)\n    {\n        _1639 = abs(_1632) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1639 = _1550;\n    }\n    if (_1639)\n    {\n        float _1649 = dot(c - p, axis) / _1632;\n        if (_1649 > 0.0)\n        {\n            q = p + (r * _1649);\n        }\n    }\n    float3 _1662 = q - c;\n    float2 xy = float2(dot(_1662, ru), dot(_1662, uu));\n    if (shape > 0.5)\n    {\n        float _1677 = length(xy);\n        if (_1677 > hx)\n        {\n            xy *= (hx / _1677);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _1156 = abs(d);\n    float _1158 = _1156.x;\n    float _1160 = _1156.y;\n    bool _1161 = _1158 >= _1160;\n    bool _1169;\n    if (_1161)\n    {\n        _1169 = _1158 >= _1156.z;\n    }\n    else\n    {\n        _1169 = _1161;\n    }\n    int _1170;\n    if (_1169)\n    {\n        _1170 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1183;\n        if (_1160 >= _1156.z)\n        {\n            _1183 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1183 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1170 = _1183;\n    }\n    return _1170;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1470 = dot(d, right);\n    float _1474 = dot(d, up);\n    float _1485;\n    if (((_1470 * _1470) + (_1474 * _1474)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1485 = precise::atan2(_1474, _1470) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1485 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1485 - floor(_1485)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1715 = fa_light_base(param, _1283);\n    bool _1719 = _1283.fa_ambient.w > 4.5;\n    int param_1 = _1715;\n    float4 _1723 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1715 + 1;\n    float4 _1728 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1731 = _1728.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1741 = _1719 && (_1731 > 2.5);\n    fa_light_is_area = _1741;\n    bool _1743 = _1731 < 0.5;\n    float3 l;\n    if (_1743)\n    {\n        l = fast::normalize(_1723.xyz);\n        if (_1719)\n        {\n            int param_3 = _1715 + 6;\n            float4 _1757 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1759 = _1757.z;\n            if (_1759 > 0.5)\n            {\n                int param_4 = _1715 + 4;\n                float4 _1767 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1715 + 5;\n                float4 _1772 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1793 = _1759 < 1.5;\n                bool _1800;\n                if (!_1793)\n                {\n                    _1800 = _1759 > 2.5;\n                }\n                else\n                {\n                    _1800 = _1793;\n                }\n                if (_1800)\n                {\n                    float2 param_6 = _1757.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1767.xyz) * _1767.w, (-dot(world_pos, _1772.xyz)) * _1772.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1759 > 1.5)\n                {\n                    int param_8 = _1715 + 7;\n                    int param_9 = _1715 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1757.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1840 = _1723.xyz;\n        float3 _1842 = _1840 - world_pos;\n        float3 to_light = _1842;\n        float _1845 = length(_1842);\n        float reach = _1845;\n        bool front = true;\n        if (_1741)\n        {\n            int param_14 = _1715 + 7;\n            reach = fast::max(_1845 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1715 + 4;\n            float4 _1868 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1715 + 5;\n            float4 _1873 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1715 + 6;\n            float4 _1878 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1879 = _1878.w;\n            int param_18 = _1715 + 2;\n            float3 _1886 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1888 = _1879 > 1.5;\n            bool _1896;\n            if (!_1888)\n            {\n                _1896 = dot(_1886, to_light) < 0.0;\n            }\n            else\n            {\n                _1896 = _1888;\n            }\n            front = _1896;\n            float3 r = float3(0.0);\n            bool _1902 = _1283.fa_stereo_px.x > 0.0;\n            bool _1913;\n            if (_1902)\n            {\n                _1913 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n            }\n            else\n            {\n                _1913 = _1902;\n            }\n            float4 _1914;\n            if (_1913)\n            {\n                _1914 = _1283.fa_camera_pos_r;\n            }\n            else\n            {\n                _1914 = _1283.fa_camera_pos;\n            }\n            float3 _1927 = _1914.xyz - world_pos;\n            bool _1931 = dot(n, n) > 0.5;\n            bool _1939;\n            if (_1931)\n            {\n                _1939 = dot(_1927, _1927) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1939 = _1931;\n            }\n            if (_1939)\n            {\n                r = reflect(-fast::normalize(_1927), fast::normalize(n));\n            }\n            float3 param_19 = _1840;\n            float3 param_20 = _1886;\n            float3 param_21 = _1868.xyz;\n            float3 param_22 = _1873.xyz;\n            float param_23 = _1868.w;\n            float param_24 = _1873.w;\n            float param_25 = _1879;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1975 = length(to_light);\n        dist = _1975;\n        l = to_light / float3(fast::max(_1975, 9.9999997473787516355514526367188e-05));\n        float _1989 = reach / fast::max(_1723.w, 0.001000000047497451305389404296875);\n        float _1995 = fast::clamp(1.0 - (_1989 * _1989), 0.0, 1.0);\n        float _1997;\n        if (front)\n        {\n            _1997 = _1995 * _1995;\n        }\n        else\n        {\n            _1997 = 0.0;\n        }\n        atten = _1997;\n        bool _2008 = _1731 < 2.5;\n        if ((_1731 > 1.5) && _2008)\n        {\n            int param_28 = _1715 + 2;\n            float4 _2016 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _2026 = _2016.w;\n            int param_29 = _1715 + 3;\n            float4 _2031 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _2032 = _2031.x;\n            float cos_inner = _2032;\n            if (_2032 > 1.5)\n            {\n                cos_inner = mix(_2026, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2026, cos_inner, dot(-l, fast::normalize(_2016.xyz)));\n        }\n        if (_1719 && (_1731 < 1.5))\n        {\n            int param_30 = _1715 + 6;\n            float4 _2056 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_2056.z > 0.5)\n            {\n                float3 _2064 = -to_light;\n                int param_31 = _1715 + 4;\n                int param_32 = _1715 + 5;\n                float3 _2078 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2082 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2091 = float3(dot(_2064, _2078), dot(_2064, _2082), dot(_2064, cross(_2078, _2082)));\n                float3 param_33 = _2091;\n                int _2095 = fa_cube_face(param_33);\n                int param_34 = _2095;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2122 = float2(dot(_2091, cross(param_35, param_36)), dot(_2091, param_36)) / float2(fast::max(dot(_2091, param_35), 9.9999997473787516355514526367188e-05));\n                int _2126 = _2095 / 3;\n                float2 param_37 = _2056.xy + (float2(float(_2095 - (_2126 * 3)), float(_2126)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _2122.x), 0.5 - (0.5 * _2122.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1715 + 7;\n            float4 _2156 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_2156.z > 0.5)\n            {\n                int param_40 = _1715 + 2;\n                int param_41 = _1715 + 4;\n                int param_42 = _1715 + 5;\n                float2 param_43 = _2156.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1719 && _2008)\n            {\n                int param_48 = _1715 + 6;\n                float4 _2203 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1715 + 7;\n                float4 _2208 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _2211 = _2203.z > 0.5;\n                bool _2218;\n                if (!_2211)\n                {\n                    _2218 = _2208.z > 0.5;\n                }\n                else\n                {\n                    _2218 = _2211;\n                }\n                if (_2218)\n                {\n                    int param_50 = _1715 + 2;\n                    float4 _2225 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2229 = fast::normalize(_2225.xyz);\n                    int param_51 = _1715 + 4;\n                    float4 _2234 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1715 + 5;\n                    float4 _2239 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_2211)\n                    {\n                        float3 _2247 = -to_light;\n                        float _2254 = _2225.w;\n                        float _2270 = 0.5 / fast::max(dot(_2247, _2229) * (sqrt(fast::max(1.0 - (_2254 * _2254), 0.0)) / fast::max(_2254, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _2203.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2247, _2234.xyz) * _2270), 0.5 - (dot(_2247, _2239.xyz) * _2270));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_2208.z > 0.5)\n                    {\n                        float2 param_55 = _2208.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2229;\n                        float3 param_58 = _2234.xyz;\n                        float3 param_59 = _2239.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17055 = _1728.xyz * atten;\n    if (_1719)\n    {\n        _17055 *= fa_light_tint;\n    }\n    int _2339;\n    if (_1743)\n    {\n        _2339 = 0;\n    }\n    else\n    {\n        _2339 = ((_1731 > 1.5) && (_1731 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _17055, atten, 1.0, dist, _2339 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _3094)\n{\n    float _3082;\n    if (i == 0)\n    {\n        _3082 = _3094.fa_shadow_split.x;\n    }\n    else\n    {\n        float _3100;\n        if (i == 1)\n        {\n            _3100 = _3094.fa_shadow_split.y;\n        }\n        else\n        {\n            float _3108;\n            if (i == 2)\n            {\n                _3108 = _3094.fa_shadow_split.z;\n            }\n            else\n            {\n                _3108 = _3094.fa_shadow_split.w;\n            }\n            _3100 = _3108;\n        }\n        _3082 = _3100;\n    }\n    return _3082;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3094)\n{\n    int param = (int(_3094.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3094)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3550 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _3094);\n    int _3553 = entry & 3;\n    float _3556;\n    if (_3553 == 0)\n    {\n        _3556 = _3550.x;\n    }\n    else\n    {\n        float _3564;\n        if (_3553 == 1)\n        {\n            _3564 = _3550.y;\n        }\n        else\n        {\n            float _3572;\n            if (_3553 == 2)\n            {\n                _3572 = _3550.z;\n            }\n            else\n            {\n                _3572 = _3550.w;\n            }\n            _3564 = _3572;\n        }\n        _3556 = _3564;\n    }\n    return _3556;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _3094)\n{\n    float _3599 = 0.125 * exp2(float(level0));\n    float _3605 = exp2(float(got - level0));\n    float _3628 = _3599 * _3605;\n    return float4(_3094.fa_vsm_win[got].xy + (floor((page + floor(((_3094.fa_vsm_win[level0].xy - _3094.fa_vsm_win[got].xy) / float2(_3599)) + float2(0.5))) / float2(_3605)) * _3628), _3628, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3094)\n{\n    float _3647 = 0.125 * exp2(float(level0));\n    float2 _3656 = floor((at - _3094.fa_vsm_win[level0].xy) / float2(_3647));\n    float _3658 = _3656.x;\n    bool _3659 = _3658 < 0.0;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _3656.y < 0.0;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    bool _3673;\n    if (!_3666)\n    {\n        _3673 = _3658 >= 64.0;\n    }\n    else\n    {\n        _3673 = _3666;\n    }\n    bool _3680;\n    if (!_3673)\n    {\n        _3680 = _3656.y >= 64.0;\n    }\n    else\n    {\n        _3680 = _3673;\n    }\n    if (_3680)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3696 = (int2(_3094.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3656)) & int2(63);\n    int param = level0;\n    int param_1 = (_3696.y * 64) + _3696.x;\n    float _3708 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _3094);\n    if (_3708 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3720 = (int(_3708 + 0.5) >> 14) & 15;\n    if (_3720 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3720;\n        float2 param_4 = _3656;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _3094).xyz, _3708);\n    }\n    return float4(_3094.fa_vsm_win[level0].xy + (_3656 * _3647), _3647, _3708);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _3094)\n{\n    int _3757 = int(found.w + 0.5);\n    int _3765 = (_3757 & 16383) - 1;\n    int _3771 = int(_3094.fa_vsm_az.w + 0.5);\n    float _3775 = found.z * 0.0078125;\n    float _3780;\n    if (_3094.fa_shadow_bias.y > 0.0)\n    {\n        _3780 = _3094.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3780 = found.z * 0.01171875;\n    }\n    float _3793 = _3780 * b.z;\n    int _3819 = _3765 / _3771;\n    float2 _3830 = float2(float(_3765 - (_3819 * _3771)), float(_3819)) * 136.0;\n    uv = ((_3830 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3793)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _3094.fa_vsm_atlas.xy;\n    rect = float4((_3830 + float2(0.5)) / _3094.fa_vsm_atlas.xy, (_3830 + float2(135.5)) / _3094.fa_vsm_atlas.xy);\n    float _3864 = fast::max(_3094.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3869;\n    if (_3094.fa_shadow_bias.x > 0.0)\n    {\n        _3869 = _3094.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3869 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3793)) - _3094.fa_vsm_ax.w) * _3094.fa_vsm_ay.w, 0.0, 1.0) - ((_3869 * (1.0 + (0.5 * b.w))) / _3864), _3775, _3864, ((_3775 * fast::min(b.w, 3.0)) * 0.5) / _3864);\n    fa_vsm_fresh = float(_3757 >> 18);\n    return (_3757 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _3094)\n{\n    float _3397 = fast::max(_3094.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3402 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3408 = sqrt(1.0 - (_3402 * _3402));\n    float _3416 = fast::min(_3408 / fast::max(_3402, 0.20000000298023223876953125), 4.0);\n    float _3421;\n    if (_3094.fa_shadow_bias.y > 0.0)\n    {\n        _3421 = _3094.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3421 = 1.5 * _3094.fa_shadow_info[ci].x;\n    }\n    float4 _3446 = _3094.fa_shadow_mat[ci] * float4(world + (n * (_3421 * _3408)), 1.0);\n    rect = _3094.fa_shadow_rect[ci];\n    uv = _3446.xy;\n    z = float4(0.0);\n    float _3454 = _3446.x;\n    bool _3457 = _3454 < rect.x;\n    bool _3466;\n    if (!_3457)\n    {\n        _3466 = _3454 > rect.z;\n    }\n    else\n    {\n        _3466 = _3457;\n    }\n    bool _3475;\n    if (!_3466)\n    {\n        _3475 = _3446.y < rect.y;\n    }\n    else\n    {\n        _3475 = _3466;\n    }\n    bool _3484;\n    if (!_3475)\n    {\n        _3484 = _3446.y > rect.w;\n    }\n    else\n    {\n        _3484 = _3475;\n    }\n    bool _3491;\n    if (!_3484)\n    {\n        _3491 = _3446.z > 1.0;\n    }\n    else\n    {\n        _3491 = _3484;\n    }\n    if (_3491)\n    {\n        return false;\n    }\n    float _3500;\n    if (_3094.fa_shadow_bias.x > 0.0)\n    {\n        _3500 = _3094.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3500 = 1.5 * _3094.fa_shadow_info[ci].x;\n    }\n    z = float4(_3446.z - ((_3500 * (1.0 + (0.5 * _3416))) / _3397), _3094.fa_shadow_info[ci].x, _3397, ((_3094.fa_shadow_info[ci].x * fast::min(_3416, 3.0)) * 0.5) / _3397);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3141 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _3145;\n    if (conv.x < 0.5)\n    {\n        _3145 = _3141;\n    }\n    else\n    {\n        _3145 = (conv.y * conv.z) / (conv.z - (_3141 * (conv.z - conv.y)));\n    }\n    return _3145;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1283, thread float4& gl_FragCoord)\n{\n    float _3043;\n    if (gl_FragCoord.x >= _1283.fa_stereo_px.x)\n    {\n        _3043 = _1283.fa_stereo_px.x;\n    }\n    else\n    {\n        _3043 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_3043, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, thread float4& gl_FragCoord, constant fa_shadows& _3094, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _3191 = fa_shadow_noise(_1283, gl_FragCoord) * 6.283185482025146484375;\n    float2 _3197 = float2(cos(_3191), sin(_3191));\n    float2 dir = _3197;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3206;\n        if (k < 0.0)\n        {\n            _3206 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3206 = k;\n        }\n        float _3228 = fast::clamp((_3206 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3246 = sqrt((float(i) + 0.5) * 0.0625) * _3228;\n            float2 param_3 = uv + (dir * (_3094.fa_shadow_bias.zw * _3246));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3260 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3260 < (zr - (_3246 * plane)))\n            {\n                sum += _3260;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3288 = sum / cnt;\n        float _3298;\n        if (k < 0.0)\n        {\n            _3298 = (-k) / fast::max(_3288, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3298 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3288, 0.0) * unit) * _3298) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3197;\n    }\n    float lit = 0.0;\n    int _3332 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3332; i_1++)\n    {\n        float _3351 = sqrt((float(i_1) + 0.5) / float(_3332)) * radius;\n        float2 param_7 = uv + (dir * (_3094.fa_shadow_bias.zw * _3351));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3351 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3332);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3094, texture2d<float> fa_shadow_tex)\n{\n    if (_1283.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4852 = int(_3094.fa_shadow_cfg.x + 0.5);\n    if (_4852 < 1)\n    {\n        return 1.0;\n    }\n    bool _4861 = _3094.fa_shadow_lcfg.y > 0.5;\n    float _4871 = dot(world - _3094.fa_shadow_eye.xyz, _3094.fa_shadow_fwd.xyz);\n    float _4874;\n    if (_4861)\n    {\n        _4874 = _3094.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4852 - 1;\n        _4874 = fa_shadow_split_at(param, _3094);\n    }\n    if (_4871 > _4874)\n    {\n        return 1.0;\n    }\n    int _4896 = int(_3094.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4861)\n    {\n        int _4913 = int(_3094.fa_vsm_sel.w + 0.5);\n        float _4928 = log2(fast::max(((_3094.fa_vsm_sel.x * _4871) + _3094.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3094.fa_vsm_sel.z;\n        int _4933 = clamp(int(floor(_4928)), 0, _4913);\n        own = _4933;\n        if (((_3094.fa_shadow_cfg.y > 0.0) && (_4928 > 0.0)) && (_4933 < _4913))\n        {\n            t = fast::clamp((fract(_4928) - (1.0 - _3094.fa_shadow_cfg.y)) / _3094.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4958 = (_4896 == 2) && (own < _4913);\n        wide = _4958;\n        int _4960;\n        if (_4958)\n        {\n            _4960 = min((own + 2), _4913);\n        }\n        else\n        {\n            _4960 = own;\n        }\n        m = _4960;\n        end = _4913 + 1;\n        tries = _4913 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4976 = _4852 > 1;\n        bool _4983;\n        if (_4976)\n        {\n            _4983 = _4871 > _3094.fa_shadow_split.x;\n        }\n        else\n        {\n            _4983 = _4976;\n        }\n        if (_4983)\n        {\n            m = 1;\n        }\n        bool _4987 = _4852 > 2;\n        bool _4994;\n        if (_4987)\n        {\n            _4994 = _4871 > _3094.fa_shadow_split.y;\n        }\n        else\n        {\n            _4994 = _4987;\n        }\n        if (_4994)\n        {\n            m = 2;\n        }\n        bool _4998 = _4852 > 3;\n        bool _5005;\n        if (_4998)\n        {\n            _5005 = _4871 > _3094.fa_shadow_split.z;\n        }\n        else\n        {\n            _5005 = _4998;\n        }\n        if (_5005)\n        {\n            m = 3;\n        }\n        int _5009 = min(_4852, 4);\n        end = _5009;\n        tries = _5009;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4861)\n    {\n        pa = float4(dot(world, _3094.fa_vsm_ax.xyz), dot(world, _3094.fa_vsm_ay.xyz), dot(n, _3094.fa_vsm_ax.xyz), dot(n, _3094.fa_vsm_ay.xyz));\n        float _5045 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _5051 = sqrt(1.0 - (_5045 * _5045));\n        pb = float4(dot(world, _3094.fa_vsm_az.xyz), dot(n, _3094.fa_vsm_az.xyz), _5051, fast::min(_5051 / fast::max(_5045, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5144;\n    int _5215;\n    float _5243;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4861)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5098 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _3094);\n            float _5100 = _5098.w;\n            bool _5101 = _5100 >= 0.0;\n            has = _5101;\n            none = (_5100 > (-1.5)) && (!_5101);\n            if (_5101)\n            {\n                float4 param_3 = _5098;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5121 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _3094);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5121;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5137 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _3094);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5137;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5144 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5144 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4896;\n            float param_25 = _3094.fa_shadow_cfg.w;\n            float param_26 = _5144;\n            float _5186 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1283, gl_FragCoord, _3094, fa_shadow_tex);\n            v = _5186;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5215 = end;\n            }\n            else\n            {\n                _5215 = m + 1;\n            }\n            m = _5215;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4861)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_3094.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5243 = fa_shadow_split_at(param_27, _3094);\n                }\n                else\n                {\n                    _5243 = _3094.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5262 = _3094.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _3094) - _5243, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4871 - (fa_shadow_split_at(param_29, _3094) - _5262)) / _5262, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4861)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4861)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5311 = fast::max(_3094.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _3094.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4871 - (_3094.fa_shadow_split.x - _5311)) / _5311, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5332;\n        if ((found + 1) < _4852)\n        {\n            _5332 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5332 = 1.0;\n        }\n        s = mix(s, _5332, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3094, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5522 = _1283.fa_ct_b.y > 0.5;\n    bool _5528;\n    if (_5522)\n    {\n        _5528 = _1283.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5528 = _5522;\n    }\n    if (_5528)\n    {\n        float _5542 = dot(_1283.fa_ct_fwd.xyz, fa_world_pos) + _1283.fa_ct_fwd.w;\n        float4 _5550 = float4(fa_world_pos, 1.0);\n        float _5556 = dot(_1283.fa_ct_vpw, _5550);\n        if (_5556 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5575 = float2(dot(_1283.fa_ct_vpx, _5550), dot(_1283.fa_ct_vpy, _5550)) / float2(_5556);\n            float _5580 = (_5575.x * 0.5) + 0.5;\n            float _5584;\n            if (_1283.fa_ct_a.y > 0.5)\n            {\n                _5584 = (_5575.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5584 = 0.5 - (_5575.y * 0.5);\n            }\n            bool _5600 = _5580 >= 0.0;\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5580 < 1.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5584 >= 0.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            bool _5618;\n            if (_5612)\n            {\n                _5618 = _5584 < 1.0;\n            }\n            else\n            {\n                _5618 = _5612;\n            }\n            if (_5618)\n            {\n                int2 _5634 = clamp(int2(float2(_5580, _5584) * _1283.fa_ct_a.zw), int2(0), int2(_1283.fa_ct_a.zw) - int2(1));\n                float4 _5641 = fa_screen_tex.read(uint2(_5634), 0);\n                bool _5644 = _5641.w > 0.5;\n                bool _5660;\n                if (_5644)\n                {\n                    _5660 = abs(_5542 - _5641.x) <= (((0.00200000009499490261077880859375 * _5542) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5660 = _5644;\n                }\n                if (_5660)\n                {\n                    rt_hit = true;\n                    rt_vis = _5641.y;\n                    if (_1283.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5680 = fa_screen_tex.read(uint2((_5634 + int2(int(_1283.fa_ct_a.z), 0))), 0);\n                        float _5681 = _5680.x;\n                        if (_5681 < 16777214.0)\n                        {\n                            float param = _5681;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5694 = _1283.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5694)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5707 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1283, fa_light_tex, gl_FragCoord, _3094, fa_shadow_tex);\n        sun = _5707;\n    }\n    if (rt_hit)\n    {\n        float _5712;\n        if (_5694)\n        {\n            _5712 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5712 = rt_vis;\n        }\n        return _5712;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5730 = clamp(p, int2(0), size - int2(1));\n    float4 _5737 = fa_screen_tex.read(uint2(_5730), 0);\n    bool _5740 = _5737.w > 0.5;\n    bool _5750;\n    if (_5740)\n    {\n        _5750 = abs(d - _5737.x) <= tol;\n    }\n    else\n    {\n        _5750 = _5740;\n    }\n    if (_5750)\n    {\n        best = fast::min(best, mod(floor(_5737.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5730;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3094)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3927 = int(face.y + 0.5);\n    int _3938 = 32 >> _3927;\n    int _3941 = 32 >> ((want < _3927) ? _3927 : want);\n    int n = _3941;\n    float2 _3953 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3965 = int2(fast::clamp(floor(_3953 * float(_3941)), float2(0.0), float2(float(_3941 - 1))));\n    int2 page = _3965;\n    int _3983 = (((((_3938 * _3938) - (_3941 * _3941)) * 4) / 3) + (_3965.y * _3941)) + _3965.x;\n    int param = int(face.x + 0.5) + (_3983 >> 2);\n    float4 _3993 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3996 = _3983 & 3;\n    float _4000;\n    if (_3996 == 0)\n    {\n        _4000 = _3993.x;\n    }\n    else\n    {\n        float _4008;\n        if (_3996 == 1)\n        {\n            _4008 = _3993.y;\n        }\n        else\n        {\n            float _4016;\n            if (_3996 == 2)\n            {\n                _4016 = _3993.z;\n            }\n            else\n            {\n                _4016 = _3993.w;\n            }\n            _4008 = _4016;\n        }\n        _4000 = _4008;\n    }\n    if (_4000 < 0.5)\n    {\n        return -1;\n    }\n    int _4035 = int(_4000 + 0.5);\n    int _4039 = (_4035 >> 14) & 15;\n    int _4041 = 32 >> _4039;\n    n = _4041;\n    float _4044 = float(_4041);\n    page = int2(fast::clamp(floor(_3953 * _4044), float2(0.0), float2(float(_4041 - 1))));\n    int _4056 = (_4035 & 16383) - 1;\n    int _4061 = int(_3094.fa_vsm_az.w + 0.5);\n    float _4072 = ((2.0 * face.z) * q.z) / (_4044 * 128.0);\n    float _4077;\n    if (biases.y > 0.0)\n    {\n        _4077 = biases.y;\n    }\n    else\n    {\n        _4077 = 1.5 * _4072;\n    }\n    float3 _4091 = q + (dq * _4077);\n    float _4099 = _4091.z;\n    int _4119 = _4056 / _4061;\n    float2 _4129 = float2(float(_4056 - (_4119 * _4061)), float(_4119)) * 136.0;\n    uv = ((_4129 + float2(4.0)) + fast::clamp(((((_4091.xy / float2((2.0 * face.z) * fast::max(_4099, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _3094.fa_vsm_atlas.xy;\n    rect = float4((_4129 + float2(0.5)) / _3094.fa_vsm_atlas.xy, (_4129 + float2(135.5)) / _3094.fa_vsm_atlas.xy);\n    float _4159;\n    if (biases.x > 0.0)\n    {\n        _4159 = biases.x;\n    }\n    else\n    {\n        _4159 = 1.5 * _4072;\n    }\n    z = float4(_4099 - (_4159 * (1.0 + (0.5 * biases.z))), _4072, (_4072 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4035 >> 18);\n    return _4039;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3094, texture2d<float> fa_shadow_tex)\n{\n    bool _4193 = _1283.fa_pbr.z < 0.5;\n    bool _4200;\n    if (!_4193)\n    {\n        _4200 = _3094.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4200 = _4193;\n    }\n    if (_4200)\n    {\n        return 1.0;\n    }\n    int param = (int(_3094.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4213 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4214 = _4213.x;\n    if (_4214 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4223 = int(_4214 + 0.5);\n    int param_1 = _4223;\n    float4 _4227 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4223 + 1;\n    float4 _4232 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4235 = _4227.y;\n    if (_4235 > 0.0)\n    {\n        float _4252 = 1.0 - smoothstep(0.75 * _4235, _4235, length(world - _3094.fa_shadow_eye.xyz));\n        fade = _4252;\n        if (_4252 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4260 = _4227.x;\n    bool _4261 = _4260 > 2.5;\n    int face = 0;\n    bool _4265 = _4260 > 3.5;\n    bool _4277;\n    if (!_4265)\n    {\n        bool _4270 = !_4261;\n        bool _4276;\n        if (_4270)\n        {\n            _4276 = _4260 > 1.5;\n        }\n        else\n        {\n            _4276 = _4270;\n        }\n        _4277 = _4276;\n    }\n    else\n    {\n        _4277 = _4265;\n    }\n    if (_4277)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4291 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4297 = sqrt(1.0 - (_4291 * _4291));\n    int _4302 = int(_4227.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4261)\n    {\n        int param_4 = _4223 + 2;\n        float4 _4321 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4223 + 3) + face;\n        float4 _4328 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4328.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4339 = world - lpos;\n        float3 axis;\n        if (_4265)\n        {\n            int param_6 = face;\n            float3 param_7 = _4339;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4297;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4223 + 4;\n            float3 _4369 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4223 + 5;\n            float3 _4375 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4223 + 6;\n            float3 _4381 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4339, _4369), dot(_4339, _4375), dot(_4339, _4381));\n            float3 _4401 = float3(dot(n, _4369), dot(n, _4375), dot(n, _4381));\n            axis = _4401;\n            dq = _4401 * _4297;\n        }\n        planes = _4321.xy;\n        bool _4411 = q.z < _4321.x;\n        bool _4420;\n        if (!_4411)\n        {\n            _4420 = q.z > planes.y;\n        }\n        else\n        {\n            _4420 = _4411;\n        }\n        bool _4433;\n        if (!_4420)\n        {\n            _4433 = abs(q.x) > (_4321.w * q.z);\n        }\n        else\n        {\n            _4433 = _4420;\n        }\n        bool _4446;\n        if (!_4433)\n        {\n            _4446 = abs(q.y) > (_4321.w * q.z);\n        }\n        else\n        {\n            _4446 = _4433;\n        }\n        if (_4446)\n        {\n            return 1.0;\n        }\n        float _4453 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4232.xy, fast::min(sqrt(1.0 - (_4453 * _4453)) / fast::max(abs(dot(n, _4339)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4328.xy, _4321.w, 0.0);\n        int _4526 = clamp(int(floor(log2(fast::max(fast::max((_3094.fa_vsm_sel.x * dot(world - _3094.fa_shadow_eye.xyz, _3094.fa_shadow_fwd.xyz)) + _3094.fa_vsm_sel.y, 0.0) / fast::max(_4321.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4232.z)), int(_4328.z + 0.5), 5);\n        own = _4526;\n        bool _4531 = (_4302 == 2) && (_4526 < 5);\n        wide = _4531;\n        tries = _4531 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4540 = (_4223 + 2) + (face * 6);\n        int param_15 = _4540;\n        int param_16 = _4540 + 1;\n        int param_17 = _4540 + 3;\n        float4 _4554 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4540 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4540 + 5;\n        float4 _4563 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4575 = _4563.x * fast::max(dot(_4554, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4592 = fast::clamp(dot(n, _4554.xyz), -1.0, 1.0);\n        float _4611 = fast::min(sqrt(1.0 - (_4592 * _4592)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4554, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4614 = _4232.y;\n        float _4616;\n        if (_4614 > 0.0)\n        {\n            _4616 = _4614;\n        }\n        else\n        {\n            _4616 = 1.5 * _4575;\n        }\n        float4 _4636 = float4(world + (n * (_4616 * _4297)), 1.0);\n        float _4640 = dot(_4554, _4636);\n        if (_4640 < _4563.y)\n        {\n            return 1.0;\n        }\n        float2 _4657 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4636), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4636)) / float2(_4640);\n        uv = _4657;\n        bool _4662 = _4657.x < rect.x;\n        bool _4671;\n        if (!_4662)\n        {\n            _4671 = uv.x > rect.z;\n        }\n        else\n        {\n            _4671 = _4662;\n        }\n        bool _4680;\n        if (!_4671)\n        {\n            _4680 = uv.y < rect.y;\n        }\n        else\n        {\n            _4680 = _4671;\n        }\n        bool _4689;\n        if (!_4680)\n        {\n            _4689 = uv.y > rect.w;\n        }\n        else\n        {\n            _4689 = _4680;\n        }\n        if (_4689)\n        {\n            return 1.0;\n        }\n        float _4695 = _4232.x;\n        float _4697;\n        if (_4695 > 0.0)\n        {\n            _4697 = _4695;\n        }\n        else\n        {\n            _4697 = 1.5 * _4575;\n        }\n        z = float4(_4640 - (_4697 * (1.0 + (0.5 * _4611))), _4575, (_4575 * fast::min(_4611, 3.0)) * 0.5, 0.0);\n        planes = _4563.yz;\n    }\n    float s = -1.0;\n    int _4737;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4769;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4261)\n        {\n            if (wide)\n            {\n                _4737 = min((own + 2), 5);\n            }\n            else\n            {\n                _4737 = own;\n            }\n            int param_20 = _4737;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4758 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _3094);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4758;\n            if (_4758 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4769 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4769 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4302;\n        float param_37 = _4227.w;\n        float param_38 = _4769;\n        float _4812 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1283, gl_FragCoord, _3094, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4812 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4812;\n        if (_4261)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4832;\n    if (s < 0.0)\n    {\n        _4832 = 1.0;\n    }\n    else\n    {\n        _4832 = mix(1.0, s, fade);\n    }\n    return _4832;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3094, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _6113 = _1283.fa_ct_b.w > 0.5;\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _1283.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    bool _6125;\n    if (_6119)\n    {\n        _6125 = _3094.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _6125 = _6119;\n    }\n    if (_6125)\n    {\n        int param = (int(_3094.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _6137 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _6138 = _6137.z;\n        if (_6138 > 0.5)\n        {\n            traced = true;\n            float _6151 = dot(_1283.fa_ct_fwd.xyz, world) + _1283.fa_ct_fwd.w;\n            float _6157 = ((0.00200000009499490261077880859375 * _6151) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _6163 = float4(world, 1.0);\n            float _6168 = dot(_1283.fa_ct_vpw, _6163);\n            if (_6168 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _6185 = float2(dot(_1283.fa_ct_vpx, _6163), dot(_1283.fa_ct_vpy, _6163)) / float2(_6168);\n                float _6190 = (_6185.x * 0.5) + 0.5;\n                float _6194;\n                if (_1283.fa_ct_a.y > 0.5)\n                {\n                    _6194 = (_6185.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6194 = 0.5 - (_6185.y * 0.5);\n                }\n                bool _6210 = _6190 >= 0.0;\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6190 < 1.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6194 >= 0.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                bool _6228;\n                if (_6222)\n                {\n                    _6228 = _6194 < 1.0;\n                }\n                else\n                {\n                    _6228 = _6222;\n                }\n                if (_6228)\n                {\n                    int2 _6235 = int2(_1283.fa_ct_a.zw);\n                    int2 _6246 = clamp(int2(float2(_6190, _6194) * _1283.fa_ct_a.zw), int2(0), _6235 - int2(1));\n                    bool _6249 = _6138 < 1.5;\n                    float _6250;\n                    if (_6249)\n                    {\n                        _6250 = 1.0;\n                    }\n                    else\n                    {\n                        _6250 = (_6138 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _6264 = fa_screen_tex.read(uint2(_6246), 0);\n                    bool _6267 = _6264.w > 0.5;\n                    bool _6277;\n                    if (_6267)\n                    {\n                        _6277 = abs(_6151 - _6264.x) <= _6157;\n                    }\n                    else\n                    {\n                        _6277 = _6267;\n                    }\n                    if (_6277)\n                    {\n                        best = mod(floor(_6264.z / _6250), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6246;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6246 + int2(-1);\n                        int2 param_2 = _6235;\n                        float param_3 = _6151;\n                        float param_4 = _6157;\n                        float param_5 = _6250;\n                        float param_6 = best;\n                        float _6302 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6302;\n                        int2 param_7 = _6246 + int2(0, -1);\n                        int2 param_8 = _6235;\n                        float param_9 = _6151;\n                        float param_10 = _6157;\n                        float param_11 = _6250;\n                        float param_12 = _6302;\n                        float _6316 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6316;\n                        int2 param_13 = _6246 + int2(1, -1);\n                        int2 param_14 = _6235;\n                        float param_15 = _6151;\n                        float param_16 = _6157;\n                        float param_17 = _6250;\n                        float param_18 = _6316;\n                        float _6330 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6330;\n                        int2 param_19 = _6246 + int2(-1, 0);\n                        int2 param_20 = _6235;\n                        float param_21 = _6151;\n                        float param_22 = _6157;\n                        float param_23 = _6250;\n                        float param_24 = _6330;\n                        float _6344 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6344;\n                        int2 param_25 = _6246 + int2(1, 0);\n                        int2 param_26 = _6235;\n                        float param_27 = _6151;\n                        float param_28 = _6157;\n                        float param_29 = _6250;\n                        float param_30 = _6344;\n                        float _6358 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6358;\n                        int2 param_31 = _6246 + int2(-1, 1);\n                        int2 param_32 = _6235;\n                        float param_33 = _6151;\n                        float param_34 = _6157;\n                        float param_35 = _6250;\n                        float param_36 = _6358;\n                        float _6372 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6372;\n                        int2 param_37 = _6246 + int2(0, 1);\n                        int2 param_38 = _6235;\n                        float param_39 = _6151;\n                        float param_40 = _6157;\n                        float param_41 = _6250;\n                        float param_42 = _6372;\n                        float _6386 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6386;\n                        int2 param_43 = _6246 + int2(1);\n                        int2 param_44 = _6235;\n                        float param_45 = _6151;\n                        float param_46 = _6157;\n                        float param_47 = _6250;\n                        float param_48 = _6386;\n                        float _6400 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6400;\n                    }\n                    if ((_1283.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _6419 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_6235.x, 0))), 0);\n                        float _6423;\n                        if (_6249)\n                        {\n                            _6423 = _6419.y;\n                        }\n                        else\n                        {\n                            float _6431;\n                            if (_6138 < 2.5)\n                            {\n                                _6431 = _6419.z;\n                            }\n                            else\n                            {\n                                _6431 = _6419.w;\n                            }\n                            _6423 = _6431;\n                        }\n                        if (_6423 < 16777214.0)\n                        {\n                            float param_49 = _6423;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6450 = !traced;\n    bool _6457;\n    if (!_6450)\n    {\n        _6457 = _1283.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6457 = _6450;\n    }\n    if (_6457)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6470 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1283, fa_light_tex, gl_FragCoord, _3094, fa_shadow_tex);\n        m = _6470;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3094)\n{\n    bool _8601 = _1283.fa_ct_a.x < 0.5;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = _3094.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    if (_8608)\n    {\n        return 1.0;\n    }\n    int param = (int(_3094.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8621 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _8622 = _8621.y;\n    float len = _8622;\n    if (_8622 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8632 = _1283.fa_stereo_px.x > 0.0;\n    bool _8640;\n    if (_8632)\n    {\n        _8640 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n    }\n    else\n    {\n        _8640 = _8632;\n    }\n    float4 _8641;\n    if (_8640)\n    {\n        _8641 = _1283.fa_camera_pos_r;\n    }\n    else\n    {\n        _8641 = _1283.fa_camera_pos;\n    }\n    float _8652 = length(world - _8641.xyz);\n    float _8661 = 1.0 - smoothstep(0.5 * _1283.fa_ct_b.x, _1283.fa_ct_b.x, _8652);\n    if (_8661 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8667 = len;\n    float _8670 = fast::min(_8667, 0.89999997615814208984375 * dist);\n    len = _8670;\n    float _8675 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8652);\n    float _8680 = _8675 + (0.5 * _8670);\n    float3 _8686 = world + (gn * _8675);\n    float _8688 = fa_shadow_noise(_1283, gl_FragCoord);\n    float occ = 0.0;\n    float _8749;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8703 = (float(k) + _8688) * 0.083333335816860198974609375;\n        float3 _8711 = _8686 + (l * (_8703 * len));\n        float4 _8717 = float4(_8711, 1.0);\n        float _8722 = dot(_1283.fa_ct_vpw, _8717);\n        if (_8722 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8740 = float2(dot(_1283.fa_ct_vpx, _8717), dot(_1283.fa_ct_vpy, _8717)) / float2(_8722);\n        float _8744 = _8740.x * 0.5;\n        float _8745 = _8744 + 0.5;\n        if (_1283.fa_ct_a.y > 0.5)\n        {\n            _8749 = (_8740.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8749 = 0.5 - (_8740.y * 0.5);\n        }\n        bool _8765 = _8745 < 0.0;\n        bool _8772;\n        if (!_8765)\n        {\n            _8772 = _8745 >= 1.0;\n        }\n        else\n        {\n            _8772 = _8765;\n        }\n        bool _8779;\n        if (!_8772)\n        {\n            _8779 = _8749 < 0.0;\n        }\n        else\n        {\n            _8779 = _8772;\n        }\n        bool _8786;\n        if (!_8779)\n        {\n            _8786 = _8749 >= 1.0;\n        }\n        else\n        {\n            _8786 = _8779;\n        }\n        if (_8786)\n        {\n            break;\n        }\n        float4 _8810 = fa_screen_tex.read(uint2(clamp(int2(float2(_8745, _8749) * _1283.fa_ct_a.zw), int2(0), int2(_1283.fa_ct_a.zw) - int2(1))), 0);\n        if (_8810.w < 0.5)\n        {\n            continue;\n        }\n        float _8828 = (dot(_1283.fa_ct_fwd.xyz, _8711) + _1283.fa_ct_fwd.w) - _8810.x;\n        if ((_8828 > _8675) && (_8828 < _8680))\n        {\n            occ = fast::max(occ, (1.0 - (_8703 * _8703)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8745, 0.5 - _8744), fast::min(_8749, 1.0 - _8749))));\n        }\n    }\n    return 1.0 - (occ * _8661);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _3094, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _9526 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1283, fa_light_tex, fa_lm);\n    if (_9526 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1283, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9552 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1283, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _17138 = _9552.color;\n    float _17139 = _9552.attenuation;\n    float _17140 = _9552.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9556 = shadow_always || fa_light_is_area;\n    bool _9563;\n    if (!_9556)\n    {\n        _9563 = _3094.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9563 = _9556;\n    }\n    bool _9572;\n    if (!_9563)\n    {\n        _9572 = dot(seen, _9552.direction) > 0.0;\n    }\n    else\n    {\n        _9572 = _9563;\n    }\n    bool _9581;\n    if (!_9572)\n    {\n        _9581 = dot(coat, _9552.direction) > 0.0;\n    }\n    else\n    {\n        _9581 = _9572;\n    }\n    bool _9588;\n    if (_9581)\n    {\n        _9588 = _9552.type == 0;\n    }\n    else\n    {\n        _9588 = _9581;\n    }\n    if (_9588 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9552.direction;\n        float _9599 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1283, fa_light_tex, gl_FragCoord, _3094, fa_shadow_tex, fa_world_pos);\n        _17140 = _9599;\n        _17138 = (_17138 * _9599) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9616;\n        if (_9581)\n        {\n            _9616 = _9552.type != 0;\n        }\n        else\n        {\n            _9616 = _9581;\n        }\n        bool _9622;\n        if (_9616)\n        {\n            _9622 = _17139 > 0.0;\n        }\n        else\n        {\n            _9622 = _9616;\n        }\n        if (_9622)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1283);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9552.direction;\n            float _9641 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1283, fa_light_tex, gl_FragCoord, _3094, fa_shadow_tex);\n            _17140 = _9641;\n            _17138 = (_17138 * _9641) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9660;\n    if (_9581)\n    {\n        _9660 = _1283.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9660 = _9581;\n    }\n    bool _9666;\n    if (_9660)\n    {\n        _9666 = _17139 > 0.0;\n    }\n    else\n    {\n        _9666 = _9660;\n    }\n    if (_9666)\n    {\n        float _9673;\n        if (_9552.type == 0)\n        {\n            _9673 = 1000000000.0;\n        }\n        else\n        {\n            _9673 = _9552._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9552.direction;\n        float param_18 = _9673;\n        float _9691 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1283, fa_light_tex, gl_FragCoord, _3094);\n        _17140 *= _9691;\n        _17138 *= _9691;\n    }\n    float _9704 = _17139;\n    float _9705 = _9704 * _9526;\n    _17139 = _9705;\n    float3 _9709 = _17138;\n    float3 _9710 = _9709 * _9526;\n    _17138 = _9710;\n    return LightSample{ _9552.direction, _9710, _9705, _17140, _9552._distance, _9552.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9781 = v - (n * dot(v, n));\n    float3 t = _9781;\n    float _9785 = dot(_9781, _9781);\n    float l2 = _9785;\n    if (_9785 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9795;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9795 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9795 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9795;\n        l2 = dot(_9795, _9795);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _10182;\n    if ((j == 0) || (j == 7))\n    {\n        _10182 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10192;\n        if ((j == 3) || (j == 4))\n        {\n            _10192 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10192 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10182 = _10192;\n    }\n    float _10213;\n    if ((j == 1) || (j == 2))\n    {\n        _10213 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10222;\n        if ((j == 5) || (j == 6))\n        {\n            _10222 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10222 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10213 = _10222;\n    }\n    return (pc + (ex * _10182)) + (ey * _10213);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9830 = dot(a, a);\n    float _9834 = dot(b, b);\n    if ((_9830 < 1.0000000195414813782625560981111e-24) || (_9834 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9848 = a * rsqrt(_9830);\n    float3 _9853 = b * rsqrt(_9834);\n    float _9857 = dot(_9848, _9853);\n    float _9860 = abs(_9857);\n    float g = (((((((((((0.0416471660137176513671875 * _9860) - 0.1924748718738555908203125) * _9860) + 0.4179156124591827392578125) * _9860) - 0.616057217121124267578125) * _9860) + 0.777722418308258056640625) * _9860) - 0.999542415142059326171875) * _9860) + 1.570791721343994140625;\n    if (_9857 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9857 * _9857), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9848, _9853) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9917 = a.z > 0.0;\n    bool _9921 = b.z > 0.0;\n    if (_9917 && _9921)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9917 != _9921)\n        {\n            float3 _9956 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9956.z = 0.0;\n            if (_9917)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9956;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9956;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9956;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9956;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _10005 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10031 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10057 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10083 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _10005;\n    float3 param_1 = _10031;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10031;\n    float3 param_7 = _10057;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10057;\n    float3 param_13 = _10083;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10083;\n    float3 param_19 = _10005;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _10251 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _10269;\n    for (int k = 0; k < (2 * _10251); k++)\n    {\n        bool _10266 = k >= _10251;\n        if (_10266)\n        {\n            _10269 = k - _10251;\n        }\n        else\n        {\n            _10269 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10251 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10315 = 2 * _10269;\n            int param_4 = _10315 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10315 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10315 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_10266));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10363 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10266)\n        {\n            float2 _17493 = sum;\n            _17493.y = _17493.y + _10363;\n            sum = _17493;\n        }\n        else\n        {\n            float2 _17496 = sum;\n            _17496.x = _17496.x + _10363;\n            sum = _17496;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _10387 = fa_light_base(param, _1283);\n    int param_1 = _10387;\n    int param_2 = _10387 + 1;\n    int param_3 = _10387 + 2;\n    int param_4 = _10387 + 4;\n    float4 _10409 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10387 + 5;\n    float4 _10414 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    int param_6 = _10387 + 6;\n    float4 _10419 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n    float _10420 = _10419.w;\n    float3 _10425 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz - world_pos;\n    bool _10427 = _10420 < 1.5;\n    bool _10434;\n    if (_10427)\n    {\n        _10434 = dot(fast::normalize(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex).xyz), _10425) >= 0.0;\n    }\n    else\n    {\n        _10434 = _10427;\n    }\n    if (_10434)\n    {\n        return float3(0.0);\n    }\n    bool _10443 = (_10420 > 0.5) && _10427;\n    float _10447 = _10443 ? 1.0539000034332275390625 : 1.0;\n    float3 _10450 = _10409.xyz;\n    float _10452 = _10409.w;\n    float3 _10458 = _10414.xyz;\n    float _10460 = _10414.w;\n    float3 up = _10458 * (_10460 * _10447);\n    float _10466;\n    if (_10443)\n    {\n        _10466 = (3.1415927410125732421875 * _10452) * _10452;\n    }\n    else\n    {\n        _10466 = (4.0 * _10452) * _10460;\n    }\n    if (_10420 > 1.5)\n    {\n        float3 _10492 = cross(_10450, -_10425);\n        float3 perp = _10492;\n        float _10496 = dot(_10492, _10492);\n        float3 _10499;\n        if (_10496 > 1.0000000133514319600180897396058e-10)\n        {\n            _10499 = perp * rsqrt(_10496);\n        }\n        else\n        {\n            _10499 = _10458;\n        }\n        perp = _10499;\n        up = _10499 * _10460;\n    }\n    float _10520 = fast::max(_10466, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10530 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10530;\n    float3 param_10 = n;\n    float3 param_11 = _10425;\n    float3 param_12 = _10530;\n    float3 param_13 = n;\n    float3 param_14 = _10450 * (_10452 * _10447);\n    float3 param_15 = _10530;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10561 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10561;\n    float2 param_21 = _10561 + float2(64.0, 0.0);\n    float4 _10571 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10420;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10583 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10583.x) + (((f0 * _10571.x) + ((float3(f90) - f0) * _10571.y)) * _10583.y)) * fa_light_texel(param_2, fa_shadow_smp, fa_light_tex).xyz) * ((((3.1415927410125732421875 * dot(_10425, _10425)) + _10520) / _10520) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1283) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _8212 = 1.0 / alpha;\n    return ((2.0 + _8212) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8212)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _8247 = fast::max(dot(L.nc, l), 0.0);\n    float _8253 = fast::max(dot(L.nc, h), 0.0);\n    float _8262 = ((_8253 * _8253) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8262) * _8262)) * (0.5 / fast::max(mix((2.0 * _8247) * L.coat_ndv, _8247 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8247)) * _8247;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, texture2d<float> fa_light_tex)\n{\n    float _10620;\n    if (bool(L.sheen_on))\n    {\n        _10620 = L.sheen_scale;\n    }\n    else\n    {\n        _10620 = 1.0;\n    }\n    float3 result = base * (L.keep * _10620);\n    float3 _10633 = fast::normalize(l + v);\n    int param = li;\n    float3 _10644 = fa_light_rgb(param, fa_shadow_smp, _1283, fa_light_tex) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10653 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10633), 0.0);\n        float param_3 = _10653;\n        float param_4 = ndv;\n        result += ((L.sheen * _10644) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10653)) * _10653) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10633;\n        float param_8 = fast::max(dot(v, _10633), 0.0);\n        result += (_10644 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _8115 = tdh / at;\n    float _8119 = bdh / ab;\n    float _8131 = ((_8115 * _8115) + (_8119 * _8119)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8131) * _8131);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _8315 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8319 = fast::max(_8315 * 0.25, 1.0);\n    float _8341 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _8345 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8341) * powr(sqrt(fast::max(1.0 - (_8341 * _8341), 0.0)), _8315)) * (_8315 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8345) * powr(sqrt(fast::max(1.0 - (_8345 * _8345), 0.0)), _8319)) * (_8319 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _8392 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _8405 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8471 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8471) * _8471);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_8405 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8392);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8405;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8405 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8392, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8392));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5771 = clamp(p, int2(0), size - int2(1));\n    float4 _5778 = fa_screen_tex.read(uint2(_5771), 0);\n    float _5784 = abs(d - _5778.x);\n    if ((_5778.w > 0.5) && (_5784 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5784;\n        fa_rt_many_px = _5771;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283)\n{\n    float4 _5801 = float4(world, 1.0);\n    float2 _5820 = float2(dot(_1283.fa_ct_vpx, _5801), dot(_1283.fa_ct_vpy, _5801)) / float2(fast::max(dot(_1283.fa_ct_vpw, _5801), 9.9999997473787516355514526367188e-05));\n    float _5829;\n    if (_1283.fa_ct_a.y > 0.5)\n    {\n        _5829 = (_5820.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5829 = 0.5 - (_5820.y * 0.5);\n    }\n    int2 _5847 = int2(_1283.fa_ct_a.zw);\n    int2 _5858 = clamp(int2(float2((_5820.x * 0.5) + 0.5, _5829) * _1283.fa_ct_a.zw), int2(0), _5847 - int2(1));\n    float _5867 = dot(_1283.fa_ct_fwd.xyz, world) + _1283.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5858;\n    int2 param_1 = _5847;\n    float param_2 = _5867;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5867)))\n    {\n        int2 param_3 = _5858 + int2(-1, 0);\n        int2 param_4 = _5847;\n        float param_5 = _5867;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_6 = _5858 + int2(1, 0);\n        int2 param_7 = _5847;\n        float param_8 = _5867;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_9 = _5858 + int2(0, -1);\n        int2 param_10 = _5847;\n        float param_11 = _5867;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_12 = _5858 + int2(0, 1);\n        int2 param_13 = _5847;\n        float param_14 = _5867;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_15 = _5858 + int2(-1);\n        int2 param_16 = _5847;\n        float param_17 = _5867;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_18 = _5858 + int2(1, -1);\n        int2 param_19 = _5847;\n        float param_20 = _5867;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_21 = _5858 + int2(-1, 1);\n        int2 param_22 = _5847;\n        float param_23 = _5867;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_24 = _5858 + int2(1);\n        int2 param_25 = _5847;\n        float param_26 = _5867;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5858 + int2(-2, 0);\n        int2 param_28 = _5847;\n        float param_29 = _5867;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_30 = _5858 + int2(2, 0);\n        int2 param_31 = _5847;\n        float param_32 = _5867;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_33 = _5858 + int2(0, -2);\n        int2 param_34 = _5847;\n        float param_35 = _5867;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_36 = _5858 + int2(0, 2);\n        int2 param_37 = _5847;\n        float param_38 = _5867;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_39 = _5858 + int2(-2);\n        int2 param_40 = _5847;\n        float param_41 = _5867;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_42 = _5858 + int2(2, -2);\n        int2 param_43 = _5847;\n        float param_44 = _5867;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_45 = _5858 + int2(-2, 2);\n        int2 param_46 = _5847;\n        float param_47 = _5867;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_48 = _5858 + int2(2);\n        int2 param_49 = _5847;\n        float param_50 = _5867;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_51 = _5858 + int2(-3, 0);\n        int2 param_52 = _5847;\n        float param_53 = _5867;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_54 = _5858 + int2(3, 0);\n        int2 param_55 = _5847;\n        float param_56 = _5867;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_57 = _5858 + int2(0, -3);\n        int2 param_58 = _5847;\n        float param_59 = _5867;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_60 = _5858 + int2(0, 3);\n        int2 param_61 = _5847;\n        float param_62 = _5867;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _6081 = _5847.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _6081, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_6081, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _7380 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7383 = _7380.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_7383 * _7383, exp2((-9.27999973297119140625) * ndv)) * _7383) + _7380.y)) + _7380.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6815 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6822 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6829 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6835 = dot(bx.xyz, d);\n    float _6839 = dot(by.xyz, d);\n    float _6843 = dot(bz.xyz, d);\n    float _6849;\n    if (_6835 > 9.9999999747524270787835121154785e-07)\n    {\n        _6849 = (1.0 - _6815) / _6835;\n    }\n    else\n    {\n        float _6863;\n        if (_6835 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6863 = ((-1.0) - _6815) / _6835;\n        }\n        else\n        {\n            _6863 = 1000000015047466219876688855040.0;\n        }\n        _6849 = _6863;\n    }\n    float tx = _6849;\n    float _6880;\n    if (_6839 > 9.9999999747524270787835121154785e-07)\n    {\n        _6880 = (1.0 - _6822) / _6839;\n    }\n    else\n    {\n        float _6893;\n        if (_6839 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6893 = ((-1.0) - _6822) / _6839;\n        }\n        else\n        {\n            _6893 = 1000000015047466219876688855040.0;\n        }\n        _6880 = _6893;\n    }\n    float ty = _6880;\n    float _6909;\n    if (_6843 > 9.9999999747524270787835121154785e-07)\n    {\n        _6909 = (1.0 - _6829) / _6843;\n    }\n    else\n    {\n        float _6922;\n        if (_6843 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6922 = ((-1.0) - _6829) / _6843;\n        }\n        else\n        {\n            _6922 = 1000000015047466219876688855040.0;\n        }\n        _6909 = _6922;\n    }\n    float _6934 = tx;\n    float _6937 = (_6934 > 0.0) ? _6934 : 1000000015047466219876688855040.0;\n    tx = _6937;\n    float _6938 = ty;\n    float _6941 = (_6938 > 0.0) ? _6938 : 1000000015047466219876688855040.0;\n    ty = _6941;\n    float _6951 = fast::min(_6937, fast::min(_6941, (_6909 > 0.0) ? _6909 : 1000000015047466219876688855040.0));\n    if (_6951 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6967 = (fa_world_pos + (d * _6951)) - posw.xyz;\n    float3 _6972;\n    if (dot(_6967, _6967) > 1.0000000133514319600180897396058e-10)\n    {\n        _6972 = fast::normalize(_6967);\n    }\n    else\n    {\n        _6972 = d;\n    }\n    return _6972;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6648;\n    if (lv == 0)\n    {\n        _6648 = 0.0;\n    }\n    else\n    {\n        _6648 = res + 2.0;\n    }\n    float _6658;\n    if (lv == 0)\n    {\n        _6658 = 0.0;\n    }\n    else\n    {\n        _6658 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6648, _6658)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6704;\n    if (res > 64.5)\n    {\n        _6704 = 5.0;\n    }\n    else\n    {\n        _6704 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6719 = fast::clamp(rough, 0.0, 1.0) * (_6704 - 1.0);\n    int _6726 = int(fast::min(floor(_6719), _6704 - 2.0));\n    float _6731 = _6719 - float(_6726);\n    float3 param = d;\n    float2 _6735 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6726;\n    float2 param_4 = _6735;\n    float3 _6745 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6731 < 0.00200000009499490261077880859375)\n    {\n        return _6745;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6726 + 1;\n    float2 param_8 = _6735;\n    return mix(_6745, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6731));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1283, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6998 = (1.0 - _1283.fa_rpa_tile.w) - _1283.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _7002 = _6998 > 0.0005000000237487256526947021484375;\n    bool _7008;\n    if (_7002)\n    {\n        _7008 = _1283.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _7008 = _7002;\n    }\n    if (_7008)\n    {\n        float _7014 = rough * rough;\n        float _7043 = 0.60000002384185791015625 * _7014;\n        outc = mix(mix(_1283.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1283.fa_env_horizon.xyz, _1283.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _7014)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _7043, 0.0500000007450580596923828125 + _7043, d.y))), ((_1283.fa_env_sky.xyz + _1283.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_7014 * 0.60000002384185791015625)) * _6998;\n    }\n    float4 _7107;\n    float4 _7128;\n    float4 _7142;\n    float4 _7156;\n    float4 _7170;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1283.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6998;\n        bool _7097;\n        if (_7002)\n        {\n            _7097 = _1283.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _7097 = _7002;\n        }\n        bool run = _7097;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7107 = _1283.fa_rpa_tile;\n            }\n            else\n            {\n                _7107 = _1283.fa_rpb_tile;\n            }\n            origin = _7107.xy;\n            res = _7107.z;\n            wgt = _7107.w;\n            run = _7107.w > 0.0;\n            if (t == 1)\n            {\n                _7128 = _1283.fa_rpa_pos;\n            }\n            else\n            {\n                _7128 = _1283.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7142 = _1283.fa_rpa_bx;\n            }\n            else\n            {\n                _7142 = _1283.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7156 = _1283.fa_rpa_by;\n            }\n            else\n            {\n                _7156 = _1283.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7170 = _1283.fa_rpa_bz;\n            }\n            else\n            {\n                _7170 = _1283.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7128;\n                float4 param_2 = _7142;\n                float4 param_3 = _7156;\n                float4 param_4 = _7170;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1283);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1283, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7935 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7935, _7935) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7935), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7963;\n            if (L.aniso >= 0.0)\n            {\n                _7963 = L.b;\n            }\n            else\n            {\n                _7963 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7963, v), _7963), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7994 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7994.x) + (float3(L.f90) * _7994.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8064 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _8064.x) + _8064.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1283, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _1283, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14597 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14597 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _1283, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14597);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _1283)\n{\n    return fast::max(floor(_1283.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _1283)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _1283).y;\n    }\n    return float2(_1283.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283)\n{\n    int param = k;\n    float2 _8931 = fa_xm_size(param, _1283);\n    int param_1 = k;\n    float2 _8935 = fa_xm_origin(param_1, _1283);\n    float2 _8941 = (uv * _8931) - float2(0.5);\n    float2 _8944 = fract(_8941);\n    float2 _8947 = floor(_8941);\n    float2 param_2 = _8931;\n    float2 param_3 = _8935;\n    float2 param_4 = _8947;\n    float2 param_5 = _8931;\n    float2 param_6 = _8935;\n    float2 param_7 = _8947 + float2(1.0, 0.0);\n    float2 param_8 = _8931;\n    float2 param_9 = _8935;\n    float2 param_10 = _8947 + float2(0.0, 1.0);\n    float2 param_11 = _8931;\n    float2 param_12 = _8935;\n    float2 param_13 = _8947 + float2(1.0);\n    float3 _8989 = float3(_8944.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp), _8989), mix(fa_xm_texel(param_8, param_9, param_10, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_11, param_12, param_13, fa_screen_tex, fa_shadow_smp), _8989), float3(_8944.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283)\n{\n    float _9008 = fast::max(_1283.fa_tr_b.w - 1.0, 0.0);\n    float _9012 = fast::clamp(lod, 0.0, _9008);\n    int _9016 = int(floor(_9012));\n    int param = _9016;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, fa_screen_tex, fa_shadow_smp, _1283);\n    float _9026 = float(_9016);\n    float _9027 = _9012 - _9026;\n    bool _9029 = _9027 > 0.001000000047497451305389404296875;\n    bool _9036;\n    if (_9029)\n    {\n        _9036 = _9026 < _9008;\n    }\n    else\n    {\n        _9036 = _9029;\n    }\n    if (_9036)\n    {\n        int param_2 = _9016 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, fa_screen_tex, fa_shadow_smp, _1283), float3(_9027));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1283, thread float3& fa_world_pos)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _9062 = fa_env_brdf(param, param_1);\n    float3 _9086 = ((float3(1.0) - fast::clamp((f0 * _9062.x) + (float3(f90) * _9062.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _9086;\n    float _9092 = fast::max(s.thickness, 0.0);\n    bool _9097 = _9092 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9097)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _9092);\n    }\n    bool _9122 = _1283.fa_tr_a.w > 1.5;\n    bool _9128;\n    if (_9122)\n    {\n        _9128 = _1283.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _9128 = _9122;\n    }\n    bool _9135;\n    if (!_9128)\n    {\n        _9135 = _1283.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _9135 = _9128;\n    }\n    if (_9135)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _9150 = float4(fa_world_pos, 1.0);\n    float _9155 = dot(_1283.fa_ct_vpw, _9150);\n    float2 uv0 = float2(0.5);\n    if (_9155 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _9173 = float2(dot(_1283.fa_ct_vpx, _9150), dot(_1283.fa_ct_vpy, _9150)) / float2(_9155);\n        float _9181;\n        if (_1283.fa_ct_a.y > 0.5)\n        {\n            _9181 = (_9173.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9181 = 0.5 - (_9173.y * 0.5);\n        }\n        uv0 = float2((_9173.x * 0.5) + 0.5, _9181);\n    }\n    if (_1283.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _9202 = fa_xm_size(param_2, _1283);\n        float2 _9210 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _9202);\n        if (fa_screen_tex.read(uint2(int2(_9210)), 0).w > 0.5)\n        {\n            int _9230 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9252 = abs(dx) > _9230;\n                    bool _9260;\n                    if (!_9252)\n                    {\n                        _9260 = abs(dy) > _9230;\n                    }\n                    else\n                    {\n                        _9260 = _9252;\n                    }\n                    if (_9260)\n                    {\n                        continue;\n                    }\n                    float4 _9281 = fa_screen_tex.read(uint2(int2(fast::clamp(_9210 + float2(float(dx), float(dy)), float2(0.0), _9202 - float2(1.0)))), 0);\n                    if (_9281.w > 0.5)\n                    {\n                        acc += _9281.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9086 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_9097)\n    {\n        float4 _9329 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _9092), 1.0);\n        float _9334 = dot(_1283.fa_ct_vpw, _9329);\n        uv = float2(0.5);\n        if (_9334 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _9351 = float2(dot(_1283.fa_ct_vpx, _9329), dot(_1283.fa_ct_vpy, _9329)) / float2(_9334);\n            float _9359;\n            if (_1283.fa_ct_a.y > 0.5)\n            {\n                _9359 = (_9351.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9359 = 0.5 - (_9351.y * 0.5);\n            }\n            uv = float2((_9351.x * 0.5) + 0.5, _9359);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_1283.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, fa_screen_tex, fa_shadow_smp, _1283);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _3094)\n{\n    if (_3094.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_3094.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5376 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5379;\n            if (_5376 == 0)\n            {\n                _5379 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5387;\n                if (_5376 == 1)\n                {\n                    _5387 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5395;\n                    if (_5376 == 2)\n                    {\n                        _5395 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5403;\n                        if (_5376 == 3)\n                        {\n                            _5403 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5403 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5376 == 4));\n                        }\n                        _5395 = _5403;\n                    }\n                    _5387 = _5395;\n                }\n                _5379 = _5387;\n            }\n            paint = mix(_5379, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5435 = int(_3094.fa_shadow_cfg.x + 0.5);\n    float _5445 = dot(world - _3094.fa_shadow_eye.xyz, _3094.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5448 = _5435 > 0;\n    bool _5457;\n    if (_5448)\n    {\n        int param = _5435 - 1;\n        _5457 = _5445 <= fa_shadow_split_at(param, _3094);\n    }\n    else\n    {\n        _5457 = _5448;\n    }\n    if (_5457)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5461 = _5435 > 1;\n        bool _5468;\n        if (_5461)\n        {\n            _5468 = _5445 > _3094.fa_shadow_split.x;\n        }\n        else\n        {\n            _5468 = _5461;\n        }\n        if (_5468)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5472 = _5435 > 2;\n        bool _5479;\n        if (_5472)\n        {\n            _5479 = _5445 > _3094.fa_shadow_split.y;\n        }\n        else\n        {\n            _5479 = _5472;\n        }\n        if (_5479)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5483 = _5435 > 3;\n        bool _5490;\n        if (_5483)\n        {\n            _5490 = _5445 > _3094.fa_shadow_split.z;\n        }\n        else\n        {\n            _5490 = _5483;\n        }\n        if (_5490)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1283)\n{\n    if (_1283.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14649 = int(fa_pv_info.x + 0.5);\n    float3 _14653;\n    if (_14649 == 0)\n    {\n        _14653 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14660;\n        if (_14649 == 1)\n        {\n            _14660 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14660 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14649 == 2));\n        }\n        _14653 = _14660;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14653 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _806 = int(g0.w);\n    float2 _820 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _823 = int2(_820);\n    int2 _834 = min((_823 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _839 = _820 - float2(_823);\n    int2 _865 = int2((k - ((k / _806) * _806)) * int(g0.x), ((k / _806) * int(g0.y)) + int(g1.w));\n    float4 _896 = float4(_839.x);\n    return mix(mix(fa_screen_tex.read(uint2((_865 + _823)), 0), fa_screen_tex.read(uint2((_865 + int2(_834.x, _823.y))), 0), _896), mix(fa_screen_tex.read(uint2((_865 + int2(_823.x, _834.y))), 0), fa_screen_tex.read(uint2((_865 + _834)), 0), _896), float4(_839.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _942 = fast::clamp(r, 0.0, g1.y);\n    float _947;\n    if (_942 < g1.x)\n    {\n        _947 = _942 / g1.x;\n    }\n    else\n    {\n        _947 = 1.0 + (((g0.z - 1.0) * log(_942 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _972 = g0.z - 1.0;\n    int _974 = int(fast::clamp(floor(_947), 0.0, _972));\n    float _978;\n    if (_974 == 0)\n    {\n        _978 = 0.0;\n    }\n    else\n    {\n        _978 = g1.x * exp((g1.z * float(_974 - 1)) / _972);\n    }\n    float _1016 = fast::clamp((_942 - _978) / fast::max((g1.x * exp((g1.z * float(_974)) / _972)) - _978, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_974 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _974 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _974;\n    float2 param_7 = s;\n    float4 _1042 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _1045 = _1042.w;\n    float _1049 = fast::max(_1045 - lo.w, 0.0);\n    float _1053;\n    if (_1049 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1057 = -_1049;\n        _1053 = (1.0 - exp(_1057 * _1016)) / (1.0 - exp(_1057));\n    }\n    else\n    {\n        _1053 = _1016;\n    }\n    return float4(mix(lo.xyz, _1042.xyz, float3(_1053)), exp(-mix(lo.w, _1045, _1016)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _11190 = int2(frag) & int2(3);\n    int _11193 = _11190.x;\n    int _11196 = _11190.y;\n    int _11197 = _11196 & 1;\n    int _11210 = _11196 >> 1;\n    return (float((4 * ((2 * ((_11193 & 1) ^ _11197)) + _11197)) + ((2 * ((_11193 >> 1) ^ _11210)) + _11210)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1283, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _11233 = _1283.fa_retro.z > 0.5;\n    if (_11233)\n    {\n        float3 param = c;\n        float3 _11238 = fa_linear_to_srgb(param);\n        c = _11238;\n    }\n    float _11243 = exp2(_1283.fa_retro.x) - 1.0;\n    float _11248;\n    if (_1283.fa_retro.y > 0.5)\n    {\n        float _11258;\n        if (gl_FragCoord.x >= _1283.fa_stereo_px.x)\n        {\n            _11258 = _1283.fa_stereo_px.x;\n        }\n        else\n        {\n            _11258 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11258, 0.0);\n        _11248 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11248 = 0.5;\n    }\n    c = floor((c * _11243) + float3(_11248)) / float3(_11243);\n    if (_11233)\n    {\n        float3 param_2 = c;\n        float3 _11288 = fa_srgb_to_linear(param_2);\n        c = _11288;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1283 [[buffer(1)]], constant fa_material& _10721 [[buffer(5)]], constant fa_shadows& _3094 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16606 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16606 = -_16606;\n    }\n    float2 param = in.fa_uv;\n    float2 _15556 = fa_retro_uv(param, _1283, gl_FragCoord);\n    bool _15563 = _1283.fa_stereo_px.x > 0.0;\n    bool _15571;\n    if (_15563)\n    {\n        _15571 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n    }\n    else\n    {\n        _15571 = _15563;\n    }\n    float4 _15572;\n    if (_15571)\n    {\n        _15572 = _1283.fa_camera_pos_r;\n    }\n    else\n    {\n        _15572 = _1283.fa_camera_pos;\n    }\n    float3 _15584 = fast::normalize(_15572.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1283, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16606, in.fa_world_tangent, _15556, in.fa_vertex_color, _15584, short(gl_FrontFacing) };\n    Surface _15592 = fa_standard_surface(param_2, fa_shadow_smp, _1283, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16637 = _15592.albedo;\n    float _16638 = _15592.alpha;\n    float3 _16639 = _15592.normal;\n    float _16640 = _15592.metallic;\n    float _16641 = _15592.roughness;\n    float _16642 = _15592.occlusion;\n    float3 _16643 = _15592.emission;\n    float _16644 = _15592.clearcoat;\n    float _16645 = _15592.clearcoat_roughness;\n    float3 _16646 = _15592.sheen_color;\n    float _16647 = _15592.sheen_roughness;\n    float _16648 = _15592.anisotropy;\n    float _16649 = _15592.anisotropy_rotation;\n    float _16650 = _15592.specular;\n    float _16651 = _15592.ior;\n    float3 _16652 = _15592.specular_color;\n    float _16653 = _15592.transmission;\n    float _16654 = _15592.thickness;\n    float3 _16655 = _15592.attenuation_color;\n    float _16656 = _15592.attenuation_distance;\n    float _16657 = _15592.hair;\n    float _16658 = _15592.hair_shift;\n    float _16659 = _15592.hair_secondary_shift;\n    float3 _16660 = _15592.hair_secondary_color;\n    float _16661 = _15592.hair_wrap;\n    float2 _16662 = _15592.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16606, in.fa_world_tangent, _15556, in.fa_vertex_color, _15584, short(gl_FrontFacing) };\n    Surface param_4 = _15592;\n    surface(param_3, param_4, tint, _10721);\n    _16637 = param_4.albedo;\n    _16638 = param_4.alpha;\n    _16639 = param_4.normal;\n    _16640 = param_4.metallic;\n    _16641 = param_4.roughness;\n    _16642 = param_4.occlusion;\n    _16643 = param_4.emission;\n    _16644 = param_4.clearcoat;\n    _16645 = param_4.clearcoat_roughness;\n    _16646 = param_4.sheen_color;\n    _16647 = param_4.sheen_roughness;\n    _16648 = param_4.anisotropy;\n    _16649 = param_4.anisotropy_rotation;\n    _16650 = param_4.specular;\n    _16651 = param_4.ior;\n    _16652 = param_4.specular_color;\n    _16653 = param_4.transmission;\n    _16654 = param_4.thickness;\n    _16655 = param_4.attenuation_color;\n    _16656 = param_4.attenuation_distance;\n    _16657 = param_4.hair;\n    _16658 = param_4.hair_shift;\n    _16659 = param_4.hair_secondary_shift;\n    _16660 = param_4.hair_secondary_color;\n    _16661 = param_4.hair_wrap;\n    _16662 = param_4.hair_flow;\n    if (_1283.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1283, fa_light_tex, fa_smp, fa_emissive_tex);\n        _16637 = param_6.albedo;\n        _16638 = param_6.alpha;\n        _16639 = param_6.normal;\n        _16640 = param_6.metallic;\n        _16641 = param_6.roughness;\n        _16642 = param_6.occlusion;\n        _16643 = param_6.emission;\n        _16644 = param_6.clearcoat;\n        _16645 = param_6.clearcoat_roughness;\n        _16646 = param_6.sheen_color;\n        _16647 = param_6.sheen_roughness;\n        _16648 = param_6.anisotropy;\n        _16649 = param_6.anisotropy_rotation;\n        _16650 = param_6.specular;\n        _16651 = param_6.ior;\n        _16652 = param_6.specular_color;\n        _16653 = param_6.transmission;\n        _16654 = param_6.thickness;\n        _16655 = param_6.attenuation_color;\n        _16656 = param_6.attenuation_distance;\n        _16657 = param_6.hair;\n        _16658 = param_6.hair_shift;\n        _16659 = param_6.hair_secondary_shift;\n        _16660 = param_6.hair_secondary_color;\n        _16661 = param_6.hair_wrap;\n        _16662 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16606;\n    float3 param_9 = _16637;\n    float3 param_10 = _16639;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1283, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _16637 = param_9;\n    _16639 = param_10;\n    if (_1283.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        float3 param_12 = _16606;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1283, fa_light_tex, in.fa_world_pos);\n        _16637 = param_11.albedo;\n        _16638 = param_11.alpha;\n        _16639 = param_11.normal;\n        _16640 = param_11.metallic;\n        _16641 = param_11.roughness;\n        _16642 = param_11.occlusion;\n        _16643 = param_11.emission;\n        _16644 = param_11.clearcoat;\n        _16645 = param_11.clearcoat_roughness;\n        _16646 = param_11.sheen_color;\n        _16647 = param_11.sheen_roughness;\n        _16648 = param_11.anisotropy;\n        _16649 = param_11.anisotropy_rotation;\n        _16650 = param_11.specular;\n        _16651 = param_11.ior;\n        _16652 = param_11.specular_color;\n        _16653 = param_11.transmission;\n        _16654 = param_11.thickness;\n        _16655 = param_11.attenuation_color;\n        _16656 = param_11.attenuation_distance;\n        _16657 = param_11.hair;\n        _16658 = param_11.hair_shift;\n        _16659 = param_11.hair_secondary_shift;\n        _16660 = param_11.hair_secondary_color;\n        _16661 = param_11.hair_wrap;\n        _16662 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_1283.fa_emissive.w > 0.5)\n    {\n        result = _16637;\n    }\n    else\n    {\n        float3 _15656 = fast::normalize(_16639);\n        bool _15662 = _1283.fa_pv.y > 0.5;\n        bool _15668;\n        if (_15662)\n        {\n            _15668 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15668 = _15662;\n        }\n        if (_15668)\n        {\n            float3 param_13 = _15656;\n            float3 param_14 = _15584;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1283, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15679 = fast::clamp(_16640, 0.0, 1.0);\n        float _15683 = fast::clamp(_16641, 0.0500000007450580596923828125, 1.0);\n        float _15687 = _15683 * _15683;\n        float _15691 = _15687 * _15687;\n        float _15696 = fast::max(dot(_15656, _15584), 9.9999997473787516355514526367188e-05);\n        float _15702 = 1.0 - _15679;\n        float _15703 = fast::clamp(_16653, 0.0, 1.0) * _15702;\n        float3 _15712 = (_16637 * _15702) * (1.0 - _15703);\n        float3 _15719 = mix(float3(0.039999999105930328369140625), _16637, float3(_15679));\n        float3 f0 = _15719;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _16606, in.fa_world_tangent, _15556, in.fa_vertex_color, _15584, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n        float3 param_17 = _15656;\n        float3 param_18 = _15584;\n        float param_19 = _15679;\n        float param_20 = _15683;\n        float3 param_21 = _15719;\n        FaLayers _15735 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15656;\n        float3 lit = (fa_indirect_diffuse(param_22, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1283, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15712) * _16642;\n        if (_15735.on)\n        {\n            lit *= _15735.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1283.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15833;\n        float _15904;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15776 = fa_cl_light(param_23, fa_shadow_smp, _1283, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_24 = _15776;\n            if (fa_baked_keep(param_24, fa_pv_cover, fa_shadow_smp, _1283, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15790 = (_1283.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15797;\n            if (_15790)\n            {\n                int param_25 = _15776;\n                _15797 = !fa_light_looped(param_25, fa_shadow_smp, _1283, fa_light_tex);\n            }\n            else\n            {\n                _15797 = _15790;\n            }\n            if (_15797)\n            {\n                continue;\n            }\n            float3 sgn = _16606;\n            bool _15806 = _1283.fa_leaf_a.x > 0.0;\n            bool _15813;\n            if (_15806)\n            {\n                int param_26 = _15776;\n                _15813 = fa_light_type(param_26, fa_shadow_smp, _1283, fa_light_tex) < 2.5;\n            }\n            else\n            {\n                _15813 = _15806;\n            }\n            if (_15813)\n            {\n                int param_27 = _15776;\n                float3 param_28 = in.fa_world_pos;\n                float3 param_29 = _16606;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29, fa_shadow_smp, _1283, fa_light_tex);\n            }\n            bool _15832;\n            if (_15735.on)\n            {\n                _15832 = _15735.coat > 0.0;\n            }\n            else\n            {\n                _15832 = _15735.on;\n            }\n            if (_15832)\n            {\n                _15833 = _15735.nc;\n            }\n            else\n            {\n                _15833 = _15656;\n            }\n            bool _15853;\n            if (!_15806)\n            {\n                _15853 = _15735.on && _15735.hair_on;\n            }\n            else\n            {\n                _15853 = _15806;\n            }\n            int param_30 = _15776;\n            float3 param_31 = in.fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15656;\n            float3 param_34 = _15833;\n            bool param_35 = _15853;\n            LightSample _15868 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1283, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _3094, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            float _15875 = dot(_15656, _15868.direction);\n            float _15876 = fast::max(_15875, 0.0);\n            float _15882 = _15868.attenuation * _15868.shadow;\n            float3 _15887 = fast::normalize(_15868.direction + _15584);\n            float _15892 = fast::max(dot(_15656, _15887), 0.0);\n            float _15897 = fast::max(dot(_15584, _15887), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15735.on)\n                {\n                    _15904 = _15735.f90;\n                }\n                else\n                {\n                    _15904 = 1.0;\n                }\n                int param_36 = _15776;\n                float3 param_37 = in.fa_world_pos;\n                float3 param_38 = _15656;\n                float3 param_39 = _15584;\n                float3 param_40 = _15712;\n                float3 param_41 = f0;\n                float param_42 = _15904;\n                float param_43 = _15683;\n                float param_44 = _15696;\n                float param_45 = _15882;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, fa_shadow_smp, _1283, fa_light_tex, fa_light_atlas, fa_env_smp);\n                if (_15735.on)\n                {\n                    FaLayers param_46 = _15735;\n                    float3 param_47 = area;\n                    int param_48 = _15776;\n                    float3 param_49 = _15656;\n                    float3 param_50 = _15584;\n                    float3 param_51 = _15868.direction;\n                    float param_52 = _15696;\n                    float param_53 = _15882;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, fa_shadow_smp, _1283, fa_light_tex);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15735.on)\n                {\n                    FaLayers param_54 = _15735;\n                    float3 param_55 = _15712;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15656;\n                    float3 param_58 = _15584;\n                    float3 param_59 = _15868.direction;\n                    float3 param_60 = _15887;\n                    float param_61 = _15876;\n                    float param_62 = _15696;\n                    float param_63 = _15892;\n                    float param_64 = _15897;\n                    float param_65 = _15687;\n                    float param_66 = _15691;\n                    int param_67 = _15776;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67, fa_shadow_smp, _1283, fa_light_tex) * fa_light_tint) * _15882));\n                }\n                else\n                {\n                    float _16008 = ((_15892 * _15892) * (_15691 - 1.0)) + 1.0;\n                    int param_68 = _15776;\n                    lit += (((_15712 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15897, 5.0))) * (((_15691 / ((3.1415927410125732421875 * _16008) * _16008)) * (0.5 / fast::max(mix((2.0 * _15876) * _15696, _15876 + _15696, _15687), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15876))) * (fa_light_rgb(param_68, fa_shadow_smp, _1283, fa_light_tex) * fa_light_tint)) * (_15876 * _15882));\n                }\n            }\n            if (_15806 && (!fa_light_is_area))\n            {\n                float _16076 = fast::clamp(-_15875, 0.0, 1.0);\n                if (_16076 > 0.0)\n                {\n                    int param_69 = _15776;\n                    lit += (((_15712 * _1283.fa_leaf_b.xyz) * (fa_light_rgb(param_69, fa_shadow_smp, _1283, fa_light_tex) * fa_light_tint)) * (((_15882 * _16076) * powr(fast::clamp(dot(_15584, -_15868.direction), 9.9999997473787516355514526367188e-05, 1.0), _1283.fa_leaf_a.y)) * _1283.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1283.fa_gi_px.z > 0.5)\n        {\n            float3 param_70 = in.fa_world_pos;\n            float3 param_71 = _15712;\n            float3 param_72 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _16127 = fa_rt_many(param_70, param_71, param_72, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp, _1283);\n            lit += _16127;\n        }\n        FaLayers param_73 = _15735;\n        float3 param_74 = _15656;\n        float3 param_75 = _15584;\n        float3 param_76 = f0;\n        float param_77 = _15683;\n        float param_78 = _16642;\n        float3 param_79 = _15656;\n        float param_80 = _15683;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78, _1283, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_79, param_80, fa_pv_light, fa_pv_cover, _1283, fa_env_smp, fa_probe_atlas));\n        if (_15703 > 0.0)\n        {\n            float _16159;\n            if (_15735.on)\n            {\n                _16159 = _15735.f90;\n            }\n            else\n            {\n                _16159 = 1.0;\n            }\n            float _16167;\n            if (_15735.on)\n            {\n                _16167 = _15735.base_scale;\n            }\n            else\n            {\n                _16167 = 1.0;\n            }\n            Surface param_81 = Surface{ _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662 };\n            float3 param_82 = _15656;\n            float3 param_83 = _15584;\n            float param_84 = _15683;\n            float3 param_85 = f0;\n            float param_86 = _16159;\n            float param_87 = _16167;\n            float param_88 = _15703;\n            float param_89 = fa_tr_blend;\n            float3 _16191 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, fa_screen_tex, fa_shadow_smp, _1283, in.fa_world_pos);\n            fa_tr_blend = param_89;\n            lit += _16191;\n            fa_fog_behind += _16191;\n            fa_fog_behind_k = _15703 * dot(fast::clamp(_16637, float3(0.0), float3(1.0)), float3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    float3 _16208 = result;\n    float3 _16209 = _16208 + _16643;\n    result = _16209;\n    float3 param_90 = _16209;\n    float3 param_91 = in.fa_world_pos;\n    float3 _16215 = fa_shadow_debug(param_90, param_91, fa_vsm_level, fa_vsm_fresh, _3094);\n    result = _16215;\n    float3 param_92 = _16215;\n    result = fa_pv_debug(param_92, fa_pv_cover, fa_pv_info, _1283);\n    bool _16221 = _1283.fa_fog.w > 0.0;\n    bool _16228;\n    if (!_16221)\n    {\n        _16228 = _1283.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _16228 = _16221;\n    }\n    if (_16228)\n    {\n        bool _16244;\n        if (_15563)\n        {\n            _16244 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n        }\n        else\n        {\n            _16244 = _15563;\n        }\n        float4 _16245;\n        if (_16244)\n        {\n            _16245 = _1283.fa_camera_pos_r;\n        }\n        else\n        {\n            _16245 = _1283.fa_camera_pos;\n        }\n        float3 _16255 = in.fa_world_pos - _16245.xyz;\n        float _16261 = dot(_16255, _1283.fa_fog_c.xyz);\n        bool _16265 = _1283.fa_fog_c.w > 0.5;\n        float _16266;\n        if (_16265)\n        {\n            _16266 = _16261;\n        }\n        else\n        {\n            _16266 = length(_16255);\n        }\n        float _16278 = _16266 - _1283.fa_fog_b.x;\n        if (_16278 > 0.0)\n        {\n            float _16287 = _1283.fa_fog.w * _16278;\n            float tau = _16287 * _16287;\n            if (_1283.fa_fog_b.y > 0.0)\n            {\n                float _16303;\n                if (_16265)\n                {\n                    _16303 = in.fa_world_pos.y - (_1283.fa_fog_c.y * _16261);\n                }\n                else\n                {\n                    bool _16323;\n                    if (_15563)\n                    {\n                        _16323 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16323 = _15563;\n                    }\n                    float4 _16324;\n                    if (_16323)\n                    {\n                        _16324 = _1283.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16324 = _1283.fa_camera_pos;\n                    }\n                    _16303 = _16324.y;\n                }\n                float _16343 = mix(_16303, in.fa_world_pos.y, fast::clamp(_1283.fa_fog_b.x / _16266, 0.0, 1.0));\n                float _16347 = in.fa_world_pos.y - _16343;\n                float _16352 = _16343 - _1283.fa_fog_b.z;\n                float _16357 = in.fa_world_pos.y - _1283.fa_fog_b.z;\n                bool _16360 = _16352 <= 0.0;\n                bool _16361 = !_16360;\n                bool _16367;\n                if (_16361)\n                {\n                    _16367 = _1283.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16367 = _16360;\n                }\n                float _16368;\n                if (_16367)\n                {\n                    _16368 = _1283.fa_fog_b.y;\n                }\n                else\n                {\n                    _16368 = _1283.fa_fog_b.y * exp(-fast::min(_1283.fa_fog_b.w * _16352, 80.0));\n                }\n                bool _16395;\n                if (_16361)\n                {\n                    _16395 = _1283.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16395 = _16360;\n                }\n                float _16396;\n                if (_16395)\n                {\n                    _16396 = _1283.fa_fog_b.y * _16352;\n                }\n                else\n                {\n                    _16396 = (_1283.fa_fog_b.y * (1.0 - exp(-fast::min(_1283.fa_fog_b.w * _16352, 80.0)))) / _1283.fa_fog_b.w;\n                }\n                bool _16421 = _16357 <= 0.0;\n                bool _16428;\n                if (!_16421)\n                {\n                    _16428 = _1283.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16428 = _16421;\n                }\n                float _16429;\n                if (_16428)\n                {\n                    _16429 = _1283.fa_fog_b.y * _16357;\n                }\n                else\n                {\n                    _16429 = (_1283.fa_fog_b.y * (1.0 - exp(-fast::min(_1283.fa_fog_b.w * _16357, 80.0)))) / _1283.fa_fog_b.w;\n                }\n                float _16456;\n                if (abs(_16347) < 0.001000000047497451305389404296875)\n                {\n                    _16456 = _16368;\n                }\n                else\n                {\n                    _16456 = (_16429 - _16396) / _16347;\n                }\n                tau += (_16278 * fast::max(_16456, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1283.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_16266 - _1283.fa_retro_b.x) / fast::max(_1283.fa_retro_b.y - _1283.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1283.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16509 = 1.0 - fa_tr_blend;\n        result /= float3(_16509);\n        _16638 *= _16509;\n    }\n    if (_1283.fa_fg0.x > 0.0)\n    {\n        bool _16550;\n        if (_15563)\n        {\n            _16550 = gl_FragCoord.x >= _1283.fa_stereo_px.x;\n        }\n        else\n        {\n            _16550 = _15563;\n        }\n        float4 _16551;\n        if (_16550)\n        {\n            _16551 = _1283.fa_camera_pos_r;\n        }\n        else\n        {\n            _16551 = _1283.fa_camera_pos;\n        }\n        float4 param_93 = _1283.fa_fg0;\n        float4 param_94 = _1283.fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1283.fa_fg_rect.xy) * _1283.fa_fg_rect.zw;\n        float param_96 = length(in.fa_world_pos - _16551.xyz);\n        float4 _16571 = fa_fog_read(param_93, param_94, param_95, param_96, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _16571.w) + (_16571.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1283.fa_retro.x > 0.0)\n    {\n        float3 param_97 = result;\n        float3 _16594 = fa_retro_depth(param_97, _1283, gl_FragCoord);\n        result = _16594;\n    }\n    out.fa_frag_color = float4(result, _16638);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _397;\n    if (h <= (-3))\n    {\n        _397 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _397 = h;\n    }\n    return _397;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _411)\n{\n    int param = int(_411.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _411, thread uint& gl_VertexIndex)\n{\n    int _420 = fa_morph_header(fa_anim_header, _411);\n    if (_420 < 0)\n    {\n        return;\n    }\n    int param = _420;\n    float4 _429 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _435 = min(int(_429.x), 64);\n    int _439 = int(_429.y);\n    int _444 = max(int(_429.z), 1);\n    int _448 = int(_429.w);\n    int _451 = _448 & 1;\n    int _452 = 1 + _451;\n    int _456 = _452 + ((_448 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _439)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _495;\n    for (int i = 0; i < _435; i++)\n    {\n        int param_1 = (_420 + 1) + (i >> 1);\n        float4 _490 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _495 = _490.xy;\n        }\n        else\n        {\n            _495 = _490.zw;\n        }\n        int _513 = ((int(_495.x) * _439) + int(gl_VertexIndex)) * _456;\n        int param_2 = _513;\n        int param_3 = _444;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _495.y);\n        if (shading)\n        {\n            if (_451 != 0)\n            {\n                int param_4 = _513 + 1;\n                int param_5 = _444;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _495.y);\n            }\n            if ((_448 & 2) != 0)\n            {\n                int param_6 = _513 + _452;\n                int param_7 = _444;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _495.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _572 = tangent;\n    float3 _574 = _572.xyz + dt;\n    tangent.x = _574.x;\n    tangent.y = _574.y;\n    tangent.z = _574.z;\n    bool _588;\n    if (shading)\n    {\n        _588 = int(_411.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _588 = shading;\n    }\n    if (_588)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_448 & 2) != 0)\n        {\n            float4 _604 = tangent;\n            float4 _606 = tangent;\n            float4 _611 = tangent;\n            float3 _613 = _611.xyz * rsqrt(fast::max(dot(_604.xyz, _606.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _613.x;\n            tangent.y = _613.y;\n            tangent.z = _613.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _411, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _411, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _108.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _108.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _145 = _108.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _193;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _645 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float2 _850 = _645.uv;\n    VertexData param_6 = _645;\n    vertex0(param_6, raise);\n    _850 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _674 = fa_view_proj_eye(_108, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _674;\n    float4 param_7 = _674;\n    float4 _677 = fa_retro_snap(param_7, _108);\n    clip = _677;\n    float2 param_8 = _850;\n    float4 param_9 = _677;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _108);\n    float inside = 1.0;\n    if (_108.fa_stereo.x > 0.5)\n    {\n        float _696 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _880 = clip;\n        inside = _880.w + (_696 * _880.x);\n        _880.x = (0.5 * _880.x) + ((0.5 * _696) * _880.w);\n        clip = _880;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_skin& _411 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _411, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _108, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_104",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_382",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _201 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_201 >> 16) & 255), float((_201 >> 8) & 255), float(_201 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _398)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_398.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _411 = int(_398.fa_skin_layout.x);\n    if (_411 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _428 = as_type<float>(weights[i]);\n            int _441 = base + ((int(joints[i]) + ((_428 < 0.0) ? 256 : 0)) * 3);\n            float _444 = abs(_428);\n            int param = _441;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _444);\n            int param_1 = _441 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _444);\n            int param_2 = _441 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _444);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _411)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _495 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_495 == 0.0)\n            {\n                break;\n            }\n            int _506 = base + (param_6 * 3);\n            total += _495;\n            int param_7 = _506;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _495);\n            int param_8 = _506 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _495);\n            int param_9 = _506 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _495);\n        }\n        if ((_411 < 8) && (total > 0.0))\n        {\n            float4 _544 = float4(total);\n            r0 /= _544;\n            r1 /= _544;\n            r2 /= _544;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _95)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _95.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _95, thread uint& gl_InstanceIndex)\n{\n    bool _102 = _95.fa_stereo.x > 0.5;\n    bool _112;\n    if (_102)\n    {\n        _112 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _112 = _102;\n    }\n    float4x4 _114;\n    if (_112)\n    {\n        _114 = _95.fa_view_proj_r;\n    }\n    else\n    {\n        _114 = _95.fa_view_proj;\n    }\n    return _114;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _95)\n{\n    bool _131 = _95.fa_retro.x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _151 = float2(_95.fa_retro.x * _95.fa_retro.y, _95.fa_retro.x) * 0.5;\n        float4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        float2 _167 = (floor(((_152.xy / float2(_155)) * _151) + float2(0.5)) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _95)\n{\n    float2 _179;\n    if (_95.fa_retro.z > 0.5)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _95, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _618 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _95);\n    float2 _817 = _618.uv;\n    VertexData param_6 = _618;\n    vertex0(param_6, raise);\n    _817 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _647 = fa_view_proj_eye(_95, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _647;\n    float4 param_7 = _647;\n    float4 _650 = fa_retro_snap(param_7, _95);\n    clip = _650;\n    float2 param_8 = _817;\n    float4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _95);\n    float inside = 1.0;\n    if (_95.fa_stereo.x > 0.5)\n    {\n        float _669 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _851 = clip;\n        inside = _851.w + (_669 * _851.x);\n        _851.x = (0.5 * _851.x) + ((0.5 * _669) * _851.w);\n        clip = _851;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _95 [[buffer(0)]], constant fa_skin& _398 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _775 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _398);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _775;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _95, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_90",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_368",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _230 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_230 >> 16) & 255), float((_230 >> 8) & 255), float(_230 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _659;\n    if (h <= (-3))\n    {\n        _659 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _659 = h;\n    }\n    return _659;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _427)\n{\n    int param = int(_427.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _427, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _679 = fa_morph_header(fa_anim_header, _427);\n    if (_679 < 0)\n    {\n        return;\n    }\n    int param = _679;\n    float4 _688 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _694 = min(int(_688.x), 64);\n    int _698 = int(_688.y);\n    int _703 = max(int(_688.z), 1);\n    int _707 = int(_688.w);\n    int _710 = _707 & 1;\n    int _711 = 1 + _710;\n    int _715 = _711 + ((_707 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _698)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _754;\n    for (int i = 0; i < _694; i++)\n    {\n        int param_1 = (_679 + 1) + (i >> 1);\n        float4 _749 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _754 = _749.xy;\n        }\n        else\n        {\n            _754 = _749.zw;\n        }\n        int _772 = ((int(_754.x) * _698) + int(gl_VertexIndex)) * _715;\n        int param_2 = _772;\n        int param_3 = _703;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _754.y);\n        if (shading)\n        {\n            if (_710 != 0)\n            {\n                int param_4 = _772 + 1;\n                int param_5 = _703;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _754.y);\n            }\n            if ((_707 & 2) != 0)\n            {\n                int param_6 = _772 + _711;\n                int param_7 = _703;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _754.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _831 = tangent;\n    float3 _833 = _831.xyz + dt;\n    tangent.x = _833.x;\n    tangent.y = _833.y;\n    tangent.z = _833.z;\n    bool _847;\n    if (shading)\n    {\n        _847 = int(_427.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _847 = shading;\n    }\n    if (_847)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_707 & 2) != 0)\n        {\n            float4 _863 = tangent;\n            float4 _865 = tangent;\n            float4 _870 = tangent;\n            float3 _872 = _870.xyz * rsqrt(fast::max(dot(_863.xyz, _865.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _872.x;\n            tangent.y = _872.y;\n            tangent.z = _872.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _427, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _427, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _393 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _393) & 65535u);\n    return float((weights[i >> 1] >> _393) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _427)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_427.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _440 = int(_427.fa_skin_layout.x);\n    if (_440 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _457 = as_type<float>(weights[i]);\n            int _470 = base + ((int(joints[i]) + ((_457 < 0.0) ? 256 : 0)) * 3);\n            float _473 = abs(_457);\n            int param = _470;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _473);\n            int param_1 = _470 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _473);\n            int param_2 = _470 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _473);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _440)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _524 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_524 == 0.0)\n            {\n                break;\n            }\n            int _535 = base + (param_6 * 3);\n            total += _524;\n            int param_7 = _535;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _524);\n            int param_8 = _535 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _524);\n            int param_9 = _535 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _524);\n        }\n        if ((_440 < 8) && (total > 0.0))\n        {\n            float4 _573 = float4(total);\n            r0 /= _573;\n            r1 /= _573;\n            r2 /= _573;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124)\n{\n    float3 _290 = cross(model[1].xyz, model[2].xyz);\n    float _294 = (dot(model[0].xyz, _290) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_290 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _294, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _294), texcoord0 * _124.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _124, thread uint& gl_InstanceIndex)\n{\n    bool _131 = _124.fa_stereo.x > 0.5;\n    bool _141;\n    if (_131)\n    {\n        _141 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _141 = _131;\n    }\n    float4x4 _143;\n    if (_141)\n    {\n        _143 = _124.fa_view_proj_r;\n    }\n    else\n    {\n        _143 = _124.fa_view_proj;\n    }\n    return _143;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _124)\n{\n    bool _160 = _124.fa_retro.x > 0.0;\n    bool _167;\n    if (_160)\n    {\n        _167 = p.w > 0.0;\n    }\n    else\n    {\n        _167 = _160;\n    }\n    if (_167)\n    {\n        float2 _180 = float2(_124.fa_retro.x * _124.fa_retro.y, _124.fa_retro.x) * 0.5;\n        float4 _181 = p;\n        float _184 = p.w;\n        float _195 = p.w;\n        float2 _196 = (floor(((_181.xy / float2(_184)) * _180) + float2(0.5)) / _180) * _195;\n        p.x = _196.x;\n        p.y = _196.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _124)\n{\n    float2 _208;\n    if (_124.fa_retro.z > 0.5)\n    {\n        _208 = uv * p.w;\n    }\n    else\n    {\n        _208 = uv;\n    }\n    return _208;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _904 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _124);\n    float2 _1121 = _904.uv;\n    VertexData param_6 = _904;\n    vertex0(param_6, raise);\n    _1121 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _933 = fa_view_proj_eye(_124, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _933;\n    float4 param_7 = _933;\n    float4 _936 = fa_retro_snap(param_7, _124);\n    clip = _936;\n    float2 param_8 = _1121;\n    float4 param_9 = _936;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _124);\n    float inside = 1.0;\n    if (_124.fa_stereo.x > 0.5)\n    {\n        float _955 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1163 = clip;\n        inside = _1163.w + (_955 * _1163.x);\n        _1163.x = (0.5 * _1163.x) + ((0.5 * _955) * _1163.w);\n        clip = _1163;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _124 [[buffer(0)]], constant fa_skin& _427 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1004 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1004;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _427, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1004;\n    float4x4 _1084 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _427);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1084;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _124, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_120",
            "msl_buffer_n": 0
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3094",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10721",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _89)\n{\n    return _89.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _98 = _89.fa_stereo.x > 0.5;\n    bool _108;\n    if (_98)\n    {\n        _108 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _89.fa_view_proj;\n    }\n    return _110;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _126 = _89.fa_retro.x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _146 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _147 = p;\n        float _150 = p.w;\n        float _161 = p.w;\n        float2 _162 = (floor(((_147.xy / float2(_150)) * _146) + float2(0.5)) / _146) * _161;\n        p.x = _162.x;\n        p.y = _162.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _174;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _174 = uv * p.w;\n    }\n    else\n    {\n        _174 = uv;\n    }\n    return _174;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, thread float& raise, constant fa_vel_params& _393, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _397;\n    if (has_prev)\n    {\n        _397 = _393.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _397 = has_prev;\n    }\n    fa_vtime = fa_time_now(_89);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _412 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float3 _678 = _412.world_pos;\n    float2 _681 = _412.uv;\n    VertexData param_6 = _412;\n    vertex0(param_6, raise);\n    _678 = param_6.world_pos;\n    _681 = param_6.uv;\n    float4 _426 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _444 = fa_view_proj_eye(_89, gl_InstanceIndex) * _426;\n    float4 clip = _444;\n    float4 param_7 = _444;\n    float4 _450 = fa_retro_snap(param_7, _89);\n    clip = _450;\n    float2 param_8 = _681;\n    float4 param_9 = _450;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    fa_pre_depth = -(_89.fa_light_vp * float4(_678, 1.0)).z;\n    fa_pre_r0 = float3(_89.fa_light_vp[0].x, _89.fa_light_vp[1].x, _89.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_89.fa_light_vp[0].y, _89.fa_light_vp[1].y, _89.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_89.fa_light_vp[0].z, _89.fa_light_vp[1].z, _89.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_397)\n    {\n        fa_vtime.x = _393.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _89);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_393.fa_vel_vp * _426).xyw);\n        fa_vel_prev = float3((_393.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_vel_params& _393 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _89, gl_InstanceIndex, raise, _393, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _693, thread float4& gl_FragCoord)\n{\n    float2 _698;\n    if (_693.fa_retro_b.z > 0.5)\n    {\n        _698 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _698 = uv;\n    }\n    return _698;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _230;\n    if (info.x < 0.0)\n    {\n        _230 = (-1.0) - info.x;\n    }\n    else\n    {\n        _230 = info.x;\n    }\n    int _242 = int(_230);\n    int param = _242 + (level0 >> 1);\n    float4 _249 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _254;\n    if ((level0 & 1) == 0)\n    {\n        _254 = _249.xy;\n    }\n    else\n    {\n        _254 = _249.zw;\n    }\n    float2 _273 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _276 = fract(uv);\n    float2 _291 = fast::min(floor((_276 * _273) * float2(0.0078125)), ceil(_273 * float2(0.0078125)) - float2(1.0));\n    int _307 = (int(_254.x) + (int(_291.y) * int(_254.y))) + int(_291.x);\n    int param_1 = (_242 + 8) + (_307 >> 2);\n    float4 _316 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _320 = _307 & 3;\n    float _324;\n    if (_320 == 0)\n    {\n        _324 = _316.x;\n    }\n    else\n    {\n        float _332;\n        if (_320 == 1)\n        {\n            _332 = _316.y;\n        }\n        else\n        {\n            float _340;\n            if (_320 == 2)\n            {\n                _340 = _316.z;\n            }\n            else\n            {\n                _340 = _316.w;\n            }\n            _332 = _340;\n        }\n        _324 = _332;\n    }\n    float _354 = fast::max(_324 - 1.0, 0.0);\n    float _359 = floor(_354 * 0.000244140625);\n    float _364 = _354 - (_359 * 4096.0);\n    float _369 = floor(_364 * 0.015625);\n    float2 _385 = fast::max(floor(info.yz * exp2(-_359)), float2(1.0));\n    return float4((((float2(_364 - (_369 * 64.0), _369) * 136.0) + float2(4.0)) + fast::clamp((_276 * _385) - (fast::min(floor(_291 * exp2(float(level0) - _359)), ceil(_385 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _385 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _442 = dx * info.yz;\n    float2 _447 = dy * info.yz;\n    float _451 = dot(_442, _442);\n    float _455 = dot(_447, _447);\n    float _477 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _488 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_451, _455), fast::max(_451, _455) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _477);\n    float _491 = floor(_488);\n    weight = _488 - _491;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_491);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_491 + 1.0, _477));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _518 = dx * tap.zw;\n    float2 _523 = dy * tap.zw;\n    float _531 = fast::max(length(_518), length(_523)) * side;\n    float _535;\n    if (_531 > 4.0)\n    {\n        _535 = 4.0 / _531;\n    }\n    else\n    {\n        _535 = 1.0;\n    }\n    return float4(_518 * _535, _523 * _535);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _577 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _583 = fast::min(_577, float2(128.0) - _577);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_583.x, _583.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _116;\n    if (bool(i.front_facing))\n    {\n        _116 = i.world_normal;\n    }\n    else\n    {\n        _116 = -i.world_normal;\n    }\n    float3 _140 = fast::normalize(i.world_tangent.xyz - (_116 * dot(_116, i.world_tangent.xyz)));\n    float3 _168 = fast::normalize(((_140 * m.x) + ((cross(_116, _140) * i.world_tangent.w) * m.y)) + (_116 * m.z));\n    float3 _171;\n    if (bool(i.front_facing))\n    {\n        _171 = _168;\n    }\n    else\n    {\n        _171 = -_168;\n    }\n    return _171;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _693, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _724 = dfdx(i.uv);\n    float2 _728 = dfdy(i.uv);\n    float4 base_t;\n    if (_693.fa_vt[0].z > 0.5)\n    {\n        float4 param = _693.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _724;\n        float2 param_3 = _728;\n        float param_4 = _693.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _724;\n        float2 param_9 = _728;\n        float4 param_10 = param_5;\n        float param_11 = _693.fa_vt[0].w;\n        float4 _770 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _724;\n        float2 param_13 = _728;\n        float4 param_14 = param_6;\n        float param_15 = _693.fa_vt[0].w;\n        float4 _781 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_770.xy, _770.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_781.xy, _781.zw)), float4(param_7));\n        if (_693.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _693.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_693.fa_env_horizon.w));\n    }\n    float param_19 = _693.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _840 = fa_tex_fix(param_21, param_22);\n    float4 _1948 = base_t;\n    _1948.x = _840.x;\n    _1948.y = _840.y;\n    _1948.z = _840.z;\n    base_t = _1948;\n    float4 _855 = (_1948 * _693.fa_base_color) * i.vertex_color;\n    float3 _1880 = i.world_normal;\n    float2 _1903 = float2(0.0);\n    if (_693.fa_maps.z > 0.5)\n    {\n        float2 _877 = dfdx(i.uv);\n        float2 _881 = dfdy(i.uv);\n        float4 normal_t;\n        if (_693.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _693.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _877;\n            float2 param_26 = _881;\n            float param_27 = _693.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _877;\n            float2 param_32 = _881;\n            float4 param_33 = param_28;\n            float param_34 = _693.fa_vt[1].w;\n            float4 _920 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _877;\n            float2 param_36 = _881;\n            float4 param_37 = param_29;\n            float param_38 = _693.fa_vt[1].w;\n            float4 _931 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_920.xy, _920.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_931.xy, _931.zw)), float4(param_30));\n            if (_693.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _693.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_693.fa_env_horizon.w));\n        }\n        float param_42 = _693.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _990 = fa_tex_fix(param_44, param_45);\n        float3 m = (_990 * 2.0) - float3(1.0);\n        bool _997 = _693.fa_layers_f.w > 0.5;\n        bool _1004;\n        if (_997)\n        {\n            _1004 = _693.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1004 = _997;\n        }\n        if (_1004)\n        {\n            _1903 = m.xy;\n        }\n        else\n        {\n            float3 _1013 = m;\n            float2 _1015 = _1013.xy * _693.fa_maps.x;\n            float3 _1957 = _1013;\n            _1957.x = _1015.x;\n            _1957.y = _1015.y;\n            m = _1957;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1957;\n            _1880 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1029 = dfdx(i.uv);\n    float2 _1033 = dfdy(i.uv);\n    float4 mrt;\n    if (_693.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _693.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1029;\n        float2 param_51 = _1033;\n        float param_52 = _693.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1029;\n        float2 param_57 = _1033;\n        float4 param_58 = param_53;\n        float param_59 = _693.fa_vt[2].w;\n        float4 _1072 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1029;\n        float2 param_61 = _1033;\n        float4 param_62 = param_54;\n        float param_63 = _693.fa_vt[2].w;\n        float4 _1083 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1072.xy, _1072.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1083.xy, _1083.zw)), float4(param_55));\n        if (_693.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _693.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_693.fa_env_horizon.w));\n    }\n    float param_67 = _693.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1141 = fa_tex_fix(param_69, param_70);\n    float4 _1961 = mrt;\n    _1961.x = _1141.x;\n    _1961.y = _1141.y;\n    _1961.z = _1141.z;\n    mrt = _1961;\n    float2 _1167 = dfdx(i.uv);\n    float2 _1171 = dfdy(i.uv);\n    float4 occ_t;\n    if (_693.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _693.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1167;\n        float2 param_74 = _1171;\n        float param_75 = _693.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1167;\n        float2 param_80 = _1171;\n        float4 param_81 = param_76;\n        float param_82 = _693.fa_vt[3].w;\n        float4 _1210 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1167;\n        float2 param_84 = _1171;\n        float4 param_85 = param_77;\n        float param_86 = _693.fa_vt[3].w;\n        float4 _1221 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1210.xy, _1210.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1221.xy, _1221.zw)), float4(param_78));\n        if (_693.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _693.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_693.fa_env_horizon.w));\n    }\n    float param_90 = _693.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1281 = fa_tex_fix(param_92, param_93);\n    float2 _1293 = dfdx(i.uv);\n    float2 _1297 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_693.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _693.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1293;\n        float2 param_97 = _1297;\n        float param_98 = _693.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1293;\n        float2 param_103 = _1297;\n        float4 param_104 = param_99;\n        float param_105 = _693.fa_vt[4].w;\n        float4 _1336 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1293;\n        float2 param_107 = _1297;\n        float4 param_108 = param_100;\n        float param_109 = _693.fa_vt[4].w;\n        float4 _1347 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1336.xy, _1336.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1347.xy, _1347.zw)), float4(param_101));\n        if (_693.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _693.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_693.fa_env_horizon.w));\n    }\n    if (_693.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _693.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1417 = fa_tex_fix(param_115, param_116);\n    float _1885 = _693.fa_layers_a.x;\n    float _1886 = _693.fa_layers_a.y;\n    float _1889 = _693.fa_layers_a.z;\n    float _1888 = _693.fa_layers_b.w;\n    float _1891 = _693.fa_layers_c.x;\n    if (_693.fa_layers_c.z > 0.5)\n    {\n        if (mod(_693.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1885 *= _1281.y;\n            _1886 *= _1281.z;\n            _1888 *= occ_t.w;\n        }\n        if (_693.fa_layers_c.z > 1.5)\n        {\n            _1889 *= mrt.x;\n            _1891 *= mrt.w;\n        }\n    }\n    return Surface{ _855.xyz, _855.w, _1880, fast::clamp(_693.fa_pbr.x * _1141.z, 0.0, 1.0), fast::clamp(_693.fa_pbr.y * _1141.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_693.fa_maps.y * (_1281.x - 1.0)), _693.fa_emissive.xyz + (_693.fa_model_emissive.xyz * _1417), _1885, _1886, _693.fa_layers_b.xyz, _1888, _1889, _693.fa_layers_a.w, _1891, _693.fa_layers_c.y, _693.fa_layers_d.xyz, _693.fa_tr_a.x, _693.fa_tr_a.y, _693.fa_tr_b.xyz, _693.fa_tr_a.z, _693.fa_layers_e.x, _693.fa_layers_e.y, _693.fa_layers_e.z, _693.fa_layers_f.xyz, _693.fa_layers_e.w, _1903 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _194)\n{\n    s.emission += ((tint.xyz * tint.w) * _194.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _693 [[buffer(1)]], constant fa_material& _194 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1751 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1751 = -_1751;\n    }\n    float2 param = in.fa_uv;\n    float2 _1585 = fa_retro_uv(param, _693, gl_FragCoord);\n    bool _1593 = _693.fa_stereo_px.x > 0.0;\n    bool _1601;\n    if (_1593)\n    {\n        _1601 = gl_FragCoord.x >= _693.fa_stereo_px.x;\n    }\n    else\n    {\n        _1601 = _1593;\n    }\n    float4 _1602;\n    if (_1601)\n    {\n        _1602 = _693.fa_camera_pos_r;\n    }\n    else\n    {\n        _1602 = _693.fa_camera_pos;\n    }\n    float3 _1615 = fast::normalize(_1602.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1751, in.fa_world_tangent, _1585, in.fa_vertex_color, _1615, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1751, in.fa_world_tangent, _1585, in.fa_vertex_color, _1615, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _693, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _194);\n    float3 _1630 = fast::normalize(param_3.normal);\n    float3 _1645 = fast::normalize(float3(dot(in.fa_pre_r0, _1630), dot(in.fa_pre_r1, _1630), dot(in.fa_pre_r2, _1630)));\n    float _1657 = _1645.z;\n    float2 e = _1645.xy / float2((abs(_1645.x) + abs(_1645.y)) + abs(_1657));\n    if (_1657 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1700 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1707;\n    if (_1700)\n    {\n        _1707 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1707 = _1700;\n    }\n    if (_1707)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_86",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_364",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_194",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _236 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_236 >> 16) & 255), float((_236 >> 8) & 255), float(_236 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _421;\n    if (h <= (-3))\n    {\n        _421 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _421 = h;\n    }\n    return _421;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _435)\n{\n    int param = int(_435.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _435, thread uint& gl_VertexIndex)\n{\n    int _444 = fa_morph_header(fa_anim_header, _435);\n    if (_444 < 0)\n    {\n        return;\n    }\n    int param = _444;\n    float4 _453 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _459 = min(int(_453.x), 64);\n    int _463 = int(_453.y);\n    int _468 = max(int(_453.z), 1);\n    int _472 = int(_453.w);\n    int _475 = _472 & 1;\n    int _476 = 1 + _475;\n    int _480 = _476 + ((_472 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _463)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _519;\n    for (int i = 0; i < _459; i++)\n    {\n        int param_1 = (_444 + 1) + (i >> 1);\n        float4 _514 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _519 = _514.xy;\n        }\n        else\n        {\n            _519 = _514.zw;\n        }\n        int _537 = ((int(_519.x) * _463) + int(gl_VertexIndex)) * _480;\n        int param_2 = _537;\n        int param_3 = _468;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _519.y);\n        if (shading)\n        {\n            if (_475 != 0)\n            {\n                int param_4 = _537 + 1;\n                int param_5 = _468;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _519.y);\n            }\n            if ((_472 & 2) != 0)\n            {\n                int param_6 = _537 + _476;\n                int param_7 = _468;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _519.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _596 = tangent;\n    float3 _598 = _596.xyz + dt;\n    tangent.x = _598.x;\n    tangent.y = _598.y;\n    tangent.z = _598.z;\n    bool _612;\n    if (shading)\n    {\n        _612 = int(_435.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _612 = shading;\n    }\n    if (_612)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_472 & 2) != 0)\n        {\n            float4 _628 = tangent;\n            float4 _630 = tangent;\n            float4 _635 = tangent;\n            float3 _637 = _635.xyz * rsqrt(fast::max(dot(_628.xyz, _630.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _637.x;\n            tangent.y = _637.y;\n            tangent.z = _637.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _435, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _435, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _130)\n{\n    return _130.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _130)\n{\n    float3 _301 = cross(model[1].xyz, model[2].xyz);\n    float _305 = (dot(model[0].xyz, _301) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_301 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _305, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _305), texcoord0 * _130.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _130, thread uint& gl_InstanceIndex)\n{\n    bool _138 = _130.fa_stereo.x > 0.5;\n    bool _148;\n    if (_138)\n    {\n        _148 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _148 = _138;\n    }\n    float4x4 _150;\n    if (_148)\n    {\n        _150 = _130.fa_view_proj_r;\n    }\n    else\n    {\n        _150 = _130.fa_view_proj;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _130)\n{\n    bool _166 = _130.fa_retro.x > 0.0;\n    bool _173;\n    if (_166)\n    {\n        _173 = p.w > 0.0;\n    }\n    else\n    {\n        _173 = _166;\n    }\n    if (_173)\n    {\n        float2 _186 = float2(_130.fa_retro.x * _130.fa_retro.y, _130.fa_retro.x) * 0.5;\n        float4 _187 = p;\n        float _190 = p.w;\n        float _201 = p.w;\n        float2 _202 = (floor(((_187.xy / float2(_190)) * _186) + float2(0.5)) / _186) * _201;\n        p.x = _202.x;\n        p.y = _202.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _130)\n{\n    float2 _214;\n    if (_130.fa_retro.z > 0.5)\n    {\n        _214 = uv * p.w;\n    }\n    else\n    {\n        _214 = uv;\n    }\n    return _214;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _664 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _669 = min(int(_664.x), 64);\n    int _673 = int(_664.y);\n    int _678 = max(int(_664.z), 1);\n    int _682 = int(_664.w);\n    int _690 = (1 + (_682 & 1)) + ((_682 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _673)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _721;\n    for (int i = 0; i < _669; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _716 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _721 = _716.xy;\n        }\n        else\n        {\n            _721 = _716.zw;\n        }\n        int param_2 = ((int(_721.x) * _673) + int(gl_VertexIndex)) * _690;\n        int param_3 = _678;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _721.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _435, thread uint& gl_VertexIndex)\n{\n    int _757 = int(_435.fa_skin_info.z);\n    int hp = _757;\n    int _760;\n    if (_757 == (-2))\n    {\n        _760 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _760 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _760;\n    if (_760 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _435);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _435, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _435, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _130, thread uint& gl_InstanceIndex, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _435, thread uint& gl_VertexIndex, constant fa_vel_params& _872, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _876;\n    if (has_prev)\n    {\n        _876 = _872.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _876 = has_prev;\n    }\n    fa_vtime = fa_time_now(_130);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _891 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _130);\n    float3 _1179 = _891.world_pos;\n    float2 _1182 = _891.uv;\n    VertexData param_6 = _891;\n    vertex0(param_6, raise);\n    _1179 = param_6.world_pos;\n    _1182 = param_6.uv;\n    float4 _905 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _923 = fa_view_proj_eye(_130, gl_InstanceIndex) * _905;\n    float4 clip = _923;\n    float4 param_7 = _923;\n    float4 _929 = fa_retro_snap(param_7, _130);\n    clip = _929;\n    float2 param_8 = _1182;\n    float4 param_9 = _929;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _130);\n    fa_pre_depth = -(_130.fa_light_vp * float4(_1179, 1.0)).z;\n    fa_pre_r0 = float3(_130.fa_light_vp[0].x, _130.fa_light_vp[1].x, _130.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_130.fa_light_vp[0].y, _130.fa_light_vp[1].y, _130.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_130.fa_light_vp[0].z, _130.fa_light_vp[1].z, _130.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_876)\n    {\n        fa_vtime.x = _872.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _435, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _130);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_872.fa_vel_vp * _905).xyw);\n        fa_vel_prev = float3((_872.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _130 [[buffer(0)]], constant fa_vel_params& _872 [[buffer(2)]], constant fa_skin& _435 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _435, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _130, gl_InstanceIndex, raise, fa_pal_tex, fa_pal_smp, fa_morph_tex, _435, gl_VertexIndex, _872, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_127",
            "msl_buffer_n": 0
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_845",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_194",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _390 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _390) & 65535u);\n    return float((weights[i >> 1] >> _390) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_424.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _436 = int(_424.fa_skin_layout.x);\n    if (_436 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _453 = as_type<float>(weights[i]);\n            int _466 = base + ((int(joints[i]) + ((_453 < 0.0) ? 256 : 0)) * 3);\n            float _469 = abs(_453);\n            int param = _466;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _469);\n            int param_1 = _466 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _469);\n            int param_2 = _466 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _469);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _436)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _520 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_520 == 0.0)\n            {\n                break;\n            }\n            int _531 = base + (param_6 * 3);\n            total += _520;\n            int param_7 = _531;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _520);\n            int param_8 = _531 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _520);\n            int param_9 = _531 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _520);\n        }\n        if ((_436 < 8) && (total > 0.0))\n        {\n            float4 _569 = float4(total);\n            r0 /= _569;\n            r1 /= _569;\n            r2 /= _569;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _289 = cross(model[1].xyz, model[2].xyz);\n    float _293 = (dot(model[0].xyz, _289) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_289 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _293, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _293), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _126 = _119.fa_stereo.x > 0.5;\n    bool _136;\n    if (_126)\n    {\n        _136 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119.fa_view_proj;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _154 = _119.fa_retro.x > 0.0;\n    bool _161;\n    if (_154)\n    {\n        _161 = p.w > 0.0;\n    }\n    else\n    {\n        _161 = _154;\n    }\n    if (_161)\n    {\n        float2 _174 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        float2 _190 = (floor(((_175.xy / float2(_178)) * _174) + float2(0.5)) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _202;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_424.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _654 = int(_424.fa_skin_layout.x);\n    if (_654 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _671 = as_type<float>(weights[i]);\n            int _683 = base + ((int(joints[i]) + ((_671 < 0.0) ? 256 : 0)) * 3);\n            float _686 = abs(_671);\n            int param = _683;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _686);\n            int param_1 = _683 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _686);\n            int param_2 = _683 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _686);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _654)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _737 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_737 == 0.0)\n            {\n                break;\n            }\n            int _748 = base + (param_6 * 3);\n            total += _737;\n            int param_7 = _748;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _737);\n            int param_8 = _748 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _737);\n            int param_9 = _748 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _737);\n        }\n        if ((_654 < 8) && (total > 0.0))\n        {\n            float4 _786 = float4(total);\n            r0 /= _786;\n            r1 /= _786;\n            r2 /= _786;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1113 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _424, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1113;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, thread float& raise, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _904, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _908;\n    if (has_prev)\n    {\n        _908 = _904.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _908 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _923 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1215 = _923.world_pos;\n    float2 _1218 = _923.uv;\n    VertexData param_6 = _923;\n    vertex0(param_6, raise);\n    _1215 = param_6.world_pos;\n    _1218 = param_6.uv;\n    float4 _937 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _955 = fa_view_proj_eye(_119, gl_InstanceIndex) * _937;\n    float4 clip = _955;\n    float4 param_7 = _955;\n    float4 _961 = fa_retro_snap(param_7, _119);\n    clip = _961;\n    float2 param_8 = _1218;\n    float4 param_9 = _961;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _119);\n    fa_pre_depth = -(_119.fa_light_vp * float4(_1215, 1.0)).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_908)\n    {\n        fa_vtime.x = _904.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _424, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _119);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_904.fa_vel_vp * _937).xyw);\n        fa_vel_prev = float3((_904.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _904 [[buffer(2)]], constant fa_skin& _424 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1173 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _424);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1173;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _119, gl_InstanceIndex, raise, fa_pal_smp, _424, fa_prev_pal_tex, _904, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 15,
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
            "inst_name": "_396",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_876",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_194",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _259 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_259 >> 16) & 255), float((_259 >> 8) & 255), float(_259 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _907;\n    if (h <= (-3))\n    {\n        _907 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _907 = h;\n    }\n    return _907;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _459)\n{\n    int param = int(_459.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _459, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _927 = fa_morph_header(fa_anim_header, _459);\n    if (_927 < 0)\n    {\n        return;\n    }\n    int param = _927;\n    float4 _936 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _942 = min(int(_936.x), 64);\n    int _946 = int(_936.y);\n    int _951 = max(int(_936.z), 1);\n    int _955 = int(_936.w);\n    int _958 = _955 & 1;\n    int _959 = 1 + _958;\n    int _963 = _959 + ((_955 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _946)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1002;\n    for (int i = 0; i < _942; i++)\n    {\n        int param_1 = (_927 + 1) + (i >> 1);\n        float4 _997 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1002 = _997.xy;\n        }\n        else\n        {\n            _1002 = _997.zw;\n        }\n        int _1020 = ((int(_1002.x) * _946) + int(gl_VertexIndex)) * _963;\n        int param_2 = _1020;\n        int param_3 = _951;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1002.y);\n        if (shading)\n        {\n            if (_958 != 0)\n            {\n                int param_4 = _1020 + 1;\n                int param_5 = _951;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1002.y);\n            }\n            if ((_955 & 2) != 0)\n            {\n                int param_6 = _1020 + _959;\n                int param_7 = _951;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1002.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1079 = tangent;\n    float3 _1081 = _1079.xyz + dt;\n    tangent.x = _1081.x;\n    tangent.y = _1081.y;\n    tangent.z = _1081.z;\n    bool _1095;\n    if (shading)\n    {\n        _1095 = int(_459.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1095 = shading;\n    }\n    if (_1095)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_955 & 2) != 0)\n        {\n            float4 _1111 = tangent;\n            float4 _1113 = tangent;\n            float4 _1118 = tangent;\n            float3 _1120 = _1118.xyz * rsqrt(fast::max(dot(_1111.xyz, _1113.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1120.x;\n            tangent.y = _1120.y;\n            tangent.z = _1120.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _459, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _459, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _425 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _425) & 65535u);\n    return float((weights[i >> 1] >> _425) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _459)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_459.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _471 = int(_459.fa_skin_layout.x);\n    if (_471 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _488 = as_type<float>(weights[i]);\n            int _501 = base + ((int(joints[i]) + ((_488 < 0.0) ? 256 : 0)) * 3);\n            float _504 = abs(_488);\n            int param = _501;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _504);\n            int param_1 = _501 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _504);\n            int param_2 = _501 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _504);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _471)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _555);\n        }\n        if ((_471 < 8) && (total > 0.0))\n        {\n            float4 _604 = float4(total);\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _154)\n{\n    return _154.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _154)\n{\n    float3 _324 = cross(model[1].xyz, model[2].xyz);\n    float _328 = (dot(model[0].xyz, _324) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_324 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _328, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _328), texcoord0 * _154.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _154, thread uint& gl_InstanceIndex)\n{\n    bool _161 = _154.fa_stereo.x > 0.5;\n    bool _171;\n    if (_161)\n    {\n        _171 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _171 = _161;\n    }\n    float4x4 _173;\n    if (_171)\n    {\n        _173 = _154.fa_view_proj_r;\n    }\n    else\n    {\n        _173 = _154.fa_view_proj;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _154)\n{\n    bool _189 = _154.fa_retro.x > 0.0;\n    bool _196;\n    if (_189)\n    {\n        _196 = p.w > 0.0;\n    }\n    else\n    {\n        _196 = _189;\n    }\n    if (_196)\n    {\n        float2 _209 = float2(_154.fa_retro.x * _154.fa_retro.y, _154.fa_retro.x) * 0.5;\n        float4 _210 = p;\n        float _213 = p.w;\n        float _224 = p.w;\n        float2 _225 = (floor(((_210.xy / float2(_213)) * _209) + float2(0.5)) / _209) * _224;\n        p.x = _225.x;\n        p.y = _225.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _154)\n{\n    float2 _237;\n    if (_154.fa_retro.z > 0.5)\n    {\n        _237 = uv * p.w;\n    }\n    else\n    {\n        _237 = uv;\n    }\n    return _237;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _459, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_459.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _689 = int(_459.fa_skin_layout.x);\n    if (_689 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _706 = as_type<float>(weights[i]);\n            int _718 = base + ((int(joints[i]) + ((_706 < 0.0) ? 256 : 0)) * 3);\n            float _721 = abs(_706);\n            int param = _718;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _721);\n            int param_1 = _718 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _721);\n            int param_2 = _718 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _721);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _689)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _772 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_772 == 0.0)\n            {\n                break;\n            }\n            int _783 = base + (param_6 * 3);\n            total += _772;\n            int param_7 = _783;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _772);\n            int param_8 = _783 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _772);\n            int param_9 = _783 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _772);\n        }\n        if ((_689 < 8) && (total > 0.0))\n        {\n            float4 _821 = float4(total);\n            r0 /= _821;\n            r1 /= _821;\n            r2 /= _821;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1147 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1152 = min(int(_1147.x), 64);\n    int _1156 = int(_1147.y);\n    int _1161 = max(int(_1147.z), 1);\n    int _1165 = int(_1147.w);\n    int _1173 = (1 + (_1165 & 1)) + ((_1165 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1156)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1204;\n    for (int i = 0; i < _1152; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1199 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1204 = _1199.xy;\n        }\n        else\n        {\n            _1204 = _1199.zw;\n        }\n        int param_2 = ((int(_1204.x) * _1156) + int(gl_VertexIndex)) * _1173;\n        int param_3 = _1161;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1204.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _459, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1240 = int(_459.fa_skin_info.z);\n    int hp = _1240;\n    int _1243;\n    if (_1240 == (-2))\n    {\n        _1243 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1243 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1243;\n    if (_1243 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _459);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _459, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1558 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _459, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1558) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _459, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _154, thread uint& gl_InstanceIndex, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _459, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1350, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1354;\n    if (has_prev)\n    {\n        _1354 = _1350.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1354 = has_prev;\n    }\n    fa_vtime = fa_time_now(_154);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1369 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _154);\n    float3 _1681 = _1369.world_pos;\n    float2 _1684 = _1369.uv;\n    VertexData param_6 = _1369;\n    vertex0(param_6, raise);\n    _1681 = param_6.world_pos;\n    _1684 = param_6.uv;\n    float4 _1383 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1401 = fa_view_proj_eye(_154, gl_InstanceIndex) * _1383;\n    float4 clip = _1401;\n    float4 param_7 = _1401;\n    float4 _1407 = fa_retro_snap(param_7, _154);\n    clip = _1407;\n    float2 param_8 = _1684;\n    float4 param_9 = _1407;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _154);\n    fa_pre_depth = -(_154.fa_light_vp * float4(_1681, 1.0)).z;\n    fa_pre_r0 = float3(_154.fa_light_vp[0].x, _154.fa_light_vp[1].x, _154.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_154.fa_light_vp[0].y, _154.fa_light_vp[1].y, _154.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_154.fa_light_vp[0].z, _154.fa_light_vp[1].z, _154.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1354)\n    {\n        fa_vtime.x = _1350.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _459, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _154);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_1350.fa_vel_vp * _1383).xyw);\n        fa_vel_prev = float3((_1350.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _154 [[buffer(0)]], constant fa_vel_params& _1350 [[buffer(2)]], constant fa_skin& _459 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1567 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1567;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _459, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1567;\n    float4x4 _1643 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _459);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1643;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _154, gl_InstanceIndex, raise, fa_pal_tex, fa_pal_smp, _459, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1350, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 15,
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
            "inst_name": "_151",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_431",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1323",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_194",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _184)\n{\n    float3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * _184.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _184 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _184);\n    vertex0(param_6, raise);\n    out.gl_Position = _184.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_184",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _96 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_96 >> 16) & 255), float((_96 >> 8) & 255), float(_96 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _290;\n    if (h <= (-3))\n    {\n        _290 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _290 = h;\n    }\n    return _290;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _304)\n{\n    int param = int(_304.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _304, thread uint& gl_VertexIndex)\n{\n    int _314 = fa_morph_header(fa_anim_header, _304);\n    if (_314 < 0)\n    {\n        return;\n    }\n    int param = _314;\n    float4 _323 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _329 = min(int(_323.x), 64);\n    int _333 = int(_323.y);\n    int _338 = max(int(_323.z), 1);\n    int _342 = int(_323.w);\n    int _345 = _342 & 1;\n    int _346 = 1 + _345;\n    int _350 = _346 + ((_342 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _333)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _390;\n    for (int i = 0; i < _329; i++)\n    {\n        int param_1 = (_314 + 1) + (i >> 1);\n        float4 _385 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _390 = _385.xy;\n        }\n        else\n        {\n            _390 = _385.zw;\n        }\n        int _408 = ((int(_390.x) * _333) + int(gl_VertexIndex)) * _350;\n        int param_2 = _408;\n        int param_3 = _338;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _390.y);\n        if (shading)\n        {\n            if (_345 != 0)\n            {\n                int param_4 = _408 + 1;\n                int param_5 = _338;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _390.y);\n            }\n            if ((_342 & 2) != 0)\n            {\n                int param_6 = _408 + _346;\n                int param_7 = _338;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _390.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _467 = tangent;\n    float3 _469 = _467.xyz + dt;\n    tangent.x = _469.x;\n    tangent.y = _469.y;\n    tangent.z = _469.z;\n    bool _483;\n    if (shading)\n    {\n        _483 = int(_304.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _483 = shading;\n    }\n    if (_483)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_342 & 2) != 0)\n        {\n            float4 _499 = tangent;\n            float4 _501 = tangent;\n            float4 _506 = tangent;\n            float3 _508 = _506.xyz * rsqrt(fast::max(dot(_499.xyz, _501.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _508.x;\n            tangent.y = _508.y;\n            tangent.z = _508.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _304, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _304, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _218)\n{\n    float3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _165 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _165, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _165), texcoord0 * _218.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _218 [[buffer(0)]], constant fa_skin& _304 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _304, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _218);\n    vertex0(param_9, raise);\n    out.gl_Position = _218.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_218",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_304",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _256 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _256) & 65535u);\n    return float((weights[i >> 1] >> _256) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _290)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_290.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _304 = int(_290.fa_skin_layout.x);\n    if (_304 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _321 = as_type<float>(weights[i]);\n            int _334 = base + ((int(joints[i]) + ((_321 < 0.0) ? 256 : 0)) * 3);\n            float _337 = abs(_321);\n            int param = _334;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _337);\n            int param_1 = _334 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _337);\n            int param_2 = _334 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _337);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _304)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _388 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_388 == 0.0)\n            {\n                break;\n            }\n            int _399 = base + (param_6 * 3);\n            total += _388;\n            int param_7 = _399;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _388);\n            int param_8 = _399 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _388);\n            int param_9 = _399 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _388);\n        }\n        if ((_304 < 8) && (total > 0.0))\n        {\n            float4 _437 = float4(total);\n            r0 /= _437;\n            r1 /= _437;\n            r2 /= _437;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _82 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_82 >> 16) & 255), float((_82 >> 8) & 255), float(_82 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _203)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * _203.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _203 [[buffer(0)]], constant fa_skin& _290 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _573 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _290);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _573;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _203);\n    vertex0(param_9, raise);\n    out.gl_Position = _203.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_203",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_290",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _286 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _286) & 65535u);\n    return float((weights[i >> 1] >> _286) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _320)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_320.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _334 = int(_320.fa_skin_layout.x);\n    if (_334 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _351 = as_type<float>(weights[i]);\n            int _364 = base + ((int(joints[i]) + ((_351 < 0.0) ? 256 : 0)) * 3);\n            float _367 = abs(_351);\n            int param = _364;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _367);\n            int param_1 = _364 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _367);\n            int param_2 = _364 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _367);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _334)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _418 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_418 == 0.0)\n            {\n                break;\n            }\n            int _429 = base + (param_6 * 3);\n            total += _418;\n            int param_7 = _429;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _418);\n            int param_8 = _429 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _418);\n            int param_9 = _429 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _418);\n        }\n        if ((_334 < 8) && (total > 0.0))\n        {\n            float4 _467 = float4(total);\n            r0 /= _467;\n            r1 /= _467;\n            r2 /= _467;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _112 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_112 >> 16) & 255), float((_112 >> 8) & 255), float(_112 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _553;\n    if (h <= (-3))\n    {\n        _553 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _553 = h;\n    }\n    return _553;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _320)\n{\n    int param = int(_320.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _320, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _573 = fa_morph_header(fa_anim_header, _320);\n    if (_573 < 0)\n    {\n        return;\n    }\n    int param = _573;\n    float4 _582 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _588 = min(int(_582.x), 64);\n    int _592 = int(_582.y);\n    int _597 = max(int(_582.z), 1);\n    int _601 = int(_582.w);\n    int _604 = _601 & 1;\n    int _605 = 1 + _604;\n    int _609 = _605 + ((_601 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _592)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _649;\n    for (int i = 0; i < _588; i++)\n    {\n        int param_1 = (_573 + 1) + (i >> 1);\n        float4 _644 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _649 = _644.xy;\n        }\n        else\n        {\n            _649 = _644.zw;\n        }\n        int _667 = ((int(_649.x) * _592) + int(gl_VertexIndex)) * _609;\n        int param_2 = _667;\n        int param_3 = _597;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _649.y);\n        if (shading)\n        {\n            if (_604 != 0)\n            {\n                int param_4 = _667 + 1;\n                int param_5 = _597;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _649.y);\n            }\n            if ((_601 & 2) != 0)\n            {\n                int param_6 = _667 + _605;\n                int param_7 = _597;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _649.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _726 = tangent;\n    float3 _728 = _726.xyz + dt;\n    tangent.x = _728.x;\n    tangent.y = _728.y;\n    tangent.z = _728.z;\n    bool _742;\n    if (shading)\n    {\n        _742 = int(_320.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _742 = shading;\n    }\n    if (_742)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_601 & 2) != 0)\n        {\n            float4 _758 = tangent;\n            float4 _760 = tangent;\n            float4 _765 = tangent;\n            float3 _767 = _765.xyz * rsqrt(fast::max(dot(_758.xyz, _760.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _767.x;\n            tangent.y = _767.y;\n            tangent.z = _767.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _320, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _320, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _233)\n{\n    float3 _175 = cross(model[1].xyz, model[2].xyz);\n    float _180 = (dot(model[0].xyz, _175) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_175 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _180, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _180), texcoord0 * _233.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _233 [[buffer(0)]], constant fa_skin& _320 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _804 = int(in.fa_inst_m0.w);\n    fa_anim_header = _804;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = _804;\n    float4x4 _864 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _320);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _320, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _864;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _233);\n    vertex0(param_12, raise);\n    out.gl_Position = _233.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_233",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_320",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
