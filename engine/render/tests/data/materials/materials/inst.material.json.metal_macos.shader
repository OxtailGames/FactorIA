{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "25d57d17909e43ba030597c2dd2fe8fbe938a6d646e5b6356b4a837676b9a541",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _7070 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _976, thread float4& gl_FragCoord)\n{\n    float2 _10777;\n    if (_976.fa_retro_b.z > 0.5)\n    {\n        _10777 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10777 = uv;\n    }\n    return _10777;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1934 = _976.fa_cl_info.x < 0.0;\n    bool _1941;\n    if (!_1934)\n    {\n        _1941 = _976.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1941 = _1934;\n    }\n    bool _1949;\n    if (!_1941)\n    {\n        _1949 = _976.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1949 = _1941;\n    }\n    bool _1956;\n    if (!_1949)\n    {\n        _1956 = _976.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1956 = _1949;\n    }\n    bool _1963;\n    if (!_1956)\n    {\n        _1963 = _976.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1963 = _1956;\n    }\n    if (_1963)\n    {\n        return float4(0.0);\n    }\n    float4 _1973 = float4(world_pos, 1.0);\n    float _1979 = dot(_976.fa_cl_vpw, _1973);\n    if (!(_1979 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2001 = float2(dot(_976.fa_cl_vpx, _1973), dot(_976.fa_cl_vpy, _1973)) / float2(_1979);\n    int _2005 = int(_976.fa_cl_grid.x);\n    int _2009 = int(_976.fa_cl_grid.y);\n    int param = (int(_976.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_976.fa_cl_fwd.xyz, world_pos) + _976.fa_cl_fwd.w, _976.fa_cl_grid.w) / _976.fa_cl_grid.w) * _976.fa_cl_grid.z)), 0, int(_976.fa_cl_info.y) - 1) * _2009) + clamp(int(floor(((_2001.y * 0.5) + 0.5) * _976.fa_cl_grid.y)), 0, _2009 - 1)) * _2005)) + clamp(int(floor(((_2001.x * 0.5) + 0.5) * _976.fa_cl_grid.x)), 0, _2005 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2085 = fa_cluster_texel(param, _976, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2085.x), int(_2085.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9074 = dot(_976.fa_ct_fwd.xyz, world_pos) + _976.fa_ct_fwd.w;\n    float _9077 = fwidth(_9074);\n    bool _9080 = _976.fa_ct_b.y > 0.5;\n    bool _9087;\n    if (!_9080)\n    {\n        _9087 = _976.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9087 = _9080;\n    }\n    if (_9087)\n    {\n        fa_rt_slope = fast::min(1.5 * _9077, 0.100000001490116119384765625 * _9074);\n    }\n    fa_cl_ndir = int(_976.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9102 = fa_cluster_lookup(param, _976, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _9102.x;\n    fa_cl_local = _9102.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10347;\n    if (info.x < 0.0)\n    {\n        _10347 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10347 = info.x;\n    }\n    int _10358 = int(_10347);\n    int param = _10358 + (level0 >> 1);\n    float4 _10365 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _10370;\n    if ((level0 & 1) == 0)\n    {\n        _10370 = _10365.xy;\n    }\n    else\n    {\n        _10370 = _10365.zw;\n    }\n    float2 _10388 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10391 = fract(uv);\n    float2 _10405 = fast::min(floor((_10391 * _10388) * float2(0.0078125)), ceil(_10388 * float2(0.0078125)) - float2(1.0));\n    int _10421 = (int(_10370.x) + (int(_10405.y) * int(_10370.y))) + int(_10405.x);\n    int param_1 = (_10358 + 8) + (_10421 >> 2);\n    float4 _10429 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10432 = _10421 & 3;\n    float _10436;\n    if (_10432 == 0)\n    {\n        _10436 = _10429.x;\n    }\n    else\n    {\n        float _10444;\n        if (_10432 == 1)\n        {\n            _10444 = _10429.y;\n        }\n        else\n        {\n            float _10452;\n            if (_10432 == 2)\n            {\n                _10452 = _10429.z;\n            }\n            else\n            {\n                _10452 = _10429.w;\n            }\n            _10444 = _10452;\n        }\n        _10436 = _10444;\n    }\n    float _10466 = fast::max(_10436 - 1.0, 0.0);\n    float _10471 = floor(_10466 * 0.000244140625);\n    float _10476 = _10466 - (_10471 * 4096.0);\n    float _10480 = floor(_10476 * 0.015625);\n    float2 _10496 = fast::max(floor(info.yz * exp2(-_10471)), float2(1.0));\n    return float4((((float2(_10476 - (_10480 * 64.0), _10480) * 136.0) + float2(4.0)) + fast::clamp((_10391 * _10496) - (fast::min(floor(_10405 * exp2(float(level0) - _10471)), ceil(_10496 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10496 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _10549 = dx * info.yz;\n    float2 _10554 = dy * info.yz;\n    float _10558 = dot(_10549, _10549);\n    float _10562 = dot(_10554, _10554);\n    float _10583 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10592 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10558, _10562), fast::max(_10558, _10562) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10583);\n    float _10595 = floor(_10592);\n    weight = _10592 - _10595;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10595);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10595 + 1.0, _10583));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10622 = dx * tap.zw;\n    float2 _10627 = dy * tap.zw;\n    float _10635 = fast::max(length(_10622), length(_10627)) * side;\n    float _10639;\n    if (_10635 > 4.0)\n    {\n        _10639 = 4.0 / _10635;\n    }\n    else\n    {\n        _10639 = 1.0;\n    }\n    return float4(_10622 * _10639, _10627 * _10639);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10681 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10687 = fast::min(_10681, float2(128.0) - _10681);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10687.x, _10687.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10761 = fa_linear_to_srgb(param);\n        c = _10761;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10769 = fa_srgb_to_linear(param_1);\n            c = _10769;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _783;\n    if (bool(i.front_facing))\n    {\n        _783 = i.world_normal;\n    }\n    else\n    {\n        _783 = -i.world_normal;\n    }\n    float3 _807 = fast::normalize(i.world_tangent.xyz - (_783 * dot(_783, i.world_tangent.xyz)));\n    float3 _834 = fast::normalize(((_807 * m.x) + ((cross(_783, _807) * i.world_tangent.w) * m.y)) + (_783 * m.z));\n    float3 _837;\n    if (bool(i.front_facing))\n    {\n        _837 = _834;\n    }\n    else\n    {\n        _837 = -_834;\n    }\n    return _837;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10906 = dfdx(i.uv);\n    float2 _10910 = dfdy(i.uv);\n    float4 base_t;\n    if (_976.fa_vt[0].z > 0.5)\n    {\n        float4 param = _976.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10906;\n        float2 param_3 = _10910;\n        float param_4 = _976.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10906;\n        float2 param_9 = _10910;\n        float4 param_10 = param_5;\n        float param_11 = _976.fa_vt[0].w;\n        float4 _10950 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10906;\n        float2 param_13 = _10910;\n        float4 param_14 = param_6;\n        float param_15 = _976.fa_vt[0].w;\n        float4 _10961 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10950.xy, _10950.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10961.xy, _10961.zw)), float4(param_7));\n        if (_976.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _976.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_976.fa_env_horizon.w));\n    }\n    float param_19 = _976.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11020 = fa_tex_fix(param_21, param_22);\n    float4 _17039 = base_t;\n    _17039.x = _11020.x;\n    _17039.y = _11020.y;\n    _17039.z = _11020.z;\n    base_t = _17039;\n    float4 _11034 = (_17039 * _976.fa_base_color) * i.vertex_color;\n    float3 _16687 = i.world_normal;\n    float2 _16710 = float2(0.0);\n    if (_976.fa_maps.z > 0.5)\n    {\n        float2 _11054 = dfdx(i.uv);\n        float2 _11058 = dfdy(i.uv);\n        float4 normal_t;\n        if (_976.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _976.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11054;\n            float2 param_26 = _11058;\n            float param_27 = _976.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _11054;\n            float2 param_32 = _11058;\n            float4 param_33 = param_28;\n            float param_34 = _976.fa_vt[1].w;\n            float4 _11097 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11054;\n            float2 param_36 = _11058;\n            float4 param_37 = param_29;\n            float param_38 = _976.fa_vt[1].w;\n            float4 _11108 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11097.xy, _11097.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11108.xy, _11108.zw)), float4(param_30));\n            if (_976.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _976.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_976.fa_env_horizon.w));\n        }\n        float param_42 = _976.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11167 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11167 * 2.0) - float3(1.0);\n        bool _11174 = _976.fa_layers_f.w > 0.5;\n        bool _11181;\n        if (_11174)\n        {\n            _11181 = _976.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11181 = _11174;\n        }\n        if (_11181)\n        {\n            _16710 = m.xy;\n        }\n        else\n        {\n            float3 _11190 = m;\n            float2 _11192 = _11190.xy * _976.fa_maps.x;\n            float3 _17048 = _11190;\n            _17048.x = _11192.x;\n            _17048.y = _11192.y;\n            m = _17048;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17048;\n            _16687 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11206 = dfdx(i.uv);\n    float2 _11210 = dfdy(i.uv);\n    float4 mrt;\n    if (_976.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _976.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11206;\n        float2 param_51 = _11210;\n        float param_52 = _976.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _11206;\n        float2 param_57 = _11210;\n        float4 param_58 = param_53;\n        float param_59 = _976.fa_vt[2].w;\n        float4 _11249 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11206;\n        float2 param_61 = _11210;\n        float4 param_62 = param_54;\n        float param_63 = _976.fa_vt[2].w;\n        float4 _11260 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11249.xy, _11249.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11260.xy, _11260.zw)), float4(param_55));\n        if (_976.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _976.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_976.fa_env_horizon.w));\n    }\n    float param_67 = _976.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11318 = fa_tex_fix(param_69, param_70);\n    float4 _17052 = mrt;\n    _17052.x = _11318.x;\n    _17052.y = _11318.y;\n    _17052.z = _11318.z;\n    mrt = _17052;\n    float2 _11342 = dfdx(i.uv);\n    float2 _11346 = dfdy(i.uv);\n    float4 occ_t;\n    if (_976.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _976.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11342;\n        float2 param_74 = _11346;\n        float param_75 = _976.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _11342;\n        float2 param_80 = _11346;\n        float4 param_81 = param_76;\n        float param_82 = _976.fa_vt[3].w;\n        float4 _11385 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11342;\n        float2 param_84 = _11346;\n        float4 param_85 = param_77;\n        float param_86 = _976.fa_vt[3].w;\n        float4 _11396 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11385.xy, _11385.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11396.xy, _11396.zw)), float4(param_78));\n        if (_976.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _976.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_976.fa_env_horizon.w));\n    }\n    float param_90 = _976.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11455 = fa_tex_fix(param_92, param_93);\n    float2 _11467 = dfdx(i.uv);\n    float2 _11471 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_976.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _976.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11467;\n        float2 param_97 = _11471;\n        float param_98 = _976.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _11467;\n        float2 param_103 = _11471;\n        float4 param_104 = param_99;\n        float param_105 = _976.fa_vt[4].w;\n        float4 _11510 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11467;\n        float2 param_107 = _11471;\n        float4 param_108 = param_100;\n        float param_109 = _976.fa_vt[4].w;\n        float4 _11521 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11510.xy, _11510.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11521.xy, _11521.zw)), float4(param_101));\n        if (_976.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _976.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_976.fa_env_horizon.w));\n    }\n    if (_976.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _976.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11591 = fa_tex_fix(param_115, param_116);\n    float _16692 = _976.fa_layers_a.x;\n    float _16693 = _976.fa_layers_a.y;\n    float _16696 = _976.fa_layers_a.z;\n    float _16695 = _976.fa_layers_b.w;\n    float _16698 = _976.fa_layers_c.x;\n    if (_976.fa_layers_c.z > 0.5)\n    {\n        if (mod(_976.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _16692 *= _11455.y;\n            _16693 *= _11455.z;\n            _16695 *= occ_t.w;\n        }\n        if (_976.fa_layers_c.z > 1.5)\n        {\n            _16696 *= mrt.x;\n            _16698 *= mrt.w;\n        }\n    }\n    return Surface{ _11034.xyz, _11034.w, _16687, fast::clamp(_976.fa_pbr.x * _11318.z, 0.0, 1.0), fast::clamp(_976.fa_pbr.y * _11318.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_976.fa_maps.y * (_11455.x - 1.0)), _976.fa_emissive.xyz + (_976.fa_model_emissive.xyz * _11591), _16692, _16693, _976.fa_layers_b.xyz, _16695, _16696, _976.fa_layers_a.w, _16698, _976.fa_layers_c.y, _976.fa_layers_d.xyz, _976.fa_tr_a.x, _976.fa_tr_a.y, _976.fa_tr_b.xyz, _976.fa_tr_a.z, _976.fa_layers_e.x, _976.fa_layers_e.y, _976.fa_layers_e.z, _976.fa_layers_f.xyz, _976.fa_layers_e.w, _16710 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _10323)\n{\n    s.emission += ((tint.xyz * tint.w) * _10323.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14485 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _14490;\n    if ((level0 & 1) == 0)\n    {\n        _14490 = _14485.xy;\n    }\n    else\n    {\n        _14490 = _14485.zw;\n    }\n    float2 _14508 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14522 = fast::min(floor((uv * _14508) * float2(0.0078125)), ceil(_14508 * float2(0.0078125)) - float2(1.0));\n    int _14538 = (int(_14490.x) + (int(_14522.y) * int(_14490.y))) + int(_14522.x);\n    int param_1 = (base_levels + 8) + (_14538 >> 2);\n    float4 _14546 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _14549 = _14538 & 3;\n    float _14553;\n    if (_14549 == 0)\n    {\n        _14553 = _14546.x;\n    }\n    else\n    {\n        float _14561;\n        if (_14549 == 1)\n        {\n            _14561 = _14546.y;\n        }\n        else\n        {\n            float _14569;\n            if (_14549 == 2)\n            {\n                _14569 = _14546.z;\n            }\n            else\n            {\n                _14569 = _14546.w;\n            }\n            _14561 = _14569;\n        }\n        _14553 = _14561;\n    }\n    float _14583 = fast::max(_14553 - 1.0, 0.0);\n    float _14587 = floor(_14583 * 0.000244140625);\n    float _14592 = _14583 - (_14587 * 4096.0);\n    float _14596 = floor(_14592 * 0.015625);\n    float2 _14612 = fast::max(floor(g0.yz * exp2(-_14587)), float2(1.0));\n    return float4(((float2(_14592 - (_14596 * 64.0), _14596) * 136.0) + float2(4.0)) + fast::clamp((uv * _14612) - (fast::min(floor(_14522 * exp2(float(level0) - _14587)), ceil(_14612 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14612);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _14659 = int(_976.fa_retro_b.w + 0.5);\n    int param = _14659 - 1;\n    float4 _14664 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = _14659;\n    float4 _14669 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _14659 + 1;\n    float4 _14674 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = _14659 + 2;\n    float4 _14679 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    int param_4 = _14659 + 3;\n    float4 _14684 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _14659 + 4;\n    float4 _14689 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    float4 _14695 = float4(world, 1.0);\n    float _14702 = dot(_14669, _14695);\n    float3 _14709 = dfdx(world);\n    float3 _14712 = dfdy(world);\n    float2 _14717 = _14684.xy;\n    float2 _14720 = (float3(dot(_14664, _14695), _14702, dot(_14674, _14695)).xz * _14717) + float2(0.5);\n    bool _14724 = any(_14720 < float2(0.0));\n    bool _14731;\n    if (!_14724)\n    {\n        _14731 = any(_14720 > float2(1.0));\n    }\n    else\n    {\n        _14731 = _14724;\n    }\n    if (_14731)\n    {\n        return;\n    }\n    float3 _14737 = _14664.xyz;\n    float3 _14741 = _14674.xyz;\n    float2 _14749 = _14679.yz;\n    float2 _14750 = (float2(dot(_14737, _14709), dot(_14741, _14709)) * _14717) * _14749;\n    float2 _14766 = (float2(dot(_14737, _14712), dot(_14741, _14712)) * _14717) * _14749;\n    float _14770 = dot(_14750, _14750);\n    float _14774 = dot(_14766, _14766);\n    float4 param_6 = _14679;\n    int param_7 = int(_14679.x + 0.5);\n    float2 param_8 = _14720;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_14770, _14774), fast::max(_14770, _14774) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _14684.z - 1.0));\n    float4 _14807 = fa_ground_page(param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp);\n    float2 _14812 = _14807.xy - float2(0.5);\n    float2 _14815 = floor(_14812);\n    int2 _14816 = int2(_14815);\n    float2 _14827 = _14812 - _14815;\n    float4 _14834 = fa_emissive_tex.read(uint2(_14816), 0);\n    float4 _14842 = fa_emissive_tex.read(uint2((_14816 + int2(1, 0))), 0);\n    float4 _14850 = fa_emissive_tex.read(uint2((_14816 + int2(0, 1))), 0);\n    float4 _14858 = fa_emissive_tex.read(uint2((_14816 + int2(1))), 0);\n    int2 _14865 = _14816 + int2(int(_14679.w + 0.5), 0);\n    float4 _14867 = fa_emissive_tex.read(uint2(_14865), 0);\n    float4 _14877 = fa_emissive_tex.read(uint2((_14865 + int2(1, 0))), 0);\n    float4 _14887 = fa_emissive_tex.read(uint2((_14865 + int2(0, 1))), 0);\n    float4 _14897 = fa_emissive_tex.read(uint2((_14865 + int2(1))), 0);\n    float _14908 = ((_14834.w * 65280.0) + (_14867.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14917 = ((_14842.w * 65280.0) + (_14877.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14926 = ((_14850.w * 65280.0) + (_14887.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14935 = ((_14858.w * 65280.0) + (_14897.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14942 = _14827.x;\n    float _14950 = _14827.y;\n    float _14953 = _14689.y;\n    float _14968 = 1.0 - smoothstep(0.0, _976.fa_leaf_b.w, (_14702 - (_14689.x + (mix(mix(_14908, _14917, _14942), mix(_14926, _14935, _14942), _14950) * _14953))) * _14689.z);\n    if (_14968 <= 0.0)\n    {\n        return;\n    }\n    float4 _14979 = float4(_14942);\n    float4 _14989 = float4(_14950);\n    float4 _14990 = mix(mix(_14834, _14842, _14979), mix(_14850, _14858, _14979), _14989);\n    float4 _15007 = mix(mix(_14867, _14877, _14979), mix(_14887, _14897, _14979), _14989);\n    float2 _15017 = float2(1.0) / fast::max(_14717 * _14807.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15055 = (_15007.xy * 2.0) - float2(1.0);\n    float3 _15075 = (fast::normalize(float3(-((mix(_14917 - _14908, _14935 - _14926, _14950) * _14953) / _15017.x), 1.0, -((mix(_14926 - _14908, _14935 - _14917, _14942) * _14953) / _15017.y))) * sqrt(fast::max(1.0 - dot(_15055, _15055), 0.0))) + float3(_15055.x, 0.0, _15055.y);\n    float3 _15100;\n    if (_14684.w > 0.5)\n    {\n        float3 param_10 = _14990.xyz;\n        float param_11 = 1.0;\n        float3 _15107 = fa_tex_fix(param_10, param_11);\n        _15100 = _15107;\n    }\n    else\n    {\n        _15100 = _14990.xyz;\n    }\n    float3 _15113 = float3(_14968);\n    s.albedo = mix(s.albedo, _15100, _15113);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_14737 * _15075.x) + (_14669.xyz * _15075.y)) + (_14741 * _15075.z)), _15113));\n    s.roughness = mix(s.roughness, _15007.z, _14968);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2165 = rect.zw - rect.xy;\n    float2 _2169 = _2165 * atlas;\n    float2 _2173 = ddx * _2169;\n    float2 _2177 = ddy * _2169;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2165)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2173, _2173), dot(_2177, _2177)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2210 = _976.fa_counts.y < 0.5;\n    bool _2217;\n    if (!_2210)\n    {\n        _2217 = _976.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2217 = _2210;\n    }\n    if (_2217)\n    {\n        return;\n    }\n    float3 _2223 = dfdx(world_pos);\n    float3 _2226 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2230 = fa_cluster_texel(param, _976, fa_light_tex, fa_shadow_smp);\n    int _2234 = int(_2230.w);\n    if (_2234 < 1)\n    {\n        return;\n    }\n    int _2244 = int(_976.fa_counts.y + 0.5);\n    int param_1 = _2244;\n    float4 _2248 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2251 = _2248.yz;\n    int _2255 = int(_2248.w);\n    int param_2 = _2244 + 1;\n    float4 _2260 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2261 = _2260.x;\n    int _2267 = int(_976.fa_counts.w + 0.5) - 1;\n    int _2271 = int(_2230.z);\n    float3 _2536;\n    for (int k = 0; k < _2234; k++)\n    {\n        int _2284 = _2271 + k;\n        int param_3 = _2255 + (_2284 >> 2);\n        int _2301 = (_2244 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2284 & 3]) * 7);\n        int param_4 = _2301 + 6;\n        float4 _2306 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2306.w + 0.5) >> _2267) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2301;\n        float4 _2321 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2301 + 1;\n        float4 _2326 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2301 + 2;\n        float4 _2331 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2334 = _2321.xyz;\n        float _2339 = dot(_2334, world_pos) + _2321.w;\n        float3 _2341 = _2326.xyz;\n        float _2346 = dot(_2341, world_pos) + _2326.w;\n        float3 _2348 = _2331.xyz;\n        float _2353 = dot(_2348, world_pos) + _2331.w;\n        bool _2358 = abs(_2339) > 0.5;\n        bool _2366;\n        if (!_2358)\n        {\n            _2366 = abs(_2346) > 0.5;\n        }\n        else\n        {\n            _2366 = _2358;\n        }\n        bool _2374;\n        if (!_2366)\n        {\n            _2374 = abs(_2353) > 0.5;\n        }\n        else\n        {\n            _2374 = _2366;\n        }\n        if (_2374)\n        {\n            continue;\n        }\n        float _2389 = fast::clamp(dot(geo_normal, fast::normalize(_2348)) * _2306.z, 0.0, 1.0);\n        if (_2389 <= 0.0)\n        {\n            continue;\n        }\n        float _2409 = (fast::clamp((0.5 - abs(_2353)) * 10.0, 0.0, 1.0) * _2389) * _2306.x;\n        float2 _2417 = float2(_2339 + 0.5, 0.5 - _2346);\n        float2 _2427 = float2(dot(_2334, _2223), dot(_2341, _2223));\n        float2 _2437 = float2(dot(_2334, _2226), dot(_2341, _2226));\n        int param_8 = _2301 + 5;\n        float4 _2442 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2301 + 3;\n        float4 _2447 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2301 + 4;\n        float4 _2452 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2442.xyz;\n        bool _2462 = _2447.z > _2447.x;\n        if (_2462)\n        {\n            float4 param_11 = _2447;\n            float2 param_12 = _2417;\n            float2 param_13 = _2251;\n            float2 param_14 = _2427;\n            float2 param_15 = _2437;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2261 > 0.5) && (_2261 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2488 = fa_dc_to_linear(param_16);\n                float4 _16788 = tx;\n                _16788.x = _2488.x;\n                _16788.y = _2488.y;\n                _16788.z = _2488.z;\n                tx = _16788;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2409 * tex_a) * _2442.w, 0.0, 1.0)));\n        if (_2452.z > _2452.x)\n        {\n            float4 param_17 = _2452;\n            float2 param_18 = _2417;\n            float2 param_19 = _2251;\n            float2 param_20 = _2427;\n            float2 param_21 = _2437;\n            float4 _2532 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2261 > 1.5)\n            {\n                float3 param_22 = _2532.xyz;\n                float3 _2542 = fa_dc_to_srgb(param_22);\n                _2536 = _2542;\n            }\n            else\n            {\n                _2536 = _2532.xyz;\n            }\n            float3 _2551 = (_2536 * 2.0) - float3(1.0);\n            float2 _2556 = _2551.xy * _2306.y;\n            float3 _2578 = (fast::normalize(_2334) * _2556.x) + (fast::normalize(_2341) * _2556.y);\n            float3 _2581 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2581, fast::normalize((_2581 * fast::max(_2551.z, 0.0500000007450580596923828125)) + (_2578 - (_2581 * dot(_2581, _2578)))), float3(fast::clamp(_2409 * (_2462 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11920 = ix < org.x;\n    bool _11929;\n    if (!_11920)\n    {\n        _11929 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11929 = _11920;\n    }\n    bool _11937;\n    if (!_11929)\n    {\n        _11937 = iz < org.y;\n    }\n    else\n    {\n        _11937 = _11929;\n    }\n    bool _11946;\n    if (!_11937)\n    {\n        _11946 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11946 = _11937;\n    }\n    if (_11946)\n    {\n        return 0.0;\n    }\n    int _11956 = ((ix & 31) * 32) + (iz & 31);\n    int _11961 = base + (_11956 >> 2);\n    float4 _11972 = fa_light_tex.read(uint2(int2(_11961 & 1023, _11961 >> 10)), 0);\n    int _11975 = _11956 & 3;\n    float _11979;\n    if (_11975 == 0)\n    {\n        _11979 = _11972.x;\n    }\n    else\n    {\n        float _11987;\n        if (_11975 == 1)\n        {\n            _11987 = _11972.y;\n        }\n        else\n        {\n            float _11995;\n            if (_11975 == 2)\n            {\n                _11995 = _11972.z;\n            }\n            else\n            {\n                _11995 = _11972.w;\n            }\n            _11987 = _11995;\n        }\n        _11979 = _11987;\n    }\n    return float(y < (_11979 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_976.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12025 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12030 = _12025.xz - float2(0.5);\n    float2 _12033 = floor(_12030);\n    float2 _12037 = _12030 - _12033;\n    int _12041 = int(_12033.x);\n    int _12045 = int(_12033.y);\n    int _12049 = int(_976.fa_weather3.x);\n    int2 _12057 = int2(int(_976.fa_weather3.y), int(_976.fa_weather3.z));\n    int param = _12041;\n    int param_1 = _12045;\n    float _12065 = _12025.y;\n    float param_2 = _12065;\n    int param_3 = _12049;\n    int2 param_4 = _12057;\n    int _12073 = _12041 + 1;\n    int param_5 = _12073;\n    int param_6 = _12045;\n    float param_7 = _12065;\n    int param_8 = _12049;\n    int2 param_9 = _12057;\n    int _12087 = _12045 + 1;\n    int param_10 = _12041;\n    int param_11 = _12087;\n    float param_12 = _12065;\n    int param_13 = _12049;\n    int2 param_14 = _12057;\n    int param_15 = _12073;\n    int param_16 = _12087;\n    float param_17 = _12065;\n    int param_18 = _12049;\n    int2 param_19 = _12057;\n    float _12117 = _12037.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _12117), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _12117), _12037.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _976)\n{\n    return _976.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11707 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11717 = _11707 + float3(dot(_11707, _11707.yzx + float3(33.3300018310546875)));\n    return fract((_11717.x + _11717.y) * _11717.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11731 = floor(p);\n    float2 _11734 = fract(p);\n    float2 _11742 = (_11734 * _11734) * (float2(3.0) - (_11734 * 2.0));\n    float2 _11747 = mod(_11731, float2(period));\n    float2 _11754 = mod(_11731 + float2(1.0), float2(period));\n    float2 param = _11747;\n    float2 param_1 = float2(_11754.x, _11747.y);\n    float _11766 = _11742.x;\n    float2 param_2 = float2(_11747.x, _11754.y);\n    float2 param_3 = _11754;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11766), mix(fa_hash21(param_2), fa_hash21(param_3), _11766), _11742.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _976)\n{\n    float _11809 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11809 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11817 = xz * 3.0;\n    float2 _11823 = mod(floor(_11817), float2(3840.0));\n    float2 param = _11823 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11841 = fract(_11817) - float2(0.5);\n    float2 param_1 = _11823 + float2(3.0);\n    float2 param_2 = _11823 + float2(29.0);\n    float2 _11859 = _11841 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11823 + float2(17.0);\n    float _11871 = fract((_976.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11874 = length(_11859);\n    float _11879 = _11874 - (_11871 * 0.3499999940395355224609375);\n    return (_11859 / float2(fast::max(_11874, 9.9999997473787516355514526367188e-05))) * ((sin(_11879 * 70.0) * (((1.0 - _11871) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11879)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11841.x), abs(_11841.y))))) * _11809);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _12133 = fast::clamp(_976.fa_weather.x, 0.0, 1.0);\n    float wet = _12133;\n    float _12137 = fast::clamp(_976.fa_weather.y, 0.0, 1.0);\n    float snow = _12137;\n    float _12141 = fast::clamp(_976.fa_weather.w, 0.0, 1.0);\n    float pud = _12141;\n    if (((_12133 <= 0.0) && (_12137 <= 0.0)) && (_12141 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12159 = 1.0 - fa_shelter(param, _976, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _12161 = wet;\n    float _12162 = _12161 * _12159;\n    wet = _12162;\n    float _12164 = snow;\n    float _12165 = _12164 * _12159;\n    snow = _12165;\n    float _12167 = pud;\n    float _12168 = _12167 * _12159;\n    pud = _12168;\n    if (((_12162 <= 0.0) && (_12165 <= 0.0)) && (_12168 <= 0.0))\n    {\n        return;\n    }\n    float3 _12183 = s.normal;\n    float _12187 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12183).y);\n    float _12190 = s.metallic;\n    float _12192 = 1.0 - fast::clamp(_12190, 0.0, 1.0);\n    float _12196 = 1.0 - _12187;\n    float _12197 = wet * _12196;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12197) * _12192));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12197);\n    float _12220 = (0.300000011920928955078125 * _12197) * _12192;\n    if (_12220 > s.clearcoat)\n    {\n        s.clearcoat = _12220;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12233;\n    if (pud > 0.0)\n    {\n        _12233 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12233 = 0.0;\n    }\n    if (_12233 > 0.0)\n    {\n        float2 _12251 = fa_world_pos.xz + fa_weather_origin(_976);\n        float2 param_1 = _12251 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12251 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12284 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12233) * _12196;\n        if (_12284 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12284));\n            float _12299 = fast::clamp(_976.fa_weather2.x, 0.0, 1.0);\n            if (_12299 > 0.0)\n            {\n                float2 param_5 = _12251;\n                float param_6 = _12299;\n                float param_7 = fa_footprint;\n                float2 _12311 = fa_ripples(param_5, param_6, param_7, _976);\n                n += (float3(_12311.x, 0.0, _12311.y) * _12284);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12284));\n            s.metallic *= (1.0 - _12284);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12284);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12284);\n            s.clearcoat = fast::max(s.clearcoat, _12284);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_976.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12187 * 0.949999988079071044921875));\n    s.metallic *= _12196;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12187);\n    s.clearcoat *= _12196;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _13013 = float(3 << rootLevel);\n    float span = _13013;\n    float3 _13019 = floor(rel / float3(_13013));\n    bool _13022 = any(_13019 < float3(0.0));\n    bool _13030;\n    if (!_13022)\n    {\n        _13030 = any(_13019 >= dims);\n    }\n    else\n    {\n        _13030 = _13022;\n    }\n    if (_13030)\n    {\n        return 0;\n    }\n    int _13050 = int((_13019.x + (dims.x * (_13019.y + (dims.y * _13019.z)))) + 0.5);\n    int param = base + (_13050 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_13050 & 3]);\n    float3 org = _13019 * span;\n    int _13068 = rootLevel + 2;\n    for (int k = 0; (k < _13068) && (code > 0); k++)\n    {\n        float _13081 = span;\n        float _13082 = _13081 * 0.5;\n        span = _13082;\n        float3 _13084 = org;\n        float3 _13089 = step(_13084 + float3(_13082), rel);\n        org = _13084 + (_13089 * _13082);\n        int _13107 = int(((_13089.x + (2.0 * _13089.y)) + (4.0 * _13089.z)) + 0.5);\n        int param_1 = (base + code) + (_13107 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_13107 & 3]);\n    }\n    int _13124;\n    if (code < 0)\n    {\n        _13124 = -code;\n    }\n    else\n    {\n        _13124 = 0;\n    }\n    return _13124;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6176 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6179 = _6176.x;\n    float _6181 = _6176.z;\n    float2 e = float2(_6179, _6181);\n    if (_6176.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6181)) * ((_6179 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6179)) * ((_6181 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13139 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13147 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13155 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _13159 = fast::max(_13139.w, 9.9999997473787516355514526367188e-05);\n    float3 _13167 = (fa_world_pos - _13139.xyz) / float3(_13159);\n    int _13174 = region + int(_13155.x + 0.5);\n    int param_3 = _13174;\n    float3 param_4 = _13167;\n    float3 param_5 = _13147.xyz;\n    int param_6 = int(_13147.w + 0.5);\n    int _13188 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_13188 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13202 = _13167 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13206 = _13174 + _13188;\n    int param_7 = _13206;\n    float4 _13208 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _13212 = _13208.x < 0.0;\n    int _13215;\n    if (_13212)\n    {\n        _13215 = min(int(_13208.y + 0.5), 8);\n    }\n    else\n    {\n        _13215 = 1;\n    }\n    float _13229 = 0.3257350027561187744140625 * n.y;\n    float _13233 = 0.3257350027561187744140625 * n.z;\n    float _13237 = 0.3257350027561187744140625 * n.x;\n    float _13244 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13251 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13260 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13267 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13280 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13290 = 8 + int(_13155.w);\n    int _13302;\n    float _13458;\n    float _13471;\n    float _13485;\n    for (int i = 0; i < _13215; i++)\n    {\n        if (_13212)\n        {\n            int param_8 = (_13206 + 1) + (i / 4);\n            _13302 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _13302 = _13188;\n        }\n        float4 brick = _13208;\n        if (_13212)\n        {\n            int param_9 = _13174 + _13302;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _13335 = int(brick.x + 0.5);\n        int _13338 = _13335 & 15;\n        float _13342 = float(1 << _13338);\n        bool _13345 = !_13212;\n        bool _13351;\n        if (_13345)\n        {\n            _13351 = (_13335 & 16) != 0;\n        }\n        else\n        {\n            _13351 = _13345;\n        }\n        bool _13355 = (_13335 & 32) != 0;\n        float3 spot = _13167;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13212)\n        {\n            float3 _13364 = spot;\n            float3 _13373 = fast::clamp(_13364, brick.yzw, brick.yzw + float3(3.0 * _13342));\n            float _13380 = 1.0 - (length(_13364 - _13373) / _13342);\n            within = _13380;\n            spot = _13373;\n            if (!(_13380 > 0.0))\n            {\n                continue;\n            }\n            float _13390 = 1.0 - within;\n            pull = within / fast::max(_13390 * _13390, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13159 * _13342;\n            info.x = float(_13338);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13417 = (spot - brick.yzw) / float3(_13342);\n        float3 _13420 = floor(_13417);\n        float3 _13421 = fast::clamp(_13420, float3(0.0), float3(2.0));\n        float3 _13426 = fast::clamp(_13417 - _13421, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13290; k++)\n        {\n            float _13444 = float(k & 1);\n            float _13448 = float((k >> 1) & 1);\n            float _13452 = float((k >> 2) & 1);\n            if (_13444 > 0.5)\n            {\n                _13458 = _13426.x;\n            }\n            else\n            {\n                _13458 = 1.0 - _13426.x;\n            }\n            if (_13448 > 0.5)\n            {\n                _13471 = _13426.y;\n            }\n            else\n            {\n                _13471 = 1.0 - _13426.y;\n            }\n            if (_13452 > 0.5)\n            {\n                _13485 = _13426.z;\n            }\n            else\n            {\n                _13485 = 1.0 - _13426.z;\n            }\n            float w = (_13458 * _13471) * _13485;\n            float3 _13499 = _13421 + float3(_13444, _13448, _13452);\n            int _13512 = int(((_13499.x + (4.0 * _13499.y)) + (16.0 * _13499.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13174 + _13302) + 1) + (_13512 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _13532 = int(blocks[_13512 & 3]);\n            if (_13532 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13532 < 0))\n            {\n                continue;\n            }\n            float2 _13559 = float2(float(_13532 % 102) * 10.0, 1024.0 + (float(_13532 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13355)\n            {\n                float2 param_11 = _13559 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13582 = ((_13202 - (brick.yzw + (_13499 * _13342))) * _13159) - moved;\n            float _13585 = length(_13582);\n            if (_13585 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13594 = _13582 / float3(_13585);\n                float _13601 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13594, n)) * 0.5);\n                w *= (_13601 * _13601);\n                if (!_13351)\n                {\n                    float3 param_12 = _13594;\n                    float2 param_13 = (_13559 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13622 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _13629 = fast::min(_13585 / _13155.y, 1.0);\n                    float _13632 = _13622.x;\n                    if (_13629 > _13632)\n                    {\n                        float _13645 = fast::max(_13622.y - (_13632 * _13632), 0.0);\n                        float _13650 = _13629 - _13632;\n                        float _13659 = _13645 / fast::max(_13645 + (_13650 * _13650), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13659 * _13659) * _13659);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13559 + float2(0.5, 10.5);\n            float4 _13679 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13559 + float2(1.5, 10.5);\n            float4 _13684 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13559 + float2(2.5, 10.5);\n            float4 _13689 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13559 + float2(3.5, 10.5);\n            float4 _13694 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13559 + float2(4.5, 10.5);\n            float4 _13699 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13559 + float2(5.5, 10.5);\n            float4 _13704 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13559 + float2(6.5, 10.5);\n            here += ((((((((((_13679.xyz * 0.2820948064327239990234375) + (float3(_13679.w, _13684.xy) * _13229)) + (float3(_13684.zw, _13689.x) * _13233)) + (_13689.yzw * _13237)) + (_13694.xyz * _13244)) + (float3(_13694.w, _13699.xy) * _13251)) + (float3(_13699.zw, _13704.x) * _13260)) + (_13704.yzw * _13267)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13280)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13795 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13795 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13795 / total));\n        weights += _13795;\n        if (_13345 || (_13795 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13420, float3(1.0)), 2.0);\n        }\n        if (_13212 && (_13795 > strongest))\n        {\n            strongest = _13795;\n            spacing = _13159 * _13342;\n            info.x = float(_13338);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13155.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _13869 = !moving;\n    bool _13876;\n    if (_13869)\n    {\n        _13876 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13876 = _13869;\n    }\n    if (_13876)\n    {\n        return;\n    }\n    float4 _13881 = slot;\n    float _13883 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13881;\n    spacing = _13883;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _13892 = left * layer.w;\n    bool _13895 = !(left > 0.001000000047497451305389404296875);\n    bool _13902;\n    if (!_13895)\n    {\n        _13902 = !(_13892 > 0.0);\n    }\n    else\n    {\n        _13902 = _13895;\n    }\n    if (_13902)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13892);\n    left -= _13892;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _13920 = int(_976.fa_pv.x + 0.5);\n    int _13925 = int(_976.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13925) && (i < 8); i++)\n    {\n        int param = _13920;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13967 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _13967;\n        if (!(_13967.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13925 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6996 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7004 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7007 = int(_6996);\n    int _7010 = int(_7004);\n    float _7020 = _7004 - float(_7010);\n    int _7074 = (_7007 * 9) + _7010;\n    int _7094 = ((_7007 + 1) * 9) + _7010;\n    return mix(mix(_7070[_7074], _7070[_7074 + 1], _7020), mix(_7070[_7094], _7070[_7094 + 1], _7020), _6996 - float(_7007));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _16596 = false;\n    float _16597 = 1.0;\n    float _16598 = 1.0;\n    float _16599 = 1.0;\n    float _16600 = 0.0;\n    float _16601 = 0.0;\n    float _16602 = 0.0;\n    float _16603 = 0.0;\n    float _16605 = 1.0;\n    bool _16606 = false;\n    float3 _16607 = float3(0.0);\n    float _16608 = 1.0;\n    float _16609 = 1.0;\n    float _16610 = 1.0;\n    float _16611 = 0.0;\n    float _16612 = 0.0;\n    float3 _16613 = float3(1.0, 0.0, 0.0);\n    float3 _16614 = float3(0.0, 0.0, 1.0);\n    float _16615 = 1.0;\n    float _16616 = 1.0;\n    bool _16617 = false;\n    float _16618 = 0.0;\n    float3 _16619 = float3(1.0, 0.0, 0.0);\n    float _16620 = 0.0;\n    float _16621 = 0.0;\n    float3 _16622 = float3(1.0);\n    float _16623 = 0.0;\n    float _7153 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7157 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7162 = (_7153 != 1.0) || (_7157 != 1.5);\n    bool _7170;\n    if (!_7162)\n    {\n        _7170 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7170 = _7162;\n    }\n    if (_7170)\n    {\n        float _7178 = (_7157 - 1.0) / (_7157 + 1.0);\n        f0 = mix(fast::min(float3(_7178 * _7178) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7153, s.albedo, float3(metallic));\n        _16597 = mix(_7153, 1.0, metallic);\n        _16596 = true;\n    }\n    float _7205 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7205 > 0.0)\n    {\n        float _7213 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _16600 = _7205;\n        _16601 = _7213;\n        float _7220 = _7213 * _7213;\n        _16602 = _7220;\n        _16603 = _7220 * _7220;\n        float _7232 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _16605 = _7232;\n        _16598 = 1.0 - (_7205 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7232, 0.0, 1.0), 5.0))));\n        _16596 = true;\n    }\n    float3 _7251 = fast::max(s.sheen_color, float3(0.0));\n    float _7260 = fast::max(_7251.x, fast::max(_7251.y, _7251.z));\n    if (_7260 > 0.0)\n    {\n        float _7268 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _16606 = true;\n        _16607 = _7251;\n        _16608 = _7268;\n        _16609 = _7268 * _7268;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7268;\n        float _7285 = fa_sheen_albedo(param, param_1);\n        _16611 = _7285;\n        _16610 = 1.0 - fast::min(_7260 * _7285, 1.0);\n        _16596 = true;\n    }\n    _16599 = _16598 * _16610;\n    float _7304 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7304 != 0.0)\n    {\n        float3 _7319 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7319;\n        if (dot(_7319, _7319) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7335 = t;\n        float3 _7336 = fast::normalize(_7335);\n        t = _7336;\n        float3 _7361 = fast::normalize((_7336 * cos(s.anisotropy_rotation)) + ((cross(n, _7336) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _16613 = _7361;\n        _16614 = cross(n, _7361);\n        float _7371 = roughness * roughness;\n        float _7377 = mix(_7371, 1.0, _7304 * _7304);\n        bool _7379 = _7304 > 0.0;\n        _16615 = _7379 ? _7377 : _7371;\n        _16616 = _7379 ? _7371 : _7377;\n        _16612 = _7304;\n        _16596 = true;\n    }\n    float _7396 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7396 > 0.0)\n    {\n        float3 _7411 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7411;\n        if (dot(_7411, _7411) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7426 = t_1;\n        float3 _7427 = fast::normalize(_7426);\n        t_1 = _7427;\n        float3 _7436 = cross(n, _7427) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _16619 = fast::normalize((t_1 * s.hair_flow.x) + (_7436 * s.hair_flow.y));\n        }\n        else\n        {\n            _16619 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7436 * sin(s.anisotropy_rotation)));\n        }\n        _16617 = true;\n        _16618 = _7396;\n        _16620 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _16621 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _16622 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _16623 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7396;\n        _16596 = true;\n    }\n    return FaLayers{ short(_16596), _16597, _16598, _16599, _16600, _16601, _16602, _16603, i.world_normal, _16605, short(_16606), _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, short(_16617), _16618, _16619, _16620, _16621, _16622, _16623 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _976, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_976.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6156 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _976)\n{\n    return 1.0 + (3.0 * fast::clamp(_976.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _976, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6808 = (1.0 - _976.fa_rpa_tile.w) - _976.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6813 = _976.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6808 > 0.0005000000237487256526947021484375)\n    {\n        if (_6813)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _976.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _976, fa_env_smp, fa_probe_atlas) * _6808;\n            }\n        }\n        else\n        {\n            amb = _976.fa_ambient.xyz * _6808;\n        }\n    }\n    bool _6863 = _976.fa_rpa_tile.w > 0.0;\n    if (_6863)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _976.fa_rpa_tile.xy;\n            float param_4 = _976.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _976, fa_env_smp, fa_probe_atlas) * _976.fa_rpa_tile.w);\n        }\n    }\n    bool _6894 = _976.fa_rpb_tile.w > 0.0;\n    if (_6894)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _976.fa_rpb_tile.xy;\n            float param_7 = _976.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _976, fa_env_smp, fa_probe_atlas) * _976.fa_rpb_tile.w);\n        }\n    }\n    if ((_6813 || _6863) || _6894)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_976);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12399 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _12404 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _12409 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _12414 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _12417 = _12414.z < 0.5;\n    bool _12425;\n    if (!_12417)\n    {\n        _12425 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12425 = _12417;\n    }\n    if (_12425)\n    {\n        return float3(0.0);\n    }\n    float _12432 = fast::max(_12399.w, 9.9999997473787516355514526367188e-05);\n    float3 _12435 = _12404.xyz;\n    float3 _12439 = _12399.xyz;\n    float3 _12443 = (fa_world_pos - _12439) / float3(_12432);\n    float3 _12452 = fast::min(_12443 + float3(0.5), (_12435 - float3(0.5)) - _12443);\n    float _12461 = fast::min(_12452.x, fast::min(_12452.y, _12452.z));\n    if (!(_12461 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12476 = _12435 - float3(1.0);\n    float3 _12477 = fast::clamp(_12443, float3(0.0), _12476);\n    float3 _12485 = fast::min(floor(_12477), fast::max(_12435 - float3(2.0), float3(0.0)));\n    float3 _12489 = _12477 - _12485;\n    float3 _12500 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12432));\n    int _12505 = int(_12409.y + 0.5);\n    float _12510 = 0.3257350027561187744140625 * n.y;\n    float _12514 = 0.3257350027561187744140625 * n.z;\n    float _12518 = 0.3257350027561187744140625 * n.x;\n    float _12525 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12532 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12541 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12548 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12561 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12568 = 8 + int(_12414.w);\n    float _12595;\n    float _12608;\n    float _12622;\n    for (int k = 0; k < _12568; k++)\n    {\n        float _12581 = float(k & 1);\n        float _12585 = float((k >> 1) & 1);\n        float _12589 = float((k >> 2) & 1);\n        if (_12581 > 0.5)\n        {\n            _12595 = _12489.x;\n        }\n        else\n        {\n            _12595 = 1.0 - _12489.x;\n        }\n        if (_12585 > 0.5)\n        {\n            _12608 = _12489.y;\n        }\n        else\n        {\n            _12608 = 1.0 - _12489.y;\n        }\n        if (_12589 > 0.5)\n        {\n            _12622 = _12489.z;\n        }\n        else\n        {\n            _12622 = 1.0 - _12489.z;\n        }\n        float _12632 = (_12595 * _12608) * _12622;\n        if (!(_12632 > 0.0))\n        {\n            continue;\n        }\n        float3 _12645 = fast::min(_12485 + float3(_12581, _12585, _12589), _12476);\n        int _12665 = int(((_12409.x + _12645.x) + (_12404.x * (_12645.y + (_12404.y * _12645.z)))) + 0.5);\n        float2 _12679 = float2(float(_12665 % _12505) * 10.0, 1024.0 + (float(_12665 / _12505) * 11.0));\n        float2 param_4 = _12679 + float2(9.5, 10.5);\n        float4 _12687 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12690 = _12687.y < 0.5;\n        bool _12699;\n        if (!_12690)\n        {\n            _12699 = _12687.x > _12414.y;\n        }\n        else\n        {\n            _12699 = _12690;\n        }\n        if (_12699)\n        {\n            continue;\n        }\n        float3 _12711 = _12500 - (_12439 + (_12645 * _12432));\n        float _12714 = length(_12711);\n        float3 _12720 = _12711 / float3(fast::max(_12714, 9.9999997473787516355514526367188e-05));\n        float _12730 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12720, n) + 1.0) * 0.5);\n        float w = _12632 * (_12730 * _12730);\n        float3 param_5 = _12720;\n        float2 param_6 = (_12679 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12749 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12756 = _12714 / fast::max(_12409.z, 9.9999997473787516355514526367188e-05);\n        float _12759 = _12749.x;\n        if (_12756 > _12759)\n        {\n            float _12772 = fast::max(_12749.y - (_12759 * _12759), 0.0);\n            float _12777 = _12756 - _12759;\n            float _12786 = _12772 / fast::max(_12772 + (_12777 * _12777), 9.9999999600419720025001879548654e-13);\n            w *= ((_12786 * _12786) * _12786);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12679 + float2(0.5, 10.5);\n        float2 param_8 = _12679 + float2(1.5, 10.5);\n        float2 param_9 = _12679 + float2(2.5, 10.5);\n        float2 param_10 = _12679 + float2(3.5, 10.5);\n        float2 param_11 = _12679 + float2(4.5, 10.5);\n        float2 param_12 = _12679 + float2(5.5, 10.5);\n        float2 param_13 = _12679 + float2(6.5, 10.5);\n        float2 param_14 = _12679 + float2(7.5, 10.5);\n        float2 param_15 = _12679 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12510)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12514)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12518)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12525)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12532)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12541)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12548)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12561)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12461 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12910;\n    if (_976.fa_gi.z > 0.5)\n    {\n        _12910 = _12414.x;\n    }\n    else\n    {\n        _12910 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12409.w * _12910);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _12930 = _976.fa_stereo_px.x > 0.0;\n    bool _12938;\n    if (_12930)\n    {\n        _12938 = gl_FragCoord.x >= _976.fa_stereo_px.x;\n    }\n    else\n    {\n        _12938 = _12930;\n    }\n    float4 _12939;\n    if (_12938)\n    {\n        _12939 = _976.fa_camera_pos_r;\n    }\n    else\n    {\n        _12939 = _976.fa_camera_pos;\n    }\n    float3 _12951 = fast::normalize(_12939.xyz - fa_world_pos);\n    int _12956 = int(_976.fa_gi.x + 0.5);\n    int _12961 = int(_976.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12961) && (k < 8); k++)\n    {\n        int param = _12956 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12951;\n        float3 _12986 = fa_gi_grid(param, param_1, param_2, param_3, _976, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12991 = param_3 * left;\n        acc += (_12986 * _12991);\n        left -= _12991;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14304 = 1.0 - fa_pv_cover;\n    float left = _14304;\n    if ((_976.fa_gi.y > 0.5) && (_14304 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14319 = fa_gi_light(param, param_1, param_2, _976, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14319;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _976, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_976.fa_gi_px.x > 0.5)\n    {\n        float4 _14360 = float4(fa_world_pos, 1.0);\n        float2 _14379 = float2(dot(_976.fa_ct_vpx, _14360), dot(_976.fa_ct_vpy, _14360)) / float2(fast::max(dot(_976.fa_ct_vpw, _14360), 9.9999997473787516355514526367188e-05));\n        float _14388;\n        if (_976.fa_ct_a.y > 0.5)\n        {\n            _14388 = (_14379.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14388 = 0.5 - (_14379.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14379.x * 0.5) + 0.5, _14388) * _976.fa_ct_a.zw), int2(0), int2(_976.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_976.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _976.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _976, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_976.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _976, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_976.fa_cl_info.x) + int(_976.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _976, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _976)\n{\n    return li * ((_976.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _9004;\n    if (fa_lm.z > 0.5)\n    {\n        _9004 = 0.0;\n    }\n    else\n    {\n        _9004 = (1.0 - fast::clamp(_976.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9020 = _976.fa_gi_px.y > 0.5;\n    if ((_9004 >= 1.0) && (!_9020))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _976) + 3;\n    float4 _9035 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _9050;\n    if (_9020)\n    {\n        _9050 = (int(_9035.y + 0.5) & (int(_976.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9050 = _9020;\n    }\n    if (_9050)\n    {\n        return 0.0;\n    }\n    bool _9055 = _9004 < 1.0;\n    bool _9061;\n    if (_9055)\n    {\n        _9061 = _9035.w > 0.5;\n    }\n    else\n    {\n        _9061 = _9055;\n    }\n    return _9061 ? _9004 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _976) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _976) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _976);\n    float3 _9323 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _9329;\n    if (fa_light_type(param_2, _976, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _9329 = fast::normalize(_9323);\n    }\n    else\n    {\n        _9329 = fast::normalize(_9323 - world_pos);\n    }\n    float3 _9344;\n    if (dot(gn, _9329) < 0.0)\n    {\n        _9344 = -gn;\n    }\n    else\n    {\n        _9344 = gn;\n    }\n    return _9344;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1163 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1176 = (c - (ru * hx)) - p;\n        float3 _1182 = ru * (2.0 * hx);\n        float _1188 = fast::max(dot(_1182, _1182), 9.9999999392252902907785028219223e-09);\n        float _1192 = dot(_1176, _1182);\n        float t = fast::clamp((-_1192) / _1188, 0.0, 1.0);\n        if (_1163)\n        {\n            float _1207 = dot(r, _1182);\n            float _1213 = _1188 - (_1207 * _1207);\n            if (abs(_1213) > (9.9999997473787516355514526367188e-06 * _1188))\n            {\n                t = fast::clamp(((dot(r, _1176) * _1207) - _1192) / _1213, 0.0, 1.0);\n            }\n        }\n        return (p + _1176) + (_1182 * t);\n    }\n    float3 q = p;\n    float _1245 = dot(r, axis);\n    bool _1253;\n    if (_1163)\n    {\n        _1253 = abs(_1245) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1253 = _1163;\n    }\n    if (_1253)\n    {\n        float _1263 = dot(c - p, axis) / _1245;\n        if (_1263 > 0.0)\n        {\n            q = p + (r * _1263);\n        }\n    }\n    float3 _1276 = q - c;\n    float2 xy = float2(dot(_1276, ru), dot(_1276, uu));\n    if (shape > 0.5)\n    {\n        float _1291 = length(xy);\n        if (_1291 > hx)\n        {\n            xy *= (hx / _1291);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _849 = abs(d);\n    float _851 = _849.x;\n    float _853 = _849.y;\n    bool _854 = _851 >= _853;\n    bool _862;\n    if (_854)\n    {\n        _862 = _851 >= _849.z;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    int _863;\n    if (_862)\n    {\n        _863 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _876;\n        if (_853 >= _849.z)\n        {\n            _876 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _876 = (d.z > 0.0) ? 4 : 5;\n        }\n        _863 = _876;\n    }\n    return _863;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1082 = dot(d, right);\n    float _1086 = dot(d, up);\n    float _1097;\n    if (((_1082 * _1082) + (_1086 * _1086)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1097 = precise::atan2(_1086, _1082) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1097 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1097 - floor(_1097)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1329 = fa_light_base(param, _976);\n    bool _1333 = _976.fa_ambient.w > 4.5;\n    int param_1 = _1329;\n    float4 _1337 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1329 + 1;\n    float4 _1342 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1345 = _1342.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1355 = _1333 && (_1345 > 2.5);\n    fa_light_is_area = _1355;\n    bool _1357 = _1345 < 0.5;\n    float3 l;\n    if (_1357)\n    {\n        l = fast::normalize(_1337.xyz);\n        if (_1333)\n        {\n            int param_3 = _1329 + 6;\n            float4 _1371 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1371.z > 0.5)\n            {\n                int param_4 = _1329 + 4;\n                float4 _1381 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1329 + 5;\n                float4 _1386 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1371.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1381.xyz) * _1381.w, (-dot(world_pos, _1386.xyz)) * _1386.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1416 = _1337.xyz;\n        float3 _1418 = _1416 - world_pos;\n        float3 to_light = _1418;\n        float _1421 = length(_1418);\n        float reach = _1421;\n        bool front = true;\n        if (_1355)\n        {\n            int param_8 = _1329 + 7;\n            reach = fast::max(_1421 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1329 + 4;\n            float4 _1445 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1329 + 5;\n            float4 _1450 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1329 + 6;\n            float4 _1455 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1456 = _1455.w;\n            int param_12 = _1329 + 2;\n            float3 _1463 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1465 = _1456 > 1.5;\n            bool _1473;\n            if (!_1465)\n            {\n                _1473 = dot(_1463, to_light) < 0.0;\n            }\n            else\n            {\n                _1473 = _1465;\n            }\n            front = _1473;\n            float3 r = float3(0.0);\n            bool _1479 = _976.fa_stereo_px.x > 0.0;\n            bool _1490;\n            if (_1479)\n            {\n                _1490 = gl_FragCoord.x >= _976.fa_stereo_px.x;\n            }\n            else\n            {\n                _1490 = _1479;\n            }\n            float4 _1491;\n            if (_1490)\n            {\n                _1491 = _976.fa_camera_pos_r;\n            }\n            else\n            {\n                _1491 = _976.fa_camera_pos;\n            }\n            float3 _1504 = _1491.xyz - world_pos;\n            bool _1508 = dot(n, n) > 0.5;\n            bool _1516;\n            if (_1508)\n            {\n                _1516 = dot(_1504, _1504) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1516 = _1508;\n            }\n            if (_1516)\n            {\n                r = reflect(-fast::normalize(_1504), fast::normalize(n));\n            }\n            float3 param_13 = _1416;\n            float3 param_14 = _1463;\n            float3 param_15 = _1445.xyz;\n            float3 param_16 = _1450.xyz;\n            float param_17 = _1445.w;\n            float param_18 = _1450.w;\n            float param_19 = _1456;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1552 = length(to_light);\n        dist = _1552;\n        l = to_light / float3(fast::max(_1552, 9.9999997473787516355514526367188e-05));\n        float _1566 = reach / fast::max(_1337.w, 0.001000000047497451305389404296875);\n        float _1572 = fast::clamp(1.0 - (_1566 * _1566), 0.0, 1.0);\n        float _1574;\n        if (front)\n        {\n            _1574 = _1572 * _1572;\n        }\n        else\n        {\n            _1574 = 0.0;\n        }\n        atten = _1574;\n        bool _1585 = _1345 < 2.5;\n        if ((_1345 > 1.5) && _1585)\n        {\n            int param_22 = _1329 + 2;\n            float4 _1593 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1603 = _1593.w;\n            int param_23 = _1329 + 3;\n            float4 _1608 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1609 = _1608.x;\n            float cos_inner = _1609;\n            if (_1609 > 1.5)\n            {\n                cos_inner = mix(_1603, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1603, cos_inner, dot(-l, fast::normalize(_1593.xyz)));\n        }\n        if (_1333 && (_1345 < 1.5))\n        {\n            int param_24 = _1329 + 6;\n            float4 _1633 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1633.z > 0.5)\n            {\n                float3 _1641 = -to_light;\n                int param_25 = _1329 + 4;\n                int param_26 = _1329 + 5;\n                float3 _1655 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1659 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1668 = float3(dot(_1641, _1655), dot(_1641, _1659), dot(_1641, cross(_1655, _1659)));\n                float3 param_27 = _1668;\n                int _1672 = fa_cube_face(param_27);\n                int param_28 = _1672;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1699 = float2(dot(_1668, cross(param_29, param_30)), dot(_1668, param_30)) / float2(fast::max(dot(_1668, param_29), 9.9999997473787516355514526367188e-05));\n                int _1703 = _1672 / 3;\n                float2 param_31 = _1633.xy + (float2(float(_1672 - (_1703 * 3)), float(_1703)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1699.x), 0.5 - (0.5 * _1699.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1329 + 7;\n            float4 _1733 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1733.z > 0.5)\n            {\n                int param_34 = _1329 + 2;\n                int param_35 = _1329 + 4;\n                int param_36 = _1329 + 5;\n                float2 param_37 = _1733.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1333 && _1585)\n            {\n                int param_42 = _1329 + 6;\n                float4 _1780 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1329 + 7;\n                float4 _1785 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1788 = _1780.z > 0.5;\n                bool _1795;\n                if (!_1788)\n                {\n                    _1795 = _1785.z > 0.5;\n                }\n                else\n                {\n                    _1795 = _1788;\n                }\n                if (_1795)\n                {\n                    int param_44 = _1329 + 2;\n                    float4 _1802 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1806 = fast::normalize(_1802.xyz);\n                    int param_45 = _1329 + 4;\n                    float4 _1811 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1329 + 5;\n                    float4 _1816 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1788)\n                    {\n                        float3 _1824 = -to_light;\n                        float _1831 = _1802.w;\n                        float _1847 = 0.5 / fast::max(dot(_1824, _1806) * (sqrt(fast::max(1.0 - (_1831 * _1831), 0.0)) / fast::max(_1831, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1780.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1824, _1811.xyz) * _1847), 0.5 - (dot(_1824, _1816.xyz) * _1847));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1785.z > 0.5)\n                    {\n                        float2 param_49 = _1785.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1806;\n                        float3 param_52 = _1811.xyz;\n                        float3 param_53 = _1816.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16584 = _1342.xyz * atten;\n    if (_1333)\n    {\n        _16584 *= fa_light_tint;\n    }\n    int _1916;\n    if (_1357)\n    {\n        _1916 = 0;\n    }\n    else\n    {\n        _1916 = ((_1345 > 1.5) && (_1345 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _16584, atten, 1.0, dist, _1916 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2672)\n{\n    float _2660;\n    if (i == 0)\n    {\n        _2660 = _2672.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2678;\n        if (i == 1)\n        {\n            _2678 = _2672.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2686;\n            if (i == 2)\n            {\n                _2686 = _2672.fa_shadow_split.z;\n            }\n            else\n            {\n                _2686 = _2672.fa_shadow_split.w;\n            }\n            _2678 = _2686;\n        }\n        _2660 = _2678;\n    }\n    return _2660;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2672)\n{\n    int param = (int(_2672.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2672)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3128 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2672);\n    int _3131 = entry & 3;\n    float _3134;\n    if (_3131 == 0)\n    {\n        _3134 = _3128.x;\n    }\n    else\n    {\n        float _3142;\n        if (_3131 == 1)\n        {\n            _3142 = _3128.y;\n        }\n        else\n        {\n            float _3150;\n            if (_3131 == 2)\n            {\n                _3150 = _3128.z;\n            }\n            else\n            {\n                _3150 = _3128.w;\n            }\n            _3142 = _3150;\n        }\n        _3134 = _3142;\n    }\n    return _3134;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2672)\n{\n    float _3177 = 0.125 * exp2(float(level0));\n    float _3183 = exp2(float(got - level0));\n    float _3206 = _3177 * _3183;\n    return float4(_2672.fa_vsm_win[got].xy + (floor((page + floor(((_2672.fa_vsm_win[level0].xy - _2672.fa_vsm_win[got].xy) / float2(_3177)) + float2(0.5))) / float2(_3183)) * _3206), _3206, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2672)\n{\n    float _3225 = 0.125 * exp2(float(level0));\n    float2 _3234 = floor((at - _2672.fa_vsm_win[level0].xy) / float2(_3225));\n    float _3236 = _3234.x;\n    bool _3237 = _3236 < 0.0;\n    bool _3244;\n    if (!_3237)\n    {\n        _3244 = _3234.y < 0.0;\n    }\n    else\n    {\n        _3244 = _3237;\n    }\n    bool _3251;\n    if (!_3244)\n    {\n        _3251 = _3236 >= 64.0;\n    }\n    else\n    {\n        _3251 = _3244;\n    }\n    bool _3258;\n    if (!_3251)\n    {\n        _3258 = _3234.y >= 64.0;\n    }\n    else\n    {\n        _3258 = _3251;\n    }\n    if (_3258)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3274 = (int2(_2672.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3234)) & int2(63);\n    int param = level0;\n    int param_1 = (_3274.y * 64) + _3274.x;\n    float _3286 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2672);\n    if (_3286 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3298 = (int(_3286 + 0.5) >> 14) & 15;\n    if (_3298 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3298;\n        float2 param_4 = _3234;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2672).xyz, _3286);\n    }\n    return float4(_2672.fa_vsm_win[level0].xy + (_3234 * _3225), _3225, _3286);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2672)\n{\n    int _3335 = int(found.w + 0.5);\n    int _3343 = (_3335 & 16383) - 1;\n    int _3349 = int(_2672.fa_vsm_az.w + 0.5);\n    float _3353 = found.z * 0.0078125;\n    float _3358;\n    if (_2672.fa_shadow_bias.y > 0.0)\n    {\n        _3358 = _2672.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3358 = found.z * 0.01171875;\n    }\n    float _3371 = _3358 * b.z;\n    int _3397 = _3343 / _3349;\n    float2 _3408 = float2(float(_3343 - (_3397 * _3349)), float(_3397)) * 136.0;\n    uv = ((_3408 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3371)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2672.fa_vsm_atlas.xy;\n    rect = float4((_3408 + float2(0.5)) / _2672.fa_vsm_atlas.xy, (_3408 + float2(135.5)) / _2672.fa_vsm_atlas.xy);\n    float _3442 = fast::max(_2672.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3447;\n    if (_2672.fa_shadow_bias.x > 0.0)\n    {\n        _3447 = _2672.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3447 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3371)) - _2672.fa_vsm_ax.w) * _2672.fa_vsm_ay.w, 0.0, 1.0) - ((_3447 * (1.0 + (0.5 * b.w))) / _3442), _3353, _3442, ((_3353 * fast::min(b.w, 3.0)) * 0.5) / _3442);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return (_3335 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2672)\n{\n    float _2975 = fast::max(_2672.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2980 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2986 = sqrt(1.0 - (_2980 * _2980));\n    float _2994 = fast::min(_2986 / fast::max(_2980, 0.20000000298023223876953125), 4.0);\n    float _2999;\n    if (_2672.fa_shadow_bias.y > 0.0)\n    {\n        _2999 = _2672.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2999 = 1.5 * _2672.fa_shadow_info[ci].x;\n    }\n    float4 _3024 = _2672.fa_shadow_mat[ci] * float4(world + (n * (_2999 * _2986)), 1.0);\n    rect = _2672.fa_shadow_rect[ci];\n    uv = _3024.xy;\n    z = float4(0.0);\n    float _3032 = _3024.x;\n    bool _3035 = _3032 < rect.x;\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3032 > rect.z;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3053;\n    if (!_3044)\n    {\n        _3053 = _3024.y < rect.y;\n    }\n    else\n    {\n        _3053 = _3044;\n    }\n    bool _3062;\n    if (!_3053)\n    {\n        _3062 = _3024.y > rect.w;\n    }\n    else\n    {\n        _3062 = _3053;\n    }\n    bool _3069;\n    if (!_3062)\n    {\n        _3069 = _3024.z > 1.0;\n    }\n    else\n    {\n        _3069 = _3062;\n    }\n    if (_3069)\n    {\n        return false;\n    }\n    float _3078;\n    if (_2672.fa_shadow_bias.x > 0.0)\n    {\n        _3078 = _2672.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3078 = 1.5 * _2672.fa_shadow_info[ci].x;\n    }\n    z = float4(_3024.z - ((_3078 * (1.0 + (0.5 * _2994))) / _2975), _2672.fa_shadow_info[ci].x, _2975, ((_2672.fa_shadow_info[ci].x * fast::min(_2994, 3.0)) * 0.5) / _2975);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2719 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2723;\n    if (conv.x < 0.5)\n    {\n        _2723 = _2719;\n    }\n    else\n    {\n        _2723 = (conv.y * conv.z) / (conv.z - (_2719 * (conv.z - conv.y)));\n    }\n    return _2723;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _976, thread float4& gl_FragCoord)\n{\n    float _2621;\n    if (gl_FragCoord.x >= _976.fa_stereo_px.x)\n    {\n        _2621 = _976.fa_stereo_px.x;\n    }\n    else\n    {\n        _2621 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2621, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _976, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2769 = fa_shadow_noise(_976, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2775 = float2(cos(_2769), sin(_2769));\n    float2 dir = _2775;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2784;\n        if (k < 0.0)\n        {\n            _2784 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2784 = k;\n        }\n        float _2806 = fast::clamp((_2784 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2824 = sqrt((float(i) + 0.5) * 0.0625) * _2806;\n            float2 param_3 = uv + (dir * (_2672.fa_shadow_bias.zw * _2824));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2838 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2838 < (zr - (_2824 * plane)))\n            {\n                sum += _2838;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2866 = sum / cnt;\n        float _2876;\n        if (k < 0.0)\n        {\n            _2876 = (-k) / fast::max(_2866, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2876 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2866, 0.0) * unit) * _2876) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2775;\n    }\n    float lit = 0.0;\n    int _2910 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2910; i_1++)\n    {\n        float _2929 = sqrt((float(i_1) + 0.5) / float(_2910)) * radius;\n        float2 param_7 = uv + (dir * (_2672.fa_shadow_bias.zw * _2929));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2929 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2910);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_shadow_tex)\n{\n    if (_976.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4431 = int(_2672.fa_shadow_cfg.x + 0.5);\n    if (_4431 < 1)\n    {\n        return 1.0;\n    }\n    bool _4440 = _2672.fa_shadow_lcfg.y > 0.5;\n    float _4450 = dot(world - _2672.fa_shadow_eye.xyz, _2672.fa_shadow_fwd.xyz);\n    float _4453;\n    if (_4440)\n    {\n        _4453 = _2672.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4431 - 1;\n        _4453 = fa_shadow_split_at(param, _2672);\n    }\n    if (_4450 > _4453)\n    {\n        return 1.0;\n    }\n    int _4475 = int(_2672.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4440)\n    {\n        int _4492 = int(_2672.fa_vsm_sel.w + 0.5);\n        float _4507 = log2(fast::max(((_2672.fa_vsm_sel.x * _4450) + _2672.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2672.fa_vsm_sel.z;\n        int _4512 = clamp(int(floor(_4507)), 0, _4492);\n        own = _4512;\n        if (((_2672.fa_shadow_cfg.y > 0.0) && (_4507 > 0.0)) && (_4512 < _4492))\n        {\n            t = fast::clamp((fract(_4507) - (1.0 - _2672.fa_shadow_cfg.y)) / _2672.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4537 = (_4475 == 2) && (own < _4492);\n        wide = _4537;\n        int _4539;\n        if (_4537)\n        {\n            _4539 = min((own + 2), _4492);\n        }\n        else\n        {\n            _4539 = own;\n        }\n        m = _4539;\n        end = _4492 + 1;\n        tries = _4492 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4555 = _4431 > 1;\n        bool _4562;\n        if (_4555)\n        {\n            _4562 = _4450 > _2672.fa_shadow_split.x;\n        }\n        else\n        {\n            _4562 = _4555;\n        }\n        if (_4562)\n        {\n            m = 1;\n        }\n        bool _4566 = _4431 > 2;\n        bool _4573;\n        if (_4566)\n        {\n            _4573 = _4450 > _2672.fa_shadow_split.y;\n        }\n        else\n        {\n            _4573 = _4566;\n        }\n        if (_4573)\n        {\n            m = 2;\n        }\n        bool _4577 = _4431 > 3;\n        bool _4584;\n        if (_4577)\n        {\n            _4584 = _4450 > _2672.fa_shadow_split.z;\n        }\n        else\n        {\n            _4584 = _4577;\n        }\n        if (_4584)\n        {\n            m = 3;\n        }\n        int _4588 = min(_4431, 4);\n        end = _4588;\n        tries = _4588;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4440)\n    {\n        pa = float4(dot(world, _2672.fa_vsm_ax.xyz), dot(world, _2672.fa_vsm_ay.xyz), dot(n, _2672.fa_vsm_ax.xyz), dot(n, _2672.fa_vsm_ay.xyz));\n        float _4624 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4630 = sqrt(1.0 - (_4624 * _4624));\n        pb = float4(dot(world, _2672.fa_vsm_az.xyz), dot(n, _2672.fa_vsm_az.xyz), _4630, fast::min(_4630 / fast::max(_4624, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4723;\n    int _4794;\n    float _4822;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4440)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4677 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2672);\n            float _4679 = _4677.w;\n            bool _4680 = _4679 >= 0.0;\n            has = _4680;\n            none = (_4679 > (-1.5)) && (!_4680);\n            if (_4680)\n            {\n                float4 param_3 = _4677;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4700 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2672);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4700;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4716 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2672);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4716;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4723 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4723 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4475;\n            float param_25 = _2672.fa_shadow_cfg.w;\n            float param_26 = _4723;\n            float _4765 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _976, fa_shadow_smp, gl_FragCoord, _2672, fa_shadow_tex);\n            v = _4765;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4794 = end;\n            }\n            else\n            {\n                _4794 = m + 1;\n            }\n            m = _4794;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4440)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2672.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4822 = fa_shadow_split_at(param_27, _2672);\n                }\n                else\n                {\n                    _4822 = _2672.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4841 = _2672.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2672) - _4822, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4450 - (fa_shadow_split_at(param_29, _2672) - _4841)) / _4841, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4440)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4440)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4890 = fast::max(_2672.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2672.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4450 - (_2672.fa_shadow_split.x - _4890)) / _4890, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4911;\n        if ((found + 1) < _4431)\n        {\n            _4911 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4911 = 1.0;\n        }\n        s = mix(s, _4911, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5101 = _976.fa_ct_b.y > 0.5;\n    bool _5107;\n    if (_5101)\n    {\n        _5107 = _976.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5107 = _5101;\n    }\n    if (_5107)\n    {\n        float _5121 = dot(_976.fa_ct_fwd.xyz, fa_world_pos) + _976.fa_ct_fwd.w;\n        float4 _5129 = float4(fa_world_pos, 1.0);\n        float _5135 = dot(_976.fa_ct_vpw, _5129);\n        if (_5135 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5154 = float2(dot(_976.fa_ct_vpx, _5129), dot(_976.fa_ct_vpy, _5129)) / float2(_5135);\n            float _5159 = (_5154.x * 0.5) + 0.5;\n            float _5163;\n            if (_976.fa_ct_a.y > 0.5)\n            {\n                _5163 = (_5154.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5163 = 0.5 - (_5154.y * 0.5);\n            }\n            bool _5179 = _5159 >= 0.0;\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5159 < 1.0;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5163 >= 0.0;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            bool _5197;\n            if (_5191)\n            {\n                _5197 = _5163 < 1.0;\n            }\n            else\n            {\n                _5197 = _5191;\n            }\n            if (_5197)\n            {\n                int2 _5213 = clamp(int2(float2(_5159, _5163) * _976.fa_ct_a.zw), int2(0), int2(_976.fa_ct_a.zw) - int2(1));\n                float4 _5221 = fa_screen_tex.read(uint2(_5213), 0);\n                bool _5224 = _5221.w > 0.5;\n                bool _5240;\n                if (_5224)\n                {\n                    _5240 = abs(_5121 - _5221.x) <= (((0.00200000009499490261077880859375 * _5121) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5240 = _5224;\n                }\n                if (_5240)\n                {\n                    rt_hit = true;\n                    rt_vis = _5221.y;\n                    if (_976.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5260 = fa_screen_tex.read(uint2((_5213 + int2(int(_976.fa_ct_a.z), 0))), 0);\n                        float _5261 = _5260.x;\n                        if (_5261 < 16777214.0)\n                        {\n                            float param = _5261;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5274 = _976.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5274)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5287 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _976, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2672, fa_shadow_tex);\n        sun = _5287;\n    }\n    if (rt_hit)\n    {\n        float _5292;\n        if (_5274)\n        {\n            _5292 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5292 = rt_vis;\n        }\n        return _5292;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5310 = clamp(p, int2(0), size - int2(1));\n    float4 _5317 = fa_screen_tex.read(uint2(_5310), 0);\n    bool _5320 = _5317.w > 0.5;\n    bool _5330;\n    if (_5320)\n    {\n        _5330 = abs(d - _5317.x) <= tol;\n    }\n    else\n    {\n        _5330 = _5320;\n    }\n    if (_5330)\n    {\n        best = fast::min(best, mod(floor(_5317.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5310;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2672)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3506 = int(face.y + 0.5);\n    int _3517 = 32 >> _3506;\n    int _3520 = 32 >> ((want < _3506) ? _3506 : want);\n    int n = _3520;\n    float2 _3532 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3544 = int2(fast::clamp(floor(_3532 * float(_3520)), float2(0.0), float2(float(_3520 - 1))));\n    int2 page = _3544;\n    int _3562 = (((((_3517 * _3517) - (_3520 * _3520)) * 4) / 3) + (_3544.y * _3520)) + _3544.x;\n    int param = int(face.x + 0.5) + (_3562 >> 2);\n    float4 _3572 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3575 = _3562 & 3;\n    float _3579;\n    if (_3575 == 0)\n    {\n        _3579 = _3572.x;\n    }\n    else\n    {\n        float _3587;\n        if (_3575 == 1)\n        {\n            _3587 = _3572.y;\n        }\n        else\n        {\n            float _3595;\n            if (_3575 == 2)\n            {\n                _3595 = _3572.z;\n            }\n            else\n            {\n                _3595 = _3572.w;\n            }\n            _3587 = _3595;\n        }\n        _3579 = _3587;\n    }\n    if (_3579 < 0.5)\n    {\n        return -1;\n    }\n    int _3614 = int(_3579 + 0.5);\n    int _3618 = (_3614 >> 14) & 15;\n    int _3620 = 32 >> _3618;\n    n = _3620;\n    float _3623 = float(_3620);\n    page = int2(fast::clamp(floor(_3532 * _3623), float2(0.0), float2(float(_3620 - 1))));\n    int _3635 = (_3614 & 16383) - 1;\n    int _3640 = int(_2672.fa_vsm_az.w + 0.5);\n    float _3651 = ((2.0 * face.z) * q.z) / (_3623 * 128.0);\n    float _3656;\n    if (biases.y > 0.0)\n    {\n        _3656 = biases.y;\n    }\n    else\n    {\n        _3656 = 1.5 * _3651;\n    }\n    float3 _3670 = q + (dq * _3656);\n    float _3678 = _3670.z;\n    int _3698 = _3635 / _3640;\n    float2 _3708 = float2(float(_3635 - (_3698 * _3640)), float(_3698)) * 136.0;\n    uv = ((_3708 + float2(4.0)) + fast::clamp(((((_3670.xy / float2((2.0 * face.z) * fast::max(_3678, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2672.fa_vsm_atlas.xy;\n    rect = float4((_3708 + float2(0.5)) / _2672.fa_vsm_atlas.xy, (_3708 + float2(135.5)) / _2672.fa_vsm_atlas.xy);\n    float _3738;\n    if (biases.x > 0.0)\n    {\n        _3738 = biases.x;\n    }\n    else\n    {\n        _3738 = 1.5 * _3651;\n    }\n    z = float4(_3678 - (_3738 * (1.0 + (0.5 * biases.z))), _3651, (_3651 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3614 >> 18);\n    return _3618;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_shadow_tex)\n{\n    bool _3772 = _976.fa_pbr.z < 0.5;\n    bool _3779;\n    if (!_3772)\n    {\n        _3779 = _2672.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3779 = _3772;\n    }\n    if (_3779)\n    {\n        return 1.0;\n    }\n    int param = (int(_2672.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3792 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3793 = _3792.x;\n    if (_3793 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3802 = int(_3793 + 0.5);\n    int param_1 = _3802;\n    float4 _3806 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3802 + 1;\n    float4 _3811 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3814 = _3806.y;\n    if (_3814 > 0.0)\n    {\n        float _3831 = 1.0 - smoothstep(0.75 * _3814, _3814, length(world - _2672.fa_shadow_eye.xyz));\n        fade = _3831;\n        if (_3831 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3839 = _3806.x;\n    bool _3840 = _3839 > 2.5;\n    int face = 0;\n    bool _3844 = _3839 > 3.5;\n    bool _3856;\n    if (!_3844)\n    {\n        bool _3849 = !_3840;\n        bool _3855;\n        if (_3849)\n        {\n            _3855 = _3839 > 1.5;\n        }\n        else\n        {\n            _3855 = _3849;\n        }\n        _3856 = _3855;\n    }\n    else\n    {\n        _3856 = _3844;\n    }\n    if (_3856)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3870 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3876 = sqrt(1.0 - (_3870 * _3870));\n    int _3881 = int(_3806.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3840)\n    {\n        int param_4 = _3802 + 2;\n        float4 _3900 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3802 + 3) + face;\n        float4 _3907 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3907.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3918 = world - lpos;\n        float3 axis;\n        if (_3844)\n        {\n            int param_6 = face;\n            float3 param_7 = _3918;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3876;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3802 + 4;\n            float3 _3948 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3802 + 5;\n            float3 _3954 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3802 + 6;\n            float3 _3960 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3918, _3948), dot(_3918, _3954), dot(_3918, _3960));\n            float3 _3980 = float3(dot(n, _3948), dot(n, _3954), dot(n, _3960));\n            axis = _3980;\n            dq = _3980 * _3876;\n        }\n        planes = _3900.xy;\n        bool _3990 = q.z < _3900.x;\n        bool _3999;\n        if (!_3990)\n        {\n            _3999 = q.z > planes.y;\n        }\n        else\n        {\n            _3999 = _3990;\n        }\n        bool _4012;\n        if (!_3999)\n        {\n            _4012 = abs(q.x) > (_3900.w * q.z);\n        }\n        else\n        {\n            _4012 = _3999;\n        }\n        bool _4025;\n        if (!_4012)\n        {\n            _4025 = abs(q.y) > (_3900.w * q.z);\n        }\n        else\n        {\n            _4025 = _4012;\n        }\n        if (_4025)\n        {\n            return 1.0;\n        }\n        float _4032 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3811.xy, fast::min(sqrt(1.0 - (_4032 * _4032)) / fast::max(abs(dot(n, _3918)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3907.xy, _3900.w, 0.0);\n        int _4105 = clamp(int(floor(log2(fast::max(fast::max((_2672.fa_vsm_sel.x * dot(world - _2672.fa_shadow_eye.xyz, _2672.fa_shadow_fwd.xyz)) + _2672.fa_vsm_sel.y, 0.0) / fast::max(_3900.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3811.z)), int(_3907.z + 0.5), 5);\n        own = _4105;\n        bool _4110 = (_3881 == 2) && (_4105 < 5);\n        wide = _4110;\n        tries = _4110 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4119 = (_3802 + 2) + (face * 6);\n        int param_15 = _4119;\n        int param_16 = _4119 + 1;\n        int param_17 = _4119 + 3;\n        float4 _4133 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4119 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4119 + 5;\n        float4 _4142 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4154 = _4142.x * fast::max(dot(_4133, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4171 = fast::clamp(dot(n, _4133.xyz), -1.0, 1.0);\n        float _4190 = fast::min(sqrt(1.0 - (_4171 * _4171)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4133, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4193 = _3811.y;\n        float _4195;\n        if (_4193 > 0.0)\n        {\n            _4195 = _4193;\n        }\n        else\n        {\n            _4195 = 1.5 * _4154;\n        }\n        float4 _4215 = float4(world + (n * (_4195 * _3876)), 1.0);\n        float _4219 = dot(_4133, _4215);\n        if (_4219 < _4142.y)\n        {\n            return 1.0;\n        }\n        float2 _4236 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4215), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4215)) / float2(_4219);\n        uv = _4236;\n        bool _4241 = _4236.x < rect.x;\n        bool _4250;\n        if (!_4241)\n        {\n            _4250 = uv.x > rect.z;\n        }\n        else\n        {\n            _4250 = _4241;\n        }\n        bool _4259;\n        if (!_4250)\n        {\n            _4259 = uv.y < rect.y;\n        }\n        else\n        {\n            _4259 = _4250;\n        }\n        bool _4268;\n        if (!_4259)\n        {\n            _4268 = uv.y > rect.w;\n        }\n        else\n        {\n            _4268 = _4259;\n        }\n        if (_4268)\n        {\n            return 1.0;\n        }\n        float _4274 = _3811.x;\n        float _4276;\n        if (_4274 > 0.0)\n        {\n            _4276 = _4274;\n        }\n        else\n        {\n            _4276 = 1.5 * _4154;\n        }\n        z = float4(_4219 - (_4276 * (1.0 + (0.5 * _4190))), _4154, (_4154 * fast::min(_4190, 3.0)) * 0.5, 0.0);\n        planes = _4142.yz;\n    }\n    float s = -1.0;\n    int _4316;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4348;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3840)\n        {\n            if (wide)\n            {\n                _4316 = min((own + 2), 5);\n            }\n            else\n            {\n                _4316 = own;\n            }\n            int param_20 = _4316;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4337 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2672);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4337;\n            if (_4337 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4348 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4348 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3881;\n        float param_37 = _3806.w;\n        float param_38 = _4348;\n        float _4391 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _976, fa_shadow_smp, gl_FragCoord, _2672, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4391 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4391;\n        if (_3840)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4411;\n    if (s < 0.0)\n    {\n        _4411 = 1.0;\n    }\n    else\n    {\n        _4411 = mix(1.0, s, fade);\n    }\n    return _4411;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5693 = _976.fa_ct_b.w > 0.5;\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = _976.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    bool _5705;\n    if (_5699)\n    {\n        _5705 = _2672.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5705 = _5699;\n    }\n    if (_5705)\n    {\n        int param = (int(_2672.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5717 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5718 = _5717.z;\n        if (_5718 > 0.5)\n        {\n            traced = true;\n            float _5731 = dot(_976.fa_ct_fwd.xyz, world) + _976.fa_ct_fwd.w;\n            float _5737 = ((0.00200000009499490261077880859375 * _5731) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5743 = float4(world, 1.0);\n            float _5748 = dot(_976.fa_ct_vpw, _5743);\n            if (_5748 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5765 = float2(dot(_976.fa_ct_vpx, _5743), dot(_976.fa_ct_vpy, _5743)) / float2(_5748);\n                float _5770 = (_5765.x * 0.5) + 0.5;\n                float _5774;\n                if (_976.fa_ct_a.y > 0.5)\n                {\n                    _5774 = (_5765.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5774 = 0.5 - (_5765.y * 0.5);\n                }\n                bool _5790 = _5770 >= 0.0;\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5770 < 1.0;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5774 >= 0.0;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                bool _5808;\n                if (_5802)\n                {\n                    _5808 = _5774 < 1.0;\n                }\n                else\n                {\n                    _5808 = _5802;\n                }\n                if (_5808)\n                {\n                    int2 _5815 = int2(_976.fa_ct_a.zw);\n                    int2 _5826 = clamp(int2(float2(_5770, _5774) * _976.fa_ct_a.zw), int2(0), _5815 - int2(1));\n                    bool _5829 = _5718 < 1.5;\n                    float _5830;\n                    if (_5829)\n                    {\n                        _5830 = 1.0;\n                    }\n                    else\n                    {\n                        _5830 = (_5718 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5844 = fa_screen_tex.read(uint2(_5826), 0);\n                    bool _5847 = _5844.w > 0.5;\n                    bool _5857;\n                    if (_5847)\n                    {\n                        _5857 = abs(_5731 - _5844.x) <= _5737;\n                    }\n                    else\n                    {\n                        _5857 = _5847;\n                    }\n                    if (_5857)\n                    {\n                        best = mod(floor(_5844.z / _5830), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5826;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5826 + int2(-1);\n                        int2 param_2 = _5815;\n                        float param_3 = _5731;\n                        float param_4 = _5737;\n                        float param_5 = _5830;\n                        float param_6 = best;\n                        float _5882 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5882;\n                        int2 param_7 = _5826 + int2(0, -1);\n                        int2 param_8 = _5815;\n                        float param_9 = _5731;\n                        float param_10 = _5737;\n                        float param_11 = _5830;\n                        float param_12 = _5882;\n                        float _5896 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5896;\n                        int2 param_13 = _5826 + int2(1, -1);\n                        int2 param_14 = _5815;\n                        float param_15 = _5731;\n                        float param_16 = _5737;\n                        float param_17 = _5830;\n                        float param_18 = _5896;\n                        float _5910 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5910;\n                        int2 param_19 = _5826 + int2(-1, 0);\n                        int2 param_20 = _5815;\n                        float param_21 = _5731;\n                        float param_22 = _5737;\n                        float param_23 = _5830;\n                        float param_24 = _5910;\n                        float _5924 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5924;\n                        int2 param_25 = _5826 + int2(1, 0);\n                        int2 param_26 = _5815;\n                        float param_27 = _5731;\n                        float param_28 = _5737;\n                        float param_29 = _5830;\n                        float param_30 = _5924;\n                        float _5938 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5938;\n                        int2 param_31 = _5826 + int2(-1, 1);\n                        int2 param_32 = _5815;\n                        float param_33 = _5731;\n                        float param_34 = _5737;\n                        float param_35 = _5830;\n                        float param_36 = _5938;\n                        float _5952 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5952;\n                        int2 param_37 = _5826 + int2(0, 1);\n                        int2 param_38 = _5815;\n                        float param_39 = _5731;\n                        float param_40 = _5737;\n                        float param_41 = _5830;\n                        float param_42 = _5952;\n                        float _5966 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5966;\n                        int2 param_43 = _5826 + int2(1);\n                        int2 param_44 = _5815;\n                        float param_45 = _5731;\n                        float param_46 = _5737;\n                        float param_47 = _5830;\n                        float param_48 = _5966;\n                        float _5980 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5980;\n                    }\n                    if ((_976.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5999 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5815.x, 0))), 0);\n                        float _6003;\n                        if (_5829)\n                        {\n                            _6003 = _5999.y;\n                        }\n                        else\n                        {\n                            float _6011;\n                            if (_5718 < 2.5)\n                            {\n                                _6011 = _5999.z;\n                            }\n                            else\n                            {\n                                _6011 = _5999.w;\n                            }\n                            _6003 = _6011;\n                        }\n                        if (_6003 < 16777214.0)\n                        {\n                            float param_49 = _6003;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6030 = !traced;\n    bool _6037;\n    if (!_6030)\n    {\n        _6037 = _976.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6037 = _6030;\n    }\n    if (_6037)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6050 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _976, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2672, fa_shadow_tex);\n        m = _6050;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_screen_tex)\n{\n    bool _8181 = _976.fa_ct_a.x < 0.5;\n    bool _8188;\n    if (!_8181)\n    {\n        _8188 = _2672.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8188 = _8181;\n    }\n    if (_8188)\n    {\n        return 1.0;\n    }\n    int param = (int(_2672.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8201 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _8202 = _8201.y;\n    float len = _8202;\n    if (_8202 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8212 = _976.fa_stereo_px.x > 0.0;\n    bool _8220;\n    if (_8212)\n    {\n        _8220 = gl_FragCoord.x >= _976.fa_stereo_px.x;\n    }\n    else\n    {\n        _8220 = _8212;\n    }\n    float4 _8221;\n    if (_8220)\n    {\n        _8221 = _976.fa_camera_pos_r;\n    }\n    else\n    {\n        _8221 = _976.fa_camera_pos;\n    }\n    float _8232 = length(world - _8221.xyz);\n    float _8241 = 1.0 - smoothstep(0.5 * _976.fa_ct_b.x, _976.fa_ct_b.x, _8232);\n    if (_8241 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8247 = len;\n    float _8250 = fast::min(_8247, 0.89999997615814208984375 * dist);\n    len = _8250;\n    float _8255 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8232);\n    float _8260 = _8255 + (0.5 * _8250);\n    float3 _8266 = world + (gn * _8255);\n    float _8268 = fa_shadow_noise(_976, gl_FragCoord);\n    float occ = 0.0;\n    float _8329;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8283 = (float(k) + _8268) * 0.083333335816860198974609375;\n        float3 _8291 = _8266 + (l * (_8283 * len));\n        float4 _8297 = float4(_8291, 1.0);\n        float _8302 = dot(_976.fa_ct_vpw, _8297);\n        if (_8302 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8320 = float2(dot(_976.fa_ct_vpx, _8297), dot(_976.fa_ct_vpy, _8297)) / float2(_8302);\n        float _8324 = _8320.x * 0.5;\n        float _8325 = _8324 + 0.5;\n        if (_976.fa_ct_a.y > 0.5)\n        {\n            _8329 = (_8320.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8329 = 0.5 - (_8320.y * 0.5);\n        }\n        bool _8345 = _8325 < 0.0;\n        bool _8352;\n        if (!_8345)\n        {\n            _8352 = _8325 >= 1.0;\n        }\n        else\n        {\n            _8352 = _8345;\n        }\n        bool _8359;\n        if (!_8352)\n        {\n            _8359 = _8329 < 0.0;\n        }\n        else\n        {\n            _8359 = _8352;\n        }\n        bool _8366;\n        if (!_8359)\n        {\n            _8366 = _8329 >= 1.0;\n        }\n        else\n        {\n            _8366 = _8359;\n        }\n        if (_8366)\n        {\n            break;\n        }\n        float4 _8390 = fa_screen_tex.read(uint2(clamp(int2(float2(_8325, _8329) * _976.fa_ct_a.zw), int2(0), int2(_976.fa_ct_a.zw) - int2(1))), 0);\n        if (_8390.w < 0.5)\n        {\n            continue;\n        }\n        float _8408 = (dot(_976.fa_ct_fwd.xyz, _8291) + _976.fa_ct_fwd.w) - _8390.x;\n        if ((_8408 > _8255) && (_8408 < _8260))\n        {\n            occ = fast::max(occ, (1.0 - (_8283 * _8283)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8325, 0.5 - _8324), fast::min(_8329, 1.0 - _8329))));\n        }\n    }\n    return 1.0 - (occ * _8241);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2672, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _9128 = fa_baked_keep(param, fa_pv_cover, _976, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_9128 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _976, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9154 = fa_light_sample_n(param_2, param_3, param_4, _976, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _16667 = _9154.color;\n    float _16668 = _9154.attenuation;\n    float _16669 = _9154.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9158 = shadow_always || fa_light_is_area;\n    bool _9165;\n    if (!_9158)\n    {\n        _9165 = _2672.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9165 = _9158;\n    }\n    bool _9174;\n    if (!_9165)\n    {\n        _9174 = dot(seen, _9154.direction) > 0.0;\n    }\n    else\n    {\n        _9174 = _9165;\n    }\n    bool _9183;\n    if (!_9174)\n    {\n        _9183 = dot(coat, _9154.direction) > 0.0;\n    }\n    else\n    {\n        _9183 = _9174;\n    }\n    bool _9190;\n    if (_9183)\n    {\n        _9190 = _9154.type == 0;\n    }\n    else\n    {\n        _9190 = _9183;\n    }\n    if (_9190 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9154.direction;\n        float _9201 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _976, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2672, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _16669 = _9201;\n        _16667 = (_16667 * _9201) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9218;\n        if (_9183)\n        {\n            _9218 = _9154.type != 0;\n        }\n        else\n        {\n            _9218 = _9183;\n        }\n        bool _9224;\n        if (_9218)\n        {\n            _9224 = _16668 > 0.0;\n        }\n        else\n        {\n            _9224 = _9218;\n        }\n        if (_9224)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _976);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9154.direction;\n            float _9243 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _976, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2672, fa_shadow_tex, fa_screen_tex);\n            _16669 = _9243;\n            _16667 = (_16667 * _9243) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9262;\n    if (_9183)\n    {\n        _9262 = _976.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9262 = _9183;\n    }\n    bool _9268;\n    if (_9262)\n    {\n        _9268 = _16668 > 0.0;\n    }\n    else\n    {\n        _9268 = _9262;\n    }\n    if (_9268)\n    {\n        float _9275;\n        if (_9154.type == 0)\n        {\n            _9275 = 1000000000.0;\n        }\n        else\n        {\n            _9275 = _9154._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9154.direction;\n        float param_18 = _9275;\n        float _9293 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _976, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2672, fa_screen_tex);\n        _16669 *= _9293;\n        _16667 *= _9293;\n    }\n    float _9306 = _16668;\n    float _9307 = _9306 * _9128;\n    _16668 = _9307;\n    float3 _9311 = _16667;\n    float3 _9312 = _9311 * _9128;\n    _16667 = _9312;\n    return LightSample{ _9154.direction, _9312, _9307, _16669, _9154._distance, _9154.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9383 = v - (n * dot(v, n));\n    float3 t = _9383;\n    float _9387 = dot(_9383, _9383);\n    float l2 = _9387;\n    if (_9387 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9397;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9397 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9397 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9397;\n        l2 = dot(_9397, _9397);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9784;\n    if ((j == 0) || (j == 7))\n    {\n        _9784 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9794;\n        if ((j == 3) || (j == 4))\n        {\n            _9794 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9794 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9784 = _9794;\n    }\n    float _9815;\n    if ((j == 1) || (j == 2))\n    {\n        _9815 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9824;\n        if ((j == 5) || (j == 6))\n        {\n            _9824 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9824 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9815 = _9824;\n    }\n    return (pc + (ex * _9784)) + (ey * _9815);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9432 = dot(a, a);\n    float _9436 = dot(b, b);\n    if ((_9432 < 1.0000000195414813782625560981111e-24) || (_9436 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9450 = a * rsqrt(_9432);\n    float3 _9455 = b * rsqrt(_9436);\n    float _9459 = dot(_9450, _9455);\n    float _9462 = abs(_9459);\n    float g = (((((((((((0.0416471660137176513671875 * _9462) - 0.1924748718738555908203125) * _9462) + 0.4179156124591827392578125) * _9462) - 0.616057217121124267578125) * _9462) + 0.777722418308258056640625) * _9462) - 0.999542415142059326171875) * _9462) + 1.570791721343994140625;\n    if (_9459 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9459 * _9459), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9450, _9455) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9519 = a.z > 0.0;\n    bool _9523 = b.z > 0.0;\n    if (_9519 && _9523)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9519 != _9523)\n        {\n            float3 _9558 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9558.z = 0.0;\n            if (_9519)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9558;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9558;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9558;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9558;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9607 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9633 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9659 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9685 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9607;\n    float3 param_1 = _9633;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9633;\n    float3 param_7 = _9659;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9659;\n    float3 param_13 = _9685;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9685;\n    float3 param_19 = _9607;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9853 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9871;\n    for (int k = 0; k < (2 * _9853); k++)\n    {\n        bool _9868 = k >= _9853;\n        if (_9868)\n        {\n            _9871 = k - _9853;\n        }\n        else\n        {\n            _9871 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9853 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9917 = 2 * _9871;\n            int param_4 = _9917 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9917 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9917 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9868));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9965 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9868)\n        {\n            float2 _17005 = sum;\n            _17005.y = _17005.y + _9965;\n            sum = _17005;\n        }\n        else\n        {\n            float2 _17008 = sum;\n            _17008.x = _17008.x + _9965;\n            sum = _17008;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9989 = fa_light_base(param, _976);\n    int param_1 = _9989;\n    int param_2 = _9989 + 1;\n    int param_3 = _9989 + 2;\n    int param_4 = _9989 + 4;\n    float4 _10011 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9989 + 5;\n    float4 _10016 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9989 + 6;\n    float4 _10021 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _10022 = _10021.w;\n    float3 _10027 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _10029 = _10022 < 1.5;\n    bool _10036;\n    if (_10029)\n    {\n        _10036 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _10027) >= 0.0;\n    }\n    else\n    {\n        _10036 = _10029;\n    }\n    if (_10036)\n    {\n        return float3(0.0);\n    }\n    bool _10045 = (_10022 > 0.5) && _10029;\n    float _10049 = _10045 ? 1.0539000034332275390625 : 1.0;\n    float3 _10052 = _10011.xyz;\n    float _10054 = _10011.w;\n    float3 _10060 = _10016.xyz;\n    float _10062 = _10016.w;\n    float3 up = _10060 * (_10062 * _10049);\n    float _10068;\n    if (_10045)\n    {\n        _10068 = (3.1415927410125732421875 * _10054) * _10054;\n    }\n    else\n    {\n        _10068 = (4.0 * _10054) * _10062;\n    }\n    if (_10022 > 1.5)\n    {\n        float3 _10094 = cross(_10052, -_10027);\n        float3 perp = _10094;\n        float _10098 = dot(_10094, _10094);\n        float3 _10101;\n        if (_10098 > 1.0000000133514319600180897396058e-10)\n        {\n            _10101 = perp * rsqrt(_10098);\n        }\n        else\n        {\n            _10101 = _10060;\n        }\n        perp = _10101;\n        up = _10101 * _10062;\n    }\n    float _10122 = fast::max(_10068, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10132 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10132;\n    float3 param_10 = n;\n    float3 param_11 = _10027;\n    float3 param_12 = _10132;\n    float3 param_13 = n;\n    float3 param_14 = _10052 * (_10054 * _10049);\n    float3 param_15 = _10132;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10163 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10163;\n    float2 param_21 = _10163 + float2(64.0, 0.0);\n    float4 _10173 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10022;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10185 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10185.x) + (((f0 * _10173.x) + ((float3(f90) - f0) * _10173.y)) * _10185.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_10027, _10027)) + _10122) / _10122) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _976) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7792 = 1.0 / alpha;\n    return ((2.0 + _7792) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7792)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7827 = fast::max(dot(L.nc, l), 0.0);\n    float _7833 = fast::max(dot(L.nc, h), 0.0);\n    float _7842 = ((_7833 * _7833) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7842) * _7842)) * (0.5 / fast::max(mix((2.0 * _7827) * L.coat_ndv, _7827 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7827)) * _7827;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _976, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10222;\n    if (bool(L.sheen_on))\n    {\n        _10222 = L.sheen_scale;\n    }\n    else\n    {\n        _10222 = 1.0;\n    }\n    float3 result = base * (L.keep * _10222);\n    float3 _10235 = fast::normalize(l + v);\n    int param = li;\n    float3 _10246 = fa_light_rgb(param, _976, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10255 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10235), 0.0);\n        float param_3 = _10255;\n        float param_4 = ndv;\n        result += ((L.sheen * _10246) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10255)) * _10255) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10235;\n        float param_8 = fast::max(dot(v, _10235), 0.0);\n        result += (_10246 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7695 = tdh / at;\n    float _7699 = bdh / ab;\n    float _7711 = ((_7695 * _7695) + (_7699 * _7699)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7711) * _7711);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7895 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7899 = fast::max(_7895 * 0.25, 1.0);\n    float _7921 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7925 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7921) * powr(sqrt(fast::max(1.0 - (_7921 * _7921), 0.0)), _7895)) * (_7895 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7925) * powr(sqrt(fast::max(1.0 - (_7925 * _7925), 0.0)), _7899)) * (_7899 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7972 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7985 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8051 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8051) * _8051);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7985 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7972);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7985;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7985 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7972, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7972));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5351 = clamp(p, int2(0), size - int2(1));\n    float4 _5358 = fa_screen_tex.read(uint2(_5351), 0);\n    float _5364 = abs(d - _5358.x);\n    if ((_5358.w > 0.5) && (_5364 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5364;\n        fa_rt_many_px = _5351;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _976, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5381 = float4(world, 1.0);\n    float2 _5400 = float2(dot(_976.fa_ct_vpx, _5381), dot(_976.fa_ct_vpy, _5381)) / float2(fast::max(dot(_976.fa_ct_vpw, _5381), 9.9999997473787516355514526367188e-05));\n    float _5409;\n    if (_976.fa_ct_a.y > 0.5)\n    {\n        _5409 = (_5400.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5409 = 0.5 - (_5400.y * 0.5);\n    }\n    int2 _5427 = int2(_976.fa_ct_a.zw);\n    int2 _5438 = clamp(int2(float2((_5400.x * 0.5) + 0.5, _5409) * _976.fa_ct_a.zw), int2(0), _5427 - int2(1));\n    float _5447 = dot(_976.fa_ct_fwd.xyz, world) + _976.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5438;\n    int2 param_1 = _5427;\n    float param_2 = _5447;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5447)))\n    {\n        int2 param_3 = _5438 + int2(-1, 0);\n        int2 param_4 = _5427;\n        float param_5 = _5447;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _5438 + int2(1, 0);\n        int2 param_7 = _5427;\n        float param_8 = _5447;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _5438 + int2(0, -1);\n        int2 param_10 = _5427;\n        float param_11 = _5447;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _5438 + int2(0, 1);\n        int2 param_13 = _5427;\n        float param_14 = _5447;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _5438 + int2(-1);\n        int2 param_16 = _5427;\n        float param_17 = _5447;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _5438 + int2(1, -1);\n        int2 param_19 = _5427;\n        float param_20 = _5447;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _5438 + int2(-1, 1);\n        int2 param_22 = _5427;\n        float param_23 = _5447;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _5438 + int2(1);\n        int2 param_25 = _5427;\n        float param_26 = _5447;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5438 + int2(-2, 0);\n        int2 param_28 = _5427;\n        float param_29 = _5447;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _5438 + int2(2, 0);\n        int2 param_31 = _5427;\n        float param_32 = _5447;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _5438 + int2(0, -2);\n        int2 param_34 = _5427;\n        float param_35 = _5447;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _5438 + int2(0, 2);\n        int2 param_37 = _5427;\n        float param_38 = _5447;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _5438 + int2(-2);\n        int2 param_40 = _5427;\n        float param_41 = _5447;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _5438 + int2(2, -2);\n        int2 param_43 = _5427;\n        float param_44 = _5447;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _5438 + int2(-2, 2);\n        int2 param_46 = _5427;\n        float param_47 = _5447;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _5438 + int2(2);\n        int2 param_49 = _5427;\n        float param_50 = _5447;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _5438 + int2(-3, 0);\n        int2 param_52 = _5427;\n        float param_53 = _5447;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _5438 + int2(3, 0);\n        int2 param_55 = _5427;\n        float param_56 = _5447;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _5438 + int2(0, -3);\n        int2 param_58 = _5427;\n        float param_59 = _5447;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _5438 + int2(0, 3);\n        int2 param_61 = _5427;\n        float param_62 = _5447;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _5661 = _5427.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _5661, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_5661, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6960 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6963 = _6960.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6963 * _6963, exp2((-9.27999973297119140625) * ndv)) * _6963) + _6960.y)) + _6960.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6395 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6402 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6409 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6415 = dot(bx.xyz, d);\n    float _6419 = dot(by.xyz, d);\n    float _6423 = dot(bz.xyz, d);\n    float _6429;\n    if (_6415 > 9.9999999747524270787835121154785e-07)\n    {\n        _6429 = (1.0 - _6395) / _6415;\n    }\n    else\n    {\n        float _6443;\n        if (_6415 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6443 = ((-1.0) - _6395) / _6415;\n        }\n        else\n        {\n            _6443 = 1000000015047466219876688855040.0;\n        }\n        _6429 = _6443;\n    }\n    float tx = _6429;\n    float _6460;\n    if (_6419 > 9.9999999747524270787835121154785e-07)\n    {\n        _6460 = (1.0 - _6402) / _6419;\n    }\n    else\n    {\n        float _6473;\n        if (_6419 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6473 = ((-1.0) - _6402) / _6419;\n        }\n        else\n        {\n            _6473 = 1000000015047466219876688855040.0;\n        }\n        _6460 = _6473;\n    }\n    float ty = _6460;\n    float _6489;\n    if (_6423 > 9.9999999747524270787835121154785e-07)\n    {\n        _6489 = (1.0 - _6409) / _6423;\n    }\n    else\n    {\n        float _6502;\n        if (_6423 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6502 = ((-1.0) - _6409) / _6423;\n        }\n        else\n        {\n            _6502 = 1000000015047466219876688855040.0;\n        }\n        _6489 = _6502;\n    }\n    float _6514 = tx;\n    float _6517 = (_6514 > 0.0) ? _6514 : 1000000015047466219876688855040.0;\n    tx = _6517;\n    float _6518 = ty;\n    float _6521 = (_6518 > 0.0) ? _6518 : 1000000015047466219876688855040.0;\n    ty = _6521;\n    float _6531 = fast::min(_6517, fast::min(_6521, (_6489 > 0.0) ? _6489 : 1000000015047466219876688855040.0));\n    if (_6531 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6547 = (fa_world_pos + (d * _6531)) - posw.xyz;\n    float3 _6552;\n    if (dot(_6547, _6547) > 1.0000000133514319600180897396058e-10)\n    {\n        _6552 = fast::normalize(_6547);\n    }\n    else\n    {\n        _6552 = d;\n    }\n    return _6552;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6228;\n    if (lv == 0)\n    {\n        _6228 = 0.0;\n    }\n    else\n    {\n        _6228 = res + 2.0;\n    }\n    float _6238;\n    if (lv == 0)\n    {\n        _6238 = 0.0;\n    }\n    else\n    {\n        _6238 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6228, _6238)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6284;\n    if (res > 64.5)\n    {\n        _6284 = 5.0;\n    }\n    else\n    {\n        _6284 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6299 = fast::clamp(rough, 0.0, 1.0) * (_6284 - 1.0);\n    int _6306 = int(fast::min(floor(_6299), _6284 - 2.0));\n    float _6311 = _6299 - float(_6306);\n    float3 param = d;\n    float2 _6315 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6306;\n    float2 param_4 = _6315;\n    float3 _6325 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6311 < 0.00200000009499490261077880859375)\n    {\n        return _6325;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6306 + 1;\n    float2 param_8 = _6315;\n    return mix(_6325, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6311));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _976, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6578 = (1.0 - _976.fa_rpa_tile.w) - _976.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6582 = _6578 > 0.0005000000237487256526947021484375;\n    bool _6588;\n    if (_6582)\n    {\n        _6588 = _976.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6588 = _6582;\n    }\n    if (_6588)\n    {\n        float _6594 = rough * rough;\n        float _6623 = 0.60000002384185791015625 * _6594;\n        outc = mix(mix(_976.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_976.fa_env_horizon.xyz, _976.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6594)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6623, 0.0500000007450580596923828125 + _6623, d.y))), ((_976.fa_env_sky.xyz + _976.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6594 * 0.60000002384185791015625)) * _6578;\n    }\n    float4 _6687;\n    float4 _6708;\n    float4 _6722;\n    float4 _6736;\n    float4 _6750;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _976.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6578;\n        bool _6677;\n        if (_6582)\n        {\n            _6677 = _976.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6677 = _6582;\n        }\n        bool run = _6677;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6687 = _976.fa_rpa_tile;\n            }\n            else\n            {\n                _6687 = _976.fa_rpb_tile;\n            }\n            origin = _6687.xy;\n            res = _6687.z;\n            wgt = _6687.w;\n            run = _6687.w > 0.0;\n            if (t == 1)\n            {\n                _6708 = _976.fa_rpa_pos;\n            }\n            else\n            {\n                _6708 = _976.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6722 = _976.fa_rpa_bx;\n            }\n            else\n            {\n                _6722 = _976.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6736 = _976.fa_rpa_by;\n            }\n            else\n            {\n                _6736 = _976.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6750 = _976.fa_rpa_bz;\n            }\n            else\n            {\n                _6750 = _976.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6708;\n                float4 param_2 = _6722;\n                float4 param_3 = _6736;\n                float4 param_4 = _6750;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_976);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _976, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7515 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7515, _7515) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7515), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7543;\n            if (L.aniso >= 0.0)\n            {\n                _7543 = L.b;\n            }\n            else\n            {\n                _7543 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7543, v), _7543), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7574 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7574.x) + (float3(L.f90) * _7574.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7644 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7644.x) + _7644.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _976, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _976, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14201 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14201 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _976, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14201);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _976)\n{\n    return fast::max(floor(_976.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _976)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _976).y;\n    }\n    return float2(_976.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _976, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8510 = fa_xm_size(param, _976);\n    int param_1 = k;\n    float2 _8514 = fa_xm_origin(param_1, _976);\n    float2 _8520 = (uv * _8510) - float2(0.5);\n    float2 _8523 = fract(_8520);\n    float2 _8526 = floor(_8520);\n    float2 param_2 = _8510;\n    float2 param_3 = _8514;\n    float2 param_4 = _8526;\n    float2 param_5 = _8510;\n    float2 param_6 = _8514;\n    float2 param_7 = _8526 + float2(1.0, 0.0);\n    float2 param_8 = _8510;\n    float2 param_9 = _8514;\n    float2 param_10 = _8526 + float2(0.0, 1.0);\n    float2 param_11 = _8510;\n    float2 param_12 = _8514;\n    float2 param_13 = _8526 + float2(1.0);\n    float4 _8568 = float4(_8523.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8568), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8568), float4(_8523.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _976, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8587 = fast::max(_976.fa_tr_b.w - 1.0, 0.0);\n    float _8591 = fast::clamp(lod, 0.0, _8587);\n    int _8595 = int(floor(_8591));\n    int param = _8595;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1, _976, fa_shadow_smp, fa_screen_tex);\n    float _8605 = float(_8595);\n    float _8606 = _8591 - _8605;\n    bool _8608 = _8606 > 0.001000000047497451305389404296875;\n    bool _8615;\n    if (_8608)\n    {\n        _8615 = _8605 < _8587;\n    }\n    else\n    {\n        _8615 = _8608;\n    }\n    if (_8615)\n    {\n        int param_2 = _8595 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _976, fa_shadow_smp, fa_screen_tex), float4(_8606));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _976, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8641 = fa_env_brdf(param, param_1);\n    float3 _8665 = ((float3(1.0) - fast::clamp((f0 * _8641.x) + (float3(f90) * _8641.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8665;\n    float _8671 = fast::max(s.thickness, 0.0);\n    bool _8676 = _8671 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8676)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8671);\n    }\n    bool _8701 = _976.fa_tr_a.w > 1.5;\n    bool _8707;\n    if (_8701)\n    {\n        _8707 = _976.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8707 = _8701;\n    }\n    bool _8714;\n    if (!_8707)\n    {\n        _8714 = _976.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8714 = _8707;\n    }\n    if (_8714)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8729 = float4(fa_world_pos, 1.0);\n    float _8734 = dot(_976.fa_ct_vpw, _8729);\n    float2 uv0 = float2(0.5);\n    if (_8734 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8752 = float2(dot(_976.fa_ct_vpx, _8729), dot(_976.fa_ct_vpy, _8729)) / float2(_8734);\n        float _8760;\n        if (_976.fa_ct_a.y > 0.5)\n        {\n            _8760 = (_8752.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8760 = 0.5 - (_8752.y * 0.5);\n        }\n        uv0 = float2((_8752.x * 0.5) + 0.5, _8760);\n    }\n    if (_976.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8781 = fa_xm_size(param_2, _976);\n        float2 _8789 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8781);\n        if (fa_screen_tex.read(uint2(int2(_8789)), 0).w > 0.5)\n        {\n            int _8809 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8831 = abs(dx) > _8809;\n                    bool _8839;\n                    if (!_8831)\n                    {\n                        _8839 = abs(dy) > _8809;\n                    }\n                    else\n                    {\n                        _8839 = _8831;\n                    }\n                    if (_8839)\n                    {\n                        continue;\n                    }\n                    float4 _8860 = fa_screen_tex.read(uint2(int2(fast::clamp(_8789 + float2(float(dx), float(dy)), float2(0.0), _8781 - float2(1.0)))), 0);\n                    if (_8860.w > 0.5)\n                    {\n                        acc += _8860.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8665 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8676)\n    {\n        float4 _8908 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8671), 1.0);\n        float _8913 = dot(_976.fa_ct_vpw, _8908);\n        uv = float2(0.5);\n        if (_8913 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8930 = float2(dot(_976.fa_ct_vpx, _8908), dot(_976.fa_ct_vpy, _8908)) / float2(_8913);\n            float _8938;\n            if (_976.fa_ct_a.y > 0.5)\n            {\n                _8938 = (_8930.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8938 = 0.5 - (_8930.y * 0.5);\n            }\n            uv = float2((_8930.x * 0.5) + 0.5, _8938);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_976.fa_tr_b.w - 1.0, 0.0);\n    float4 _8972 = fa_xm_sample(param_3, param_4, _976, fa_shadow_smp, fa_screen_tex);\n    bool _8976 = _976.fa_tr_a.w > 1.10000002384185791015625;\n    bool _8982;\n    if (_8976)\n    {\n        _8982 = _976.fa_tr_a.w < 1.5;\n    }\n    else\n    {\n        _8982 = _8976;\n    }\n    if (_8982)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)) * (1.0 - fast::clamp(_8972.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _8972.xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2672)\n{\n    if (_2672.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2672.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4955 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4958;\n            if (_4955 == 0)\n            {\n                _4958 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4966;\n                if (_4955 == 1)\n                {\n                    _4966 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4974;\n                    if (_4955 == 2)\n                    {\n                        _4974 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4982;\n                        if (_4955 == 3)\n                        {\n                            _4982 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4982 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4955 == 4));\n                        }\n                        _4974 = _4982;\n                    }\n                    _4966 = _4974;\n                }\n                _4958 = _4966;\n            }\n            paint = mix(_4958, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5014 = int(_2672.fa_shadow_cfg.x + 0.5);\n    float _5024 = dot(world - _2672.fa_shadow_eye.xyz, _2672.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5027 = _5014 > 0;\n    bool _5036;\n    if (_5027)\n    {\n        int param = _5014 - 1;\n        _5036 = _5024 <= fa_shadow_split_at(param, _2672);\n    }\n    else\n    {\n        _5036 = _5027;\n    }\n    if (_5036)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5040 = _5014 > 1;\n        bool _5047;\n        if (_5040)\n        {\n            _5047 = _5024 > _2672.fa_shadow_split.x;\n        }\n        else\n        {\n            _5047 = _5040;\n        }\n        if (_5047)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5051 = _5014 > 2;\n        bool _5058;\n        if (_5051)\n        {\n            _5058 = _5024 > _2672.fa_shadow_split.y;\n        }\n        else\n        {\n            _5058 = _5051;\n        }\n        if (_5058)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5062 = _5014 > 3;\n        bool _5069;\n        if (_5062)\n        {\n            _5069 = _5024 > _2672.fa_shadow_split.z;\n        }\n        else\n        {\n            _5069 = _5062;\n        }\n        if (_5069)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _976)\n{\n    if (_976.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14253 = int(fa_pv_info.x + 0.5);\n    float3 _14257;\n    if (_14253 == 0)\n    {\n        _14257 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14264;\n        if (_14253 == 1)\n        {\n            _14264 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14264 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14253 == 2));\n        }\n        _14257 = _14264;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14257 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10793 = int2(frag) & int2(3);\n    int _10796 = _10793.x;\n    int _10799 = _10793.y;\n    int _10800 = _10799 & 1;\n    int _10813 = _10799 >> 1;\n    return (float((4 * ((2 * ((_10796 & 1) ^ _10800)) + _10800)) + ((2 * ((_10796 >> 1) ^ _10813)) + _10813)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _976, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10836 = _976.fa_retro.z > 0.5;\n    if (_10836)\n    {\n        float3 param = c;\n        float3 _10841 = fa_linear_to_srgb(param);\n        c = _10841;\n    }\n    float _10846 = exp2(_976.fa_retro.x) - 1.0;\n    float _10851;\n    if (_976.fa_retro.y > 0.5)\n    {\n        float _10861;\n        if (gl_FragCoord.x >= _976.fa_stereo_px.x)\n        {\n            _10861 = _976.fa_stereo_px.x;\n        }\n        else\n        {\n            _10861 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10861, 0.0);\n        _10851 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10851 = 0.5;\n    }\n    c = floor((c * _10846) + float3(_10851)) / float3(_10846);\n    if (_10836)\n    {\n        float3 param_2 = c;\n        float3 _10891 = fa_srgb_to_linear(param_2);\n        c = _10891;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _976 [[buffer(1)]], constant fa_material& _10323 [[buffer(5)]], constant fa_shadows& _2672 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16135 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16135 = -_16135;\n    }\n    float2 param = in.fa_uv;\n    float2 _15160 = fa_retro_uv(param, _976, gl_FragCoord);\n    bool _15167 = _976.fa_stereo_px.x > 0.0;\n    bool _15175;\n    if (_15167)\n    {\n        _15175 = gl_FragCoord.x >= _976.fa_stereo_px.x;\n    }\n    else\n    {\n        _15175 = _15167;\n    }\n    float4 _15176;\n    if (_15175)\n    {\n        _15176 = _976.fa_camera_pos_r;\n    }\n    else\n    {\n        _15176 = _976.fa_camera_pos;\n    }\n    float3 _15188 = fast::normalize(_15176.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _976, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16135, in.fa_world_tangent, _15160, in.fa_vertex_color, _15188, short(gl_FrontFacing) };\n    Surface _15196 = fa_standard_surface(param_2, _976, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16166 = _15196.albedo;\n    float _16167 = _15196.alpha;\n    float3 _16168 = _15196.normal;\n    float _16169 = _15196.metallic;\n    float _16170 = _15196.roughness;\n    float _16171 = _15196.occlusion;\n    float3 _16172 = _15196.emission;\n    float _16173 = _15196.clearcoat;\n    float _16174 = _15196.clearcoat_roughness;\n    float3 _16175 = _15196.sheen_color;\n    float _16176 = _15196.sheen_roughness;\n    float _16177 = _15196.anisotropy;\n    float _16178 = _15196.anisotropy_rotation;\n    float _16179 = _15196.specular;\n    float _16180 = _15196.ior;\n    float3 _16181 = _15196.specular_color;\n    float _16182 = _15196.transmission;\n    float _16183 = _15196.thickness;\n    float3 _16184 = _15196.attenuation_color;\n    float _16185 = _15196.attenuation_distance;\n    float _16186 = _15196.hair;\n    float _16187 = _15196.hair_shift;\n    float _16188 = _15196.hair_secondary_shift;\n    float3 _16189 = _15196.hair_secondary_color;\n    float _16190 = _15196.hair_wrap;\n    float2 _16191 = _15196.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16135, in.fa_world_tangent, _15160, in.fa_vertex_color, _15188, short(gl_FrontFacing) };\n    Surface param_4 = _15196;\n    surface(param_3, param_4, tint, _10323);\n    _16166 = param_4.albedo;\n    _16167 = param_4.alpha;\n    _16168 = param_4.normal;\n    _16169 = param_4.metallic;\n    _16170 = param_4.roughness;\n    _16171 = param_4.occlusion;\n    _16172 = param_4.emission;\n    _16173 = param_4.clearcoat;\n    _16174 = param_4.clearcoat_roughness;\n    _16175 = param_4.sheen_color;\n    _16176 = param_4.sheen_roughness;\n    _16177 = param_4.anisotropy;\n    _16178 = param_4.anisotropy_rotation;\n    _16179 = param_4.specular;\n    _16180 = param_4.ior;\n    _16181 = param_4.specular_color;\n    _16182 = param_4.transmission;\n    _16183 = param_4.thickness;\n    _16184 = param_4.attenuation_color;\n    _16185 = param_4.attenuation_distance;\n    _16186 = param_4.hair;\n    _16187 = param_4.hair_shift;\n    _16188 = param_4.hair_secondary_shift;\n    _16189 = param_4.hair_secondary_color;\n    _16190 = param_4.hair_wrap;\n    _16191 = param_4.hair_flow;\n    if (_976.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n        fa_ground_blend(param_5, param_6, _976, fa_light_tex, fa_shadow_smp, fa_smp, fa_emissive_tex);\n        _16166 = param_6.albedo;\n        _16167 = param_6.alpha;\n        _16168 = param_6.normal;\n        _16169 = param_6.metallic;\n        _16170 = param_6.roughness;\n        _16171 = param_6.occlusion;\n        _16172 = param_6.emission;\n        _16173 = param_6.clearcoat;\n        _16174 = param_6.clearcoat_roughness;\n        _16175 = param_6.sheen_color;\n        _16176 = param_6.sheen_roughness;\n        _16177 = param_6.anisotropy;\n        _16178 = param_6.anisotropy_rotation;\n        _16179 = param_6.specular;\n        _16180 = param_6.ior;\n        _16181 = param_6.specular_color;\n        _16182 = param_6.transmission;\n        _16183 = param_6.thickness;\n        _16184 = param_6.attenuation_color;\n        _16185 = param_6.attenuation_distance;\n        _16186 = param_6.hair;\n        _16187 = param_6.hair_shift;\n        _16188 = param_6.hair_secondary_shift;\n        _16189 = param_6.hair_secondary_color;\n        _16190 = param_6.hair_wrap;\n        _16191 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16135;\n    float3 param_9 = _16166;\n    float3 param_10 = _16168;\n    fa_apply_decals(param_7, param_8, param_9, param_10, _976, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _16166 = param_9;\n    _16168 = param_10;\n    if (_976.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n        float3 param_12 = _16135;\n        fa_apply_weather(param_11, param_12, fa_footprint, _976, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _16166 = param_11.albedo;\n        _16167 = param_11.alpha;\n        _16168 = param_11.normal;\n        _16169 = param_11.metallic;\n        _16170 = param_11.roughness;\n        _16171 = param_11.occlusion;\n        _16172 = param_11.emission;\n        _16173 = param_11.clearcoat;\n        _16174 = param_11.clearcoat_roughness;\n        _16175 = param_11.sheen_color;\n        _16176 = param_11.sheen_roughness;\n        _16177 = param_11.anisotropy;\n        _16178 = param_11.anisotropy_rotation;\n        _16179 = param_11.specular;\n        _16180 = param_11.ior;\n        _16181 = param_11.specular_color;\n        _16182 = param_11.transmission;\n        _16183 = param_11.thickness;\n        _16184 = param_11.attenuation_color;\n        _16185 = param_11.attenuation_distance;\n        _16186 = param_11.hair;\n        _16187 = param_11.hair_shift;\n        _16188 = param_11.hair_secondary_shift;\n        _16189 = param_11.hair_secondary_color;\n        _16190 = param_11.hair_wrap;\n        _16191 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_976.fa_emissive.w > 0.5)\n    {\n        result = _16166;\n    }\n    else\n    {\n        float3 _15260 = fast::normalize(_16168);\n        bool _15266 = _976.fa_pv.y > 0.5;\n        bool _15272;\n        if (_15266)\n        {\n            _15272 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15272 = _15266;\n        }\n        if (_15272)\n        {\n            float3 param_13 = _15260;\n            float3 param_14 = _15188;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, _976, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15283 = fast::clamp(_16169, 0.0, 1.0);\n        float _15287 = fast::clamp(_16170, 0.0500000007450580596923828125, 1.0);\n        float _15291 = _15287 * _15287;\n        float _15295 = _15291 * _15291;\n        float _15300 = fast::max(dot(_15260, _15188), 9.9999997473787516355514526367188e-05);\n        float _15306 = 1.0 - _15283;\n        float _15307 = fast::clamp(_16182, 0.0, 1.0) * _15306;\n        float3 _15316 = (_16166 * _15306) * (1.0 - _15307);\n        float3 _15323 = mix(float3(0.039999999105930328369140625), _16166, float3(_15283));\n        float3 f0 = _15323;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _16135, in.fa_world_tangent, _15160, in.fa_vertex_color, _15188, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n        float3 param_17 = _15260;\n        float3 param_18 = _15188;\n        float param_19 = _15283;\n        float param_20 = _15287;\n        float3 param_21 = _15323;\n        FaLayers _15339 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15260;\n        float3 lit = (fa_indirect_diffuse(param_22, fa_pv_light, fa_pv_cover, _976, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15316) * _16171;\n        if (_15339.on)\n        {\n            lit *= _15339.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_976.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15437;\n        float _15508;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15380 = fa_cl_light(param_23, _976, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_24 = _15380;\n            if (fa_baked_keep(param_24, fa_pv_cover, _976, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15394 = (_976.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15401;\n            if (_15394)\n            {\n                int param_25 = _15380;\n                _15401 = !fa_light_looped(param_25, _976, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _15401 = _15394;\n            }\n            if (_15401)\n            {\n                continue;\n            }\n            float3 sgn = _16135;\n            bool _15410 = _976.fa_leaf_a.x > 0.0;\n            bool _15417;\n            if (_15410)\n            {\n                int param_26 = _15380;\n                _15417 = fa_light_type(param_26, _976, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _15417 = _15410;\n            }\n            if (_15417)\n            {\n                int param_27 = _15380;\n                float3 param_28 = in.fa_world_pos;\n                float3 param_29 = _16135;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29, _976, fa_light_tex, fa_shadow_smp);\n            }\n            bool _15436;\n            if (_15339.on)\n            {\n                _15436 = _15339.coat > 0.0;\n            }\n            else\n            {\n                _15436 = _15339.on;\n            }\n            if (_15436)\n            {\n                _15437 = _15339.nc;\n            }\n            else\n            {\n                _15437 = _15260;\n            }\n            bool _15457;\n            if (!_15410)\n            {\n                _15457 = _15339.on && _15339.hair_on;\n            }\n            else\n            {\n                _15457 = _15410;\n            }\n            int param_30 = _15380;\n            float3 param_31 = in.fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15260;\n            float3 param_34 = _15437;\n            bool param_35 = _15457;\n            LightSample _15472 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _976, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2672, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _15479 = dot(_15260, _15472.direction);\n            float _15480 = fast::max(_15479, 0.0);\n            float _15486 = _15472.attenuation * _15472.shadow;\n            float3 _15491 = fast::normalize(_15472.direction + _15188);\n            float _15496 = fast::max(dot(_15260, _15491), 0.0);\n            float _15501 = fast::max(dot(_15188, _15491), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15339.on)\n                {\n                    _15508 = _15339.f90;\n                }\n                else\n                {\n                    _15508 = 1.0;\n                }\n                int param_36 = _15380;\n                float3 param_37 = in.fa_world_pos;\n                float3 param_38 = _15260;\n                float3 param_39 = _15188;\n                float3 param_40 = _15316;\n                float3 param_41 = f0;\n                float param_42 = _15508;\n                float param_43 = _15287;\n                float param_44 = _15300;\n                float param_45 = _15486;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _976, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_15339.on)\n                {\n                    FaLayers param_46 = _15339;\n                    float3 param_47 = area;\n                    int param_48 = _15380;\n                    float3 param_49 = _15260;\n                    float3 param_50 = _15188;\n                    float3 param_51 = _15472.direction;\n                    float param_52 = _15300;\n                    float param_53 = _15486;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, _976, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15339.on)\n                {\n                    FaLayers param_54 = _15339;\n                    float3 param_55 = _15316;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15260;\n                    float3 param_58 = _15188;\n                    float3 param_59 = _15472.direction;\n                    float3 param_60 = _15491;\n                    float param_61 = _15480;\n                    float param_62 = _15300;\n                    float param_63 = _15496;\n                    float param_64 = _15501;\n                    float param_65 = _15291;\n                    float param_66 = _15295;\n                    int param_67 = _15380;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67, _976, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _15486));\n                }\n                else\n                {\n                    float _15612 = ((_15496 * _15496) * (_15295 - 1.0)) + 1.0;\n                    int param_68 = _15380;\n                    lit += (((_15316 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15501, 5.0))) * (((_15295 / ((3.1415927410125732421875 * _15612) * _15612)) * (0.5 / fast::max(mix((2.0 * _15480) * _15300, _15480 + _15300, _15291), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15480))) * (fa_light_rgb(param_68, _976, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_15480 * _15486));\n                }\n            }\n            if (_15410 && (!fa_light_is_area))\n            {\n                float _15680 = fast::clamp(-_15479, 0.0, 1.0);\n                if (_15680 > 0.0)\n                {\n                    int param_69 = _15380;\n                    lit += (((_15316 * _976.fa_leaf_b.xyz) * (fa_light_rgb(param_69, _976, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_15486 * _15680) * powr(fast::clamp(dot(_15188, -_15472.direction), 9.9999997473787516355514526367188e-05, 1.0), _976.fa_leaf_a.y)) * _976.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_976.fa_gi_px.z > 0.5)\n        {\n            float3 param_70 = in.fa_world_pos;\n            float3 param_71 = _15316;\n            float3 param_72 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _15731 = fa_rt_many(param_70, param_71, param_72, fa_rt_many_px, fa_rt_many_err, _976, fa_shadow_smp, fa_screen_tex);\n            lit += _15731;\n        }\n        FaLayers param_73 = _15339;\n        float3 param_74 = _15260;\n        float3 param_75 = _15188;\n        float3 param_76 = f0;\n        float param_77 = _15287;\n        float param_78 = _16171;\n        float3 param_79 = _15260;\n        float param_80 = _15287;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78, _976, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_79, param_80, fa_pv_light, fa_pv_cover, _976, fa_env_smp, fa_probe_atlas));\n        if (_15307 > 0.0)\n        {\n            float _15762;\n            if (_15339.on)\n            {\n                _15762 = _15339.f90;\n            }\n            else\n            {\n                _15762 = 1.0;\n            }\n            float _15770;\n            if (_15339.on)\n            {\n                _15770 = _15339.base_scale;\n            }\n            else\n            {\n                _15770 = 1.0;\n            }\n            Surface param_81 = Surface{ _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n            float3 param_82 = _15260;\n            float3 param_83 = _15188;\n            float param_84 = _15287;\n            float3 param_85 = f0;\n            float param_86 = _15762;\n            float param_87 = _15770;\n            float param_88 = _15307;\n            float param_89 = fa_tr_blend;\n            float3 _15794 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, _976, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_89;\n            lit += _15794;\n        }\n        result = lit;\n    }\n    float3 _15801 = result;\n    float3 _15802 = _15801 + _16172;\n    result = _15802;\n    float3 param_90 = _15802;\n    float3 param_91 = in.fa_world_pos;\n    float3 _15808 = fa_shadow_debug(param_90, param_91, fa_vsm_level, fa_vsm_fresh, _2672);\n    result = _15808;\n    float3 param_92 = _15808;\n    result = fa_pv_debug(param_92, fa_pv_cover, fa_pv_info, _976);\n    bool _15814 = _976.fa_fog.w > 0.0;\n    bool _15821;\n    if (!_15814)\n    {\n        _15821 = _976.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _15821 = _15814;\n    }\n    if (_15821)\n    {\n        bool _15837;\n        if (_15167)\n        {\n            _15837 = gl_FragCoord.x >= _976.fa_stereo_px.x;\n        }\n        else\n        {\n            _15837 = _15167;\n        }\n        float4 _15838;\n        if (_15837)\n        {\n            _15838 = _976.fa_camera_pos_r;\n        }\n        else\n        {\n            _15838 = _976.fa_camera_pos;\n        }\n        float3 _15848 = in.fa_world_pos - _15838.xyz;\n        float _15854 = dot(_15848, _976.fa_fog_c.xyz);\n        bool _15858 = _976.fa_fog_c.w > 0.5;\n        float _15859;\n        if (_15858)\n        {\n            _15859 = _15854;\n        }\n        else\n        {\n            _15859 = length(_15848);\n        }\n        float _15871 = _15859 - _976.fa_fog_b.x;\n        if (_15871 > 0.0)\n        {\n            float _15880 = _976.fa_fog.w * _15871;\n            float tau = _15880 * _15880;\n            if (_976.fa_fog_b.y > 0.0)\n            {\n                float _15896;\n                if (_15858)\n                {\n                    _15896 = in.fa_world_pos.y - (_976.fa_fog_c.y * _15854);\n                }\n                else\n                {\n                    bool _15916;\n                    if (_15167)\n                    {\n                        _15916 = gl_FragCoord.x >= _976.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15916 = _15167;\n                    }\n                    float4 _15917;\n                    if (_15916)\n                    {\n                        _15917 = _976.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15917 = _976.fa_camera_pos;\n                    }\n                    _15896 = _15917.y;\n                }\n                float _15936 = mix(_15896, in.fa_world_pos.y, fast::clamp(_976.fa_fog_b.x / _15859, 0.0, 1.0));\n                float _15940 = in.fa_world_pos.y - _15936;\n                float _15945 = _15936 - _976.fa_fog_b.z;\n                float _15950 = in.fa_world_pos.y - _976.fa_fog_b.z;\n                bool _15953 = _15945 <= 0.0;\n                bool _15954 = !_15953;\n                bool _15960;\n                if (_15954)\n                {\n                    _15960 = _976.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15960 = _15953;\n                }\n                float _15961;\n                if (_15960)\n                {\n                    _15961 = _976.fa_fog_b.y;\n                }\n                else\n                {\n                    _15961 = _976.fa_fog_b.y * exp(-fast::min(_976.fa_fog_b.w * _15945, 80.0));\n                }\n                bool _15988;\n                if (_15954)\n                {\n                    _15988 = _976.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15988 = _15953;\n                }\n                float _15989;\n                if (_15988)\n                {\n                    _15989 = _976.fa_fog_b.y * _15945;\n                }\n                else\n                {\n                    _15989 = (_976.fa_fog_b.y * (1.0 - exp(-fast::min(_976.fa_fog_b.w * _15945, 80.0)))) / _976.fa_fog_b.w;\n                }\n                bool _16014 = _15950 <= 0.0;\n                bool _16021;\n                if (!_16014)\n                {\n                    _16021 = _976.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16021 = _16014;\n                }\n                float _16022;\n                if (_16021)\n                {\n                    _16022 = _976.fa_fog_b.y * _15950;\n                }\n                else\n                {\n                    _16022 = (_976.fa_fog_b.y * (1.0 - exp(-fast::min(_976.fa_fog_b.w * _15950, 80.0)))) / _976.fa_fog_b.w;\n                }\n                float _16049;\n                if (abs(_15940) < 0.001000000047497451305389404296875)\n                {\n                    _16049 = _15961;\n                }\n                else\n                {\n                    _16049 = (_16022 - _15989) / _15940;\n                }\n                tau += (_15871 * fast::max(_16049, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_976.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_15859 - _976.fa_retro_b.x) / fast::max(_976.fa_retro_b.y - _976.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _976.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _16097 = fa_tr_blend;\n    float _16100 = fast::max(_16097, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _16100;\n    if (_16100 > 0.0)\n    {\n        float _16106 = 1.0 - fa_tr_blend;\n        result /= float3(_16106);\n        _16167 *= _16106;\n    }\n    if (_976.fa_retro.x > 0.0)\n    {\n        float3 param_93 = result;\n        float3 _16123 = fa_retro_depth(param_93, _976, gl_FragCoord);\n        result = _16123;\n    }\n    out.fa_frag_color = float4(result, _16167);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10323",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10323",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10323",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2672",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10323",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _692, thread float4& gl_FragCoord)\n{\n    float2 _697;\n    if (_692.fa_retro_b.z > 0.5)\n    {\n        _697 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _697 = uv;\n    }\n    return _697;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _229;\n    if (info.x < 0.0)\n    {\n        _229 = (-1.0) - info.x;\n    }\n    else\n    {\n        _229 = info.x;\n    }\n    int _241 = int(_229);\n    int param = _241 + (level0 >> 1);\n    float4 _248 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _253;\n    if ((level0 & 1) == 0)\n    {\n        _253 = _248.xy;\n    }\n    else\n    {\n        _253 = _248.zw;\n    }\n    float2 _272 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _275 = fract(uv);\n    float2 _290 = fast::min(floor((_275 * _272) * float2(0.0078125)), ceil(_272 * float2(0.0078125)) - float2(1.0));\n    int _306 = (int(_253.x) + (int(_290.y) * int(_253.y))) + int(_290.x);\n    int param_1 = (_241 + 8) + (_306 >> 2);\n    float4 _315 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _319 = _306 & 3;\n    float _323;\n    if (_319 == 0)\n    {\n        _323 = _315.x;\n    }\n    else\n    {\n        float _331;\n        if (_319 == 1)\n        {\n            _331 = _315.y;\n        }\n        else\n        {\n            float _339;\n            if (_319 == 2)\n            {\n                _339 = _315.z;\n            }\n            else\n            {\n                _339 = _315.w;\n            }\n            _331 = _339;\n        }\n        _323 = _331;\n    }\n    float _353 = fast::max(_323 - 1.0, 0.0);\n    float _358 = floor(_353 * 0.000244140625);\n    float _363 = _353 - (_358 * 4096.0);\n    float _368 = floor(_363 * 0.015625);\n    float2 _384 = fast::max(floor(info.yz * exp2(-_358)), float2(1.0));\n    return float4((((float2(_363 - (_368 * 64.0), _368) * 136.0) + float2(4.0)) + fast::clamp((_275 * _384) - (fast::min(floor(_290 * exp2(float(level0) - _358)), ceil(_384 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _384 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _441 = dx * info.yz;\n    float2 _446 = dy * info.yz;\n    float _450 = dot(_441, _441);\n    float _454 = dot(_446, _446);\n    float _476 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _487 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_450, _454), fast::max(_450, _454) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _476);\n    float _490 = floor(_487);\n    weight = _487 - _490;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_490);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_490 + 1.0, _476));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _517 = dx * tap.zw;\n    float2 _522 = dy * tap.zw;\n    float _530 = fast::max(length(_517), length(_522)) * side;\n    float _534;\n    if (_530 > 4.0)\n    {\n        _534 = 4.0 / _530;\n    }\n    else\n    {\n        _534 = 1.0;\n    }\n    return float4(_517 * _534, _522 * _534);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _576 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _582 = fast::min(_576, float2(128.0) - _576);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_582.x, _582.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _674 = fa_linear_to_srgb(param);\n        c = _674;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _682 = fa_srgb_to_linear(param_1);\n            c = _682;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _115;\n    if (bool(i.front_facing))\n    {\n        _115 = i.world_normal;\n    }\n    else\n    {\n        _115 = -i.world_normal;\n    }\n    float3 _139 = fast::normalize(i.world_tangent.xyz - (_115 * dot(_115, i.world_tangent.xyz)));\n    float3 _167 = fast::normalize(((_139 * m.x) + ((cross(_115, _139) * i.world_tangent.w) * m.y)) + (_115 * m.z));\n    float3 _170;\n    if (bool(i.front_facing))\n    {\n        _170 = _167;\n    }\n    else\n    {\n        _170 = -_167;\n    }\n    return _170;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _692, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _723 = dfdx(i.uv);\n    float2 _727 = dfdy(i.uv);\n    float4 base_t;\n    if (_692.fa_vt[0].z > 0.5)\n    {\n        float4 param = _692.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _723;\n        float2 param_3 = _727;\n        float param_4 = _692.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _723;\n        float2 param_9 = _727;\n        float4 param_10 = param_5;\n        float param_11 = _692.fa_vt[0].w;\n        float4 _769 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _723;\n        float2 param_13 = _727;\n        float4 param_14 = param_6;\n        float param_15 = _692.fa_vt[0].w;\n        float4 _780 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_769.xy, _769.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_780.xy, _780.zw)), float4(param_7));\n        if (_692.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _692.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_692.fa_env_horizon.w));\n    }\n    float param_19 = _692.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _839 = fa_tex_fix(param_21, param_22);\n    float4 _1947 = base_t;\n    _1947.x = _839.x;\n    _1947.y = _839.y;\n    _1947.z = _839.z;\n    base_t = _1947;\n    float4 _854 = (_1947 * _692.fa_base_color) * i.vertex_color;\n    float3 _1879 = i.world_normal;\n    float2 _1902 = float2(0.0);\n    if (_692.fa_maps.z > 0.5)\n    {\n        float2 _876 = dfdx(i.uv);\n        float2 _880 = dfdy(i.uv);\n        float4 normal_t;\n        if (_692.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _692.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _876;\n            float2 param_26 = _880;\n            float param_27 = _692.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _876;\n            float2 param_32 = _880;\n            float4 param_33 = param_28;\n            float param_34 = _692.fa_vt[1].w;\n            float4 _919 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _876;\n            float2 param_36 = _880;\n            float4 param_37 = param_29;\n            float param_38 = _692.fa_vt[1].w;\n            float4 _930 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_919.xy, _919.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_930.xy, _930.zw)), float4(param_30));\n            if (_692.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _692.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_692.fa_env_horizon.w));\n        }\n        float param_42 = _692.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _989 = fa_tex_fix(param_44, param_45);\n        float3 m = (_989 * 2.0) - float3(1.0);\n        bool _996 = _692.fa_layers_f.w > 0.5;\n        bool _1003;\n        if (_996)\n        {\n            _1003 = _692.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1003 = _996;\n        }\n        if (_1003)\n        {\n            _1902 = m.xy;\n        }\n        else\n        {\n            float3 _1012 = m;\n            float2 _1014 = _1012.xy * _692.fa_maps.x;\n            float3 _1956 = _1012;\n            _1956.x = _1014.x;\n            _1956.y = _1014.y;\n            m = _1956;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1956;\n            _1879 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1028 = dfdx(i.uv);\n    float2 _1032 = dfdy(i.uv);\n    float4 mrt;\n    if (_692.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _692.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1028;\n        float2 param_51 = _1032;\n        float param_52 = _692.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1028;\n        float2 param_57 = _1032;\n        float4 param_58 = param_53;\n        float param_59 = _692.fa_vt[2].w;\n        float4 _1071 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1028;\n        float2 param_61 = _1032;\n        float4 param_62 = param_54;\n        float param_63 = _692.fa_vt[2].w;\n        float4 _1082 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1071.xy, _1071.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1082.xy, _1082.zw)), float4(param_55));\n        if (_692.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _692.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_692.fa_env_horizon.w));\n    }\n    float param_67 = _692.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1140 = fa_tex_fix(param_69, param_70);\n    float4 _1960 = mrt;\n    _1960.x = _1140.x;\n    _1960.y = _1140.y;\n    _1960.z = _1140.z;\n    mrt = _1960;\n    float2 _1166 = dfdx(i.uv);\n    float2 _1170 = dfdy(i.uv);\n    float4 occ_t;\n    if (_692.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _692.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1166;\n        float2 param_74 = _1170;\n        float param_75 = _692.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1166;\n        float2 param_80 = _1170;\n        float4 param_81 = param_76;\n        float param_82 = _692.fa_vt[3].w;\n        float4 _1209 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1166;\n        float2 param_84 = _1170;\n        float4 param_85 = param_77;\n        float param_86 = _692.fa_vt[3].w;\n        float4 _1220 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1209.xy, _1209.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1220.xy, _1220.zw)), float4(param_78));\n        if (_692.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _692.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_692.fa_env_horizon.w));\n    }\n    float param_90 = _692.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1280 = fa_tex_fix(param_92, param_93);\n    float2 _1292 = dfdx(i.uv);\n    float2 _1296 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_692.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _692.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1292;\n        float2 param_97 = _1296;\n        float param_98 = _692.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1292;\n        float2 param_103 = _1296;\n        float4 param_104 = param_99;\n        float param_105 = _692.fa_vt[4].w;\n        float4 _1335 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1292;\n        float2 param_107 = _1296;\n        float4 param_108 = param_100;\n        float param_109 = _692.fa_vt[4].w;\n        float4 _1346 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1335.xy, _1335.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1346.xy, _1346.zw)), float4(param_101));\n        if (_692.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _692.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_692.fa_env_horizon.w));\n    }\n    if (_692.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _692.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1416 = fa_tex_fix(param_115, param_116);\n    float _1884 = _692.fa_layers_a.x;\n    float _1885 = _692.fa_layers_a.y;\n    float _1888 = _692.fa_layers_a.z;\n    float _1887 = _692.fa_layers_b.w;\n    float _1890 = _692.fa_layers_c.x;\n    if (_692.fa_layers_c.z > 0.5)\n    {\n        if (mod(_692.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1884 *= _1280.y;\n            _1885 *= _1280.z;\n            _1887 *= occ_t.w;\n        }\n        if (_692.fa_layers_c.z > 1.5)\n        {\n            _1888 *= mrt.x;\n            _1890 *= mrt.w;\n        }\n    }\n    return Surface{ _854.xyz, _854.w, _1879, fast::clamp(_692.fa_pbr.x * _1140.z, 0.0, 1.0), fast::clamp(_692.fa_pbr.y * _1140.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_692.fa_maps.y * (_1280.x - 1.0)), _692.fa_emissive.xyz + (_692.fa_model_emissive.xyz * _1416), _1884, _1885, _692.fa_layers_b.xyz, _1887, _1888, _692.fa_layers_a.w, _1890, _692.fa_layers_c.y, _692.fa_layers_d.xyz, _692.fa_tr_a.x, _692.fa_tr_a.y, _692.fa_tr_b.xyz, _692.fa_tr_a.z, _692.fa_layers_e.x, _692.fa_layers_e.y, _692.fa_layers_e.z, _692.fa_layers_f.xyz, _692.fa_layers_e.w, _1902 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _193)\n{\n    s.emission += ((tint.xyz * tint.w) * _193.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _692 [[buffer(1)]], constant fa_material& _193 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1750 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1750 = -_1750;\n    }\n    float2 param = in.fa_uv;\n    float2 _1584 = fa_retro_uv(param, _692, gl_FragCoord);\n    bool _1592 = _692.fa_stereo_px.x > 0.0;\n    bool _1600;\n    if (_1592)\n    {\n        _1600 = gl_FragCoord.x >= _692.fa_stereo_px.x;\n    }\n    else\n    {\n        _1600 = _1592;\n    }\n    float4 _1601;\n    if (_1600)\n    {\n        _1601 = _692.fa_camera_pos_r;\n    }\n    else\n    {\n        _1601 = _692.fa_camera_pos;\n    }\n    float3 _1614 = fast::normalize(_1601.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1750, in.fa_world_tangent, _1584, in.fa_vertex_color, _1614, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1750, in.fa_world_tangent, _1584, in.fa_vertex_color, _1614, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _692, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _193);\n    float3 _1629 = fast::normalize(param_3.normal);\n    float3 _1644 = fast::normalize(float3(dot(in.fa_pre_r0, _1629), dot(in.fa_pre_r1, _1629), dot(in.fa_pre_r2, _1629)));\n    float _1656 = _1644.z;\n    float2 e = _1644.xy / float2((abs(_1644.x) + abs(_1644.y)) + abs(_1656));\n    if (_1656 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1699 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1706;\n    if (_1699)\n    {\n        _1706 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1706 = _1699;\n    }\n    if (_1706)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_193",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_692",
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
            "inst_name": "_193",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_692",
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
            "inst_name": "_193",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_692",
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
            "inst_name": "_193",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_692",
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
