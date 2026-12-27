{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "a4bf7ef5a00915593762c45dd167b095002d8f1589140a8600b8ddf72f45d5e3",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _7058 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _964, thread float4& gl_FragCoord)\n{\n    float2 _10743;\n    if (_964.fa_retro_b.z > 0.5)\n    {\n        _10743 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10743 = uv;\n    }\n    return _10743;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1922 = _964.fa_cl_info.x < 0.0;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _964.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    bool _1937;\n    if (!_1929)\n    {\n        _1937 = _964.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1937 = _1929;\n    }\n    bool _1944;\n    if (!_1937)\n    {\n        _1944 = _964.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1944 = _1937;\n    }\n    bool _1951;\n    if (!_1944)\n    {\n        _1951 = _964.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1951 = _1944;\n    }\n    if (_1951)\n    {\n        return float4(0.0);\n    }\n    float4 _1961 = float4(world_pos, 1.0);\n    float _1967 = dot(_964.fa_cl_vpw, _1961);\n    if (!(_1967 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1989 = float2(dot(_964.fa_cl_vpx, _1961), dot(_964.fa_cl_vpy, _1961)) / float2(_1967);\n    int _1993 = int(_964.fa_cl_grid.x);\n    int _1997 = int(_964.fa_cl_grid.y);\n    int param = (int(_964.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_964.fa_cl_fwd.xyz, world_pos) + _964.fa_cl_fwd.w, _964.fa_cl_grid.w) / _964.fa_cl_grid.w) * _964.fa_cl_grid.z)), 0, int(_964.fa_cl_info.y) - 1) * _1997) + clamp(int(floor(((_1989.y * 0.5) + 0.5) * _964.fa_cl_grid.y)), 0, _1997 - 1)) * _1993)) + clamp(int(floor(((_1989.x * 0.5) + 0.5) * _964.fa_cl_grid.x)), 0, _1993 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2073 = fa_cluster_texel(param, _964, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2073.x), int(_2073.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9040 = dot(_964.fa_ct_fwd.xyz, world_pos) + _964.fa_ct_fwd.w;\n    float _9043 = fwidth(_9040);\n    bool _9046 = _964.fa_ct_b.y > 0.5;\n    bool _9053;\n    if (!_9046)\n    {\n        _9053 = _964.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9053 = _9046;\n    }\n    if (_9053)\n    {\n        fa_rt_slope = fast::min(1.5 * _9043, 0.100000001490116119384765625 * _9040);\n    }\n    fa_cl_ndir = int(_964.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9068 = fa_cluster_lookup(param, _964, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _9068.x;\n    fa_cl_local = _9068.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10313;\n    if (info.x < 0.0)\n    {\n        _10313 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10313 = info.x;\n    }\n    int _10324 = int(_10313);\n    int param = _10324 + (level0 >> 1);\n    float4 _10331 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _10336;\n    if ((level0 & 1) == 0)\n    {\n        _10336 = _10331.xy;\n    }\n    else\n    {\n        _10336 = _10331.zw;\n    }\n    float2 _10354 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10357 = fract(uv);\n    float2 _10371 = fast::min(floor((_10357 * _10354) * float2(0.0078125)), ceil(_10354 * float2(0.0078125)) - float2(1.0));\n    int _10387 = (int(_10336.x) + (int(_10371.y) * int(_10336.y))) + int(_10371.x);\n    int param_1 = (_10324 + 8) + (_10387 >> 2);\n    float4 _10395 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10398 = _10387 & 3;\n    float _10402;\n    if (_10398 == 0)\n    {\n        _10402 = _10395.x;\n    }\n    else\n    {\n        float _10410;\n        if (_10398 == 1)\n        {\n            _10410 = _10395.y;\n        }\n        else\n        {\n            float _10418;\n            if (_10398 == 2)\n            {\n                _10418 = _10395.z;\n            }\n            else\n            {\n                _10418 = _10395.w;\n            }\n            _10410 = _10418;\n        }\n        _10402 = _10410;\n    }\n    float _10432 = fast::max(_10402 - 1.0, 0.0);\n    float _10437 = floor(_10432 * 0.000244140625);\n    float _10442 = _10432 - (_10437 * 4096.0);\n    float _10446 = floor(_10442 * 0.015625);\n    float2 _10462 = fast::max(floor(info.yz * exp2(-_10437)), float2(1.0));\n    return float4((((float2(_10442 - (_10446 * 64.0), _10446) * 136.0) + float2(4.0)) + fast::clamp((_10357 * _10462) - (fast::min(floor(_10371 * exp2(float(level0) - _10437)), ceil(_10462 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10462 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _10515 = dx * info.yz;\n    float2 _10520 = dy * info.yz;\n    float _10524 = dot(_10515, _10515);\n    float _10528 = dot(_10520, _10520);\n    float _10549 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10558 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10524, _10528), fast::max(_10524, _10528) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10549);\n    float _10561 = floor(_10558);\n    weight = _10558 - _10561;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10561);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10561 + 1.0, _10549));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10588 = dx * tap.zw;\n    float2 _10593 = dy * tap.zw;\n    float _10601 = fast::max(length(_10588), length(_10593)) * side;\n    float _10605;\n    if (_10601 > 4.0)\n    {\n        _10605 = 4.0 / _10601;\n    }\n    else\n    {\n        _10605 = 1.0;\n    }\n    return float4(_10588 * _10605, _10593 * _10605);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10647 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10653 = fast::min(_10647, float2(128.0) - _10647);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10653.x, _10653.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10727 = fa_linear_to_srgb(param);\n        c = _10727;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10735 = fa_srgb_to_linear(param_1);\n            c = _10735;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _771;\n    if (bool(i.front_facing))\n    {\n        _771 = i.world_normal;\n    }\n    else\n    {\n        _771 = -i.world_normal;\n    }\n    float3 _795 = fast::normalize(i.world_tangent.xyz - (_771 * dot(_771, i.world_tangent.xyz)));\n    float3 _822 = fast::normalize(((_795 * m.x) + ((cross(_771, _795) * i.world_tangent.w) * m.y)) + (_771 * m.z));\n    float3 _825;\n    if (bool(i.front_facing))\n    {\n        _825 = _822;\n    }\n    else\n    {\n        _825 = -_822;\n    }\n    return _825;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10872 = dfdx(i.uv);\n    float2 _10876 = dfdy(i.uv);\n    float4 base_t;\n    if (_964.fa_vt[0].z > 0.5)\n    {\n        float4 param = _964.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10872;\n        float2 param_3 = _10876;\n        float param_4 = _964.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10872;\n        float2 param_9 = _10876;\n        float4 param_10 = param_5;\n        float param_11 = _964.fa_vt[0].w;\n        float4 _10916 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10872;\n        float2 param_13 = _10876;\n        float4 param_14 = param_6;\n        float param_15 = _964.fa_vt[0].w;\n        float4 _10927 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10916.xy, _10916.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10927.xy, _10927.zw)), float4(param_7));\n        if (_964.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _964.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_964.fa_env_horizon.w));\n    }\n    float param_19 = _964.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10986 = fa_tex_fix(param_21, param_22);\n    float4 _16276 = base_t;\n    _16276.x = _10986.x;\n    _16276.y = _10986.y;\n    _16276.z = _10986.z;\n    base_t = _16276;\n    float4 _11000 = (_16276 * _964.fa_base_color) * i.vertex_color;\n    float3 _15925 = i.world_normal;\n    float2 _15948 = float2(0.0);\n    if (_964.fa_maps.z > 0.5)\n    {\n        float2 _11020 = dfdx(i.uv);\n        float2 _11024 = dfdy(i.uv);\n        float4 normal_t;\n        if (_964.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _964.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11020;\n            float2 param_26 = _11024;\n            float param_27 = _964.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _11020;\n            float2 param_32 = _11024;\n            float4 param_33 = param_28;\n            float param_34 = _964.fa_vt[1].w;\n            float4 _11063 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11020;\n            float2 param_36 = _11024;\n            float4 param_37 = param_29;\n            float param_38 = _964.fa_vt[1].w;\n            float4 _11074 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11063.xy, _11063.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11074.xy, _11074.zw)), float4(param_30));\n            if (_964.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _964.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_964.fa_env_horizon.w));\n        }\n        float param_42 = _964.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11133 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11133 * 2.0) - float3(1.0);\n        bool _11140 = _964.fa_layers_f.w > 0.5;\n        bool _11147;\n        if (_11140)\n        {\n            _11147 = _964.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11147 = _11140;\n        }\n        if (_11147)\n        {\n            _15948 = m.xy;\n        }\n        else\n        {\n            float3 _11156 = m;\n            float2 _11158 = _11156.xy * _964.fa_maps.x;\n            float3 _16285 = _11156;\n            _16285.x = _11158.x;\n            _16285.y = _11158.y;\n            m = _16285;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _16285;\n            _15925 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11172 = dfdx(i.uv);\n    float2 _11176 = dfdy(i.uv);\n    float4 mrt;\n    if (_964.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _964.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11172;\n        float2 param_51 = _11176;\n        float param_52 = _964.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _11172;\n        float2 param_57 = _11176;\n        float4 param_58 = param_53;\n        float param_59 = _964.fa_vt[2].w;\n        float4 _11215 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11172;\n        float2 param_61 = _11176;\n        float4 param_62 = param_54;\n        float param_63 = _964.fa_vt[2].w;\n        float4 _11226 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11215.xy, _11215.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11226.xy, _11226.zw)), float4(param_55));\n        if (_964.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _964.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_964.fa_env_horizon.w));\n    }\n    float param_67 = _964.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11284 = fa_tex_fix(param_69, param_70);\n    float4 _16289 = mrt;\n    _16289.x = _11284.x;\n    _16289.y = _11284.y;\n    _16289.z = _11284.z;\n    mrt = _16289;\n    float2 _11308 = dfdx(i.uv);\n    float2 _11312 = dfdy(i.uv);\n    float4 occ_t;\n    if (_964.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _964.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11308;\n        float2 param_74 = _11312;\n        float param_75 = _964.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _11308;\n        float2 param_80 = _11312;\n        float4 param_81 = param_76;\n        float param_82 = _964.fa_vt[3].w;\n        float4 _11351 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11308;\n        float2 param_84 = _11312;\n        float4 param_85 = param_77;\n        float param_86 = _964.fa_vt[3].w;\n        float4 _11362 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11351.xy, _11351.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11362.xy, _11362.zw)), float4(param_78));\n        if (_964.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _964.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_964.fa_env_horizon.w));\n    }\n    float param_90 = _964.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11421 = fa_tex_fix(param_92, param_93);\n    float2 _11433 = dfdx(i.uv);\n    float2 _11437 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_964.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _964.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11433;\n        float2 param_97 = _11437;\n        float param_98 = _964.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _11433;\n        float2 param_103 = _11437;\n        float4 param_104 = param_99;\n        float param_105 = _964.fa_vt[4].w;\n        float4 _11476 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11433;\n        float2 param_107 = _11437;\n        float4 param_108 = param_100;\n        float param_109 = _964.fa_vt[4].w;\n        float4 _11487 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11476.xy, _11476.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11487.xy, _11487.zw)), float4(param_101));\n        if (_964.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _964.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_964.fa_env_horizon.w));\n    }\n    float param_113 = _964.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11551 = fa_tex_fix(param_115, param_116);\n    float _15930 = _964.fa_layers_a.x;\n    float _15931 = _964.fa_layers_a.y;\n    float _15934 = _964.fa_layers_a.z;\n    float _15933 = _964.fa_layers_b.w;\n    float _15936 = _964.fa_layers_c.x;\n    if (_964.fa_layers_c.z > 0.5)\n    {\n        if (mod(_964.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _15930 *= _11421.y;\n            _15931 *= _11421.z;\n            _15933 *= occ_t.w;\n        }\n        if (_964.fa_layers_c.z > 1.5)\n        {\n            _15934 *= mrt.x;\n            _15936 *= mrt.w;\n        }\n    }\n    return Surface{ _11000.xyz, _11000.w, _15925, fast::clamp(_964.fa_pbr.x * _11284.z, 0.0, 1.0), fast::clamp(_964.fa_pbr.y * _11284.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_964.fa_maps.y * (_11421.x - 1.0)), _964.fa_emissive.xyz + (_964.fa_model_emissive.xyz * _11551), _15930, _15931, _964.fa_layers_b.xyz, _15933, _15934, _964.fa_layers_a.w, _15936, _964.fa_layers_c.y, _964.fa_layers_d.xyz, _964.fa_tr_a.x, _964.fa_tr_a.y, _964.fa_tr_b.xyz, _964.fa_tr_a.z, _964.fa_layers_e.x, _964.fa_layers_e.y, _964.fa_layers_e.z, _964.fa_layers_f.xyz, _964.fa_layers_e.w, _15948 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _10289)\n{\n    s.emission += ((tint.xyz * tint.w) * _10289.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2153 = rect.zw - rect.xy;\n    float2 _2157 = _2153 * atlas;\n    float2 _2161 = ddx * _2157;\n    float2 _2165 = ddy * _2157;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2153)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2161, _2161), dot(_2165, _2165)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2198 = _964.fa_counts.y < 0.5;\n    bool _2205;\n    if (!_2198)\n    {\n        _2205 = _964.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2205 = _2198;\n    }\n    if (_2205)\n    {\n        return;\n    }\n    float3 _2211 = dfdx(world_pos);\n    float3 _2214 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2218 = fa_cluster_texel(param, _964, fa_light_tex, fa_shadow_smp);\n    int _2222 = int(_2218.w);\n    if (_2222 < 1)\n    {\n        return;\n    }\n    int _2232 = int(_964.fa_counts.y + 0.5);\n    int param_1 = _2232;\n    float4 _2236 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2239 = _2236.yz;\n    int _2243 = int(_2236.w);\n    int param_2 = _2232 + 1;\n    float4 _2248 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2249 = _2248.x;\n    int _2255 = int(_964.fa_counts.w + 0.5) - 1;\n    int _2259 = int(_2218.z);\n    float3 _2524;\n    for (int k = 0; k < _2222; k++)\n    {\n        int _2272 = _2259 + k;\n        int param_3 = _2243 + (_2272 >> 2);\n        int _2289 = (_2232 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2272 & 3]) * 7);\n        int param_4 = _2289 + 6;\n        float4 _2294 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2294.w + 0.5) >> _2255) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2289;\n        float4 _2309 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2289 + 1;\n        float4 _2314 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2289 + 2;\n        float4 _2319 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2322 = _2309.xyz;\n        float _2327 = dot(_2322, world_pos) + _2309.w;\n        float3 _2329 = _2314.xyz;\n        float _2334 = dot(_2329, world_pos) + _2314.w;\n        float3 _2336 = _2319.xyz;\n        float _2341 = dot(_2336, world_pos) + _2319.w;\n        bool _2346 = abs(_2327) > 0.5;\n        bool _2354;\n        if (!_2346)\n        {\n            _2354 = abs(_2334) > 0.5;\n        }\n        else\n        {\n            _2354 = _2346;\n        }\n        bool _2362;\n        if (!_2354)\n        {\n            _2362 = abs(_2341) > 0.5;\n        }\n        else\n        {\n            _2362 = _2354;\n        }\n        if (_2362)\n        {\n            continue;\n        }\n        float _2377 = fast::clamp(dot(geo_normal, fast::normalize(_2336)) * _2294.z, 0.0, 1.0);\n        if (_2377 <= 0.0)\n        {\n            continue;\n        }\n        float _2397 = (fast::clamp((0.5 - abs(_2341)) * 10.0, 0.0, 1.0) * _2377) * _2294.x;\n        float2 _2405 = float2(_2327 + 0.5, 0.5 - _2334);\n        float2 _2415 = float2(dot(_2322, _2211), dot(_2329, _2211));\n        float2 _2425 = float2(dot(_2322, _2214), dot(_2329, _2214));\n        int param_8 = _2289 + 5;\n        float4 _2430 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2289 + 3;\n        float4 _2435 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2289 + 4;\n        float4 _2440 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2430.xyz;\n        bool _2450 = _2435.z > _2435.x;\n        if (_2450)\n        {\n            float4 param_11 = _2435;\n            float2 param_12 = _2405;\n            float2 param_13 = _2239;\n            float2 param_14 = _2415;\n            float2 param_15 = _2425;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2249 > 0.5) && (_2249 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2476 = fa_dc_to_linear(param_16);\n                float4 _16026 = tx;\n                _16026.x = _2476.x;\n                _16026.y = _2476.y;\n                _16026.z = _2476.z;\n                tx = _16026;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2397 * tex_a) * _2430.w, 0.0, 1.0)));\n        if (_2440.z > _2440.x)\n        {\n            float4 param_17 = _2440;\n            float2 param_18 = _2405;\n            float2 param_19 = _2239;\n            float2 param_20 = _2415;\n            float2 param_21 = _2425;\n            float4 _2520 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2249 > 1.5)\n            {\n                float3 param_22 = _2520.xyz;\n                float3 _2530 = fa_dc_to_srgb(param_22);\n                _2524 = _2530;\n            }\n            else\n            {\n                _2524 = _2520.xyz;\n            }\n            float3 _2539 = (_2524 * 2.0) - float3(1.0);\n            float2 _2544 = _2539.xy * _2294.y;\n            float3 _2566 = (fast::normalize(_2322) * _2544.x) + (fast::normalize(_2329) * _2544.y);\n            float3 _2569 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2569, fast::normalize((_2569 * fast::max(_2539.z, 0.0500000007450580596923828125)) + (_2566 - (_2569 * dot(_2569, _2566)))), float3(fast::clamp(_2397 * (_2450 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11880 = ix < org.x;\n    bool _11889;\n    if (!_11880)\n    {\n        _11889 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11889 = _11880;\n    }\n    bool _11897;\n    if (!_11889)\n    {\n        _11897 = iz < org.y;\n    }\n    else\n    {\n        _11897 = _11889;\n    }\n    bool _11906;\n    if (!_11897)\n    {\n        _11906 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11906 = _11897;\n    }\n    if (_11906)\n    {\n        return 0.0;\n    }\n    int _11916 = ((ix & 31) * 32) + (iz & 31);\n    int _11921 = base + (_11916 >> 2);\n    float4 _11932 = fa_light_tex.read(uint2(int2(_11921 & 1023, _11921 >> 10)), 0);\n    int _11935 = _11916 & 3;\n    float _11939;\n    if (_11935 == 0)\n    {\n        _11939 = _11932.x;\n    }\n    else\n    {\n        float _11947;\n        if (_11935 == 1)\n        {\n            _11947 = _11932.y;\n        }\n        else\n        {\n            float _11955;\n            if (_11935 == 2)\n            {\n                _11955 = _11932.z;\n            }\n            else\n            {\n                _11955 = _11932.w;\n            }\n            _11947 = _11955;\n        }\n        _11939 = _11947;\n    }\n    return float(y < (_11939 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_964.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11985 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11990 = _11985.xz - float2(0.5);\n    float2 _11993 = floor(_11990);\n    float2 _11997 = _11990 - _11993;\n    int _12001 = int(_11993.x);\n    int _12005 = int(_11993.y);\n    int _12009 = int(_964.fa_weather3.x);\n    int2 _12017 = int2(int(_964.fa_weather3.y), int(_964.fa_weather3.z));\n    int param = _12001;\n    int param_1 = _12005;\n    float _12025 = _11985.y;\n    float param_2 = _12025;\n    int param_3 = _12009;\n    int2 param_4 = _12017;\n    int _12033 = _12001 + 1;\n    int param_5 = _12033;\n    int param_6 = _12005;\n    float param_7 = _12025;\n    int param_8 = _12009;\n    int2 param_9 = _12017;\n    int _12047 = _12005 + 1;\n    int param_10 = _12001;\n    int param_11 = _12047;\n    float param_12 = _12025;\n    int param_13 = _12009;\n    int2 param_14 = _12017;\n    int param_15 = _12033;\n    int param_16 = _12047;\n    float param_17 = _12025;\n    int param_18 = _12009;\n    int2 param_19 = _12017;\n    float _12077 = _11997.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _12077), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _12077), _11997.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _964)\n{\n    return _964.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11667 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11677 = _11667 + float3(dot(_11667, _11667.yzx + float3(33.3300018310546875)));\n    return fract((_11677.x + _11677.y) * _11677.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11691 = floor(p);\n    float2 _11694 = fract(p);\n    float2 _11702 = (_11694 * _11694) * (float2(3.0) - (_11694 * 2.0));\n    float2 _11707 = mod(_11691, float2(period));\n    float2 _11714 = mod(_11691 + float2(1.0), float2(period));\n    float2 param = _11707;\n    float2 param_1 = float2(_11714.x, _11707.y);\n    float _11726 = _11702.x;\n    float2 param_2 = float2(_11707.x, _11714.y);\n    float2 param_3 = _11714;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11726), mix(fa_hash21(param_2), fa_hash21(param_3), _11726), _11702.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _964)\n{\n    float _11769 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11769 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11777 = xz * 3.0;\n    float2 _11783 = mod(floor(_11777), float2(3840.0));\n    float2 param = _11783 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11801 = fract(_11777) - float2(0.5);\n    float2 param_1 = _11783 + float2(3.0);\n    float2 param_2 = _11783 + float2(29.0);\n    float2 _11819 = _11801 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11783 + float2(17.0);\n    float _11831 = fract((_964.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11834 = length(_11819);\n    float _11839 = _11834 - (_11831 * 0.3499999940395355224609375);\n    return (_11819 / float2(fast::max(_11834, 9.9999997473787516355514526367188e-05))) * ((sin(_11839 * 70.0) * (((1.0 - _11831) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11839)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11801.x), abs(_11801.y))))) * _11769);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _12093 = fast::clamp(_964.fa_weather.x, 0.0, 1.0);\n    float wet = _12093;\n    float _12097 = fast::clamp(_964.fa_weather.y, 0.0, 1.0);\n    float snow = _12097;\n    float _12101 = fast::clamp(_964.fa_weather.w, 0.0, 1.0);\n    float pud = _12101;\n    if (((_12093 <= 0.0) && (_12097 <= 0.0)) && (_12101 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12119 = 1.0 - fa_shelter(param, _964, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _12121 = wet;\n    float _12122 = _12121 * _12119;\n    wet = _12122;\n    float _12124 = snow;\n    float _12125 = _12124 * _12119;\n    snow = _12125;\n    float _12127 = pud;\n    float _12128 = _12127 * _12119;\n    pud = _12128;\n    if (((_12122 <= 0.0) && (_12125 <= 0.0)) && (_12128 <= 0.0))\n    {\n        return;\n    }\n    float3 _12143 = s.normal;\n    float _12147 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12143).y);\n    float _12150 = s.metallic;\n    float _12152 = 1.0 - fast::clamp(_12150, 0.0, 1.0);\n    float _12156 = 1.0 - _12147;\n    float _12157 = wet * _12156;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12157) * _12152));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12157);\n    float _12180 = (0.300000011920928955078125 * _12157) * _12152;\n    if (_12180 > s.clearcoat)\n    {\n        s.clearcoat = _12180;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12193;\n    if (pud > 0.0)\n    {\n        _12193 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12193 = 0.0;\n    }\n    if (_12193 > 0.0)\n    {\n        float2 _12211 = fa_world_pos.xz + fa_weather_origin(_964);\n        float2 param_1 = _12211 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12211 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12244 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12193) * _12156;\n        if (_12244 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12244));\n            float _12259 = fast::clamp(_964.fa_weather2.x, 0.0, 1.0);\n            if (_12259 > 0.0)\n            {\n                float2 param_5 = _12211;\n                float param_6 = _12259;\n                float param_7 = fa_footprint;\n                float2 _12271 = fa_ripples(param_5, param_6, param_7, _964);\n                n += (float3(_12271.x, 0.0, _12271.y) * _12244);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12244));\n            s.metallic *= (1.0 - _12244);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12244);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12244);\n            s.clearcoat = fast::max(s.clearcoat, _12244);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_964.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12147 * 0.949999988079071044921875));\n    s.metallic *= _12156;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12147);\n    s.clearcoat *= _12156;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _12973 = float(3 << rootLevel);\n    float span = _12973;\n    float3 _12979 = floor(rel / float3(_12973));\n    bool _12982 = any(_12979 < float3(0.0));\n    bool _12990;\n    if (!_12982)\n    {\n        _12990 = any(_12979 >= dims);\n    }\n    else\n    {\n        _12990 = _12982;\n    }\n    if (_12990)\n    {\n        return 0;\n    }\n    int _13010 = int((_12979.x + (dims.x * (_12979.y + (dims.y * _12979.z)))) + 0.5);\n    int param = base + (_13010 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_13010 & 3]);\n    float3 org = _12979 * span;\n    int _13028 = rootLevel + 2;\n    for (int k = 0; (k < _13028) && (code > 0); k++)\n    {\n        float _13041 = span;\n        float _13042 = _13041 * 0.5;\n        span = _13042;\n        float3 _13044 = org;\n        float3 _13049 = step(_13044 + float3(_13042), rel);\n        org = _13044 + (_13049 * _13042);\n        int _13067 = int(((_13049.x + (2.0 * _13049.y)) + (4.0 * _13049.z)) + 0.5);\n        int param_1 = (base + code) + (_13067 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_13067 & 3]);\n    }\n    int _13084;\n    if (code < 0)\n    {\n        _13084 = -code;\n    }\n    else\n    {\n        _13084 = 0;\n    }\n    return _13084;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6164 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6167 = _6164.x;\n    float _6169 = _6164.z;\n    float2 e = float2(_6167, _6169);\n    if (_6164.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6169)) * ((_6167 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6167)) * ((_6169 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13099 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13107 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13115 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _13119 = fast::max(_13099.w, 9.9999997473787516355514526367188e-05);\n    float3 _13127 = (fa_world_pos - _13099.xyz) / float3(_13119);\n    int _13134 = region + int(_13115.x + 0.5);\n    int param_3 = _13134;\n    float3 param_4 = _13127;\n    float3 param_5 = _13107.xyz;\n    int param_6 = int(_13107.w + 0.5);\n    int _13148 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_13148 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13162 = _13127 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13166 = _13134 + _13148;\n    int param_7 = _13166;\n    float4 _13168 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _13172 = _13168.x < 0.0;\n    int _13175;\n    if (_13172)\n    {\n        _13175 = min(int(_13168.y + 0.5), 8);\n    }\n    else\n    {\n        _13175 = 1;\n    }\n    float _13189 = 0.3257350027561187744140625 * n.y;\n    float _13193 = 0.3257350027561187744140625 * n.z;\n    float _13197 = 0.3257350027561187744140625 * n.x;\n    float _13204 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13211 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13220 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13227 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13240 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13250 = 8 + int(_13115.w);\n    int _13262;\n    float _13418;\n    float _13431;\n    float _13445;\n    for (int i = 0; i < _13175; i++)\n    {\n        if (_13172)\n        {\n            int param_8 = (_13166 + 1) + (i / 4);\n            _13262 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _13262 = _13148;\n        }\n        float4 brick = _13168;\n        if (_13172)\n        {\n            int param_9 = _13134 + _13262;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _13295 = int(brick.x + 0.5);\n        int _13298 = _13295 & 15;\n        float _13302 = float(1 << _13298);\n        bool _13305 = !_13172;\n        bool _13311;\n        if (_13305)\n        {\n            _13311 = (_13295 & 16) != 0;\n        }\n        else\n        {\n            _13311 = _13305;\n        }\n        bool _13315 = (_13295 & 32) != 0;\n        float3 spot = _13127;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13172)\n        {\n            float3 _13324 = spot;\n            float3 _13333 = fast::clamp(_13324, brick.yzw, brick.yzw + float3(3.0 * _13302));\n            float _13340 = 1.0 - (length(_13324 - _13333) / _13302);\n            within = _13340;\n            spot = _13333;\n            if (!(_13340 > 0.0))\n            {\n                continue;\n            }\n            float _13350 = 1.0 - within;\n            pull = within / fast::max(_13350 * _13350, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13119 * _13302;\n            info.x = float(_13298);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13377 = (spot - brick.yzw) / float3(_13302);\n        float3 _13380 = floor(_13377);\n        float3 _13381 = fast::clamp(_13380, float3(0.0), float3(2.0));\n        float3 _13386 = fast::clamp(_13377 - _13381, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13250; k++)\n        {\n            float _13404 = float(k & 1);\n            float _13408 = float((k >> 1) & 1);\n            float _13412 = float((k >> 2) & 1);\n            if (_13404 > 0.5)\n            {\n                _13418 = _13386.x;\n            }\n            else\n            {\n                _13418 = 1.0 - _13386.x;\n            }\n            if (_13408 > 0.5)\n            {\n                _13431 = _13386.y;\n            }\n            else\n            {\n                _13431 = 1.0 - _13386.y;\n            }\n            if (_13412 > 0.5)\n            {\n                _13445 = _13386.z;\n            }\n            else\n            {\n                _13445 = 1.0 - _13386.z;\n            }\n            float w = (_13418 * _13431) * _13445;\n            float3 _13459 = _13381 + float3(_13404, _13408, _13412);\n            int _13472 = int(((_13459.x + (4.0 * _13459.y)) + (16.0 * _13459.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13134 + _13262) + 1) + (_13472 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _13492 = int(blocks[_13472 & 3]);\n            if (_13492 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13492 < 0))\n            {\n                continue;\n            }\n            float2 _13519 = float2(float(_13492 % 102) * 10.0, 1024.0 + (float(_13492 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13315)\n            {\n                float2 param_11 = _13519 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13542 = ((_13162 - (brick.yzw + (_13459 * _13302))) * _13119) - moved;\n            float _13545 = length(_13542);\n            if (_13545 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13554 = _13542 / float3(_13545);\n                float _13561 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13554, n)) * 0.5);\n                w *= (_13561 * _13561);\n                if (!_13311)\n                {\n                    float3 param_12 = _13554;\n                    float2 param_13 = (_13519 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13582 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _13589 = fast::min(_13545 / _13115.y, 1.0);\n                    float _13592 = _13582.x;\n                    if (_13589 > _13592)\n                    {\n                        float _13605 = fast::max(_13582.y - (_13592 * _13592), 0.0);\n                        float _13610 = _13589 - _13592;\n                        float _13619 = _13605 / fast::max(_13605 + (_13610 * _13610), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13619 * _13619) * _13619);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13519 + float2(0.5, 10.5);\n            float4 _13639 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13519 + float2(1.5, 10.5);\n            float4 _13644 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13519 + float2(2.5, 10.5);\n            float4 _13649 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13519 + float2(3.5, 10.5);\n            float4 _13654 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13519 + float2(4.5, 10.5);\n            float4 _13659 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13519 + float2(5.5, 10.5);\n            float4 _13664 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13519 + float2(6.5, 10.5);\n            here += ((((((((((_13639.xyz * 0.2820948064327239990234375) + (float3(_13639.w, _13644.xy) * _13189)) + (float3(_13644.zw, _13649.x) * _13193)) + (_13649.yzw * _13197)) + (_13654.xyz * _13204)) + (float3(_13654.w, _13659.xy) * _13211)) + (float3(_13659.zw, _13664.x) * _13220)) + (_13664.yzw * _13227)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13240)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13755 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13755 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13755 / total));\n        weights += _13755;\n        if (_13305 || (_13755 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13380, float3(1.0)), 2.0);\n        }\n        if (_13172 && (_13755 > strongest))\n        {\n            strongest = _13755;\n            spacing = _13119 * _13302;\n            info.x = float(_13298);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13115.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _13829 = !moving;\n    bool _13836;\n    if (_13829)\n    {\n        _13836 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13836 = _13829;\n    }\n    if (_13836)\n    {\n        return;\n    }\n    float4 _13841 = slot;\n    float _13843 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13841;\n    spacing = _13843;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _13852 = left * layer.w;\n    bool _13855 = !(left > 0.001000000047497451305389404296875);\n    bool _13862;\n    if (!_13855)\n    {\n        _13862 = !(_13852 > 0.0);\n    }\n    else\n    {\n        _13862 = _13855;\n    }\n    if (_13862)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13852);\n    left -= _13852;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _13880 = int(_964.fa_pv.x + 0.5);\n    int _13885 = int(_964.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13885) && (i < 8); i++)\n    {\n        int param = _13880;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13927 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _13927;\n        if (!(_13927.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13885 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6984 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6992 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6995 = int(_6984);\n    int _6998 = int(_6992);\n    float _7008 = _6992 - float(_6998);\n    int _7062 = (_6995 * 9) + _6998;\n    int _7082 = ((_6995 + 1) * 9) + _6998;\n    return mix(mix(_7058[_7062], _7058[_7062 + 1], _7008), mix(_7058[_7082], _7058[_7082 + 1], _7008), _6984 - float(_6995));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _15834 = false;\n    float _15835 = 1.0;\n    float _15836 = 1.0;\n    float _15837 = 1.0;\n    float _15838 = 0.0;\n    float _15839 = 0.0;\n    float _15840 = 0.0;\n    float _15841 = 0.0;\n    float _15843 = 1.0;\n    bool _15844 = false;\n    float3 _15845 = float3(0.0);\n    float _15846 = 1.0;\n    float _15847 = 1.0;\n    float _15848 = 1.0;\n    float _15849 = 0.0;\n    float _15850 = 0.0;\n    float3 _15851 = float3(1.0, 0.0, 0.0);\n    float3 _15852 = float3(0.0, 0.0, 1.0);\n    float _15853 = 1.0;\n    float _15854 = 1.0;\n    bool _15855 = false;\n    float _15856 = 0.0;\n    float3 _15857 = float3(1.0, 0.0, 0.0);\n    float _15858 = 0.0;\n    float _15859 = 0.0;\n    float3 _15860 = float3(1.0);\n    float _15861 = 0.0;\n    float _7141 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7145 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7150 = (_7141 != 1.0) || (_7145 != 1.5);\n    bool _7158;\n    if (!_7150)\n    {\n        _7158 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7158 = _7150;\n    }\n    if (_7158)\n    {\n        float _7166 = (_7145 - 1.0) / (_7145 + 1.0);\n        f0 = mix(fast::min(float3(_7166 * _7166) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7141, s.albedo, float3(metallic));\n        _15835 = mix(_7141, 1.0, metallic);\n        _15834 = true;\n    }\n    float _7193 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7193 > 0.0)\n    {\n        float _7201 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _15838 = _7193;\n        _15839 = _7201;\n        float _7208 = _7201 * _7201;\n        _15840 = _7208;\n        _15841 = _7208 * _7208;\n        float _7220 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _15843 = _7220;\n        _15836 = 1.0 - (_7193 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7220, 0.0, 1.0), 5.0))));\n        _15834 = true;\n    }\n    float3 _7239 = fast::max(s.sheen_color, float3(0.0));\n    float _7248 = fast::max(_7239.x, fast::max(_7239.y, _7239.z));\n    if (_7248 > 0.0)\n    {\n        float _7256 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _15844 = true;\n        _15845 = _7239;\n        _15846 = _7256;\n        _15847 = _7256 * _7256;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7256;\n        float _7273 = fa_sheen_albedo(param, param_1);\n        _15849 = _7273;\n        _15848 = 1.0 - fast::min(_7248 * _7273, 1.0);\n        _15834 = true;\n    }\n    _15837 = _15836 * _15848;\n    float _7292 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7292 != 0.0)\n    {\n        float3 _7307 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7307;\n        if (dot(_7307, _7307) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7323 = t;\n        float3 _7324 = fast::normalize(_7323);\n        t = _7324;\n        float3 _7349 = fast::normalize((_7324 * cos(s.anisotropy_rotation)) + ((cross(n, _7324) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _15851 = _7349;\n        _15852 = cross(n, _7349);\n        float _7359 = roughness * roughness;\n        float _7365 = mix(_7359, 1.0, _7292 * _7292);\n        bool _7367 = _7292 > 0.0;\n        _15853 = _7367 ? _7365 : _7359;\n        _15854 = _7367 ? _7359 : _7365;\n        _15850 = _7292;\n        _15834 = true;\n    }\n    float _7384 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7384 > 0.0)\n    {\n        float3 _7399 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7399;\n        if (dot(_7399, _7399) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7414 = t_1;\n        float3 _7415 = fast::normalize(_7414);\n        t_1 = _7415;\n        float3 _7424 = cross(n, _7415) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _15857 = fast::normalize((t_1 * s.hair_flow.x) + (_7424 * s.hair_flow.y));\n        }\n        else\n        {\n            _15857 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7424 * sin(s.anisotropy_rotation)));\n        }\n        _15855 = true;\n        _15856 = _7384;\n        _15858 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _15859 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _15860 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _15861 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7384;\n        _15834 = true;\n    }\n    return FaLayers{ short(_15834), _15835, _15836, _15837, _15838, _15839, _15840, _15841, i.world_normal, _15843, short(_15844), _15845, _15846, _15847, _15848, _15849, _15850, _15851, _15852, _15853, _15854, short(_15855), _15856, _15857, _15858, _15859, _15860, _15861 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _964, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_964.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6144 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6144;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _964)\n{\n    return 1.0 + (3.0 * fast::clamp(_964.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _964, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6796 = (1.0 - _964.fa_rpa_tile.w) - _964.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6801 = _964.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6796 > 0.0005000000237487256526947021484375)\n    {\n        if (_6801)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _964.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _964, fa_env_smp, fa_probe_atlas) * _6796;\n            }\n        }\n        else\n        {\n            amb = _964.fa_ambient.xyz * _6796;\n        }\n    }\n    bool _6851 = _964.fa_rpa_tile.w > 0.0;\n    if (_6851)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _964.fa_rpa_tile.xy;\n            float param_4 = _964.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _964, fa_env_smp, fa_probe_atlas) * _964.fa_rpa_tile.w);\n        }\n    }\n    bool _6882 = _964.fa_rpb_tile.w > 0.0;\n    if (_6882)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _964.fa_rpb_tile.xy;\n            float param_7 = _964.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _964, fa_env_smp, fa_probe_atlas) * _964.fa_rpb_tile.w);\n        }\n    }\n    if ((_6801 || _6851) || _6882)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_964);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12359 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _12364 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _12369 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _12374 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _12377 = _12374.z < 0.5;\n    bool _12385;\n    if (!_12377)\n    {\n        _12385 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12385 = _12377;\n    }\n    if (_12385)\n    {\n        return float3(0.0);\n    }\n    float _12392 = fast::max(_12359.w, 9.9999997473787516355514526367188e-05);\n    float3 _12395 = _12364.xyz;\n    float3 _12399 = _12359.xyz;\n    float3 _12403 = (fa_world_pos - _12399) / float3(_12392);\n    float3 _12412 = fast::min(_12403 + float3(0.5), (_12395 - float3(0.5)) - _12403);\n    float _12421 = fast::min(_12412.x, fast::min(_12412.y, _12412.z));\n    if (!(_12421 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12436 = _12395 - float3(1.0);\n    float3 _12437 = fast::clamp(_12403, float3(0.0), _12436);\n    float3 _12445 = fast::min(floor(_12437), fast::max(_12395 - float3(2.0), float3(0.0)));\n    float3 _12449 = _12437 - _12445;\n    float3 _12460 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12392));\n    int _12465 = int(_12369.y + 0.5);\n    float _12470 = 0.3257350027561187744140625 * n.y;\n    float _12474 = 0.3257350027561187744140625 * n.z;\n    float _12478 = 0.3257350027561187744140625 * n.x;\n    float _12485 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12492 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12501 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12508 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12521 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12528 = 8 + int(_12374.w);\n    float _12555;\n    float _12568;\n    float _12582;\n    for (int k = 0; k < _12528; k++)\n    {\n        float _12541 = float(k & 1);\n        float _12545 = float((k >> 1) & 1);\n        float _12549 = float((k >> 2) & 1);\n        if (_12541 > 0.5)\n        {\n            _12555 = _12449.x;\n        }\n        else\n        {\n            _12555 = 1.0 - _12449.x;\n        }\n        if (_12545 > 0.5)\n        {\n            _12568 = _12449.y;\n        }\n        else\n        {\n            _12568 = 1.0 - _12449.y;\n        }\n        if (_12549 > 0.5)\n        {\n            _12582 = _12449.z;\n        }\n        else\n        {\n            _12582 = 1.0 - _12449.z;\n        }\n        float _12592 = (_12555 * _12568) * _12582;\n        if (!(_12592 > 0.0))\n        {\n            continue;\n        }\n        float3 _12605 = fast::min(_12445 + float3(_12541, _12545, _12549), _12436);\n        int _12625 = int(((_12369.x + _12605.x) + (_12364.x * (_12605.y + (_12364.y * _12605.z)))) + 0.5);\n        float2 _12639 = float2(float(_12625 % _12465) * 10.0, 1024.0 + (float(_12625 / _12465) * 11.0));\n        float2 param_4 = _12639 + float2(9.5, 10.5);\n        float4 _12647 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12650 = _12647.y < 0.5;\n        bool _12659;\n        if (!_12650)\n        {\n            _12659 = _12647.x > _12374.y;\n        }\n        else\n        {\n            _12659 = _12650;\n        }\n        if (_12659)\n        {\n            continue;\n        }\n        float3 _12671 = _12460 - (_12399 + (_12605 * _12392));\n        float _12674 = length(_12671);\n        float3 _12680 = _12671 / float3(fast::max(_12674, 9.9999997473787516355514526367188e-05));\n        float _12690 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12680, n) + 1.0) * 0.5);\n        float w = _12592 * (_12690 * _12690);\n        float3 param_5 = _12680;\n        float2 param_6 = (_12639 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12709 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12716 = _12674 / fast::max(_12369.z, 9.9999997473787516355514526367188e-05);\n        float _12719 = _12709.x;\n        if (_12716 > _12719)\n        {\n            float _12732 = fast::max(_12709.y - (_12719 * _12719), 0.0);\n            float _12737 = _12716 - _12719;\n            float _12746 = _12732 / fast::max(_12732 + (_12737 * _12737), 9.9999999600419720025001879548654e-13);\n            w *= ((_12746 * _12746) * _12746);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12639 + float2(0.5, 10.5);\n        float2 param_8 = _12639 + float2(1.5, 10.5);\n        float2 param_9 = _12639 + float2(2.5, 10.5);\n        float2 param_10 = _12639 + float2(3.5, 10.5);\n        float2 param_11 = _12639 + float2(4.5, 10.5);\n        float2 param_12 = _12639 + float2(5.5, 10.5);\n        float2 param_13 = _12639 + float2(6.5, 10.5);\n        float2 param_14 = _12639 + float2(7.5, 10.5);\n        float2 param_15 = _12639 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12470)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12474)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12478)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12485)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12492)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12501)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12508)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12521)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12421 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12870;\n    if (_964.fa_gi.z > 0.5)\n    {\n        _12870 = _12374.x;\n    }\n    else\n    {\n        _12870 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12369.w * _12870);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _12890 = _964.fa_stereo_px.x > 0.0;\n    bool _12898;\n    if (_12890)\n    {\n        _12898 = gl_FragCoord.x >= _964.fa_stereo_px.x;\n    }\n    else\n    {\n        _12898 = _12890;\n    }\n    float4 _12899;\n    if (_12898)\n    {\n        _12899 = _964.fa_camera_pos_r;\n    }\n    else\n    {\n        _12899 = _964.fa_camera_pos;\n    }\n    float3 _12911 = fast::normalize(_12899.xyz - fa_world_pos);\n    int _12916 = int(_964.fa_gi.x + 0.5);\n    int _12921 = int(_964.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12921) && (k < 8); k++)\n    {\n        int param = _12916 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12911;\n        float3 _12946 = fa_gi_grid(param, param_1, param_2, param_3, _964, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12951 = param_3 * left;\n        acc += (_12946 * _12951);\n        left -= _12951;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14264 = 1.0 - fa_pv_cover;\n    float left = _14264;\n    if ((_964.fa_gi.y > 0.5) && (_14264 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14279 = fa_gi_light(param, param_1, param_2, _964, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14279;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _964, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_964.fa_gi_px.x > 0.5)\n    {\n        float4 _14320 = float4(fa_world_pos, 1.0);\n        float2 _14339 = float2(dot(_964.fa_ct_vpx, _14320), dot(_964.fa_ct_vpy, _14320)) / float2(fast::max(dot(_964.fa_ct_vpw, _14320), 9.9999997473787516355514526367188e-05));\n        float _14348;\n        if (_964.fa_ct_a.y > 0.5)\n        {\n            _14348 = (_14339.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14348 = 0.5 - (_14339.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14339.x * 0.5) + 0.5, _14348) * _964.fa_ct_a.zw), int2(0), int2(_964.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_964.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _964.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _964, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_964.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _964, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_964.fa_cl_info.x) + int(_964.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _964, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _964)\n{\n    return li * ((_964.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8970;\n    if (fa_lm.z > 0.5)\n    {\n        _8970 = 0.0;\n    }\n    else\n    {\n        _8970 = (1.0 - fast::clamp(_964.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8986 = _964.fa_gi_px.y > 0.5;\n    if ((_8970 >= 1.0) && (!_8986))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _964) + 3;\n    float4 _9001 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _9016;\n    if (_8986)\n    {\n        _9016 = (int(_9001.y + 0.5) & (int(_964.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9016 = _8986;\n    }\n    if (_9016)\n    {\n        return 0.0;\n    }\n    bool _9021 = _8970 < 1.0;\n    bool _9027;\n    if (_9021)\n    {\n        _9027 = _9001.w > 0.5;\n    }\n    else\n    {\n        _9027 = _9021;\n    }\n    return _9027 ? _8970 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _964) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _964) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _964);\n    float3 _9289 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _9295;\n    if (fa_light_type(param_2, _964, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _9295 = fast::normalize(_9289);\n    }\n    else\n    {\n        _9295 = fast::normalize(_9289 - world_pos);\n    }\n    float3 _9310;\n    if (dot(gn, _9295) < 0.0)\n    {\n        _9310 = -gn;\n    }\n    else\n    {\n        _9310 = gn;\n    }\n    return _9310;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1151 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1164 = (c - (ru * hx)) - p;\n        float3 _1170 = ru * (2.0 * hx);\n        float _1176 = fast::max(dot(_1170, _1170), 9.9999999392252902907785028219223e-09);\n        float _1180 = dot(_1164, _1170);\n        float t = fast::clamp((-_1180) / _1176, 0.0, 1.0);\n        if (_1151)\n        {\n            float _1195 = dot(r, _1170);\n            float _1201 = _1176 - (_1195 * _1195);\n            if (abs(_1201) > (9.9999997473787516355514526367188e-06 * _1176))\n            {\n                t = fast::clamp(((dot(r, _1164) * _1195) - _1180) / _1201, 0.0, 1.0);\n            }\n        }\n        return (p + _1164) + (_1170 * t);\n    }\n    float3 q = p;\n    float _1233 = dot(r, axis);\n    bool _1241;\n    if (_1151)\n    {\n        _1241 = abs(_1233) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1241 = _1151;\n    }\n    if (_1241)\n    {\n        float _1251 = dot(c - p, axis) / _1233;\n        if (_1251 > 0.0)\n        {\n            q = p + (r * _1251);\n        }\n    }\n    float3 _1264 = q - c;\n    float2 xy = float2(dot(_1264, ru), dot(_1264, uu));\n    if (shape > 0.5)\n    {\n        float _1279 = length(xy);\n        if (_1279 > hx)\n        {\n            xy *= (hx / _1279);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _837 = abs(d);\n    float _839 = _837.x;\n    float _841 = _837.y;\n    bool _842 = _839 >= _841;\n    bool _850;\n    if (_842)\n    {\n        _850 = _839 >= _837.z;\n    }\n    else\n    {\n        _850 = _842;\n    }\n    int _851;\n    if (_850)\n    {\n        _851 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _864;\n        if (_841 >= _837.z)\n        {\n            _864 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _864 = (d.z > 0.0) ? 4 : 5;\n        }\n        _851 = _864;\n    }\n    return _851;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1070 = dot(d, right);\n    float _1074 = dot(d, up);\n    float _1085;\n    if (((_1070 * _1070) + (_1074 * _1074)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1085 = precise::atan2(_1074, _1070) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1085 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1085 - floor(_1085)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1317 = fa_light_base(param, _964);\n    bool _1321 = _964.fa_ambient.w > 4.5;\n    int param_1 = _1317;\n    float4 _1325 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1317 + 1;\n    float4 _1330 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1333 = _1330.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1343 = _1321 && (_1333 > 2.5);\n    fa_light_is_area = _1343;\n    bool _1345 = _1333 < 0.5;\n    float3 l;\n    if (_1345)\n    {\n        l = fast::normalize(_1325.xyz);\n        if (_1321)\n        {\n            int param_3 = _1317 + 6;\n            float4 _1359 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1359.z > 0.5)\n            {\n                int param_4 = _1317 + 4;\n                float4 _1369 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1317 + 5;\n                float4 _1374 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1359.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1369.xyz) * _1369.w, (-dot(world_pos, _1374.xyz)) * _1374.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1404 = _1325.xyz;\n        float3 _1406 = _1404 - world_pos;\n        float3 to_light = _1406;\n        float _1409 = length(_1406);\n        float reach = _1409;\n        bool front = true;\n        if (_1343)\n        {\n            int param_8 = _1317 + 7;\n            reach = fast::max(_1409 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1317 + 4;\n            float4 _1433 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1317 + 5;\n            float4 _1438 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1317 + 6;\n            float4 _1443 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1444 = _1443.w;\n            int param_12 = _1317 + 2;\n            float3 _1451 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1453 = _1444 > 1.5;\n            bool _1461;\n            if (!_1453)\n            {\n                _1461 = dot(_1451, to_light) < 0.0;\n            }\n            else\n            {\n                _1461 = _1453;\n            }\n            front = _1461;\n            float3 r = float3(0.0);\n            bool _1467 = _964.fa_stereo_px.x > 0.0;\n            bool _1478;\n            if (_1467)\n            {\n                _1478 = gl_FragCoord.x >= _964.fa_stereo_px.x;\n            }\n            else\n            {\n                _1478 = _1467;\n            }\n            float4 _1479;\n            if (_1478)\n            {\n                _1479 = _964.fa_camera_pos_r;\n            }\n            else\n            {\n                _1479 = _964.fa_camera_pos;\n            }\n            float3 _1492 = _1479.xyz - world_pos;\n            bool _1496 = dot(n, n) > 0.5;\n            bool _1504;\n            if (_1496)\n            {\n                _1504 = dot(_1492, _1492) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1504 = _1496;\n            }\n            if (_1504)\n            {\n                r = reflect(-fast::normalize(_1492), fast::normalize(n));\n            }\n            float3 param_13 = _1404;\n            float3 param_14 = _1451;\n            float3 param_15 = _1433.xyz;\n            float3 param_16 = _1438.xyz;\n            float param_17 = _1433.w;\n            float param_18 = _1438.w;\n            float param_19 = _1444;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1540 = length(to_light);\n        dist = _1540;\n        l = to_light / float3(fast::max(_1540, 9.9999997473787516355514526367188e-05));\n        float _1554 = reach / fast::max(_1325.w, 0.001000000047497451305389404296875);\n        float _1560 = fast::clamp(1.0 - (_1554 * _1554), 0.0, 1.0);\n        float _1562;\n        if (front)\n        {\n            _1562 = _1560 * _1560;\n        }\n        else\n        {\n            _1562 = 0.0;\n        }\n        atten = _1562;\n        bool _1573 = _1333 < 2.5;\n        if ((_1333 > 1.5) && _1573)\n        {\n            int param_22 = _1317 + 2;\n            float4 _1581 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1591 = _1581.w;\n            int param_23 = _1317 + 3;\n            float4 _1596 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1597 = _1596.x;\n            float cos_inner = _1597;\n            if (_1597 > 1.5)\n            {\n                cos_inner = mix(_1591, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1591, cos_inner, dot(-l, fast::normalize(_1581.xyz)));\n        }\n        if (_1321 && (_1333 < 1.5))\n        {\n            int param_24 = _1317 + 6;\n            float4 _1621 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1621.z > 0.5)\n            {\n                float3 _1629 = -to_light;\n                int param_25 = _1317 + 4;\n                int param_26 = _1317 + 5;\n                float3 _1643 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1647 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1656 = float3(dot(_1629, _1643), dot(_1629, _1647), dot(_1629, cross(_1643, _1647)));\n                float3 param_27 = _1656;\n                int _1660 = fa_cube_face(param_27);\n                int param_28 = _1660;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1687 = float2(dot(_1656, cross(param_29, param_30)), dot(_1656, param_30)) / float2(fast::max(dot(_1656, param_29), 9.9999997473787516355514526367188e-05));\n                int _1691 = _1660 / 3;\n                float2 param_31 = _1621.xy + (float2(float(_1660 - (_1691 * 3)), float(_1691)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1687.x), 0.5 - (0.5 * _1687.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1317 + 7;\n            float4 _1721 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1721.z > 0.5)\n            {\n                int param_34 = _1317 + 2;\n                int param_35 = _1317 + 4;\n                int param_36 = _1317 + 5;\n                float2 param_37 = _1721.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1321 && _1573)\n            {\n                int param_42 = _1317 + 6;\n                float4 _1768 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1317 + 7;\n                float4 _1773 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1776 = _1768.z > 0.5;\n                bool _1783;\n                if (!_1776)\n                {\n                    _1783 = _1773.z > 0.5;\n                }\n                else\n                {\n                    _1783 = _1776;\n                }\n                if (_1783)\n                {\n                    int param_44 = _1317 + 2;\n                    float4 _1790 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1794 = fast::normalize(_1790.xyz);\n                    int param_45 = _1317 + 4;\n                    float4 _1799 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1317 + 5;\n                    float4 _1804 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1776)\n                    {\n                        float3 _1812 = -to_light;\n                        float _1819 = _1790.w;\n                        float _1835 = 0.5 / fast::max(dot(_1812, _1794) * (sqrt(fast::max(1.0 - (_1819 * _1819), 0.0)) / fast::max(_1819, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1768.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1812, _1799.xyz) * _1835), 0.5 - (dot(_1812, _1804.xyz) * _1835));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1773.z > 0.5)\n                    {\n                        float2 param_49 = _1773.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1794;\n                        float3 param_52 = _1799.xyz;\n                        float3 param_53 = _1804.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _15822 = _1330.xyz * atten;\n    if (_1321)\n    {\n        _15822 *= fa_light_tint;\n    }\n    int _1904;\n    if (_1345)\n    {\n        _1904 = 0;\n    }\n    else\n    {\n        _1904 = ((_1333 > 1.5) && (_1333 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _15822, atten, 1.0, dist, _1904 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2660)\n{\n    float _2648;\n    if (i == 0)\n    {\n        _2648 = _2660.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2666;\n        if (i == 1)\n        {\n            _2666 = _2660.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2674;\n            if (i == 2)\n            {\n                _2674 = _2660.fa_shadow_split.z;\n            }\n            else\n            {\n                _2674 = _2660.fa_shadow_split.w;\n            }\n            _2666 = _2674;\n        }\n        _2648 = _2666;\n    }\n    return _2648;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2660)\n{\n    int param = (int(_2660.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2660)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3116 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2660);\n    int _3119 = entry & 3;\n    float _3122;\n    if (_3119 == 0)\n    {\n        _3122 = _3116.x;\n    }\n    else\n    {\n        float _3130;\n        if (_3119 == 1)\n        {\n            _3130 = _3116.y;\n        }\n        else\n        {\n            float _3138;\n            if (_3119 == 2)\n            {\n                _3138 = _3116.z;\n            }\n            else\n            {\n                _3138 = _3116.w;\n            }\n            _3130 = _3138;\n        }\n        _3122 = _3130;\n    }\n    return _3122;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2660)\n{\n    float _3165 = 0.125 * exp2(float(level0));\n    float _3171 = exp2(float(got - level0));\n    float _3194 = _3165 * _3171;\n    return float4(_2660.fa_vsm_win[got].xy + (floor((page + floor(((_2660.fa_vsm_win[level0].xy - _2660.fa_vsm_win[got].xy) / float2(_3165)) + float2(0.5))) / float2(_3171)) * _3194), _3194, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2660)\n{\n    float _3213 = 0.125 * exp2(float(level0));\n    float2 _3222 = floor((at - _2660.fa_vsm_win[level0].xy) / float2(_3213));\n    float _3224 = _3222.x;\n    bool _3225 = _3224 < 0.0;\n    bool _3232;\n    if (!_3225)\n    {\n        _3232 = _3222.y < 0.0;\n    }\n    else\n    {\n        _3232 = _3225;\n    }\n    bool _3239;\n    if (!_3232)\n    {\n        _3239 = _3224 >= 64.0;\n    }\n    else\n    {\n        _3239 = _3232;\n    }\n    bool _3246;\n    if (!_3239)\n    {\n        _3246 = _3222.y >= 64.0;\n    }\n    else\n    {\n        _3246 = _3239;\n    }\n    if (_3246)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3262 = (int2(_2660.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3222)) & int2(63);\n    int param = level0;\n    int param_1 = (_3262.y * 64) + _3262.x;\n    float _3274 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2660);\n    if (_3274 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3286 = (int(_3274 + 0.5) >> 14) & 15;\n    if (_3286 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3286;\n        float2 param_4 = _3222;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2660).xyz, _3274);\n    }\n    return float4(_2660.fa_vsm_win[level0].xy + (_3222 * _3213), _3213, _3274);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2660)\n{\n    int _3323 = int(found.w + 0.5);\n    int _3331 = (_3323 & 16383) - 1;\n    int _3337 = int(_2660.fa_vsm_az.w + 0.5);\n    float _3341 = found.z * 0.0078125;\n    float _3346;\n    if (_2660.fa_shadow_bias.y > 0.0)\n    {\n        _3346 = _2660.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3346 = found.z * 0.01171875;\n    }\n    float _3359 = _3346 * b.z;\n    int _3385 = _3331 / _3337;\n    float2 _3396 = float2(float(_3331 - (_3385 * _3337)), float(_3385)) * 136.0;\n    uv = ((_3396 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3359)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2660.fa_vsm_atlas.xy;\n    rect = float4((_3396 + float2(0.5)) / _2660.fa_vsm_atlas.xy, (_3396 + float2(135.5)) / _2660.fa_vsm_atlas.xy);\n    float _3430 = fast::max(_2660.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3435;\n    if (_2660.fa_shadow_bias.x > 0.0)\n    {\n        _3435 = _2660.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3435 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3359)) - _2660.fa_vsm_ax.w) * _2660.fa_vsm_ay.w, 0.0, 1.0) - ((_3435 * (1.0 + (0.5 * b.w))) / _3430), _3341, _3430, ((_3341 * fast::min(b.w, 3.0)) * 0.5) / _3430);\n    fa_vsm_fresh = float(_3323 >> 18);\n    return (_3323 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2660)\n{\n    float _2963 = fast::max(_2660.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2968 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2974 = sqrt(1.0 - (_2968 * _2968));\n    float _2982 = fast::min(_2974 / fast::max(_2968, 0.20000000298023223876953125), 4.0);\n    float _2987;\n    if (_2660.fa_shadow_bias.y > 0.0)\n    {\n        _2987 = _2660.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2987 = 1.5 * _2660.fa_shadow_info[ci].x;\n    }\n    float4 _3012 = _2660.fa_shadow_mat[ci] * float4(world + (n * (_2987 * _2974)), 1.0);\n    rect = _2660.fa_shadow_rect[ci];\n    uv = _3012.xy;\n    z = float4(0.0);\n    float _3020 = _3012.x;\n    bool _3023 = _3020 < rect.x;\n    bool _3032;\n    if (!_3023)\n    {\n        _3032 = _3020 > rect.z;\n    }\n    else\n    {\n        _3032 = _3023;\n    }\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3012.y < rect.y;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    bool _3050;\n    if (!_3041)\n    {\n        _3050 = _3012.y > rect.w;\n    }\n    else\n    {\n        _3050 = _3041;\n    }\n    bool _3057;\n    if (!_3050)\n    {\n        _3057 = _3012.z > 1.0;\n    }\n    else\n    {\n        _3057 = _3050;\n    }\n    if (_3057)\n    {\n        return false;\n    }\n    float _3066;\n    if (_2660.fa_shadow_bias.x > 0.0)\n    {\n        _3066 = _2660.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3066 = 1.5 * _2660.fa_shadow_info[ci].x;\n    }\n    z = float4(_3012.z - ((_3066 * (1.0 + (0.5 * _2982))) / _2963), _2660.fa_shadow_info[ci].x, _2963, ((_2660.fa_shadow_info[ci].x * fast::min(_2982, 3.0)) * 0.5) / _2963);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2707 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2711;\n    if (conv.x < 0.5)\n    {\n        _2711 = _2707;\n    }\n    else\n    {\n        _2711 = (conv.y * conv.z) / (conv.z - (_2707 * (conv.z - conv.y)));\n    }\n    return _2711;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _964, thread float4& gl_FragCoord)\n{\n    float _2609;\n    if (gl_FragCoord.x >= _964.fa_stereo_px.x)\n    {\n        _2609 = _964.fa_stereo_px.x;\n    }\n    else\n    {\n        _2609 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2609, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _964, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2757 = fa_shadow_noise(_964, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2763 = float2(cos(_2757), sin(_2757));\n    float2 dir = _2763;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2772;\n        if (k < 0.0)\n        {\n            _2772 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2772 = k;\n        }\n        float _2794 = fast::clamp((_2772 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2812 = sqrt((float(i) + 0.5) * 0.0625) * _2794;\n            float2 param_3 = uv + (dir * (_2660.fa_shadow_bias.zw * _2812));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2826 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2826 < (zr - (_2812 * plane)))\n            {\n                sum += _2826;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2854 = sum / cnt;\n        float _2864;\n        if (k < 0.0)\n        {\n            _2864 = (-k) / fast::max(_2854, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2864 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2854, 0.0) * unit) * _2864) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2763;\n    }\n    float lit = 0.0;\n    int _2898 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2898; i_1++)\n    {\n        float _2917 = sqrt((float(i_1) + 0.5) / float(_2898)) * radius;\n        float2 param_7 = uv + (dir * (_2660.fa_shadow_bias.zw * _2917));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2917 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2898);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_shadow_tex)\n{\n    if (_964.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4419 = int(_2660.fa_shadow_cfg.x + 0.5);\n    if (_4419 < 1)\n    {\n        return 1.0;\n    }\n    bool _4428 = _2660.fa_shadow_lcfg.y > 0.5;\n    float _4438 = dot(world - _2660.fa_shadow_eye.xyz, _2660.fa_shadow_fwd.xyz);\n    float _4441;\n    if (_4428)\n    {\n        _4441 = _2660.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4419 - 1;\n        _4441 = fa_shadow_split_at(param, _2660);\n    }\n    if (_4438 > _4441)\n    {\n        return 1.0;\n    }\n    int _4463 = int(_2660.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4428)\n    {\n        int _4480 = int(_2660.fa_vsm_sel.w + 0.5);\n        float _4495 = log2(fast::max(((_2660.fa_vsm_sel.x * _4438) + _2660.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2660.fa_vsm_sel.z;\n        int _4500 = clamp(int(floor(_4495)), 0, _4480);\n        own = _4500;\n        if (((_2660.fa_shadow_cfg.y > 0.0) && (_4495 > 0.0)) && (_4500 < _4480))\n        {\n            t = fast::clamp((fract(_4495) - (1.0 - _2660.fa_shadow_cfg.y)) / _2660.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4525 = (_4463 == 2) && (own < _4480);\n        wide = _4525;\n        int _4527;\n        if (_4525)\n        {\n            _4527 = min((own + 2), _4480);\n        }\n        else\n        {\n            _4527 = own;\n        }\n        m = _4527;\n        end = _4480 + 1;\n        tries = _4480 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4543 = _4419 > 1;\n        bool _4550;\n        if (_4543)\n        {\n            _4550 = _4438 > _2660.fa_shadow_split.x;\n        }\n        else\n        {\n            _4550 = _4543;\n        }\n        if (_4550)\n        {\n            m = 1;\n        }\n        bool _4554 = _4419 > 2;\n        bool _4561;\n        if (_4554)\n        {\n            _4561 = _4438 > _2660.fa_shadow_split.y;\n        }\n        else\n        {\n            _4561 = _4554;\n        }\n        if (_4561)\n        {\n            m = 2;\n        }\n        bool _4565 = _4419 > 3;\n        bool _4572;\n        if (_4565)\n        {\n            _4572 = _4438 > _2660.fa_shadow_split.z;\n        }\n        else\n        {\n            _4572 = _4565;\n        }\n        if (_4572)\n        {\n            m = 3;\n        }\n        int _4576 = min(_4419, 4);\n        end = _4576;\n        tries = _4576;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4428)\n    {\n        pa = float4(dot(world, _2660.fa_vsm_ax.xyz), dot(world, _2660.fa_vsm_ay.xyz), dot(n, _2660.fa_vsm_ax.xyz), dot(n, _2660.fa_vsm_ay.xyz));\n        float _4612 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4618 = sqrt(1.0 - (_4612 * _4612));\n        pb = float4(dot(world, _2660.fa_vsm_az.xyz), dot(n, _2660.fa_vsm_az.xyz), _4618, fast::min(_4618 / fast::max(_4612, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4711;\n    int _4782;\n    float _4810;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4428)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4665 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2660);\n            float _4667 = _4665.w;\n            bool _4668 = _4667 >= 0.0;\n            has = _4668;\n            none = (_4667 > (-1.5)) && (!_4668);\n            if (_4668)\n            {\n                float4 param_3 = _4665;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4688 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2660);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4688;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4704 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2660);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4704;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4711 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4711 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4463;\n            float param_25 = _2660.fa_shadow_cfg.w;\n            float param_26 = _4711;\n            float _4753 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _964, fa_shadow_smp, gl_FragCoord, _2660, fa_shadow_tex);\n            v = _4753;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4782 = end;\n            }\n            else\n            {\n                _4782 = m + 1;\n            }\n            m = _4782;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4428)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2660.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4810 = fa_shadow_split_at(param_27, _2660);\n                }\n                else\n                {\n                    _4810 = _2660.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4829 = _2660.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2660) - _4810, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4438 - (fa_shadow_split_at(param_29, _2660) - _4829)) / _4829, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4428)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4428)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4878 = fast::max(_2660.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2660.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4438 - (_2660.fa_shadow_split.x - _4878)) / _4878, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4899;\n        if ((found + 1) < _4419)\n        {\n            _4899 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4899 = 1.0;\n        }\n        s = mix(s, _4899, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5089 = _964.fa_ct_b.y > 0.5;\n    bool _5095;\n    if (_5089)\n    {\n        _5095 = _964.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5095 = _5089;\n    }\n    if (_5095)\n    {\n        float _5109 = dot(_964.fa_ct_fwd.xyz, fa_world_pos) + _964.fa_ct_fwd.w;\n        float4 _5117 = float4(fa_world_pos, 1.0);\n        float _5123 = dot(_964.fa_ct_vpw, _5117);\n        if (_5123 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5142 = float2(dot(_964.fa_ct_vpx, _5117), dot(_964.fa_ct_vpy, _5117)) / float2(_5123);\n            float _5147 = (_5142.x * 0.5) + 0.5;\n            float _5151;\n            if (_964.fa_ct_a.y > 0.5)\n            {\n                _5151 = (_5142.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5151 = 0.5 - (_5142.y * 0.5);\n            }\n            bool _5167 = _5147 >= 0.0;\n            bool _5173;\n            if (_5167)\n            {\n                _5173 = _5147 < 1.0;\n            }\n            else\n            {\n                _5173 = _5167;\n            }\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5151 >= 0.0;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5151 < 1.0;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            if (_5185)\n            {\n                int2 _5201 = clamp(int2(float2(_5147, _5151) * _964.fa_ct_a.zw), int2(0), int2(_964.fa_ct_a.zw) - int2(1));\n                float4 _5209 = fa_screen_tex.read(uint2(_5201), 0);\n                bool _5212 = _5209.w > 0.5;\n                bool _5228;\n                if (_5212)\n                {\n                    _5228 = abs(_5109 - _5209.x) <= (((0.00200000009499490261077880859375 * _5109) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5228 = _5212;\n                }\n                if (_5228)\n                {\n                    rt_hit = true;\n                    rt_vis = _5209.y;\n                    if (_964.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5248 = fa_screen_tex.read(uint2((_5201 + int2(int(_964.fa_ct_a.z), 0))), 0);\n                        float _5249 = _5248.x;\n                        if (_5249 < 16777214.0)\n                        {\n                            float param = _5249;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5262 = _964.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5262)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5275 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _964, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2660, fa_shadow_tex);\n        sun = _5275;\n    }\n    if (rt_hit)\n    {\n        float _5280;\n        if (_5262)\n        {\n            _5280 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5280 = rt_vis;\n        }\n        return _5280;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5298 = clamp(p, int2(0), size - int2(1));\n    float4 _5305 = fa_screen_tex.read(uint2(_5298), 0);\n    bool _5308 = _5305.w > 0.5;\n    bool _5318;\n    if (_5308)\n    {\n        _5318 = abs(d - _5305.x) <= tol;\n    }\n    else\n    {\n        _5318 = _5308;\n    }\n    if (_5318)\n    {\n        best = fast::min(best, mod(floor(_5305.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5298;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2660)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3494 = int(face.y + 0.5);\n    int _3505 = 32 >> _3494;\n    int _3508 = 32 >> ((want < _3494) ? _3494 : want);\n    int n = _3508;\n    float2 _3520 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3532 = int2(fast::clamp(floor(_3520 * float(_3508)), float2(0.0), float2(float(_3508 - 1))));\n    int2 page = _3532;\n    int _3550 = (((((_3505 * _3505) - (_3508 * _3508)) * 4) / 3) + (_3532.y * _3508)) + _3532.x;\n    int param = int(face.x + 0.5) + (_3550 >> 2);\n    float4 _3560 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3563 = _3550 & 3;\n    float _3567;\n    if (_3563 == 0)\n    {\n        _3567 = _3560.x;\n    }\n    else\n    {\n        float _3575;\n        if (_3563 == 1)\n        {\n            _3575 = _3560.y;\n        }\n        else\n        {\n            float _3583;\n            if (_3563 == 2)\n            {\n                _3583 = _3560.z;\n            }\n            else\n            {\n                _3583 = _3560.w;\n            }\n            _3575 = _3583;\n        }\n        _3567 = _3575;\n    }\n    if (_3567 < 0.5)\n    {\n        return -1;\n    }\n    int _3602 = int(_3567 + 0.5);\n    int _3606 = (_3602 >> 14) & 15;\n    int _3608 = 32 >> _3606;\n    n = _3608;\n    float _3611 = float(_3608);\n    page = int2(fast::clamp(floor(_3520 * _3611), float2(0.0), float2(float(_3608 - 1))));\n    int _3623 = (_3602 & 16383) - 1;\n    int _3628 = int(_2660.fa_vsm_az.w + 0.5);\n    float _3639 = ((2.0 * face.z) * q.z) / (_3611 * 128.0);\n    float _3644;\n    if (biases.y > 0.0)\n    {\n        _3644 = biases.y;\n    }\n    else\n    {\n        _3644 = 1.5 * _3639;\n    }\n    float3 _3658 = q + (dq * _3644);\n    float _3666 = _3658.z;\n    int _3686 = _3623 / _3628;\n    float2 _3696 = float2(float(_3623 - (_3686 * _3628)), float(_3686)) * 136.0;\n    uv = ((_3696 + float2(4.0)) + fast::clamp(((((_3658.xy / float2((2.0 * face.z) * fast::max(_3666, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2660.fa_vsm_atlas.xy;\n    rect = float4((_3696 + float2(0.5)) / _2660.fa_vsm_atlas.xy, (_3696 + float2(135.5)) / _2660.fa_vsm_atlas.xy);\n    float _3726;\n    if (biases.x > 0.0)\n    {\n        _3726 = biases.x;\n    }\n    else\n    {\n        _3726 = 1.5 * _3639;\n    }\n    z = float4(_3666 - (_3726 * (1.0 + (0.5 * biases.z))), _3639, (_3639 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3602 >> 18);\n    return _3606;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_shadow_tex)\n{\n    bool _3760 = _964.fa_pbr.z < 0.5;\n    bool _3767;\n    if (!_3760)\n    {\n        _3767 = _2660.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3767 = _3760;\n    }\n    if (_3767)\n    {\n        return 1.0;\n    }\n    int param = (int(_2660.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3780 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3781 = _3780.x;\n    if (_3781 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3790 = int(_3781 + 0.5);\n    int param_1 = _3790;\n    float4 _3794 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3790 + 1;\n    float4 _3799 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3802 = _3794.y;\n    if (_3802 > 0.0)\n    {\n        float _3819 = 1.0 - smoothstep(0.75 * _3802, _3802, length(world - _2660.fa_shadow_eye.xyz));\n        fade = _3819;\n        if (_3819 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3827 = _3794.x;\n    bool _3828 = _3827 > 2.5;\n    int face = 0;\n    bool _3832 = _3827 > 3.5;\n    bool _3844;\n    if (!_3832)\n    {\n        bool _3837 = !_3828;\n        bool _3843;\n        if (_3837)\n        {\n            _3843 = _3827 > 1.5;\n        }\n        else\n        {\n            _3843 = _3837;\n        }\n        _3844 = _3843;\n    }\n    else\n    {\n        _3844 = _3832;\n    }\n    if (_3844)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3858 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3864 = sqrt(1.0 - (_3858 * _3858));\n    int _3869 = int(_3794.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3828)\n    {\n        int param_4 = _3790 + 2;\n        float4 _3888 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3790 + 3) + face;\n        float4 _3895 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3895.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3906 = world - lpos;\n        float3 axis;\n        if (_3832)\n        {\n            int param_6 = face;\n            float3 param_7 = _3906;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3864;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3790 + 4;\n            float3 _3936 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3790 + 5;\n            float3 _3942 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3790 + 6;\n            float3 _3948 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3906, _3936), dot(_3906, _3942), dot(_3906, _3948));\n            float3 _3968 = float3(dot(n, _3936), dot(n, _3942), dot(n, _3948));\n            axis = _3968;\n            dq = _3968 * _3864;\n        }\n        planes = _3888.xy;\n        bool _3978 = q.z < _3888.x;\n        bool _3987;\n        if (!_3978)\n        {\n            _3987 = q.z > planes.y;\n        }\n        else\n        {\n            _3987 = _3978;\n        }\n        bool _4000;\n        if (!_3987)\n        {\n            _4000 = abs(q.x) > (_3888.w * q.z);\n        }\n        else\n        {\n            _4000 = _3987;\n        }\n        bool _4013;\n        if (!_4000)\n        {\n            _4013 = abs(q.y) > (_3888.w * q.z);\n        }\n        else\n        {\n            _4013 = _4000;\n        }\n        if (_4013)\n        {\n            return 1.0;\n        }\n        float _4020 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3799.xy, fast::min(sqrt(1.0 - (_4020 * _4020)) / fast::max(abs(dot(n, _3906)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3895.xy, _3888.w, 0.0);\n        int _4093 = clamp(int(floor(log2(fast::max(fast::max((_2660.fa_vsm_sel.x * dot(world - _2660.fa_shadow_eye.xyz, _2660.fa_shadow_fwd.xyz)) + _2660.fa_vsm_sel.y, 0.0) / fast::max(_3888.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3799.z)), int(_3895.z + 0.5), 5);\n        own = _4093;\n        bool _4098 = (_3869 == 2) && (_4093 < 5);\n        wide = _4098;\n        tries = _4098 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4107 = (_3790 + 2) + (face * 6);\n        int param_15 = _4107;\n        int param_16 = _4107 + 1;\n        int param_17 = _4107 + 3;\n        float4 _4121 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4107 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4107 + 5;\n        float4 _4130 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4142 = _4130.x * fast::max(dot(_4121, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4159 = fast::clamp(dot(n, _4121.xyz), -1.0, 1.0);\n        float _4178 = fast::min(sqrt(1.0 - (_4159 * _4159)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4121, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4181 = _3799.y;\n        float _4183;\n        if (_4181 > 0.0)\n        {\n            _4183 = _4181;\n        }\n        else\n        {\n            _4183 = 1.5 * _4142;\n        }\n        float4 _4203 = float4(world + (n * (_4183 * _3864)), 1.0);\n        float _4207 = dot(_4121, _4203);\n        if (_4207 < _4130.y)\n        {\n            return 1.0;\n        }\n        float2 _4224 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4203), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4203)) / float2(_4207);\n        uv = _4224;\n        bool _4229 = _4224.x < rect.x;\n        bool _4238;\n        if (!_4229)\n        {\n            _4238 = uv.x > rect.z;\n        }\n        else\n        {\n            _4238 = _4229;\n        }\n        bool _4247;\n        if (!_4238)\n        {\n            _4247 = uv.y < rect.y;\n        }\n        else\n        {\n            _4247 = _4238;\n        }\n        bool _4256;\n        if (!_4247)\n        {\n            _4256 = uv.y > rect.w;\n        }\n        else\n        {\n            _4256 = _4247;\n        }\n        if (_4256)\n        {\n            return 1.0;\n        }\n        float _4262 = _3799.x;\n        float _4264;\n        if (_4262 > 0.0)\n        {\n            _4264 = _4262;\n        }\n        else\n        {\n            _4264 = 1.5 * _4142;\n        }\n        z = float4(_4207 - (_4264 * (1.0 + (0.5 * _4178))), _4142, (_4142 * fast::min(_4178, 3.0)) * 0.5, 0.0);\n        planes = _4130.yz;\n    }\n    float s = -1.0;\n    int _4304;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4336;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3828)\n        {\n            if (wide)\n            {\n                _4304 = min((own + 2), 5);\n            }\n            else\n            {\n                _4304 = own;\n            }\n            int param_20 = _4304;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4325 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2660);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4325;\n            if (_4325 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4336 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4336 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3869;\n        float param_37 = _3794.w;\n        float param_38 = _4336;\n        float _4379 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _964, fa_shadow_smp, gl_FragCoord, _2660, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4379 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4379;\n        if (_3828)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4399;\n    if (s < 0.0)\n    {\n        _4399 = 1.0;\n    }\n    else\n    {\n        _4399 = mix(1.0, s, fade);\n    }\n    return _4399;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5681 = _964.fa_ct_b.w > 0.5;\n    bool _5687;\n    if (_5681)\n    {\n        _5687 = _964.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5687 = _5681;\n    }\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = _2660.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    if (_5693)\n    {\n        int param = (int(_2660.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5705 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5706 = _5705.z;\n        if (_5706 > 0.5)\n        {\n            traced = true;\n            float _5719 = dot(_964.fa_ct_fwd.xyz, world) + _964.fa_ct_fwd.w;\n            float _5725 = ((0.00200000009499490261077880859375 * _5719) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5731 = float4(world, 1.0);\n            float _5736 = dot(_964.fa_ct_vpw, _5731);\n            if (_5736 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5753 = float2(dot(_964.fa_ct_vpx, _5731), dot(_964.fa_ct_vpy, _5731)) / float2(_5736);\n                float _5758 = (_5753.x * 0.5) + 0.5;\n                float _5762;\n                if (_964.fa_ct_a.y > 0.5)\n                {\n                    _5762 = (_5753.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5762 = 0.5 - (_5753.y * 0.5);\n                }\n                bool _5778 = _5758 >= 0.0;\n                bool _5784;\n                if (_5778)\n                {\n                    _5784 = _5758 < 1.0;\n                }\n                else\n                {\n                    _5784 = _5778;\n                }\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5762 >= 0.0;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5762 < 1.0;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                if (_5796)\n                {\n                    int2 _5803 = int2(_964.fa_ct_a.zw);\n                    int2 _5814 = clamp(int2(float2(_5758, _5762) * _964.fa_ct_a.zw), int2(0), _5803 - int2(1));\n                    bool _5817 = _5706 < 1.5;\n                    float _5818;\n                    if (_5817)\n                    {\n                        _5818 = 1.0;\n                    }\n                    else\n                    {\n                        _5818 = (_5706 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5832 = fa_screen_tex.read(uint2(_5814), 0);\n                    bool _5835 = _5832.w > 0.5;\n                    bool _5845;\n                    if (_5835)\n                    {\n                        _5845 = abs(_5719 - _5832.x) <= _5725;\n                    }\n                    else\n                    {\n                        _5845 = _5835;\n                    }\n                    if (_5845)\n                    {\n                        best = mod(floor(_5832.z / _5818), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5814;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5814 + int2(-1);\n                        int2 param_2 = _5803;\n                        float param_3 = _5719;\n                        float param_4 = _5725;\n                        float param_5 = _5818;\n                        float param_6 = best;\n                        float _5870 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5870;\n                        int2 param_7 = _5814 + int2(0, -1);\n                        int2 param_8 = _5803;\n                        float param_9 = _5719;\n                        float param_10 = _5725;\n                        float param_11 = _5818;\n                        float param_12 = _5870;\n                        float _5884 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5884;\n                        int2 param_13 = _5814 + int2(1, -1);\n                        int2 param_14 = _5803;\n                        float param_15 = _5719;\n                        float param_16 = _5725;\n                        float param_17 = _5818;\n                        float param_18 = _5884;\n                        float _5898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5898;\n                        int2 param_19 = _5814 + int2(-1, 0);\n                        int2 param_20 = _5803;\n                        float param_21 = _5719;\n                        float param_22 = _5725;\n                        float param_23 = _5818;\n                        float param_24 = _5898;\n                        float _5912 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5912;\n                        int2 param_25 = _5814 + int2(1, 0);\n                        int2 param_26 = _5803;\n                        float param_27 = _5719;\n                        float param_28 = _5725;\n                        float param_29 = _5818;\n                        float param_30 = _5912;\n                        float _5926 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5926;\n                        int2 param_31 = _5814 + int2(-1, 1);\n                        int2 param_32 = _5803;\n                        float param_33 = _5719;\n                        float param_34 = _5725;\n                        float param_35 = _5818;\n                        float param_36 = _5926;\n                        float _5940 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5940;\n                        int2 param_37 = _5814 + int2(0, 1);\n                        int2 param_38 = _5803;\n                        float param_39 = _5719;\n                        float param_40 = _5725;\n                        float param_41 = _5818;\n                        float param_42 = _5940;\n                        float _5954 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5954;\n                        int2 param_43 = _5814 + int2(1);\n                        int2 param_44 = _5803;\n                        float param_45 = _5719;\n                        float param_46 = _5725;\n                        float param_47 = _5818;\n                        float param_48 = _5954;\n                        float _5968 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5968;\n                    }\n                    if ((_964.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5987 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5803.x, 0))), 0);\n                        float _5991;\n                        if (_5817)\n                        {\n                            _5991 = _5987.y;\n                        }\n                        else\n                        {\n                            float _5999;\n                            if (_5706 < 2.5)\n                            {\n                                _5999 = _5987.z;\n                            }\n                            else\n                            {\n                                _5999 = _5987.w;\n                            }\n                            _5991 = _5999;\n                        }\n                        if (_5991 < 16777214.0)\n                        {\n                            float param_49 = _5991;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6018 = !traced;\n    bool _6025;\n    if (!_6018)\n    {\n        _6025 = _964.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6025 = _6018;\n    }\n    if (_6025)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6038 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _964, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2660, fa_shadow_tex);\n        m = _6038;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_screen_tex)\n{\n    bool _8169 = _964.fa_ct_a.x < 0.5;\n    bool _8176;\n    if (!_8169)\n    {\n        _8176 = _2660.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8176 = _8169;\n    }\n    if (_8176)\n    {\n        return 1.0;\n    }\n    int param = (int(_2660.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8189 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _8190 = _8189.y;\n    float len = _8190;\n    if (_8190 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8200 = _964.fa_stereo_px.x > 0.0;\n    bool _8208;\n    if (_8200)\n    {\n        _8208 = gl_FragCoord.x >= _964.fa_stereo_px.x;\n    }\n    else\n    {\n        _8208 = _8200;\n    }\n    float4 _8209;\n    if (_8208)\n    {\n        _8209 = _964.fa_camera_pos_r;\n    }\n    else\n    {\n        _8209 = _964.fa_camera_pos;\n    }\n    float _8220 = length(world - _8209.xyz);\n    float _8229 = 1.0 - smoothstep(0.5 * _964.fa_ct_b.x, _964.fa_ct_b.x, _8220);\n    if (_8229 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8235 = len;\n    float _8238 = fast::min(_8235, 0.89999997615814208984375 * dist);\n    len = _8238;\n    float _8243 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8220);\n    float _8248 = _8243 + (0.5 * _8238);\n    float3 _8254 = world + (gn * _8243);\n    float _8256 = fa_shadow_noise(_964, gl_FragCoord);\n    float occ = 0.0;\n    float _8317;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8271 = (float(k) + _8256) * 0.083333335816860198974609375;\n        float3 _8279 = _8254 + (l * (_8271 * len));\n        float4 _8285 = float4(_8279, 1.0);\n        float _8290 = dot(_964.fa_ct_vpw, _8285);\n        if (_8290 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8308 = float2(dot(_964.fa_ct_vpx, _8285), dot(_964.fa_ct_vpy, _8285)) / float2(_8290);\n        float _8312 = _8308.x * 0.5;\n        float _8313 = _8312 + 0.5;\n        if (_964.fa_ct_a.y > 0.5)\n        {\n            _8317 = (_8308.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8317 = 0.5 - (_8308.y * 0.5);\n        }\n        bool _8333 = _8313 < 0.0;\n        bool _8340;\n        if (!_8333)\n        {\n            _8340 = _8313 >= 1.0;\n        }\n        else\n        {\n            _8340 = _8333;\n        }\n        bool _8347;\n        if (!_8340)\n        {\n            _8347 = _8317 < 0.0;\n        }\n        else\n        {\n            _8347 = _8340;\n        }\n        bool _8354;\n        if (!_8347)\n        {\n            _8354 = _8317 >= 1.0;\n        }\n        else\n        {\n            _8354 = _8347;\n        }\n        if (_8354)\n        {\n            break;\n        }\n        float4 _8378 = fa_screen_tex.read(uint2(clamp(int2(float2(_8313, _8317) * _964.fa_ct_a.zw), int2(0), int2(_964.fa_ct_a.zw) - int2(1))), 0);\n        if (_8378.w < 0.5)\n        {\n            continue;\n        }\n        float _8396 = (dot(_964.fa_ct_fwd.xyz, _8279) + _964.fa_ct_fwd.w) - _8378.x;\n        if ((_8396 > _8243) && (_8396 < _8248))\n        {\n            occ = fast::max(occ, (1.0 - (_8271 * _8271)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8313, 0.5 - _8312), fast::min(_8317, 1.0 - _8317))));\n        }\n    }\n    return 1.0 - (occ * _8229);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2660, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _9094 = fa_baked_keep(param, fa_pv_cover, _964, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_9094 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _964, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9120 = fa_light_sample_n(param_2, param_3, param_4, _964, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _15905 = _9120.color;\n    float _15906 = _9120.attenuation;\n    float _15907 = _9120.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9124 = shadow_always || fa_light_is_area;\n    bool _9131;\n    if (!_9124)\n    {\n        _9131 = _2660.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9131 = _9124;\n    }\n    bool _9140;\n    if (!_9131)\n    {\n        _9140 = dot(seen, _9120.direction) > 0.0;\n    }\n    else\n    {\n        _9140 = _9131;\n    }\n    bool _9149;\n    if (!_9140)\n    {\n        _9149 = dot(coat, _9120.direction) > 0.0;\n    }\n    else\n    {\n        _9149 = _9140;\n    }\n    bool _9156;\n    if (_9149)\n    {\n        _9156 = _9120.type == 0;\n    }\n    else\n    {\n        _9156 = _9149;\n    }\n    if (_9156 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9120.direction;\n        float _9167 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _964, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2660, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _15907 = _9167;\n        _15905 = (_15905 * _9167) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9184;\n        if (_9149)\n        {\n            _9184 = _9120.type != 0;\n        }\n        else\n        {\n            _9184 = _9149;\n        }\n        bool _9190;\n        if (_9184)\n        {\n            _9190 = _15906 > 0.0;\n        }\n        else\n        {\n            _9190 = _9184;\n        }\n        if (_9190)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _964);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9120.direction;\n            float _9209 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _964, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2660, fa_shadow_tex, fa_screen_tex);\n            _15907 = _9209;\n            _15905 = (_15905 * _9209) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9228;\n    if (_9149)\n    {\n        _9228 = _964.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9228 = _9149;\n    }\n    bool _9234;\n    if (_9228)\n    {\n        _9234 = _15906 > 0.0;\n    }\n    else\n    {\n        _9234 = _9228;\n    }\n    if (_9234)\n    {\n        float _9241;\n        if (_9120.type == 0)\n        {\n            _9241 = 1000000000.0;\n        }\n        else\n        {\n            _9241 = _9120._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9120.direction;\n        float param_18 = _9241;\n        float _9259 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _964, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2660, fa_screen_tex);\n        _15907 *= _9259;\n        _15905 *= _9259;\n    }\n    float _9272 = _15906;\n    float _9273 = _9272 * _9094;\n    _15906 = _9273;\n    float3 _9277 = _15905;\n    float3 _9278 = _9277 * _9094;\n    _15905 = _9278;\n    return LightSample{ _9120.direction, _9278, _9273, _15907, _9120._distance, _9120.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9349 = v - (n * dot(v, n));\n    float3 t = _9349;\n    float _9353 = dot(_9349, _9349);\n    float l2 = _9353;\n    if (_9353 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9363;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9363 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9363 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9363;\n        l2 = dot(_9363, _9363);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9750;\n    if ((j == 0) || (j == 7))\n    {\n        _9750 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9760;\n        if ((j == 3) || (j == 4))\n        {\n            _9760 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9760 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9750 = _9760;\n    }\n    float _9781;\n    if ((j == 1) || (j == 2))\n    {\n        _9781 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9790;\n        if ((j == 5) || (j == 6))\n        {\n            _9790 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9790 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9781 = _9790;\n    }\n    return (pc + (ex * _9750)) + (ey * _9781);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9398 = dot(a, a);\n    float _9402 = dot(b, b);\n    if ((_9398 < 1.0000000195414813782625560981111e-24) || (_9402 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9416 = a * rsqrt(_9398);\n    float3 _9421 = b * rsqrt(_9402);\n    float _9425 = dot(_9416, _9421);\n    float _9428 = abs(_9425);\n    float g = (((((((((((0.0416471660137176513671875 * _9428) - 0.1924748718738555908203125) * _9428) + 0.4179156124591827392578125) * _9428) - 0.616057217121124267578125) * _9428) + 0.777722418308258056640625) * _9428) - 0.999542415142059326171875) * _9428) + 1.570791721343994140625;\n    if (_9425 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9425 * _9425), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9416, _9421) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9485 = a.z > 0.0;\n    bool _9489 = b.z > 0.0;\n    if (_9485 && _9489)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9485 != _9489)\n        {\n            float3 _9524 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9524.z = 0.0;\n            if (_9485)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9524;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9524;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9524;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9524;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9573 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9599 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9625 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9651 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9573;\n    float3 param_1 = _9599;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9599;\n    float3 param_7 = _9625;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9625;\n    float3 param_13 = _9651;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9651;\n    float3 param_19 = _9573;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9819 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9837;\n    for (int k = 0; k < (2 * _9819); k++)\n    {\n        bool _9834 = k >= _9819;\n        if (_9834)\n        {\n            _9837 = k - _9819;\n        }\n        else\n        {\n            _9837 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9819 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9883 = 2 * _9837;\n            int param_4 = _9883 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9883 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9883 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9834));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9931 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9834)\n        {\n            float2 _16242 = sum;\n            _16242.y = _16242.y + _9931;\n            sum = _16242;\n        }\n        else\n        {\n            float2 _16245 = sum;\n            _16245.x = _16245.x + _9931;\n            sum = _16245;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9955 = fa_light_base(param, _964);\n    int param_1 = _9955;\n    int param_2 = _9955 + 1;\n    int param_3 = _9955 + 2;\n    int param_4 = _9955 + 4;\n    float4 _9977 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9955 + 5;\n    float4 _9982 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9955 + 6;\n    float4 _9987 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9988 = _9987.w;\n    float3 _9993 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9995 = _9988 < 1.5;\n    bool _10002;\n    if (_9995)\n    {\n        _10002 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9993) >= 0.0;\n    }\n    else\n    {\n        _10002 = _9995;\n    }\n    if (_10002)\n    {\n        return float3(0.0);\n    }\n    bool _10011 = (_9988 > 0.5) && _9995;\n    float _10015 = _10011 ? 1.0539000034332275390625 : 1.0;\n    float3 _10018 = _9977.xyz;\n    float _10020 = _9977.w;\n    float3 _10026 = _9982.xyz;\n    float _10028 = _9982.w;\n    float3 up = _10026 * (_10028 * _10015);\n    float _10034;\n    if (_10011)\n    {\n        _10034 = (3.1415927410125732421875 * _10020) * _10020;\n    }\n    else\n    {\n        _10034 = (4.0 * _10020) * _10028;\n    }\n    if (_9988 > 1.5)\n    {\n        float3 _10060 = cross(_10018, -_9993);\n        float3 perp = _10060;\n        float _10064 = dot(_10060, _10060);\n        float3 _10067;\n        if (_10064 > 1.0000000133514319600180897396058e-10)\n        {\n            _10067 = perp * rsqrt(_10064);\n        }\n        else\n        {\n            _10067 = _10026;\n        }\n        perp = _10067;\n        up = _10067 * _10028;\n    }\n    float _10088 = fast::max(_10034, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10098 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10098;\n    float3 param_10 = n;\n    float3 param_11 = _9993;\n    float3 param_12 = _10098;\n    float3 param_13 = n;\n    float3 param_14 = _10018 * (_10020 * _10015);\n    float3 param_15 = _10098;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10129 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10129;\n    float2 param_21 = _10129 + float2(64.0, 0.0);\n    float4 _10139 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9988;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10151 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10151.x) + (((f0 * _10139.x) + ((float3(f90) - f0) * _10139.y)) * _10151.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9993, _9993)) + _10088) / _10088) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _964) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7780 = 1.0 / alpha;\n    return ((2.0 + _7780) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7780)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7815 = fast::max(dot(L.nc, l), 0.0);\n    float _7821 = fast::max(dot(L.nc, h), 0.0);\n    float _7830 = ((_7821 * _7821) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7830) * _7830)) * (0.5 / fast::max(mix((2.0 * _7815) * L.coat_ndv, _7815 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7815)) * _7815;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _964, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10188;\n    if (bool(L.sheen_on))\n    {\n        _10188 = L.sheen_scale;\n    }\n    else\n    {\n        _10188 = 1.0;\n    }\n    float3 result = base * (L.keep * _10188);\n    float3 _10201 = fast::normalize(l + v);\n    int param = li;\n    float3 _10212 = fa_light_rgb(param, _964, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10221 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10201), 0.0);\n        float param_3 = _10221;\n        float param_4 = ndv;\n        result += ((L.sheen * _10212) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10221)) * _10221) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10201;\n        float param_8 = fast::max(dot(v, _10201), 0.0);\n        result += (_10212 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7683 = tdh / at;\n    float _7687 = bdh / ab;\n    float _7699 = ((_7683 * _7683) + (_7687 * _7687)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7699) * _7699);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7883 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7887 = fast::max(_7883 * 0.25, 1.0);\n    float _7909 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7913 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7909) * powr(sqrt(fast::max(1.0 - (_7909 * _7909), 0.0)), _7883)) * (_7883 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7913) * powr(sqrt(fast::max(1.0 - (_7913 * _7913), 0.0)), _7887)) * (_7887 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7960 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7973 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8039 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8039) * _8039);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7973 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7960);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7973;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7973 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7960, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7960));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5339 = clamp(p, int2(0), size - int2(1));\n    float4 _5346 = fa_screen_tex.read(uint2(_5339), 0);\n    float _5352 = abs(d - _5346.x);\n    if ((_5346.w > 0.5) && (_5352 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5352;\n        fa_rt_many_px = _5339;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _964, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5369 = float4(world, 1.0);\n    float2 _5388 = float2(dot(_964.fa_ct_vpx, _5369), dot(_964.fa_ct_vpy, _5369)) / float2(fast::max(dot(_964.fa_ct_vpw, _5369), 9.9999997473787516355514526367188e-05));\n    float _5397;\n    if (_964.fa_ct_a.y > 0.5)\n    {\n        _5397 = (_5388.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5397 = 0.5 - (_5388.y * 0.5);\n    }\n    int2 _5415 = int2(_964.fa_ct_a.zw);\n    int2 _5426 = clamp(int2(float2((_5388.x * 0.5) + 0.5, _5397) * _964.fa_ct_a.zw), int2(0), _5415 - int2(1));\n    float _5435 = dot(_964.fa_ct_fwd.xyz, world) + _964.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5426;\n    int2 param_1 = _5415;\n    float param_2 = _5435;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5435)))\n    {\n        int2 param_3 = _5426 + int2(-1, 0);\n        int2 param_4 = _5415;\n        float param_5 = _5435;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _5426 + int2(1, 0);\n        int2 param_7 = _5415;\n        float param_8 = _5435;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _5426 + int2(0, -1);\n        int2 param_10 = _5415;\n        float param_11 = _5435;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _5426 + int2(0, 1);\n        int2 param_13 = _5415;\n        float param_14 = _5435;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _5426 + int2(-1);\n        int2 param_16 = _5415;\n        float param_17 = _5435;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _5426 + int2(1, -1);\n        int2 param_19 = _5415;\n        float param_20 = _5435;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _5426 + int2(-1, 1);\n        int2 param_22 = _5415;\n        float param_23 = _5435;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _5426 + int2(1);\n        int2 param_25 = _5415;\n        float param_26 = _5435;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5426 + int2(-2, 0);\n        int2 param_28 = _5415;\n        float param_29 = _5435;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _5426 + int2(2, 0);\n        int2 param_31 = _5415;\n        float param_32 = _5435;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _5426 + int2(0, -2);\n        int2 param_34 = _5415;\n        float param_35 = _5435;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _5426 + int2(0, 2);\n        int2 param_37 = _5415;\n        float param_38 = _5435;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _5426 + int2(-2);\n        int2 param_40 = _5415;\n        float param_41 = _5435;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _5426 + int2(2, -2);\n        int2 param_43 = _5415;\n        float param_44 = _5435;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _5426 + int2(-2, 2);\n        int2 param_46 = _5415;\n        float param_47 = _5435;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _5426 + int2(2);\n        int2 param_49 = _5415;\n        float param_50 = _5435;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _5426 + int2(-3, 0);\n        int2 param_52 = _5415;\n        float param_53 = _5435;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _5426 + int2(3, 0);\n        int2 param_55 = _5415;\n        float param_56 = _5435;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _5426 + int2(0, -3);\n        int2 param_58 = _5415;\n        float param_59 = _5435;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _5426 + int2(0, 3);\n        int2 param_61 = _5415;\n        float param_62 = _5435;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _5649 = _5415.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _5649, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_5649, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6948 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6951 = _6948.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6951 * _6951, exp2((-9.27999973297119140625) * ndv)) * _6951) + _6948.y)) + _6948.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6383 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6390 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6397 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6403 = dot(bx.xyz, d);\n    float _6407 = dot(by.xyz, d);\n    float _6411 = dot(bz.xyz, d);\n    float _6417;\n    if (_6403 > 9.9999999747524270787835121154785e-07)\n    {\n        _6417 = (1.0 - _6383) / _6403;\n    }\n    else\n    {\n        float _6431;\n        if (_6403 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6431 = ((-1.0) - _6383) / _6403;\n        }\n        else\n        {\n            _6431 = 1000000015047466219876688855040.0;\n        }\n        _6417 = _6431;\n    }\n    float tx = _6417;\n    float _6448;\n    if (_6407 > 9.9999999747524270787835121154785e-07)\n    {\n        _6448 = (1.0 - _6390) / _6407;\n    }\n    else\n    {\n        float _6461;\n        if (_6407 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6461 = ((-1.0) - _6390) / _6407;\n        }\n        else\n        {\n            _6461 = 1000000015047466219876688855040.0;\n        }\n        _6448 = _6461;\n    }\n    float ty = _6448;\n    float _6477;\n    if (_6411 > 9.9999999747524270787835121154785e-07)\n    {\n        _6477 = (1.0 - _6397) / _6411;\n    }\n    else\n    {\n        float _6490;\n        if (_6411 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6490 = ((-1.0) - _6397) / _6411;\n        }\n        else\n        {\n            _6490 = 1000000015047466219876688855040.0;\n        }\n        _6477 = _6490;\n    }\n    float _6502 = tx;\n    float _6505 = (_6502 > 0.0) ? _6502 : 1000000015047466219876688855040.0;\n    tx = _6505;\n    float _6506 = ty;\n    float _6509 = (_6506 > 0.0) ? _6506 : 1000000015047466219876688855040.0;\n    ty = _6509;\n    float _6519 = fast::min(_6505, fast::min(_6509, (_6477 > 0.0) ? _6477 : 1000000015047466219876688855040.0));\n    if (_6519 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6535 = (fa_world_pos + (d * _6519)) - posw.xyz;\n    float3 _6540;\n    if (dot(_6535, _6535) > 1.0000000133514319600180897396058e-10)\n    {\n        _6540 = fast::normalize(_6535);\n    }\n    else\n    {\n        _6540 = d;\n    }\n    return _6540;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6216;\n    if (lv == 0)\n    {\n        _6216 = 0.0;\n    }\n    else\n    {\n        _6216 = res + 2.0;\n    }\n    float _6226;\n    if (lv == 0)\n    {\n        _6226 = 0.0;\n    }\n    else\n    {\n        _6226 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6216, _6226)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6272;\n    if (res > 64.5)\n    {\n        _6272 = 5.0;\n    }\n    else\n    {\n        _6272 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6287 = fast::clamp(rough, 0.0, 1.0) * (_6272 - 1.0);\n    int _6294 = int(fast::min(floor(_6287), _6272 - 2.0));\n    float _6299 = _6287 - float(_6294);\n    float3 param = d;\n    float2 _6303 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6294;\n    float2 param_4 = _6303;\n    float3 _6313 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6299 < 0.00200000009499490261077880859375)\n    {\n        return _6313;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6294 + 1;\n    float2 param_8 = _6303;\n    return mix(_6313, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6299));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _964, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6566 = (1.0 - _964.fa_rpa_tile.w) - _964.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6570 = _6566 > 0.0005000000237487256526947021484375;\n    bool _6576;\n    if (_6570)\n    {\n        _6576 = _964.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6576 = _6570;\n    }\n    if (_6576)\n    {\n        float _6582 = rough * rough;\n        float _6611 = 0.60000002384185791015625 * _6582;\n        outc = mix(mix(_964.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_964.fa_env_horizon.xyz, _964.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6582)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6611, 0.0500000007450580596923828125 + _6611, d.y))), ((_964.fa_env_sky.xyz + _964.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6582 * 0.60000002384185791015625)) * _6566;\n    }\n    float4 _6675;\n    float4 _6696;\n    float4 _6710;\n    float4 _6724;\n    float4 _6738;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _964.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6566;\n        bool _6665;\n        if (_6570)\n        {\n            _6665 = _964.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6665 = _6570;\n        }\n        bool run = _6665;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6675 = _964.fa_rpa_tile;\n            }\n            else\n            {\n                _6675 = _964.fa_rpb_tile;\n            }\n            origin = _6675.xy;\n            res = _6675.z;\n            wgt = _6675.w;\n            run = _6675.w > 0.0;\n            if (t == 1)\n            {\n                _6696 = _964.fa_rpa_pos;\n            }\n            else\n            {\n                _6696 = _964.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6710 = _964.fa_rpa_bx;\n            }\n            else\n            {\n                _6710 = _964.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6724 = _964.fa_rpa_by;\n            }\n            else\n            {\n                _6724 = _964.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6738 = _964.fa_rpa_bz;\n            }\n            else\n            {\n                _6738 = _964.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6696;\n                float4 param_2 = _6710;\n                float4 param_3 = _6724;\n                float4 param_4 = _6738;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_964);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _964, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7503 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7503, _7503) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7503), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7531;\n            if (L.aniso >= 0.0)\n            {\n                _7531 = L.b;\n            }\n            else\n            {\n                _7531 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7531, v), _7531), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7562 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7562.x) + (float3(L.f90) * _7562.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7632 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7632.x) + _7632.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _964, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _964, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14161 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14161 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _964, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14161);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _964)\n{\n    return fast::max(floor(_964.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _964)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _964).y;\n    }\n    return float2(_964.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _964, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8499 = fa_xm_size(param, _964);\n    int param_1 = k;\n    float2 _8503 = fa_xm_origin(param_1, _964);\n    float2 _8509 = (uv * _8499) - float2(0.5);\n    float2 _8512 = fract(_8509);\n    float2 _8515 = floor(_8509);\n    float2 param_2 = _8499;\n    float2 param_3 = _8503;\n    float2 param_4 = _8515;\n    float2 param_5 = _8499;\n    float2 param_6 = _8503;\n    float2 param_7 = _8515 + float2(1.0, 0.0);\n    float2 param_8 = _8499;\n    float2 param_9 = _8503;\n    float2 param_10 = _8515 + float2(0.0, 1.0);\n    float2 param_11 = _8499;\n    float2 param_12 = _8503;\n    float2 param_13 = _8515 + float2(1.0);\n    float3 _8557 = float3(_8512.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8557), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8557), float3(_8512.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _964, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8576 = fast::max(_964.fa_tr_b.w - 1.0, 0.0);\n    float _8580 = fast::clamp(lod, 0.0, _8576);\n    int _8584 = int(floor(_8580));\n    int param = _8584;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _964, fa_shadow_smp, fa_screen_tex);\n    float _8594 = float(_8584);\n    float _8595 = _8580 - _8594;\n    bool _8597 = _8595 > 0.001000000047497451305389404296875;\n    bool _8604;\n    if (_8597)\n    {\n        _8604 = _8594 < _8576;\n    }\n    else\n    {\n        _8604 = _8597;\n    }\n    if (_8604)\n    {\n        int param_2 = _8584 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _964, fa_shadow_smp, fa_screen_tex), float3(_8595));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _964, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8630 = fa_env_brdf(param, param_1);\n    float3 _8654 = ((float3(1.0) - fast::clamp((f0 * _8630.x) + (float3(f90) * _8630.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8654;\n    float _8660 = fast::max(s.thickness, 0.0);\n    bool _8665 = _8660 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8665)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8660);\n    }\n    bool _8690 = _964.fa_tr_a.w > 1.5;\n    bool _8696;\n    if (_8690)\n    {\n        _8696 = _964.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8696 = _8690;\n    }\n    bool _8703;\n    if (!_8696)\n    {\n        _8703 = _964.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8703 = _8696;\n    }\n    if (_8703)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8718 = float4(fa_world_pos, 1.0);\n    float _8723 = dot(_964.fa_ct_vpw, _8718);\n    float2 uv0 = float2(0.5);\n    if (_8723 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8741 = float2(dot(_964.fa_ct_vpx, _8718), dot(_964.fa_ct_vpy, _8718)) / float2(_8723);\n        float _8749;\n        if (_964.fa_ct_a.y > 0.5)\n        {\n            _8749 = (_8741.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8749 = 0.5 - (_8741.y * 0.5);\n        }\n        uv0 = float2((_8741.x * 0.5) + 0.5, _8749);\n    }\n    if (_964.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8770 = fa_xm_size(param_2, _964);\n        float2 _8778 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8770);\n        if (fa_screen_tex.read(uint2(int2(_8778)), 0).w > 0.5)\n        {\n            int _8798 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8820 = abs(dx) > _8798;\n                    bool _8828;\n                    if (!_8820)\n                    {\n                        _8828 = abs(dy) > _8798;\n                    }\n                    else\n                    {\n                        _8828 = _8820;\n                    }\n                    if (_8828)\n                    {\n                        continue;\n                    }\n                    float4 _8849 = fa_screen_tex.read(uint2(int2(fast::clamp(_8778 + float2(float(dx), float(dy)), float2(0.0), _8770 - float2(1.0)))), 0);\n                    if (_8849.w > 0.5)\n                    {\n                        acc += _8849.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8654 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8665)\n    {\n        float4 _8897 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8660), 1.0);\n        float _8902 = dot(_964.fa_ct_vpw, _8897);\n        uv = float2(0.5);\n        if (_8902 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8919 = float2(dot(_964.fa_ct_vpx, _8897), dot(_964.fa_ct_vpy, _8897)) / float2(_8902);\n            float _8927;\n            if (_964.fa_ct_a.y > 0.5)\n            {\n                _8927 = (_8919.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8927 = 0.5 - (_8919.y * 0.5);\n            }\n            uv = float2((_8919.x * 0.5) + 0.5, _8927);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_964.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _964, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2660)\n{\n    if (_2660.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2660.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4943 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4946;\n            if (_4943 == 0)\n            {\n                _4946 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4954;\n                if (_4943 == 1)\n                {\n                    _4954 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4962;\n                    if (_4943 == 2)\n                    {\n                        _4962 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4970;\n                        if (_4943 == 3)\n                        {\n                            _4970 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4970 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4943 == 4));\n                        }\n                        _4962 = _4970;\n                    }\n                    _4954 = _4962;\n                }\n                _4946 = _4954;\n            }\n            paint = mix(_4946, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5002 = int(_2660.fa_shadow_cfg.x + 0.5);\n    float _5012 = dot(world - _2660.fa_shadow_eye.xyz, _2660.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5015 = _5002 > 0;\n    bool _5024;\n    if (_5015)\n    {\n        int param = _5002 - 1;\n        _5024 = _5012 <= fa_shadow_split_at(param, _2660);\n    }\n    else\n    {\n        _5024 = _5015;\n    }\n    if (_5024)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5028 = _5002 > 1;\n        bool _5035;\n        if (_5028)\n        {\n            _5035 = _5012 > _2660.fa_shadow_split.x;\n        }\n        else\n        {\n            _5035 = _5028;\n        }\n        if (_5035)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5039 = _5002 > 2;\n        bool _5046;\n        if (_5039)\n        {\n            _5046 = _5012 > _2660.fa_shadow_split.y;\n        }\n        else\n        {\n            _5046 = _5039;\n        }\n        if (_5046)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5050 = _5002 > 3;\n        bool _5057;\n        if (_5050)\n        {\n            _5057 = _5012 > _2660.fa_shadow_split.z;\n        }\n        else\n        {\n            _5057 = _5050;\n        }\n        if (_5057)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _964)\n{\n    if (_964.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14213 = int(fa_pv_info.x + 0.5);\n    float3 _14217;\n    if (_14213 == 0)\n    {\n        _14217 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14224;\n        if (_14213 == 1)\n        {\n            _14224 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14224 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14213 == 2));\n        }\n        _14217 = _14224;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14217 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10759 = int2(frag) & int2(3);\n    int _10762 = _10759.x;\n    int _10765 = _10759.y;\n    int _10766 = _10765 & 1;\n    int _10779 = _10765 >> 1;\n    return (float((4 * ((2 * ((_10762 & 1) ^ _10766)) + _10766)) + ((2 * ((_10762 >> 1) ^ _10779)) + _10779)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _964, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10802 = _964.fa_retro.z > 0.5;\n    if (_10802)\n    {\n        float3 param = c;\n        float3 _10807 = fa_linear_to_srgb(param);\n        c = _10807;\n    }\n    float _10812 = exp2(_964.fa_retro.x) - 1.0;\n    float _10817;\n    if (_964.fa_retro.y > 0.5)\n    {\n        float _10827;\n        if (gl_FragCoord.x >= _964.fa_stereo_px.x)\n        {\n            _10827 = _964.fa_stereo_px.x;\n        }\n        else\n        {\n            _10827 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10827, 0.0);\n        _10817 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10817 = 0.5;\n    }\n    c = floor((c * _10812) + float3(_10817)) / float3(_10812);\n    if (_10802)\n    {\n        float3 param_2 = c;\n        float3 _10857 = fa_srgb_to_linear(param_2);\n        c = _10857;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _964 [[buffer(1)]], constant fa_material& _10289 [[buffer(5)]], constant fa_shadows& _2660 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _15426 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _15426 = -_15426;\n    }\n    float2 param = in.fa_uv;\n    float2 _14466 = fa_retro_uv(param, _964, gl_FragCoord);\n    bool _14473 = _964.fa_stereo_px.x > 0.0;\n    bool _14481;\n    if (_14473)\n    {\n        _14481 = gl_FragCoord.x >= _964.fa_stereo_px.x;\n    }\n    else\n    {\n        _14481 = _14473;\n    }\n    float4 _14482;\n    if (_14481)\n    {\n        _14482 = _964.fa_camera_pos_r;\n    }\n    else\n    {\n        _14482 = _964.fa_camera_pos;\n    }\n    float3 _14494 = fast::normalize(_14482.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _964, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _15426, in.fa_world_tangent, _14466, in.fa_vertex_color, _14494, short(gl_FrontFacing) };\n    Surface _14502 = fa_standard_surface(param_2, _964, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _15457 = _14502.albedo;\n    float _15458 = _14502.alpha;\n    float3 _15459 = _14502.normal;\n    float _15460 = _14502.metallic;\n    float _15461 = _14502.roughness;\n    float _15462 = _14502.occlusion;\n    float3 _15463 = _14502.emission;\n    float _15464 = _14502.clearcoat;\n    float _15465 = _14502.clearcoat_roughness;\n    float3 _15466 = _14502.sheen_color;\n    float _15467 = _14502.sheen_roughness;\n    float _15468 = _14502.anisotropy;\n    float _15469 = _14502.anisotropy_rotation;\n    float _15470 = _14502.specular;\n    float _15471 = _14502.ior;\n    float3 _15472 = _14502.specular_color;\n    float _15473 = _14502.transmission;\n    float _15474 = _14502.thickness;\n    float3 _15475 = _14502.attenuation_color;\n    float _15476 = _14502.attenuation_distance;\n    float _15477 = _14502.hair;\n    float _15478 = _14502.hair_shift;\n    float _15479 = _14502.hair_secondary_shift;\n    float3 _15480 = _14502.hair_secondary_color;\n    float _15481 = _14502.hair_wrap;\n    float2 _15482 = _14502.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _15426, in.fa_world_tangent, _14466, in.fa_vertex_color, _14494, short(gl_FrontFacing) };\n    Surface param_4 = _14502;\n    surface(param_3, param_4, tint, _10289);\n    _15457 = param_4.albedo;\n    _15458 = param_4.alpha;\n    _15459 = param_4.normal;\n    _15460 = param_4.metallic;\n    _15461 = param_4.roughness;\n    _15462 = param_4.occlusion;\n    _15463 = param_4.emission;\n    _15464 = param_4.clearcoat;\n    _15465 = param_4.clearcoat_roughness;\n    _15466 = param_4.sheen_color;\n    _15467 = param_4.sheen_roughness;\n    _15468 = param_4.anisotropy;\n    _15469 = param_4.anisotropy_rotation;\n    _15470 = param_4.specular;\n    _15471 = param_4.ior;\n    _15472 = param_4.specular_color;\n    _15473 = param_4.transmission;\n    _15474 = param_4.thickness;\n    _15475 = param_4.attenuation_color;\n    _15476 = param_4.attenuation_distance;\n    _15477 = param_4.hair;\n    _15478 = param_4.hair_shift;\n    _15479 = param_4.hair_secondary_shift;\n    _15480 = param_4.hair_secondary_color;\n    _15481 = param_4.hair_wrap;\n    _15482 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _15426;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _964, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _15457 = param_7;\n    _15459 = param_8;\n    if (_964.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482 };\n        float3 param_10 = _15426;\n        fa_apply_weather(param_9, param_10, fa_footprint, _964, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _15457 = param_9.albedo;\n        _15458 = param_9.alpha;\n        _15459 = param_9.normal;\n        _15460 = param_9.metallic;\n        _15461 = param_9.roughness;\n        _15462 = param_9.occlusion;\n        _15463 = param_9.emission;\n        _15464 = param_9.clearcoat;\n        _15465 = param_9.clearcoat_roughness;\n        _15466 = param_9.sheen_color;\n        _15467 = param_9.sheen_roughness;\n        _15468 = param_9.anisotropy;\n        _15469 = param_9.anisotropy_rotation;\n        _15470 = param_9.specular;\n        _15471 = param_9.ior;\n        _15472 = param_9.specular_color;\n        _15473 = param_9.transmission;\n        _15474 = param_9.thickness;\n        _15475 = param_9.attenuation_color;\n        _15476 = param_9.attenuation_distance;\n        _15477 = param_9.hair;\n        _15478 = param_9.hair_shift;\n        _15479 = param_9.hair_secondary_shift;\n        _15480 = param_9.hair_secondary_color;\n        _15481 = param_9.hair_wrap;\n        _15482 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_964.fa_emissive.w > 0.5)\n    {\n        result = _15457;\n    }\n    else\n    {\n        float3 _14554 = fast::normalize(_15459);\n        bool _14560 = _964.fa_pv.y > 0.5;\n        bool _14566;\n        if (_14560)\n        {\n            _14566 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _14566 = _14560;\n        }\n        if (_14566)\n        {\n            float3 param_11 = _14554;\n            float3 param_12 = _14494;\n            fa_pv_apply(param_11, param_12, fa_pv_light, fa_pv_cover, fa_pv_info, _964, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _14577 = fast::clamp(_15460, 0.0, 1.0);\n        float _14581 = fast::clamp(_15461, 0.0500000007450580596923828125, 1.0);\n        float _14585 = _14581 * _14581;\n        float _14589 = _14585 * _14585;\n        float _14594 = fast::max(dot(_14554, _14494), 9.9999997473787516355514526367188e-05);\n        float _14600 = 1.0 - _14577;\n        float _14601 = fast::clamp(_15473, 0.0, 1.0) * _14600;\n        float3 _14610 = (_15457 * _14600) * (1.0 - _14601);\n        float3 _14617 = mix(float3(0.039999999105930328369140625), _15457, float3(_14577));\n        float3 f0 = _14617;\n        SurfaceInput param_13 = SurfaceInput{ in.fa_world_pos, _15426, in.fa_world_tangent, _14466, in.fa_vertex_color, _14494, short(gl_FrontFacing) };\n        Surface param_14 = Surface{ _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482 };\n        float3 param_15 = _14554;\n        float3 param_16 = _14494;\n        float param_17 = _14577;\n        float param_18 = _14581;\n        float3 param_19 = _14617;\n        FaLayers _14633 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _14554;\n        float3 lit = (fa_indirect_diffuse(param_20, fa_pv_light, fa_pv_cover, _964, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _14610) * _15462;\n        if (_14633.on)\n        {\n            lit *= _14633.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_964.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _14731;\n        float _14802;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _14674 = fa_cl_light(param_21, _964, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_22 = _14674;\n            if (fa_baked_keep(param_22, fa_pv_cover, _964, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _14688 = (_964.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _14695;\n            if (_14688)\n            {\n                int param_23 = _14674;\n                _14695 = !fa_light_looped(param_23, _964, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _14695 = _14688;\n            }\n            if (_14695)\n            {\n                continue;\n            }\n            float3 sgn = _15426;\n            bool _14704 = _964.fa_leaf_a.x > 0.0;\n            bool _14711;\n            if (_14704)\n            {\n                int param_24 = _14674;\n                _14711 = fa_light_type(param_24, _964, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _14711 = _14704;\n            }\n            if (_14711)\n            {\n                int param_25 = _14674;\n                float3 param_26 = in.fa_world_pos;\n                float3 param_27 = _15426;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27, _964, fa_light_tex, fa_shadow_smp);\n            }\n            bool _14730;\n            if (_14633.on)\n            {\n                _14730 = _14633.coat > 0.0;\n            }\n            else\n            {\n                _14730 = _14633.on;\n            }\n            if (_14730)\n            {\n                _14731 = _14633.nc;\n            }\n            else\n            {\n                _14731 = _14554;\n            }\n            bool _14751;\n            if (!_14704)\n            {\n                _14751 = _14633.on && _14633.hair_on;\n            }\n            else\n            {\n                _14751 = _14704;\n            }\n            int param_28 = _14674;\n            float3 param_29 = in.fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _14554;\n            float3 param_32 = _14731;\n            bool param_33 = _14751;\n            LightSample _14766 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _964, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2660, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _14773 = dot(_14554, _14766.direction);\n            float _14774 = fast::max(_14773, 0.0);\n            float _14780 = _14766.attenuation * _14766.shadow;\n            float3 _14785 = fast::normalize(_14766.direction + _14494);\n            float _14790 = fast::max(dot(_14554, _14785), 0.0);\n            float _14795 = fast::max(dot(_14494, _14785), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_14633.on)\n                {\n                    _14802 = _14633.f90;\n                }\n                else\n                {\n                    _14802 = 1.0;\n                }\n                int param_34 = _14674;\n                float3 param_35 = in.fa_world_pos;\n                float3 param_36 = _14554;\n                float3 param_37 = _14494;\n                float3 param_38 = _14610;\n                float3 param_39 = f0;\n                float param_40 = _14802;\n                float param_41 = _14581;\n                float param_42 = _14594;\n                float param_43 = _14780;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, _964, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_14633.on)\n                {\n                    FaLayers param_44 = _14633;\n                    float3 param_45 = area;\n                    int param_46 = _14674;\n                    float3 param_47 = _14554;\n                    float3 param_48 = _14494;\n                    float3 param_49 = _14766.direction;\n                    float param_50 = _14594;\n                    float param_51 = _14780;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, _964, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14633.on)\n                {\n                    FaLayers param_52 = _14633;\n                    float3 param_53 = _14610;\n                    float3 param_54 = f0;\n                    float3 param_55 = _14554;\n                    float3 param_56 = _14494;\n                    float3 param_57 = _14766.direction;\n                    float3 param_58 = _14785;\n                    float param_59 = _14774;\n                    float param_60 = _14594;\n                    float param_61 = _14790;\n                    float param_62 = _14795;\n                    float param_63 = _14585;\n                    float param_64 = _14589;\n                    int param_65 = _14674;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65, _964, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _14780));\n                }\n                else\n                {\n                    float _14906 = ((_14790 * _14790) * (_14589 - 1.0)) + 1.0;\n                    int param_66 = _14674;\n                    lit += (((_14610 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _14795, 5.0))) * (((_14589 / ((3.1415927410125732421875 * _14906) * _14906)) * (0.5 / fast::max(mix((2.0 * _14774) * _14594, _14774 + _14594, _14585), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _14774))) * (fa_light_rgb(param_66, _964, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_14774 * _14780));\n                }\n            }\n            if (_14704 && (!fa_light_is_area))\n            {\n                float _14974 = fast::clamp(-_14773, 0.0, 1.0);\n                if (_14974 > 0.0)\n                {\n                    int param_67 = _14674;\n                    lit += (((_14610 * _964.fa_leaf_b.xyz) * (fa_light_rgb(param_67, _964, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_14780 * _14974) * powr(fast::clamp(dot(_14494, -_14766.direction), 9.9999997473787516355514526367188e-05, 1.0), _964.fa_leaf_a.y)) * _964.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_964.fa_gi_px.z > 0.5)\n        {\n            float3 param_68 = in.fa_world_pos;\n            float3 param_69 = _14610;\n            float3 param_70 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _15026 = fa_rt_many(param_68, param_69, param_70, fa_rt_many_px, fa_rt_many_err, _964, fa_shadow_smp, fa_screen_tex);\n            lit += _15026;\n        }\n        FaLayers param_71 = _14633;\n        float3 param_72 = _14554;\n        float3 param_73 = _14494;\n        float3 param_74 = f0;\n        float param_75 = _14581;\n        float param_76 = _15462;\n        float3 param_77 = _14554;\n        float param_78 = _14581;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76, _964, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_77, param_78, fa_pv_light, fa_pv_cover, _964, fa_env_smp, fa_probe_atlas));\n        if (_14601 > 0.0)\n        {\n            float _15057;\n            if (_14633.on)\n            {\n                _15057 = _14633.f90;\n            }\n            else\n            {\n                _15057 = 1.0;\n            }\n            float _15065;\n            if (_14633.on)\n            {\n                _15065 = _14633.base_scale;\n            }\n            else\n            {\n                _15065 = 1.0;\n            }\n            Surface param_79 = Surface{ _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482 };\n            float3 param_80 = _14554;\n            float3 param_81 = _14494;\n            float param_82 = _14581;\n            float3 param_83 = f0;\n            float param_84 = _15057;\n            float param_85 = _15065;\n            float param_86 = _14601;\n            float param_87 = fa_tr_blend;\n            float3 _15089 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, _964, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_87;\n            lit += _15089;\n        }\n        result = lit;\n    }\n    float3 _15096 = result;\n    float3 _15097 = _15096 + _15463;\n    result = _15097;\n    float3 param_88 = _15097;\n    float3 param_89 = in.fa_world_pos;\n    float3 _15103 = fa_shadow_debug(param_88, param_89, fa_vsm_level, fa_vsm_fresh, _2660);\n    result = _15103;\n    float3 param_90 = _15103;\n    result = fa_pv_debug(param_90, fa_pv_cover, fa_pv_info, _964);\n    bool _15109 = _964.fa_fog.w > 0.0;\n    bool _15116;\n    if (!_15109)\n    {\n        _15116 = _964.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _15116 = _15109;\n    }\n    if (_15116)\n    {\n        bool _15132;\n        if (_14473)\n        {\n            _15132 = gl_FragCoord.x >= _964.fa_stereo_px.x;\n        }\n        else\n        {\n            _15132 = _14473;\n        }\n        float4 _15133;\n        if (_15132)\n        {\n            _15133 = _964.fa_camera_pos_r;\n        }\n        else\n        {\n            _15133 = _964.fa_camera_pos;\n        }\n        float3 _15143 = in.fa_world_pos - _15133.xyz;\n        float _15149 = dot(_15143, _964.fa_fog_c.xyz);\n        bool _15153 = _964.fa_fog_c.w > 0.5;\n        float _15154;\n        if (_15153)\n        {\n            _15154 = _15149;\n        }\n        else\n        {\n            _15154 = length(_15143);\n        }\n        float _15166 = _15154 - _964.fa_fog_b.x;\n        if (_15166 > 0.0)\n        {\n            float _15175 = _964.fa_fog.w * _15166;\n            float tau = _15175 * _15175;\n            if (_964.fa_fog_b.y > 0.0)\n            {\n                float _15191;\n                if (_15153)\n                {\n                    _15191 = in.fa_world_pos.y - (_964.fa_fog_c.y * _15149);\n                }\n                else\n                {\n                    bool _15211;\n                    if (_14473)\n                    {\n                        _15211 = gl_FragCoord.x >= _964.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15211 = _14473;\n                    }\n                    float4 _15212;\n                    if (_15211)\n                    {\n                        _15212 = _964.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15212 = _964.fa_camera_pos;\n                    }\n                    _15191 = _15212.y;\n                }\n                float _15231 = mix(_15191, in.fa_world_pos.y, fast::clamp(_964.fa_fog_b.x / _15154, 0.0, 1.0));\n                float _15235 = in.fa_world_pos.y - _15231;\n                float _15240 = _15231 - _964.fa_fog_b.z;\n                float _15245 = in.fa_world_pos.y - _964.fa_fog_b.z;\n                bool _15248 = _15240 <= 0.0;\n                bool _15249 = !_15248;\n                bool _15255;\n                if (_15249)\n                {\n                    _15255 = _964.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15255 = _15248;\n                }\n                float _15256;\n                if (_15255)\n                {\n                    _15256 = _964.fa_fog_b.y;\n                }\n                else\n                {\n                    _15256 = _964.fa_fog_b.y * exp(-fast::min(_964.fa_fog_b.w * _15240, 80.0));\n                }\n                bool _15283;\n                if (_15249)\n                {\n                    _15283 = _964.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15283 = _15248;\n                }\n                float _15284;\n                if (_15283)\n                {\n                    _15284 = _964.fa_fog_b.y * _15240;\n                }\n                else\n                {\n                    _15284 = (_964.fa_fog_b.y * (1.0 - exp(-fast::min(_964.fa_fog_b.w * _15240, 80.0)))) / _964.fa_fog_b.w;\n                }\n                bool _15309 = _15245 <= 0.0;\n                bool _15316;\n                if (!_15309)\n                {\n                    _15316 = _964.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15316 = _15309;\n                }\n                float _15317;\n                if (_15316)\n                {\n                    _15317 = _964.fa_fog_b.y * _15245;\n                }\n                else\n                {\n                    _15317 = (_964.fa_fog_b.y * (1.0 - exp(-fast::min(_964.fa_fog_b.w * _15245, 80.0)))) / _964.fa_fog_b.w;\n                }\n                float _15344;\n                if (abs(_15235) < 0.001000000047497451305389404296875)\n                {\n                    _15344 = _15256;\n                }\n                else\n                {\n                    _15344 = (_15317 - _15284) / _15235;\n                }\n                tau += (_15166 * fast::max(_15344, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_964.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_15154 - _964.fa_retro_b.x) / fast::max(_964.fa_retro_b.y - _964.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _964.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _15397 = 1.0 - fa_tr_blend;\n        result /= float3(_15397);\n        _15458 *= _15397;\n    }\n    if (_964.fa_retro.x > 0.0)\n    {\n        float3 param_91 = result;\n        float3 _15414 = fa_retro_depth(param_91, _964, gl_FragCoord);\n        result = _15414;\n    }\n    out.fa_frag_color = float4(result, _15458);\n    return out;\n}\n\n",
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
            "inst_name": "_964",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _211 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_211 >> 16) & 255), float((_211 >> 8) & 255), float(_211 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _386)\n{\n    int _389 = int(_386.fa_skin_info.y);\n    return (_389 == (-2)) ? fa_anim_header : _389;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _386, thread uint& gl_VertexIndex)\n{\n    int _399 = fa_morph_header(fa_anim_header, _386);\n    if (_399 < 0)\n    {\n        return;\n    }\n    int param = _399;\n    float4 _408 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _414 = min(int(_408.x), 64);\n    int _418 = int(_408.y);\n    int _423 = max(int(_408.z), 1);\n    int _427 = int(_408.w);\n    int _430 = _427 & 1;\n    int _431 = 1 + _430;\n    int _435 = _431 + ((_427 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _418)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _474;\n    for (int i = 0; i < _414; i++)\n    {\n        int param_1 = (_399 + 1) + (i >> 1);\n        float4 _469 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _474 = _469.xy;\n        }\n        else\n        {\n            _474 = _469.zw;\n        }\n        int _492 = ((int(_474.x) * _418) + int(gl_VertexIndex)) * _435;\n        int param_2 = _492;\n        int param_3 = _423;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _474.y);\n        if (shading)\n        {\n            if (_430 != 0)\n            {\n                int param_4 = _492 + 1;\n                int param_5 = _423;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _474.y);\n            }\n            if ((_427 & 2) != 0)\n            {\n                int param_6 = _492 + _431;\n                int param_7 = _423;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _474.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _551 = tangent;\n    float3 _553 = _551.xyz + dt;\n    tangent.x = _553.x;\n    tangent.y = _553.y;\n    tangent.z = _553.z;\n    bool _567;\n    if (shading)\n    {\n        _567 = int(_386.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _567 = shading;\n    }\n    if (_567)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_427 & 2) != 0)\n        {\n            float4 _583 = tangent;\n            float4 _585 = tangent;\n            float4 _590 = tangent;\n            float3 _592 = _590.xyz * rsqrt(fast::max(dot(_583.xyz, _585.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _592.x;\n            tangent.y = _592.y;\n            tangent.z = _592.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _386, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _386, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _104)\n{\n    float3 _271 = cross(model[1].xyz, model[2].xyz);\n    float _275 = (dot(model[0].xyz, _271) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_271 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _275, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _275), texcoord0 * _104.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex)\n{\n    bool _112 = _104.fa_stereo.x > 0.5;\n    bool _122;\n    if (_112)\n    {\n        _122 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _122 = _112;\n    }\n    float4x4 _124;\n    if (_122)\n    {\n        _124 = _104.fa_view_proj_r;\n    }\n    else\n    {\n        _124 = _104.fa_view_proj;\n    }\n    return _124;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _104)\n{\n    bool _141 = _104.fa_retro.x > 0.0;\n    bool _148;\n    if (_141)\n    {\n        _148 = p.w > 0.0;\n    }\n    else\n    {\n        _148 = _141;\n    }\n    if (_148)\n    {\n        float2 _161 = float2(_104.fa_retro.x * _104.fa_retro.y, _104.fa_retro.x) * 0.5;\n        float4 _162 = p;\n        float _165 = p.w;\n        float _176 = p.w;\n        float2 _177 = (floor(((_162.xy / float2(_165)) * _161) + float2(0.5)) / _161) * _176;\n        p.x = _177.x;\n        p.y = _177.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _104)\n{\n    float2 _189;\n    if (_104.fa_retro.z > 0.5)\n    {\n        _189 = uv * p.w;\n    }\n    else\n    {\n        _189 = uv;\n    }\n    return _189;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _104, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _624 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _104);\n    float2 _829 = _624.uv;\n    VertexData param_6 = _624;\n    vertex0(param_6, raise);\n    _829 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _653 = fa_view_proj_eye(_104, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _653;\n    float4 param_7 = _653;\n    float4 _656 = fa_retro_snap(param_7, _104);\n    clip = _656;\n    float2 param_8 = _829;\n    float4 param_9 = _656;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _104);\n    float inside = 1.0;\n    if (_104.fa_stereo.x > 0.5)\n    {\n        float _675 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _859 = clip;\n        inside = _859.w + (_675 * _859.x);\n        _859.x = (0.5 * _859.x) + ((0.5 * _675) * _859.w);\n        clip = _859;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _104 [[buffer(0)]], constant fa_skin& _386 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _386, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _104, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_100",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_357",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
            "inst_name": "_964",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _423)\n{\n    int _648 = int(_423.fa_skin_info.y);\n    return (_648 == (-2)) ? fa_anim_header : _648;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _423, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _658 = fa_morph_header(fa_anim_header, _423);\n    if (_658 < 0)\n    {\n        return;\n    }\n    int param = _658;\n    float4 _667 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _673 = min(int(_667.x), 64);\n    int _677 = int(_667.y);\n    int _682 = max(int(_667.z), 1);\n    int _686 = int(_667.w);\n    int _689 = _686 & 1;\n    int _690 = 1 + _689;\n    int _694 = _690 + ((_686 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _677)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _733;\n    for (int i = 0; i < _673; i++)\n    {\n        int param_1 = (_658 + 1) + (i >> 1);\n        float4 _728 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _733 = _728.xy;\n        }\n        else\n        {\n            _733 = _728.zw;\n        }\n        int _751 = ((int(_733.x) * _677) + int(gl_VertexIndex)) * _694;\n        int param_2 = _751;\n        int param_3 = _682;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _733.y);\n        if (shading)\n        {\n            if (_689 != 0)\n            {\n                int param_4 = _751 + 1;\n                int param_5 = _682;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _733.y);\n            }\n            if ((_686 & 2) != 0)\n            {\n                int param_6 = _751 + _690;\n                int param_7 = _682;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _733.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _810 = tangent;\n    float3 _812 = _810.xyz + dt;\n    tangent.x = _812.x;\n    tangent.y = _812.y;\n    tangent.z = _812.z;\n    bool _826;\n    if (shading)\n    {\n        _826 = int(_423.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _826 = shading;\n    }\n    if (_826)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_686 & 2) != 0)\n        {\n            float4 _842 = tangent;\n            float4 _844 = tangent;\n            float4 _849 = tangent;\n            float3 _851 = _849.xyz * rsqrt(fast::max(dot(_842.xyz, _844.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _851.x;\n            tangent.y = _851.y;\n            tangent.z = _851.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _423, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _423, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _389 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _389) & 65535u);\n    return float((weights[i >> 1] >> _389) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _423)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_423.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _436 = int(_423.fa_skin_layout.x);\n    if (_436 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _453 = as_type<float>(weights[i]);\n            int _466 = base + ((int(joints[i]) + ((_453 < 0.0) ? 256 : 0)) * 3);\n            float _469 = abs(_453);\n            int param = _466;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _469);\n            int param_1 = _466 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _469);\n            int param_2 = _466 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _469);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _436)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _520 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_520 == 0.0)\n            {\n                break;\n            }\n            int _531 = base + (param_6 * 3);\n            total += _520;\n            int param_7 = _531;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _520);\n            int param_8 = _531 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _520);\n            int param_9 = _531 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _520);\n        }\n        if ((_436 < 8) && (total > 0.0))\n        {\n            float4 _569 = float4(total);\n            r0 /= _569;\n            r1 /= _569;\n            r2 /= _569;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _286 = cross(model[1].xyz, model[2].xyz);\n    float _290 = (dot(model[0].xyz, _286) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_286 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _290, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _290), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _120.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _120.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _883 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float2 _1097 = _883.uv;\n    VertexData param_6 = _883;\n    vertex0(param_6, raise);\n    _1097 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _912 = fa_view_proj_eye(_120, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _912;\n    float4 param_7 = _912;\n    float4 _915 = fa_retro_snap(param_7, _120);\n    clip = _915;\n    float2 param_8 = _1097;\n    float4 param_9 = _915;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    float inside = 1.0;\n    if (_120.fa_stereo.x > 0.5)\n    {\n        float _934 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1139 = clip;\n        inside = _1139.w + (_934 * _1139.x);\n        _1139.x = (0.5 * _1139.x) + ((0.5 * _934) * _1139.w);\n        clip = _1139;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_skin& _423 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _423, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1060 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _423);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1060;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _120, gl_InstanceIndex, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_394",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2660",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10289",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _691, thread float4& gl_FragCoord)\n{\n    float2 _696;\n    if (_691.fa_retro_b.z > 0.5)\n    {\n        _696 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _696 = uv;\n    }\n    return _696;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _228;\n    if (info.x < 0.0)\n    {\n        _228 = (-1.0) - info.x;\n    }\n    else\n    {\n        _228 = info.x;\n    }\n    int _240 = int(_228);\n    int param = _240 + (level0 >> 1);\n    float4 _247 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _252;\n    if ((level0 & 1) == 0)\n    {\n        _252 = _247.xy;\n    }\n    else\n    {\n        _252 = _247.zw;\n    }\n    float2 _271 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _274 = fract(uv);\n    float2 _289 = fast::min(floor((_274 * _271) * float2(0.0078125)), ceil(_271 * float2(0.0078125)) - float2(1.0));\n    int _305 = (int(_252.x) + (int(_289.y) * int(_252.y))) + int(_289.x);\n    int param_1 = (_240 + 8) + (_305 >> 2);\n    float4 _314 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _318 = _305 & 3;\n    float _322;\n    if (_318 == 0)\n    {\n        _322 = _314.x;\n    }\n    else\n    {\n        float _330;\n        if (_318 == 1)\n        {\n            _330 = _314.y;\n        }\n        else\n        {\n            float _338;\n            if (_318 == 2)\n            {\n                _338 = _314.z;\n            }\n            else\n            {\n                _338 = _314.w;\n            }\n            _330 = _338;\n        }\n        _322 = _330;\n    }\n    float _352 = fast::max(_322 - 1.0, 0.0);\n    float _357 = floor(_352 * 0.000244140625);\n    float _362 = _352 - (_357 * 4096.0);\n    float _367 = floor(_362 * 0.015625);\n    float2 _383 = fast::max(floor(info.yz * exp2(-_357)), float2(1.0));\n    return float4((((float2(_362 - (_367 * 64.0), _367) * 136.0) + float2(4.0)) + fast::clamp((_274 * _383) - (fast::min(floor(_289 * exp2(float(level0) - _357)), ceil(_383 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _383 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _440 = dx * info.yz;\n    float2 _445 = dy * info.yz;\n    float _449 = dot(_440, _440);\n    float _453 = dot(_445, _445);\n    float _475 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _486 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_449, _453), fast::max(_449, _453) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _475);\n    float _489 = floor(_486);\n    weight = _486 - _489;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_489);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_489 + 1.0, _475));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _516 = dx * tap.zw;\n    float2 _521 = dy * tap.zw;\n    float _529 = fast::max(length(_516), length(_521)) * side;\n    float _533;\n    if (_529 > 4.0)\n    {\n        _533 = 4.0 / _529;\n    }\n    else\n    {\n        _533 = 1.0;\n    }\n    return float4(_516 * _533, _521 * _533);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _575 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _581 = fast::min(_575, float2(128.0) - _575);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_581.x, _581.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _673 = fa_linear_to_srgb(param);\n        c = _673;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _681 = fa_srgb_to_linear(param_1);\n            c = _681;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _114;\n    if (bool(i.front_facing))\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    float3 _138 = fast::normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    float3 _166 = fast::normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    float3 _169;\n    if (bool(i.front_facing))\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _691, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _722 = dfdx(i.uv);\n    float2 _726 = dfdy(i.uv);\n    float4 base_t;\n    if (_691.fa_vt[0].z > 0.5)\n    {\n        float4 param = _691.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _722;\n        float2 param_3 = _726;\n        float param_4 = _691.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _722;\n        float2 param_9 = _726;\n        float4 param_10 = param_5;\n        float param_11 = _691.fa_vt[0].w;\n        float4 _768 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _722;\n        float2 param_13 = _726;\n        float4 param_14 = param_6;\n        float param_15 = _691.fa_vt[0].w;\n        float4 _779 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_768.xy, _768.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_779.xy, _779.zw)), float4(param_7));\n        if (_691.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _691.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_691.fa_env_horizon.w));\n    }\n    float param_19 = _691.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _838 = fa_tex_fix(param_21, param_22);\n    float4 _1940 = base_t;\n    _1940.x = _838.x;\n    _1940.y = _838.y;\n    _1940.z = _838.z;\n    base_t = _1940;\n    float4 _853 = (_1940 * _691.fa_base_color) * i.vertex_color;\n    float3 _1872 = i.world_normal;\n    float2 _1895 = float2(0.0);\n    if (_691.fa_maps.z > 0.5)\n    {\n        float2 _875 = dfdx(i.uv);\n        float2 _879 = dfdy(i.uv);\n        float4 normal_t;\n        if (_691.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _691.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _875;\n            float2 param_26 = _879;\n            float param_27 = _691.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _875;\n            float2 param_32 = _879;\n            float4 param_33 = param_28;\n            float param_34 = _691.fa_vt[1].w;\n            float4 _918 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _875;\n            float2 param_36 = _879;\n            float4 param_37 = param_29;\n            float param_38 = _691.fa_vt[1].w;\n            float4 _929 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_918.xy, _918.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_929.xy, _929.zw)), float4(param_30));\n            if (_691.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _691.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_691.fa_env_horizon.w));\n        }\n        float param_42 = _691.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _988 = fa_tex_fix(param_44, param_45);\n        float3 m = (_988 * 2.0) - float3(1.0);\n        bool _995 = _691.fa_layers_f.w > 0.5;\n        bool _1002;\n        if (_995)\n        {\n            _1002 = _691.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1002 = _995;\n        }\n        if (_1002)\n        {\n            _1895 = m.xy;\n        }\n        else\n        {\n            float3 _1011 = m;\n            float2 _1013 = _1011.xy * _691.fa_maps.x;\n            float3 _1949 = _1011;\n            _1949.x = _1013.x;\n            _1949.y = _1013.y;\n            m = _1949;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1949;\n            _1872 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1027 = dfdx(i.uv);\n    float2 _1031 = dfdy(i.uv);\n    float4 mrt;\n    if (_691.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _691.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1027;\n        float2 param_51 = _1031;\n        float param_52 = _691.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1027;\n        float2 param_57 = _1031;\n        float4 param_58 = param_53;\n        float param_59 = _691.fa_vt[2].w;\n        float4 _1070 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1027;\n        float2 param_61 = _1031;\n        float4 param_62 = param_54;\n        float param_63 = _691.fa_vt[2].w;\n        float4 _1081 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1070.xy, _1070.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1081.xy, _1081.zw)), float4(param_55));\n        if (_691.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _691.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_691.fa_env_horizon.w));\n    }\n    float param_67 = _691.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1139 = fa_tex_fix(param_69, param_70);\n    float4 _1953 = mrt;\n    _1953.x = _1139.x;\n    _1953.y = _1139.y;\n    _1953.z = _1139.z;\n    mrt = _1953;\n    float2 _1165 = dfdx(i.uv);\n    float2 _1169 = dfdy(i.uv);\n    float4 occ_t;\n    if (_691.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _691.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1165;\n        float2 param_74 = _1169;\n        float param_75 = _691.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1165;\n        float2 param_80 = _1169;\n        float4 param_81 = param_76;\n        float param_82 = _691.fa_vt[3].w;\n        float4 _1208 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1165;\n        float2 param_84 = _1169;\n        float4 param_85 = param_77;\n        float param_86 = _691.fa_vt[3].w;\n        float4 _1219 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1208.xy, _1208.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1219.xy, _1219.zw)), float4(param_78));\n        if (_691.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _691.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_691.fa_env_horizon.w));\n    }\n    float param_90 = _691.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1279 = fa_tex_fix(param_92, param_93);\n    float2 _1291 = dfdx(i.uv);\n    float2 _1295 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_691.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _691.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1291;\n        float2 param_97 = _1295;\n        float param_98 = _691.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1291;\n        float2 param_103 = _1295;\n        float4 param_104 = param_99;\n        float param_105 = _691.fa_vt[4].w;\n        float4 _1334 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1291;\n        float2 param_107 = _1295;\n        float4 param_108 = param_100;\n        float param_109 = _691.fa_vt[4].w;\n        float4 _1345 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1334.xy, _1334.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1345.xy, _1345.zw)), float4(param_101));\n        if (_691.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _691.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_691.fa_env_horizon.w));\n    }\n    float param_113 = _691.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1409 = fa_tex_fix(param_115, param_116);\n    float _1877 = _691.fa_layers_a.x;\n    float _1878 = _691.fa_layers_a.y;\n    float _1881 = _691.fa_layers_a.z;\n    float _1880 = _691.fa_layers_b.w;\n    float _1883 = _691.fa_layers_c.x;\n    if (_691.fa_layers_c.z > 0.5)\n    {\n        if (mod(_691.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1877 *= _1279.y;\n            _1878 *= _1279.z;\n            _1880 *= occ_t.w;\n        }\n        if (_691.fa_layers_c.z > 1.5)\n        {\n            _1881 *= mrt.x;\n            _1883 *= mrt.w;\n        }\n    }\n    return Surface{ _853.xyz, _853.w, _1872, fast::clamp(_691.fa_pbr.x * _1139.z, 0.0, 1.0), fast::clamp(_691.fa_pbr.y * _1139.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_691.fa_maps.y * (_1279.x - 1.0)), _691.fa_emissive.xyz + (_691.fa_model_emissive.xyz * _1409), _1877, _1878, _691.fa_layers_b.xyz, _1880, _1881, _691.fa_layers_a.w, _1883, _691.fa_layers_c.y, _691.fa_layers_d.xyz, _691.fa_tr_a.x, _691.fa_tr_a.y, _691.fa_tr_b.xyz, _691.fa_tr_a.z, _691.fa_layers_e.x, _691.fa_layers_e.y, _691.fa_layers_e.z, _691.fa_layers_f.xyz, _691.fa_layers_e.w, _1895 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _192)\n{\n    s.emission += ((tint.xyz * tint.w) * _192.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _691 [[buffer(1)]], constant fa_material& _192 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1743 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1743 = -_1743;\n    }\n    float2 param = in.fa_uv;\n    float2 _1577 = fa_retro_uv(param, _691, gl_FragCoord);\n    bool _1585 = _691.fa_stereo_px.x > 0.0;\n    bool _1593;\n    if (_1585)\n    {\n        _1593 = gl_FragCoord.x >= _691.fa_stereo_px.x;\n    }\n    else\n    {\n        _1593 = _1585;\n    }\n    float4 _1594;\n    if (_1593)\n    {\n        _1594 = _691.fa_camera_pos_r;\n    }\n    else\n    {\n        _1594 = _691.fa_camera_pos;\n    }\n    float3 _1607 = fast::normalize(_1594.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1743, in.fa_world_tangent, _1577, in.fa_vertex_color, _1607, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1743, in.fa_world_tangent, _1577, in.fa_vertex_color, _1607, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _691, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _192);\n    float3 _1622 = fast::normalize(param_3.normal);\n    float3 _1637 = fast::normalize(float3(dot(in.fa_pre_r0, _1622), dot(in.fa_pre_r1, _1622), dot(in.fa_pre_r2, _1622)));\n    float _1649 = _1637.z;\n    float2 e = _1637.xy / float2((abs(_1637.x) + abs(_1637.y)) + abs(_1649));\n    if (_1649 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1692 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1699;\n    if (_1692)\n    {\n        _1699 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    if (_1699)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_192",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _232 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_232 >> 16) & 255), float((_232 >> 8) & 255), float(_232 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _410)\n{\n    int _413 = int(_410.fa_skin_info.y);\n    return (_413 == (-2)) ? fa_anim_header : _413;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _410);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_410.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _126)\n{\n    return _126.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _126)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _126.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex)\n{\n    bool _134 = _126.fa_stereo.x > 0.5;\n    bool _144;\n    if (_134)\n    {\n        _144 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _144 = _134;\n    }\n    float4x4 _146;\n    if (_144)\n    {\n        _146 = _126.fa_view_proj_r;\n    }\n    else\n    {\n        _146 = _126.fa_view_proj;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _126)\n{\n    bool _162 = _126.fa_retro.x > 0.0;\n    bool _169;\n    if (_162)\n    {\n        _169 = p.w > 0.0;\n    }\n    else\n    {\n        _169 = _162;\n    }\n    if (_169)\n    {\n        float2 _182 = float2(_126.fa_retro.x * _126.fa_retro.y, _126.fa_retro.x) * 0.5;\n        float4 _183 = p;\n        float _186 = p.w;\n        float _197 = p.w;\n        float2 _198 = (floor(((_183.xy / float2(_186)) * _182) + float2(0.5)) / _182) * _197;\n        p.x = _198.x;\n        p.y = _198.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _126)\n{\n    float2 _210;\n    if (_126.fa_retro.z > 0.5)\n    {\n        _210 = uv * p.w;\n    }\n    else\n    {\n        _210 = uv;\n    }\n    return _210;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_410.fa_skin_info.z);\n    int hp = _736;\n    if (_736 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _410);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _126, thread uint& gl_InstanceIndex, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _410, thread uint& gl_VertexIndex, constant fa_vel_params& _845, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _849;\n    if (has_prev)\n    {\n        _849 = _845.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _849 = has_prev;\n    }\n    fa_vtime = fa_time_now(_126);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _864 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _126);\n    float3 _1152 = _864.world_pos;\n    float2 _1155 = _864.uv;\n    VertexData param_6 = _864;\n    vertex0(param_6, raise);\n    _1152 = param_6.world_pos;\n    _1155 = param_6.uv;\n    float4 _878 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _896 = fa_view_proj_eye(_126, gl_InstanceIndex) * _878;\n    float4 clip = _896;\n    float4 param_7 = _896;\n    float4 _902 = fa_retro_snap(param_7, _126);\n    clip = _902;\n    float2 param_8 = _1155;\n    float4 param_9 = _902;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _126);\n    fa_pre_depth = -(_126.fa_light_vp * float4(_1152, 1.0)).z;\n    fa_pre_r0 = float3(_126.fa_light_vp[0].x, _126.fa_light_vp[1].x, _126.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_126.fa_light_vp[0].y, _126.fa_light_vp[1].y, _126.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_126.fa_light_vp[0].z, _126.fa_light_vp[1].z, _126.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_849)\n    {\n        fa_vtime.x = _845.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _126);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_845.fa_vel_vp * _878).xyw);\n        fa_vel_prev = float3((_845.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _126 [[buffer(0)]], constant fa_vel_params& _845 [[buffer(2)]], constant fa_skin& _410 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _126, gl_InstanceIndex, raise, fa_pal_tex, fa_pal_smp, fa_morph_tex, _410, gl_VertexIndex, _845, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_123",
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_818",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_192",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
            "inst_name": "_192",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _255 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_255 >> 16) & 255), float((_255 >> 8) & 255), float(_255 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _455)\n{\n    int _896 = int(_455.fa_skin_info.y);\n    return (_896 == (-2)) ? fa_anim_header : _896;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _455);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_455.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _455, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _467 = int(_455.fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = as_type<float>(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0))\n        {\n            float4 _600 = float4(total);\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _150)\n{\n    return _150.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _150)\n{\n    float3 _320 = cross(model[1].xyz, model[2].xyz);\n    float _324 = (dot(model[0].xyz, _320) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_320 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _324, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _324), texcoord0 * _150.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex)\n{\n    bool _157 = _150.fa_stereo.x > 0.5;\n    bool _167;\n    if (_157)\n    {\n        _167 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _167 = _157;\n    }\n    float4x4 _169;\n    if (_167)\n    {\n        _169 = _150.fa_view_proj_r;\n    }\n    else\n    {\n        _169 = _150.fa_view_proj;\n    }\n    return _169;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _150)\n{\n    bool _185 = _150.fa_retro.x > 0.0;\n    bool _192;\n    if (_185)\n    {\n        _192 = p.w > 0.0;\n    }\n    else\n    {\n        _192 = _185;\n    }\n    if (_192)\n    {\n        float2 _205 = float2(_150.fa_retro.x * _150.fa_retro.y, _150.fa_retro.x) * 0.5;\n        float4 _206 = p;\n        float _209 = p.w;\n        float _220 = p.w;\n        float2 _221 = (floor(((_206.xy / float2(_209)) * _205) + float2(0.5)) / _205) * _220;\n        p.x = _221.x;\n        p.y = _221.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _150)\n{\n    float2 _233;\n    if (_150.fa_retro.z > 0.5)\n    {\n        _233 = uv * p.w;\n    }\n    else\n    {\n        _233 = uv;\n    }\n    return _233;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _685 = int(_455.fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = as_type<float>(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0))\n        {\n            float4 _817 = float4(total);\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_455.fa_skin_info.z);\n    int hp = _1219;\n    if (_1219 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _455);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1531 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _455, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1531) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _455, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _150, thread uint& gl_InstanceIndex, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1323, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1327;\n    if (has_prev)\n    {\n        _1327 = _1323.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1327 = has_prev;\n    }\n    fa_vtime = fa_time_now(_150);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1342 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _150);\n    float3 _1651 = _1342.world_pos;\n    float2 _1654 = _1342.uv;\n    VertexData param_6 = _1342;\n    vertex0(param_6, raise);\n    _1651 = param_6.world_pos;\n    _1654 = param_6.uv;\n    float4 _1356 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1374 = fa_view_proj_eye(_150, gl_InstanceIndex) * _1356;\n    float4 clip = _1374;\n    float4 param_7 = _1374;\n    float4 _1380 = fa_retro_snap(param_7, _150);\n    clip = _1380;\n    float2 param_8 = _1654;\n    float4 param_9 = _1380;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _150);\n    fa_pre_depth = -(_150.fa_light_vp * float4(_1651, 1.0)).z;\n    fa_pre_r0 = float3(_150.fa_light_vp[0].x, _150.fa_light_vp[1].x, _150.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_150.fa_light_vp[0].y, _150.fa_light_vp[1].y, _150.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_150.fa_light_vp[0].z, _150.fa_light_vp[1].z, _150.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1327)\n    {\n        fa_vtime.x = _1323.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _455, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _150);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_1323.fa_vel_vp * _1356).xyw);\n        fa_vel_prev = float3((_1323.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _150 [[buffer(0)]], constant fa_vel_params& _1323 [[buffer(2)]], constant fa_skin& _455 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _455, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1613 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _455);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1613;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _150, gl_InstanceIndex, raise, fa_pal_tex, fa_pal_smp, _455, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1323, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_147",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_427",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1296",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_192",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _92 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_92 >> 16) & 255), float((_92 >> 8) & 255), float(_92 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _279)\n{\n    int _283 = int(_279.fa_skin_info.y);\n    return (_283 == (-2)) ? fa_anim_header : _283;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _279, thread uint& gl_VertexIndex)\n{\n    int _293 = fa_morph_header(fa_anim_header, _279);\n    if (_293 < 0)\n    {\n        return;\n    }\n    int param = _293;\n    float4 _302 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _308 = min(int(_302.x), 64);\n    int _312 = int(_302.y);\n    int _317 = max(int(_302.z), 1);\n    int _321 = int(_302.w);\n    int _324 = _321 & 1;\n    int _325 = 1 + _324;\n    int _329 = _325 + ((_321 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _312)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _369;\n    for (int i = 0; i < _308; i++)\n    {\n        int param_1 = (_293 + 1) + (i >> 1);\n        float4 _364 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _369 = _364.xy;\n        }\n        else\n        {\n            _369 = _364.zw;\n        }\n        int _387 = ((int(_369.x) * _312) + int(gl_VertexIndex)) * _329;\n        int param_2 = _387;\n        int param_3 = _317;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _369.y);\n        if (shading)\n        {\n            if (_324 != 0)\n            {\n                int param_4 = _387 + 1;\n                int param_5 = _317;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _369.y);\n            }\n            if ((_321 & 2) != 0)\n            {\n                int param_6 = _387 + _325;\n                int param_7 = _317;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _369.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _446 = tangent;\n    float3 _448 = _446.xyz + dt;\n    tangent.x = _448.x;\n    tangent.y = _448.y;\n    tangent.z = _448.z;\n    bool _462;\n    if (shading)\n    {\n        _462 = int(_279.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _462 = shading;\n    }\n    if (_462)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_321 & 2) != 0)\n        {\n            float4 _478 = tangent;\n            float4 _480 = tangent;\n            float4 _485 = tangent;\n            float3 _487 = _485.xyz * rsqrt(fast::max(dot(_478.xyz, _480.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _487.x;\n            tangent.y = _487.y;\n            tangent.z = _487.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _279, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _279, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _214)\n{\n    float3 _156 = cross(model[1].xyz, model[2].xyz);\n    float _161 = (dot(model[0].xyz, _156) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_156 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _161, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _161), texcoord0 * _214.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _214 [[buffer(0)]], constant fa_skin& _279 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _279, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _214);\n    vertex0(param_9, raise);\n    out.gl_Position = _214.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_214",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_279",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _282 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _282) & 65535u);\n    return float((weights[i >> 1] >> _282) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _316)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_316.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _330 = int(_316.fa_skin_layout.x);\n    if (_330 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _347 = as_type<float>(weights[i]);\n            int _360 = base + ((int(joints[i]) + ((_347 < 0.0) ? 256 : 0)) * 3);\n            float _363 = abs(_347);\n            int param = _360;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _363);\n            int param_1 = _360 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _363);\n            int param_2 = _360 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _363);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _330)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _414 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_414 == 0.0)\n            {\n                break;\n            }\n            int _425 = base + (param_6 * 3);\n            total += _414;\n            int param_7 = _425;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _414);\n            int param_8 = _425 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _414);\n            int param_9 = _425 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _414);\n        }\n        if ((_330 < 8) && (total > 0.0))\n        {\n            float4 _463 = float4(total);\n            r0 /= _463;\n            r1 /= _463;\n            r2 /= _463;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _108 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_108 >> 16) & 255), float((_108 >> 8) & 255), float(_108 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _316)\n{\n    int _542 = int(_316.fa_skin_info.y);\n    return (_542 == (-2)) ? fa_anim_header : _542;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _316, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _552 = fa_morph_header(fa_anim_header, _316);\n    if (_552 < 0)\n    {\n        return;\n    }\n    int param = _552;\n    float4 _561 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _567 = min(int(_561.x), 64);\n    int _571 = int(_561.y);\n    int _576 = max(int(_561.z), 1);\n    int _580 = int(_561.w);\n    int _583 = _580 & 1;\n    int _584 = 1 + _583;\n    int _588 = _584 + ((_580 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _571)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _628;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (_552 + 1) + (i >> 1);\n        float4 _623 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _628 = _623.xy;\n        }\n        else\n        {\n            _628 = _623.zw;\n        }\n        int _646 = ((int(_628.x) * _571) + int(gl_VertexIndex)) * _588;\n        int param_2 = _646;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _628.y);\n        if (shading)\n        {\n            if (_583 != 0)\n            {\n                int param_4 = _646 + 1;\n                int param_5 = _576;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _628.y);\n            }\n            if ((_580 & 2) != 0)\n            {\n                int param_6 = _646 + _584;\n                int param_7 = _576;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _628.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _705 = tangent;\n    float3 _707 = _705.xyz + dt;\n    tangent.x = _707.x;\n    tangent.y = _707.y;\n    tangent.z = _707.z;\n    bool _721;\n    if (shading)\n    {\n        _721 = int(_316.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _721 = shading;\n    }\n    if (_721)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_580 & 2) != 0)\n        {\n            float4 _737 = tangent;\n            float4 _739 = tangent;\n            float4 _744 = tangent;\n            float3 _746 = _744.xyz * rsqrt(fast::max(dot(_737.xyz, _739.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _746.x;\n            tangent.y = _746.y;\n            tangent.z = _746.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _316, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _316, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _229)\n{\n    float3 _171 = cross(model[1].xyz, model[2].xyz);\n    float _176 = (dot(model[0].xyz, _171) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_171 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _176, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _176), texcoord0 * _229.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _229 [[buffer(0)]], constant fa_skin& _316 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _840 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _316);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _316, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _840;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _229);\n    vertex0(param_12, raise);\n    out.gl_Position = _229.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_229",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_316",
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
