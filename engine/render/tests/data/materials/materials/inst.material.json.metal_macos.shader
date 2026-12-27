{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _6551 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _885, thread float4& gl_FragCoord)\n{\n    float2 _10227;\n    if (_885.fa_retro_b.z > 0.5)\n    {\n        _10227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10227 = uv;\n    }\n    return _10227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1836 = _885.fa_cl_info.x < 0.0;\n    bool _1843;\n    if (!_1836)\n    {\n        _1843 = _885.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1843 = _1836;\n    }\n    bool _1851;\n    if (!_1843)\n    {\n        _1851 = _885.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1851 = _1843;\n    }\n    bool _1858;\n    if (!_1851)\n    {\n        _1858 = _885.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1858 = _1851;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _885.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    if (_1865)\n    {\n        return float4(0.0);\n    }\n    float4 _1875 = float4(world_pos, 1.0);\n    float _1881 = dot(_885.fa_cl_vpw, _1875);\n    if (!(_1881 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1903 = float2(dot(_885.fa_cl_vpx, _1875), dot(_885.fa_cl_vpy, _1875)) / float2(_1881);\n    int _1907 = int(_885.fa_cl_grid.x);\n    int _1911 = int(_885.fa_cl_grid.y);\n    int param = (int(_885.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_885.fa_cl_fwd.xyz, world_pos) + _885.fa_cl_fwd.w, _885.fa_cl_grid.w) / _885.fa_cl_grid.w) * _885.fa_cl_grid.z)), 0, int(_885.fa_cl_info.y) - 1) * _1911) + clamp(int(floor(((_1903.y * 0.5) + 0.5) * _885.fa_cl_grid.y)), 0, _1911 - 1)) * _1907)) + clamp(int(floor(((_1903.x * 0.5) + 0.5) * _885.fa_cl_grid.x)), 0, _1907 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1987 = fa_cluster_texel(param, _885, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1987.x), int(_1987.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8531 = dot(_885.fa_ct_fwd.xyz, world_pos) + _885.fa_ct_fwd.w;\n    float _8534 = fwidth(_8531);\n    bool _8537 = _885.fa_ct_b.y > 0.5;\n    bool _8544;\n    if (!_8537)\n    {\n        _8544 = _885.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8544 = _8537;\n    }\n    if (_8544)\n    {\n        fa_rt_slope = fast::min(1.5 * _8534, 0.100000001490116119384765625 * _8531);\n    }\n    fa_cl_ndir = int(_885.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8559 = fa_cluster_lookup(param, _885, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8559.x;\n    fa_cl_local = _8559.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9797;\n    if (info.x < 0.0)\n    {\n        _9797 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9797 = info.x;\n    }\n    int _9808 = int(_9797);\n    int param = _9808 + (level0 >> 1);\n    float4 _9815 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _9820;\n    if ((level0 & 1) == 0)\n    {\n        _9820 = _9815.xy;\n    }\n    else\n    {\n        _9820 = _9815.zw;\n    }\n    float2 _9838 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _9841 = fract(uv);\n    float2 _9855 = fast::min(floor((_9841 * _9838) * float2(0.0078125)), ceil(_9838 * float2(0.0078125)) - float2(1.0));\n    int _9871 = (int(_9820.x) + (int(_9855.y) * int(_9820.y))) + int(_9855.x);\n    int param_1 = (_9808 + 8) + (_9871 >> 2);\n    float4 _9879 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _9882 = _9871 & 3;\n    float _9886;\n    if (_9882 == 0)\n    {\n        _9886 = _9879.x;\n    }\n    else\n    {\n        float _9894;\n        if (_9882 == 1)\n        {\n            _9894 = _9879.y;\n        }\n        else\n        {\n            float _9902;\n            if (_9882 == 2)\n            {\n                _9902 = _9879.z;\n            }\n            else\n            {\n                _9902 = _9879.w;\n            }\n            _9894 = _9902;\n        }\n        _9886 = _9894;\n    }\n    float _9916 = fast::max(_9886 - 1.0, 0.0);\n    float _9921 = floor(_9916 * 0.000244140625);\n    float _9926 = _9916 - (_9921 * 4096.0);\n    float _9930 = floor(_9926 * 0.015625);\n    float2 _9946 = fast::max(floor(info.yz * exp2(-_9921)), float2(1.0));\n    return float4((((float2(_9926 - (_9930 * 64.0), _9930) * 136.0) + float2(4.0)) + fast::clamp((_9841 * _9946) - (fast::min(floor(_9855 * exp2(float(level0) - _9921)), ceil(_9946 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _9946 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _9999 = dx * info.yz;\n    float2 _10004 = dy * info.yz;\n    float _10008 = dot(_9999, _9999);\n    float _10012 = dot(_10004, _10004);\n    float _10033 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10042 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10008, _10012), fast::max(_10008, _10012) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10033);\n    float _10045 = floor(_10042);\n    weight = _10042 - _10045;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10045);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10045 + 1.0, _10033));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10072 = dx * tap.zw;\n    float2 _10077 = dy * tap.zw;\n    float _10085 = fast::max(length(_10072), length(_10077)) * side;\n    float _10089;\n    if (_10085 > 4.0)\n    {\n        _10089 = 4.0 / _10085;\n    }\n    else\n    {\n        _10089 = 1.0;\n    }\n    return float4(_10072 * _10089, _10077 * _10089);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10131 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10137 = fast::min(_10131, float2(128.0) - _10131);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10137.x, _10137.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10211 = fa_linear_to_srgb(param);\n        c = _10211;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10219 = fa_srgb_to_linear(param_1);\n            c = _10219;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _691;\n    if (bool(i.front_facing))\n    {\n        _691 = i.world_normal;\n    }\n    else\n    {\n        _691 = -i.world_normal;\n    }\n    float3 _715 = fast::normalize(i.world_tangent.xyz - (_691 * dot(_691, i.world_tangent.xyz)));\n    float3 _742 = fast::normalize(((_715 * m.x) + ((cross(_691, _715) * i.world_tangent.w) * m.y)) + (_691 * m.z));\n    float3 _745;\n    if (bool(i.front_facing))\n    {\n        _745 = _742;\n    }\n    else\n    {\n        _745 = -_742;\n    }\n    return _745;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10356 = dfdx(i.uv);\n    float2 _10360 = dfdy(i.uv);\n    float4 base_t;\n    if (_885.fa_vt[0].z > 0.5)\n    {\n        float4 param = _885.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10356;\n        float2 param_3 = _10360;\n        float param_4 = _885.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10356;\n        float2 param_9 = _10360;\n        float4 param_10 = param_5;\n        float param_11 = _885.fa_vt[0].w;\n        float4 _10400 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10356;\n        float2 param_13 = _10360;\n        float4 param_14 = param_6;\n        float param_15 = _885.fa_vt[0].w;\n        float4 _10411 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10400.xy, _10400.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10411.xy, _10411.zw)), float4(param_7));\n        if (_885.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _885.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_885.fa_env_horizon.w));\n    }\n    float param_19 = _885.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10470 = fa_tex_fix(param_21, param_22);\n    float4 _14373 = base_t;\n    _14373.x = _10470.x;\n    _14373.y = _10470.y;\n    _14373.z = _10470.z;\n    base_t = _14373;\n    float4 _10484 = (_14373 * _885.fa_base_color) * i.vertex_color;\n    float3 _14033 = i.world_normal;\n    float2 _14056 = float2(0.0);\n    if (_885.fa_maps.z > 0.5)\n    {\n        float2 _10504 = dfdx(i.uv);\n        float2 _10508 = dfdy(i.uv);\n        float4 normal_t;\n        if (_885.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _885.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10504;\n            float2 param_26 = _10508;\n            float param_27 = _885.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _10504;\n            float2 param_32 = _10508;\n            float4 param_33 = param_28;\n            float param_34 = _885.fa_vt[1].w;\n            float4 _10547 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10504;\n            float2 param_36 = _10508;\n            float4 param_37 = param_29;\n            float param_38 = _885.fa_vt[1].w;\n            float4 _10558 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_10547.xy, _10547.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_10558.xy, _10558.zw)), float4(param_30));\n            if (_885.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _885.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_885.fa_env_horizon.w));\n        }\n        float param_42 = _885.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _10617 = fa_tex_fix(param_44, param_45);\n        float3 m = (_10617 * 2.0) - float3(1.0);\n        bool _10624 = _885.fa_layers_f.w > 0.5;\n        bool _10631;\n        if (_10624)\n        {\n            _10631 = _885.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10631 = _10624;\n        }\n        if (_10631)\n        {\n            _14056 = m.xy;\n        }\n        else\n        {\n            float3 _10640 = m;\n            float2 _10642 = _10640.xy * _885.fa_maps.x;\n            float3 _14382 = _10640;\n            _14382.x = _10642.x;\n            _14382.y = _10642.y;\n            m = _14382;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14382;\n            _14033 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _10656 = dfdx(i.uv);\n    float2 _10660 = dfdy(i.uv);\n    float4 mrt;\n    if (_885.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _885.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _10656;\n        float2 param_51 = _10660;\n        float param_52 = _885.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _10656;\n        float2 param_57 = _10660;\n        float4 param_58 = param_53;\n        float param_59 = _885.fa_vt[2].w;\n        float4 _10699 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _10656;\n        float2 param_61 = _10660;\n        float4 param_62 = param_54;\n        float param_63 = _885.fa_vt[2].w;\n        float4 _10710 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_10699.xy, _10699.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_10710.xy, _10710.zw)), float4(param_55));\n        if (_885.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _885.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_885.fa_env_horizon.w));\n    }\n    float param_67 = _885.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _10768 = fa_tex_fix(param_69, param_70);\n    float4 _14386 = mrt;\n    _14386.x = _10768.x;\n    _14386.y = _10768.y;\n    _14386.z = _10768.z;\n    mrt = _14386;\n    float2 _10792 = dfdx(i.uv);\n    float2 _10796 = dfdy(i.uv);\n    float4 occ_t;\n    if (_885.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _885.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _10792;\n        float2 param_74 = _10796;\n        float param_75 = _885.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _10792;\n        float2 param_80 = _10796;\n        float4 param_81 = param_76;\n        float param_82 = _885.fa_vt[3].w;\n        float4 _10835 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _10792;\n        float2 param_84 = _10796;\n        float4 param_85 = param_77;\n        float param_86 = _885.fa_vt[3].w;\n        float4 _10846 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_10835.xy, _10835.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_10846.xy, _10846.zw)), float4(param_78));\n        if (_885.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _885.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_885.fa_env_horizon.w));\n    }\n    float param_90 = _885.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _10905 = fa_tex_fix(param_92, param_93);\n    float2 _10917 = dfdx(i.uv);\n    float2 _10921 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_885.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _885.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _10917;\n        float2 param_97 = _10921;\n        float param_98 = _885.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _10917;\n        float2 param_103 = _10921;\n        float4 param_104 = param_99;\n        float param_105 = _885.fa_vt[4].w;\n        float4 _10960 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _10917;\n        float2 param_107 = _10921;\n        float4 param_108 = param_100;\n        float param_109 = _885.fa_vt[4].w;\n        float4 _10971 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_10960.xy, _10960.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_10971.xy, _10971.zw)), float4(param_101));\n        if (_885.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _885.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_885.fa_env_horizon.w));\n    }\n    float param_113 = _885.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11035 = fa_tex_fix(param_115, param_116);\n    float _14038 = _885.fa_layers_a.x;\n    float _14039 = _885.fa_layers_a.y;\n    float _14042 = _885.fa_layers_a.z;\n    float _14041 = _885.fa_layers_b.w;\n    float _14044 = _885.fa_layers_c.x;\n    if (_885.fa_layers_c.z > 0.5)\n    {\n        if (mod(_885.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14038 *= _10905.y;\n            _14039 *= _10905.z;\n            _14041 *= occ_t.w;\n        }\n        if (_885.fa_layers_c.z > 1.5)\n        {\n            _14042 *= mrt.x;\n            _14044 *= mrt.w;\n        }\n    }\n    return Surface{ _10484.xyz, _10484.w, _14033, fast::clamp(_885.fa_pbr.x * _10768.z, 0.0, 1.0), fast::clamp(_885.fa_pbr.y * _10768.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_885.fa_maps.y * (_10905.x - 1.0)), _885.fa_emissive.xyz + (_885.fa_model_emissive.xyz * _11035), _14038, _14039, _885.fa_layers_b.xyz, _14041, _14042, _885.fa_layers_a.w, _14044, _885.fa_layers_c.y, _885.fa_layers_d.xyz, _885.fa_tr_a.x, _885.fa_tr_a.y, _885.fa_tr_b.xyz, _885.fa_tr_a.z, _885.fa_layers_e.x, _885.fa_layers_e.y, _885.fa_layers_e.z, _885.fa_layers_f.xyz, _885.fa_layers_e.w, _14056 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _9773)\n{\n    s.emission += ((tint.xyz * tint.w) * _9773.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2067 = rect.zw - rect.xy;\n    float2 _2071 = _2067 * atlas;\n    float2 _2075 = ddx * _2071;\n    float2 _2079 = ddy * _2071;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2067)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2075, _2075), dot(_2079, _2079)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2112 = _885.fa_counts.y < 0.5;\n    bool _2119;\n    if (!_2112)\n    {\n        _2119 = _885.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2119 = _2112;\n    }\n    if (_2119)\n    {\n        return;\n    }\n    float3 _2125 = dfdx(world_pos);\n    float3 _2128 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2132 = fa_cluster_texel(param, _885, fa_light_tex, fa_shadow_smp);\n    int _2136 = int(_2132.w);\n    if (_2136 < 1)\n    {\n        return;\n    }\n    int _2146 = int(_885.fa_counts.y + 0.5);\n    int param_1 = _2146;\n    float4 _2150 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2153 = _2150.yz;\n    int _2157 = int(_2150.w);\n    int param_2 = _2146 + 1;\n    float4 _2162 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2163 = _2162.x;\n    int _2169 = int(_885.fa_counts.w + 0.5) - 1;\n    int _2173 = int(_2132.z);\n    float3 _2438;\n    for (int k = 0; k < _2136; k++)\n    {\n        int _2186 = _2173 + k;\n        int param_3 = _2157 + (_2186 >> 2);\n        int _2203 = (_2146 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2186 & 3]) * 7);\n        int param_4 = _2203 + 6;\n        float4 _2208 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2208.w + 0.5) >> _2169) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2203;\n        float4 _2223 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2203 + 1;\n        float4 _2228 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2203 + 2;\n        float4 _2233 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2236 = _2223.xyz;\n        float _2241 = dot(_2236, world_pos) + _2223.w;\n        float3 _2243 = _2228.xyz;\n        float _2248 = dot(_2243, world_pos) + _2228.w;\n        float3 _2250 = _2233.xyz;\n        float _2255 = dot(_2250, world_pos) + _2233.w;\n        bool _2260 = abs(_2241) > 0.5;\n        bool _2268;\n        if (!_2260)\n        {\n            _2268 = abs(_2248) > 0.5;\n        }\n        else\n        {\n            _2268 = _2260;\n        }\n        bool _2276;\n        if (!_2268)\n        {\n            _2276 = abs(_2255) > 0.5;\n        }\n        else\n        {\n            _2276 = _2268;\n        }\n        if (_2276)\n        {\n            continue;\n        }\n        float _2291 = fast::clamp(dot(geo_normal, fast::normalize(_2250)) * _2208.z, 0.0, 1.0);\n        if (_2291 <= 0.0)\n        {\n            continue;\n        }\n        float _2311 = (fast::clamp((0.5 - abs(_2255)) * 10.0, 0.0, 1.0) * _2291) * _2208.x;\n        float2 _2319 = float2(_2241 + 0.5, 0.5 - _2248);\n        float2 _2329 = float2(dot(_2236, _2125), dot(_2243, _2125));\n        float2 _2339 = float2(dot(_2236, _2128), dot(_2243, _2128));\n        int param_8 = _2203 + 5;\n        float4 _2344 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2203 + 3;\n        float4 _2349 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2203 + 4;\n        float4 _2354 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2344.xyz;\n        bool _2364 = _2349.z > _2349.x;\n        if (_2364)\n        {\n            float4 param_11 = _2349;\n            float2 param_12 = _2319;\n            float2 param_13 = _2153;\n            float2 param_14 = _2329;\n            float2 param_15 = _2339;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2163 > 0.5) && (_2163 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2390 = fa_dc_to_linear(param_16);\n                float4 _14134 = tx;\n                _14134.x = _2390.x;\n                _14134.y = _2390.y;\n                _14134.z = _2390.z;\n                tx = _14134;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2311 * tex_a) * _2344.w, 0.0, 1.0)));\n        if (_2354.z > _2354.x)\n        {\n            float4 param_17 = _2354;\n            float2 param_18 = _2319;\n            float2 param_19 = _2153;\n            float2 param_20 = _2329;\n            float2 param_21 = _2339;\n            float4 _2434 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2163 > 1.5)\n            {\n                float3 param_22 = _2434.xyz;\n                float3 _2444 = fa_dc_to_srgb(param_22);\n                _2438 = _2444;\n            }\n            else\n            {\n                _2438 = _2434.xyz;\n            }\n            float3 _2453 = (_2438 * 2.0) - float3(1.0);\n            float2 _2458 = _2453.xy * _2208.y;\n            float3 _2480 = (fast::normalize(_2236) * _2458.x) + (fast::normalize(_2243) * _2458.y);\n            float3 _2483 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2483, fast::normalize((_2483 * fast::max(_2453.z, 0.0500000007450580596923828125)) + (_2480 - (_2483 * dot(_2483, _2480)))), float3(fast::clamp(_2311 * (_2364 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11364 = ix < org.x;\n    bool _11373;\n    if (!_11364)\n    {\n        _11373 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11373 = _11364;\n    }\n    bool _11381;\n    if (!_11373)\n    {\n        _11381 = iz < org.y;\n    }\n    else\n    {\n        _11381 = _11373;\n    }\n    bool _11390;\n    if (!_11381)\n    {\n        _11390 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11390 = _11381;\n    }\n    if (_11390)\n    {\n        return 0.0;\n    }\n    int _11400 = ((ix & 31) * 32) + (iz & 31);\n    int _11405 = base + (_11400 >> 2);\n    float4 _11416 = fa_light_tex.read(uint2(int2(_11405 & 1023, _11405 >> 10)), 0);\n    int _11419 = _11400 & 3;\n    float _11423;\n    if (_11419 == 0)\n    {\n        _11423 = _11416.x;\n    }\n    else\n    {\n        float _11431;\n        if (_11419 == 1)\n        {\n            _11431 = _11416.y;\n        }\n        else\n        {\n            float _11439;\n            if (_11419 == 2)\n            {\n                _11439 = _11416.z;\n            }\n            else\n            {\n                _11439 = _11416.w;\n            }\n            _11431 = _11439;\n        }\n        _11423 = _11431;\n    }\n    return float(y < (_11423 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_885.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11469 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11474 = _11469.xz - float2(0.5);\n    float2 _11477 = floor(_11474);\n    float2 _11481 = _11474 - _11477;\n    int _11485 = int(_11477.x);\n    int _11489 = int(_11477.y);\n    int _11493 = int(_885.fa_weather3.x);\n    int2 _11501 = int2(int(_885.fa_weather3.y), int(_885.fa_weather3.z));\n    int param = _11485;\n    int param_1 = _11489;\n    float _11509 = _11469.y;\n    float param_2 = _11509;\n    int param_3 = _11493;\n    int2 param_4 = _11501;\n    int _11517 = _11485 + 1;\n    int param_5 = _11517;\n    int param_6 = _11489;\n    float param_7 = _11509;\n    int param_8 = _11493;\n    int2 param_9 = _11501;\n    int _11531 = _11489 + 1;\n    int param_10 = _11485;\n    int param_11 = _11531;\n    float param_12 = _11509;\n    int param_13 = _11493;\n    int2 param_14 = _11501;\n    int param_15 = _11517;\n    int param_16 = _11531;\n    float param_17 = _11509;\n    int param_18 = _11493;\n    int2 param_19 = _11501;\n    float _11561 = _11481.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _11561), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _11561), _11481.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _885)\n{\n    return _885.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11151 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11161 = _11151 + float3(dot(_11151, _11151.yzx + float3(33.3300018310546875)));\n    return fract((_11161.x + _11161.y) * _11161.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11175 = floor(p);\n    float2 _11178 = fract(p);\n    float2 _11186 = (_11178 * _11178) * (float2(3.0) - (_11178 * 2.0));\n    float2 _11191 = mod(_11175, float2(period));\n    float2 _11198 = mod(_11175 + float2(1.0), float2(period));\n    float2 param = _11191;\n    float2 param_1 = float2(_11198.x, _11191.y);\n    float _11210 = _11186.x;\n    float2 param_2 = float2(_11191.x, _11198.y);\n    float2 param_3 = _11198;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11210), mix(fa_hash21(param_2), fa_hash21(param_3), _11210), _11186.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _885)\n{\n    float _11253 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11253 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11261 = xz * 3.0;\n    float2 _11267 = mod(floor(_11261), float2(3840.0));\n    float2 param = _11267 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11285 = fract(_11261) - float2(0.5);\n    float2 param_1 = _11267 + float2(3.0);\n    float2 param_2 = _11267 + float2(29.0);\n    float2 _11303 = _11285 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11267 + float2(17.0);\n    float _11315 = fract((_885.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11318 = length(_11303);\n    float _11323 = _11318 - (_11315 * 0.3499999940395355224609375);\n    return (_11303 / float2(fast::max(_11318, 9.9999997473787516355514526367188e-05))) * ((sin(_11323 * 70.0) * (((1.0 - _11315) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11323)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11285.x), abs(_11285.y))))) * _11253);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _11577 = fast::clamp(_885.fa_weather.x, 0.0, 1.0);\n    float wet = _11577;\n    float _11581 = fast::clamp(_885.fa_weather.y, 0.0, 1.0);\n    float snow = _11581;\n    float _11585 = fast::clamp(_885.fa_weather.w, 0.0, 1.0);\n    float pud = _11585;\n    if (((_11577 <= 0.0) && (_11581 <= 0.0)) && (_11585 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11603 = 1.0 - fa_shelter(param, _885, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _11605 = wet;\n    float _11606 = _11605 * _11603;\n    wet = _11606;\n    float _11608 = snow;\n    float _11609 = _11608 * _11603;\n    snow = _11609;\n    float _11611 = pud;\n    float _11612 = _11611 * _11603;\n    pud = _11612;\n    if (((_11606 <= 0.0) && (_11609 <= 0.0)) && (_11612 <= 0.0))\n    {\n        return;\n    }\n    float3 _11627 = s.normal;\n    float _11631 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_11627).y);\n    float _11634 = s.metallic;\n    float _11636 = 1.0 - fast::clamp(_11634, 0.0, 1.0);\n    float _11640 = 1.0 - _11631;\n    float _11641 = wet * _11640;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11641) * _11636));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _11641);\n    float _11664 = (0.300000011920928955078125 * _11641) * _11636;\n    if (_11664 > s.clearcoat)\n    {\n        s.clearcoat = _11664;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11677;\n    if (pud > 0.0)\n    {\n        _11677 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11677 = 0.0;\n    }\n    if (_11677 > 0.0)\n    {\n        float2 _11695 = fa_world_pos.xz + fa_weather_origin(_885);\n        float2 param_1 = _11695 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_11695 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11728 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11677) * _11640;\n        if (_11728 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_11728));\n            float _11743 = fast::clamp(_885.fa_weather2.x, 0.0, 1.0);\n            if (_11743 > 0.0)\n            {\n                float2 param_5 = _11695;\n                float param_6 = _11743;\n                float param_7 = fa_footprint;\n                float2 _11755 = fa_ripples(param_5, param_6, param_7, _885);\n                n += (float3(_11755.x, 0.0, _11755.y) * _11728);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11728));\n            s.metallic *= (1.0 - _11728);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11728);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11728);\n            s.clearcoat = fast::max(s.clearcoat, _11728);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_885.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_11631 * 0.949999988079071044921875));\n    s.metallic *= _11640;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11631);\n    s.clearcoat *= _11640;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6476 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6484 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6487 = int(_6476);\n    int _6490 = int(_6484);\n    float _6500 = _6484 - float(_6490);\n    int _6555 = (_6487 * 9) + _6490;\n    int _6575 = ((_6487 + 1) * 9) + _6490;\n    return mix(mix(_6551[_6555], _6551[_6555 + 1], _6500), mix(_6551[_6575], _6551[_6575 + 1], _6500), _6476 - float(_6487));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13942 = false;\n    float _13943 = 1.0;\n    float _13944 = 1.0;\n    float _13945 = 1.0;\n    float _13946 = 0.0;\n    float _13947 = 0.0;\n    float _13948 = 0.0;\n    float _13949 = 0.0;\n    float _13951 = 1.0;\n    bool _13952 = false;\n    float3 _13953 = float3(0.0);\n    float _13954 = 1.0;\n    float _13955 = 1.0;\n    float _13956 = 1.0;\n    float _13957 = 0.0;\n    float _13958 = 0.0;\n    float3 _13959 = float3(1.0, 0.0, 0.0);\n    float3 _13960 = float3(0.0, 0.0, 1.0);\n    float _13961 = 1.0;\n    float _13962 = 1.0;\n    bool _13963 = false;\n    float _13964 = 0.0;\n    float3 _13965 = float3(1.0, 0.0, 0.0);\n    float _13966 = 0.0;\n    float _13967 = 0.0;\n    float3 _13968 = float3(1.0);\n    float _13969 = 0.0;\n    float _6634 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6638 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6643 = (_6634 != 1.0) || (_6638 != 1.5);\n    bool _6651;\n    if (!_6643)\n    {\n        _6651 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6651 = _6643;\n    }\n    if (_6651)\n    {\n        float _6659 = (_6638 - 1.0) / (_6638 + 1.0);\n        f0 = mix(fast::min(float3(_6659 * _6659) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6634, s.albedo, float3(metallic));\n        _13943 = mix(_6634, 1.0, metallic);\n        _13942 = true;\n    }\n    float _6686 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6686 > 0.0)\n    {\n        float _6694 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13946 = _6686;\n        _13947 = _6694;\n        float _6701 = _6694 * _6694;\n        _13948 = _6701;\n        _13949 = _6701 * _6701;\n        float _6713 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13951 = _6713;\n        _13944 = 1.0 - (_6686 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6713, 0.0, 1.0), 5.0))));\n        _13942 = true;\n    }\n    float3 _6732 = fast::max(s.sheen_color, float3(0.0));\n    float _6741 = fast::max(_6732.x, fast::max(_6732.y, _6732.z));\n    if (_6741 > 0.0)\n    {\n        float _6749 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13952 = true;\n        _13953 = _6732;\n        _13954 = _6749;\n        _13955 = _6749 * _6749;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6749;\n        float _6766 = fa_sheen_albedo(param, param_1);\n        _13957 = _6766;\n        _13956 = 1.0 - fast::min(_6741 * _6766, 1.0);\n        _13942 = true;\n    }\n    _13945 = _13944 * _13956;\n    float _6785 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6785 != 0.0)\n    {\n        float3 _6800 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6800;\n        if (dot(_6800, _6800) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6816 = t;\n        float3 _6817 = fast::normalize(_6816);\n        t = _6817;\n        float3 _6842 = fast::normalize((_6817 * cos(s.anisotropy_rotation)) + ((cross(n, _6817) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13959 = _6842;\n        _13960 = cross(n, _6842);\n        float _6852 = roughness * roughness;\n        float _6858 = mix(_6852, 1.0, _6785 * _6785);\n        bool _6860 = _6785 > 0.0;\n        _13961 = _6860 ? _6858 : _6852;\n        _13962 = _6860 ? _6852 : _6858;\n        _13958 = _6785;\n        _13942 = true;\n    }\n    float _6877 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6877 > 0.0)\n    {\n        float3 _6892 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6892;\n        if (dot(_6892, _6892) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6907 = t_1;\n        float3 _6908 = fast::normalize(_6907);\n        t_1 = _6908;\n        float3 _6917 = cross(n, _6908) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13965 = fast::normalize((t_1 * s.hair_flow.x) + (_6917 * s.hair_flow.y));\n        }\n        else\n        {\n            _13965 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6917 * sin(s.anisotropy_rotation)));\n        }\n        _13963 = true;\n        _13964 = _6877;\n        _13966 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13967 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13968 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13969 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6877;\n        _13942 = true;\n    }\n    return FaLayers{ short(_13942), _13943, _13944, _13945, _13946, _13947, _13948, _13949, i.world_normal, _13951, short(_13952), _13953, _13954, _13955, _13956, _13957, _13958, _13959, _13960, _13961, _13962, short(_13963), _13964, _13965, _13966, _13967, _13968, _13969 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _885, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_885.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5636 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5636;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _885)\n{\n    return 1.0 + (3.0 * fast::clamp(_885.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _885, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6288 = (1.0 - _885.fa_rpa_tile.w) - _885.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6293 = _885.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6288 > 0.0005000000237487256526947021484375)\n    {\n        if (_6293)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _885.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _885, fa_env_smp, fa_probe_atlas) * _6288;\n            }\n        }\n        else\n        {\n            amb = _885.fa_ambient.xyz * _6288;\n        }\n    }\n    bool _6343 = _885.fa_rpa_tile.w > 0.0;\n    if (_6343)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _885.fa_rpa_tile.xy;\n            float param_4 = _885.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _885, fa_env_smp, fa_probe_atlas) * _885.fa_rpa_tile.w);\n        }\n    }\n    bool _6374 = _885.fa_rpb_tile.w > 0.0;\n    if (_6374)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _885.fa_rpb_tile.xy;\n            float param_7 = _885.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _885, fa_env_smp, fa_probe_atlas) * _885.fa_rpb_tile.w);\n        }\n    }\n    if ((_6293 || _6343) || _6374)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_885);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5656 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5659 = _5656.x;\n    float _5661 = _5656.z;\n    float2 e = float2(_5659, _5661);\n    if (_5656.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5661)) * ((_5659 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5659)) * ((_5661 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _11843 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _11848 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _11853 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11858 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11861 = _11858.z < 0.5;\n    bool _11869;\n    if (!_11861)\n    {\n        _11869 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11869 = _11861;\n    }\n    if (_11869)\n    {\n        return float3(0.0);\n    }\n    float _11876 = fast::max(_11843.w, 9.9999997473787516355514526367188e-05);\n    float3 _11879 = _11848.xyz;\n    float3 _11883 = _11843.xyz;\n    float3 _11887 = (fa_world_pos - _11883) / float3(_11876);\n    float3 _11896 = fast::min(_11887 + float3(0.5), (_11879 - float3(0.5)) - _11887);\n    float _11905 = fast::min(_11896.x, fast::min(_11896.y, _11896.z));\n    if (!(_11905 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11920 = _11879 - float3(1.0);\n    float3 _11921 = fast::clamp(_11887, float3(0.0), _11920);\n    float3 _11929 = fast::min(floor(_11921), fast::max(_11879 - float3(2.0), float3(0.0)));\n    float3 _11933 = _11921 - _11929;\n    float3 _11944 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11876));\n    int _11949 = int(_11853.y + 0.5);\n    float _11954 = 0.3257350027561187744140625 * n.y;\n    float _11958 = 0.3257350027561187744140625 * n.z;\n    float _11962 = 0.3257350027561187744140625 * n.x;\n    float _11969 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11976 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11985 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11992 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12005 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12012 = 8 + int(_11858.w);\n    float _12039;\n    float _12052;\n    float _12066;\n    for (int k = 0; k < _12012; k++)\n    {\n        float _12025 = float(k & 1);\n        float _12029 = float((k >> 1) & 1);\n        float _12033 = float((k >> 2) & 1);\n        if (_12025 > 0.5)\n        {\n            _12039 = _11933.x;\n        }\n        else\n        {\n            _12039 = 1.0 - _11933.x;\n        }\n        if (_12029 > 0.5)\n        {\n            _12052 = _11933.y;\n        }\n        else\n        {\n            _12052 = 1.0 - _11933.y;\n        }\n        if (_12033 > 0.5)\n        {\n            _12066 = _11933.z;\n        }\n        else\n        {\n            _12066 = 1.0 - _11933.z;\n        }\n        float _12076 = (_12039 * _12052) * _12066;\n        if (!(_12076 > 0.0))\n        {\n            continue;\n        }\n        float3 _12089 = fast::min(_11929 + float3(_12025, _12029, _12033), _11920);\n        int _12109 = int(((_11853.x + _12089.x) + (_11848.x * (_12089.y + (_11848.y * _12089.z)))) + 0.5);\n        float2 _12123 = float2(float(_12109 % _11949) * 10.0, 1024.0 + (float(_12109 / _11949) * 11.0));\n        float2 param_4 = _12123 + float2(9.5, 10.5);\n        float4 _12131 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12134 = _12131.y < 0.5;\n        bool _12143;\n        if (!_12134)\n        {\n            _12143 = _12131.x > _11858.y;\n        }\n        else\n        {\n            _12143 = _12134;\n        }\n        if (_12143)\n        {\n            continue;\n        }\n        float3 _12155 = _11944 - (_11883 + (_12089 * _11876));\n        float _12158 = length(_12155);\n        float3 _12164 = _12155 / float3(fast::max(_12158, 9.9999997473787516355514526367188e-05));\n        float _12174 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12164, n) + 1.0) * 0.5);\n        float w = _12076 * (_12174 * _12174);\n        float3 param_5 = _12164;\n        float2 param_6 = (_12123 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12193 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12200 = _12158 / fast::max(_11853.z, 9.9999997473787516355514526367188e-05);\n        float _12203 = _12193.x;\n        if (_12200 > _12203)\n        {\n            float _12216 = fast::max(_12193.y - (_12203 * _12203), 0.0);\n            float _12221 = _12200 - _12203;\n            float _12230 = _12216 / fast::max(_12216 + (_12221 * _12221), 9.9999999600419720025001879548654e-13);\n            w *= ((_12230 * _12230) * _12230);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12123 + float2(0.5, 10.5);\n        float2 param_8 = _12123 + float2(1.5, 10.5);\n        float2 param_9 = _12123 + float2(2.5, 10.5);\n        float2 param_10 = _12123 + float2(3.5, 10.5);\n        float2 param_11 = _12123 + float2(4.5, 10.5);\n        float2 param_12 = _12123 + float2(5.5, 10.5);\n        float2 param_13 = _12123 + float2(6.5, 10.5);\n        float2 param_14 = _12123 + float2(7.5, 10.5);\n        float2 param_15 = _12123 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11954)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11958)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11962)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11969)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11976)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11985)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11992)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12005)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11905 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12354;\n    if (_885.fa_gi.z > 0.5)\n    {\n        _12354 = _11858.x;\n    }\n    else\n    {\n        _12354 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_11853.w * _12354);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _12375 = _885.fa_stereo_px.x > 0.0;\n    bool _12383;\n    if (_12375)\n    {\n        _12383 = gl_FragCoord.x >= _885.fa_stereo_px.x;\n    }\n    else\n    {\n        _12383 = _12375;\n    }\n    float4 _12384;\n    if (_12383)\n    {\n        _12384 = _885.fa_camera_pos_r;\n    }\n    else\n    {\n        _12384 = _885.fa_camera_pos;\n    }\n    float3 _12396 = fast::normalize(_12384.xyz - fa_world_pos);\n    int _12401 = int(_885.fa_gi.x + 0.5);\n    int _12406 = int(_885.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12406) && (k < 8); k++)\n    {\n        int param = _12401 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12396;\n        float3 _12431 = fa_gi_grid(param, param_1, param_2, param_3, _885, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12436 = param_3 * left;\n        acc += (_12431 * _12436);\n        left -= _12436;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_885.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12465 = fa_gi_light(param, param_1, _885, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _12465;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _885, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_885.fa_gi_px.x > 0.5)\n    {\n        float4 _12506 = float4(fa_world_pos, 1.0);\n        float2 _12525 = float2(dot(_885.fa_ct_vpx, _12506), dot(_885.fa_ct_vpy, _12506)) / float2(fast::max(dot(_885.fa_ct_vpw, _12506), 9.9999997473787516355514526367188e-05));\n        float _12534;\n        if (_885.fa_ct_a.y > 0.5)\n        {\n            _12534 = (_12525.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12534 = 0.5 - (_12525.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_12525.x * 0.5) + 0.5, _12534) * _885.fa_ct_a.zw), int2(0), int2(_885.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_885.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _885.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _885, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_885.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _885, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_885.fa_cl_info.x) + int(_885.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _885, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _885)\n{\n    return li * ((_885.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8464;\n    if (fa_lm.z > 0.5)\n    {\n        _8464 = 0.0;\n    }\n    else\n    {\n        _8464 = 1.0 - fast::clamp(_885.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8477 = _885.fa_gi_px.y > 0.5;\n    if ((_8464 >= 1.0) && (!_8477))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _885) + 3;\n    float4 _8492 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8507;\n    if (_8477)\n    {\n        _8507 = (int(_8492.y + 0.5) & (int(_885.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8507 = _8477;\n    }\n    if (_8507)\n    {\n        return 0.0;\n    }\n    bool _8512 = _8464 < 1.0;\n    bool _8518;\n    if (_8512)\n    {\n        _8518 = _8492.w > 0.5;\n    }\n    else\n    {\n        _8518 = _8512;\n    }\n    return _8518 ? _8464 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _885) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _885);\n    float3 _8773 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8779;\n    if (fa_light_type(param_2, _885, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8779 = fast::normalize(_8773);\n    }\n    else\n    {\n        _8779 = fast::normalize(_8773 - world_pos);\n    }\n    float3 _8794;\n    if (dot(gn, _8779) < 0.0)\n    {\n        _8794 = -gn;\n    }\n    else\n    {\n        _8794 = gn;\n    }\n    return _8794;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1062 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1075 = (c - (ru * hx)) - p;\n        float3 _1081 = ru * (2.0 * hx);\n        float _1087 = fast::max(dot(_1081, _1081), 9.9999999392252902907785028219223e-09);\n        float _1091 = dot(_1075, _1081);\n        float t = fast::clamp((-_1091) / _1087, 0.0, 1.0);\n        if (_1062)\n        {\n            float _1106 = dot(r, _1081);\n            float _1112 = _1087 - (_1106 * _1106);\n            if (abs(_1112) > (9.9999997473787516355514526367188e-06 * _1087))\n            {\n                t = fast::clamp(((dot(r, _1075) * _1106) - _1091) / _1112, 0.0, 1.0);\n            }\n        }\n        return (p + _1075) + (_1081 * t);\n    }\n    float3 q = p;\n    float _1144 = dot(r, axis);\n    bool _1152;\n    if (_1062)\n    {\n        _1152 = abs(_1144) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1152 = _1062;\n    }\n    if (_1152)\n    {\n        float _1162 = dot(c - p, axis) / _1144;\n        if (_1162 > 0.0)\n        {\n            q = p + (r * _1162);\n        }\n    }\n    float3 _1175 = q - c;\n    float2 xy = float2(dot(_1175, ru), dot(_1175, uu));\n    if (shape > 0.5)\n    {\n        float _1190 = length(xy);\n        if (_1190 > hx)\n        {\n            xy *= (hx / _1190);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _757 = abs(d);\n    float _759 = _757.x;\n    float _761 = _757.y;\n    bool _762 = _759 >= _761;\n    bool _770;\n    if (_762)\n    {\n        _770 = _759 >= _757.z;\n    }\n    else\n    {\n        _770 = _762;\n    }\n    int _771;\n    if (_770)\n    {\n        _771 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _785;\n        if (_761 >= _757.z)\n        {\n            _785 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _785 = (d.z > 0.0) ? 4 : 5;\n        }\n        _771 = _785;\n    }\n    return _771;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _981 = dot(d, right);\n    float _985 = dot(d, up);\n    float _996;\n    if (((_981 * _981) + (_985 * _985)) > 1.0000000133514319600180897396058e-10)\n    {\n        _996 = precise::atan2(_985, _981) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _996 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_996 - floor(_996)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1228 = fa_light_base(param, _885);\n    bool _1232 = _885.fa_ambient.w > 4.5;\n    int param_1 = _1228;\n    float4 _1236 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1228 + 1;\n    float4 _1241 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1244 = _1241.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1256 = _1232 && (_1244 > 2.5);\n    fa_light_is_area = _1256;\n    bool _1258 = _1244 < 0.5;\n    float3 l;\n    if (_1258)\n    {\n        l = fast::normalize(_1236.xyz);\n        if (_1232)\n        {\n            int param_3 = _1228 + 6;\n            float4 _1272 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1272.z > 0.5)\n            {\n                int param_4 = _1228 + 4;\n                float4 _1282 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1228 + 5;\n                float4 _1287 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1272.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1282.xyz) * _1282.w, (-dot(world_pos, _1287.xyz)) * _1287.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1317 = _1236.xyz;\n        float3 _1319 = _1317 - world_pos;\n        float3 to_light = _1319;\n        float _1322 = length(_1319);\n        float reach = _1322;\n        bool front = true;\n        if (_1256)\n        {\n            int param_8 = _1228 + 7;\n            reach = fast::max(_1322 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1228 + 4;\n            float4 _1346 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1228 + 5;\n            float4 _1351 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1228 + 6;\n            float4 _1356 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1357 = _1356.w;\n            int param_12 = _1228 + 2;\n            float3 _1364 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1366 = _1357 > 1.5;\n            bool _1374;\n            if (!_1366)\n            {\n                _1374 = dot(_1364, to_light) < 0.0;\n            }\n            else\n            {\n                _1374 = _1366;\n            }\n            front = _1374;\n            float3 r = float3(0.0);\n            bool _1381 = _885.fa_stereo_px.x > 0.0;\n            bool _1392;\n            if (_1381)\n            {\n                _1392 = gl_FragCoord.x >= _885.fa_stereo_px.x;\n            }\n            else\n            {\n                _1392 = _1381;\n            }\n            float4 _1393;\n            if (_1392)\n            {\n                _1393 = _885.fa_camera_pos_r;\n            }\n            else\n            {\n                _1393 = _885.fa_camera_pos;\n            }\n            float3 _1406 = _1393.xyz - world_pos;\n            bool _1410 = dot(n, n) > 0.5;\n            bool _1418;\n            if (_1410)\n            {\n                _1418 = dot(_1406, _1406) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1418 = _1410;\n            }\n            if (_1418)\n            {\n                r = reflect(-fast::normalize(_1406), fast::normalize(n));\n            }\n            float3 param_13 = _1317;\n            float3 param_14 = _1364;\n            float3 param_15 = _1346.xyz;\n            float3 param_16 = _1351.xyz;\n            float param_17 = _1346.w;\n            float param_18 = _1351.w;\n            float param_19 = _1357;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1454 = length(to_light);\n        dist = _1454;\n        l = to_light / float3(fast::max(_1454, 9.9999997473787516355514526367188e-05));\n        float _1468 = reach / fast::max(_1236.w, 0.001000000047497451305389404296875);\n        float _1474 = fast::clamp(1.0 - (_1468 * _1468), 0.0, 1.0);\n        float _1476;\n        if (front)\n        {\n            _1476 = _1474 * _1474;\n        }\n        else\n        {\n            _1476 = 0.0;\n        }\n        atten = _1476;\n        bool _1487 = _1244 < 2.5;\n        if ((_1244 > 1.5) && _1487)\n        {\n            int param_22 = _1228 + 2;\n            float4 _1495 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1505 = _1495.w;\n            int param_23 = _1228 + 3;\n            float4 _1510 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1511 = _1510.x;\n            float cos_inner = _1511;\n            if (_1511 > 1.5)\n            {\n                cos_inner = mix(_1505, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1505, cos_inner, dot(-l, fast::normalize(_1495.xyz)));\n        }\n        if (_1232 && (_1244 < 1.5))\n        {\n            int param_24 = _1228 + 6;\n            float4 _1535 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1535.z > 0.5)\n            {\n                float3 _1543 = -to_light;\n                int param_25 = _1228 + 4;\n                int param_26 = _1228 + 5;\n                float3 _1557 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1561 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1570 = float3(dot(_1543, _1557), dot(_1543, _1561), dot(_1543, cross(_1557, _1561)));\n                float3 param_27 = _1570;\n                int _1574 = fa_cube_face(param_27);\n                int param_28 = _1574;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1601 = float2(dot(_1570, cross(param_29, param_30)), dot(_1570, param_30)) / float2(fast::max(dot(_1570, param_29), 9.9999997473787516355514526367188e-05));\n                int _1605 = _1574 / 3;\n                float2 param_31 = _1535.xy + (float2(float(_1574 - (_1605 * 3)), float(_1605)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1601.x), 0.5 - (0.5 * _1601.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1228 + 7;\n            float4 _1635 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1635.z > 0.5)\n            {\n                int param_34 = _1228 + 2;\n                int param_35 = _1228 + 4;\n                int param_36 = _1228 + 5;\n                float2 param_37 = _1635.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1232 && _1487)\n            {\n                int param_42 = _1228 + 6;\n                float4 _1682 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1228 + 7;\n                float4 _1687 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1690 = _1682.z > 0.5;\n                bool _1697;\n                if (!_1690)\n                {\n                    _1697 = _1687.z > 0.5;\n                }\n                else\n                {\n                    _1697 = _1690;\n                }\n                if (_1697)\n                {\n                    int param_44 = _1228 + 2;\n                    float4 _1704 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1708 = fast::normalize(_1704.xyz);\n                    int param_45 = _1228 + 4;\n                    float4 _1713 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1228 + 5;\n                    float4 _1718 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1690)\n                    {\n                        float3 _1726 = -to_light;\n                        float _1733 = _1704.w;\n                        float _1749 = 0.5 / fast::max(dot(_1726, _1708) * (sqrt(fast::max(1.0 - (_1733 * _1733), 0.0)) / fast::max(_1733, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1682.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1726, _1713.xyz) * _1749), 0.5 - (dot(_1726, _1718.xyz) * _1749));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1687.z > 0.5)\n                    {\n                        float2 param_49 = _1687.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1708;\n                        float3 param_52 = _1713.xyz;\n                        float3 param_53 = _1718.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13930 = _1241.xyz * atten;\n    if (_1232)\n    {\n        _13930 *= fa_light_tint;\n    }\n    int _1818;\n    if (_1258)\n    {\n        _1818 = 0;\n    }\n    else\n    {\n        _1818 = ((_1244 > 1.5) && (_1244 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13930, atten, 1.0, dist, _1818 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2574)\n{\n    float _2562;\n    if (i == 0)\n    {\n        _2562 = _2574.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2580;\n        if (i == 1)\n        {\n            _2580 = _2574.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2588;\n            if (i == 2)\n            {\n                _2588 = _2574.fa_shadow_split.z;\n            }\n            else\n            {\n                _2588 = _2574.fa_shadow_split.w;\n            }\n            _2580 = _2588;\n        }\n        _2562 = _2580;\n    }\n    return _2562;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2574)\n{\n    int param = (int(_2574.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2574)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3031 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2574);\n    int _3034 = entry & 3;\n    float _3037;\n    if (_3034 == 0)\n    {\n        _3037 = _3031.x;\n    }\n    else\n    {\n        float _3045;\n        if (_3034 == 1)\n        {\n            _3045 = _3031.y;\n        }\n        else\n        {\n            float _3053;\n            if (_3034 == 2)\n            {\n                _3053 = _3031.z;\n            }\n            else\n            {\n                _3053 = _3031.w;\n            }\n            _3045 = _3053;\n        }\n        _3037 = _3045;\n    }\n    return _3037;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2574)\n{\n    float _3080 = 0.125 * exp2(float(level0));\n    float _3086 = exp2(float(got - level0));\n    float _3109 = _3080 * _3086;\n    return float4(_2574.fa_vsm_win[got].xy + (floor((page + floor(((_2574.fa_vsm_win[level0].xy - _2574.fa_vsm_win[got].xy) / float2(_3080)) + float2(0.5))) / float2(_3086)) * _3109), _3109, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2574)\n{\n    float _3128 = 0.125 * exp2(float(level0));\n    float2 _3137 = floor((at - _2574.fa_vsm_win[level0].xy) / float2(_3128));\n    float _3139 = _3137.x;\n    bool _3140 = _3139 < 0.0;\n    bool _3147;\n    if (!_3140)\n    {\n        _3147 = _3137.y < 0.0;\n    }\n    else\n    {\n        _3147 = _3140;\n    }\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3139 >= 64.0;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3137.y >= 64.0;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    if (_3161)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3177 = (int2(_2574.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3137)) & int2(63);\n    int param = level0;\n    int param_1 = (_3177.y * 64) + _3177.x;\n    float _3189 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2574);\n    if (_3189 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3201 = (int(_3189 + 0.5) >> 14) & 15;\n    if (_3201 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3201;\n        float2 param_4 = _3137;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2574).xyz, _3189);\n    }\n    return float4(_2574.fa_vsm_win[level0].xy + (_3137 * _3128), _3128, _3189);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2574)\n{\n    int _3238 = int(found.w + 0.5);\n    int _3246 = (_3238 & 16383) - 1;\n    int _3252 = int(_2574.fa_vsm_az.w + 0.5);\n    float _3256 = found.z * 0.0078125;\n    float _3261;\n    if (_2574.fa_shadow_bias.y > 0.0)\n    {\n        _3261 = _2574.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3261 = found.z * 0.01171875;\n    }\n    float _3274 = _3261 * b.z;\n    int _3300 = _3246 / _3252;\n    float2 _3311 = float2(float(_3246 - (_3300 * _3252)), float(_3300)) * 136.0;\n    uv = ((_3311 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3274)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2574.fa_vsm_atlas.xy;\n    rect = float4((_3311 + float2(0.5)) / _2574.fa_vsm_atlas.xy, (_3311 + float2(135.5)) / _2574.fa_vsm_atlas.xy);\n    float _3345 = fast::max(_2574.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3350;\n    if (_2574.fa_shadow_bias.x > 0.0)\n    {\n        _3350 = _2574.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3350 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3274)) - _2574.fa_vsm_ax.w) * _2574.fa_vsm_ay.w, 0.0, 1.0) - ((_3350 * (1.0 + (0.5 * b.w))) / _3345), _3256, _3345, ((_3256 * fast::min(b.w, 3.0)) * 0.5) / _3345);\n    fa_vsm_fresh = float(_3238 >> 18);\n    return (_3238 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2574)\n{\n    float _2878 = fast::max(_2574.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2883 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2889 = sqrt(1.0 - (_2883 * _2883));\n    float _2897 = fast::min(_2889 / fast::max(_2883, 0.20000000298023223876953125), 4.0);\n    float _2902;\n    if (_2574.fa_shadow_bias.y > 0.0)\n    {\n        _2902 = _2574.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2902 = 1.5 * _2574.fa_shadow_info[ci].x;\n    }\n    float4 _2927 = _2574.fa_shadow_mat[ci] * float4(world + (n * (_2902 * _2889)), 1.0);\n    rect = _2574.fa_shadow_rect[ci];\n    uv = _2927.xy;\n    z = float4(0.0);\n    float _2935 = _2927.x;\n    bool _2938 = _2935 < rect.x;\n    bool _2947;\n    if (!_2938)\n    {\n        _2947 = _2935 > rect.z;\n    }\n    else\n    {\n        _2947 = _2938;\n    }\n    bool _2956;\n    if (!_2947)\n    {\n        _2956 = _2927.y < rect.y;\n    }\n    else\n    {\n        _2956 = _2947;\n    }\n    bool _2965;\n    if (!_2956)\n    {\n        _2965 = _2927.y > rect.w;\n    }\n    else\n    {\n        _2965 = _2956;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2927.z > 1.0;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    if (_2972)\n    {\n        return false;\n    }\n    float _2981;\n    if (_2574.fa_shadow_bias.x > 0.0)\n    {\n        _2981 = _2574.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2981 = 1.5 * _2574.fa_shadow_info[ci].x;\n    }\n    z = float4(_2927.z - ((_2981 * (1.0 + (0.5 * _2897))) / _2878), _2574.fa_shadow_info[ci].x, _2878, ((_2574.fa_shadow_info[ci].x * fast::min(_2897, 3.0)) * 0.5) / _2878);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2621 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2625;\n    if (conv.x < 0.5)\n    {\n        _2625 = _2621;\n    }\n    else\n    {\n        _2625 = (conv.y * conv.z) / (conv.z - (_2621 * (conv.z - conv.y)));\n    }\n    return _2625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _885, thread float4& gl_FragCoord)\n{\n    float _2523;\n    if (gl_FragCoord.x >= _885.fa_stereo_px.x)\n    {\n        _2523 = _885.fa_stereo_px.x;\n    }\n    else\n    {\n        _2523 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2523, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _885, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2671 = fa_shadow_noise(_885, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2677 = float2(cos(_2671), sin(_2671));\n    float2 dir = _2677;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2686;\n        if (k < 0.0)\n        {\n            _2686 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2686 = k;\n        }\n        float _2709 = fast::clamp((_2686 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2727 = sqrt((float(i) + 0.5) * 0.0625) * _2709;\n            float2 param_3 = uv + (dir * (_2574.fa_shadow_bias.zw * _2727));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2741 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2741 < (zr - (_2727 * plane)))\n            {\n                sum += _2741;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2769 = sum / cnt;\n        float _2779;\n        if (k < 0.0)\n        {\n            _2779 = (-k) / fast::max(_2769, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2779 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2769, 0.0) * unit) * _2779) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2677;\n    }\n    float lit = 0.0;\n    int _2813 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2813; i_1++)\n    {\n        float _2832 = sqrt((float(i_1) + 0.5) / float(_2813)) * radius;\n        float2 param_7 = uv + (dir * (_2574.fa_shadow_bias.zw * _2832));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2832 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2813);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_shadow_tex)\n{\n    if (_885.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4334 = int(_2574.fa_shadow_cfg.x + 0.5);\n    if (_4334 < 1)\n    {\n        return 1.0;\n    }\n    bool _4343 = _2574.fa_shadow_lcfg.y > 0.5;\n    float _4353 = dot(world - _2574.fa_shadow_eye.xyz, _2574.fa_shadow_fwd.xyz);\n    float _4356;\n    if (_4343)\n    {\n        _4356 = _2574.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4334 - 1;\n        _4356 = fa_shadow_split_at(param, _2574);\n    }\n    if (_4353 > _4356)\n    {\n        return 1.0;\n    }\n    int _4378 = int(_2574.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4343)\n    {\n        int _4395 = int(_2574.fa_vsm_sel.w + 0.5);\n        float _4410 = log2(fast::max(((_2574.fa_vsm_sel.x * _4353) + _2574.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2574.fa_vsm_sel.z;\n        int _4415 = clamp(int(floor(_4410)), 0, _4395);\n        own = _4415;\n        if (((_2574.fa_shadow_cfg.y > 0.0) && (_4410 > 0.0)) && (_4415 < _4395))\n        {\n            t = fast::clamp((fract(_4410) - (1.0 - _2574.fa_shadow_cfg.y)) / _2574.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4440 = (_4378 == 2) && (own < _4395);\n        wide = _4440;\n        int _4442;\n        if (_4440)\n        {\n            _4442 = min((own + 2), _4395);\n        }\n        else\n        {\n            _4442 = own;\n        }\n        m = _4442;\n        end = _4395 + 1;\n        tries = _4395 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4458 = _4334 > 1;\n        bool _4465;\n        if (_4458)\n        {\n            _4465 = _4353 > _2574.fa_shadow_split.x;\n        }\n        else\n        {\n            _4465 = _4458;\n        }\n        if (_4465)\n        {\n            m = 1;\n        }\n        bool _4469 = _4334 > 2;\n        bool _4476;\n        if (_4469)\n        {\n            _4476 = _4353 > _2574.fa_shadow_split.y;\n        }\n        else\n        {\n            _4476 = _4469;\n        }\n        if (_4476)\n        {\n            m = 2;\n        }\n        bool _4480 = _4334 > 3;\n        bool _4487;\n        if (_4480)\n        {\n            _4487 = _4353 > _2574.fa_shadow_split.z;\n        }\n        else\n        {\n            _4487 = _4480;\n        }\n        if (_4487)\n        {\n            m = 3;\n        }\n        int _4491 = min(_4334, 4);\n        end = _4491;\n        tries = _4491;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4343)\n    {\n        pa = float4(dot(world, _2574.fa_vsm_ax.xyz), dot(world, _2574.fa_vsm_ay.xyz), dot(n, _2574.fa_vsm_ax.xyz), dot(n, _2574.fa_vsm_ay.xyz));\n        float _4527 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4533 = sqrt(1.0 - (_4527 * _4527));\n        pb = float4(dot(world, _2574.fa_vsm_az.xyz), dot(n, _2574.fa_vsm_az.xyz), _4533, fast::min(_4533 / fast::max(_4527, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4626;\n    int _4697;\n    float _4725;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4343)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4580 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2574);\n            float _4582 = _4580.w;\n            bool _4583 = _4582 >= 0.0;\n            has = _4583;\n            none = (_4582 > (-1.5)) && (!_4583);\n            if (_4583)\n            {\n                float4 param_3 = _4580;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4603 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2574);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4603;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4619 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2574);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4619;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4626 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4626 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4378;\n            float param_25 = _2574.fa_shadow_cfg.w;\n            float param_26 = _4626;\n            float _4668 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _885, fa_shadow_smp, gl_FragCoord, _2574, fa_shadow_tex);\n            v = _4668;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4697 = end;\n            }\n            else\n            {\n                _4697 = m + 1;\n            }\n            m = _4697;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4343)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2574.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4725 = fa_shadow_split_at(param_27, _2574);\n                }\n                else\n                {\n                    _4725 = _2574.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4744 = _2574.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2574) - _4725, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4353 - (fa_shadow_split_at(param_29, _2574) - _4744)) / _4744, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4343)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4343)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4793 = fast::max(_2574.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2574.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4353 - (_2574.fa_shadow_split.x - _4793)) / _4793, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4814;\n        if ((found + 1) < _4334)\n        {\n            _4814 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4814 = 1.0;\n        }\n        s = mix(s, _4814, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4986 = _885.fa_ct_b.y > 0.5;\n    bool _4992;\n    if (_4986)\n    {\n        _4992 = _885.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4992 = _4986;\n    }\n    if (_4992)\n    {\n        float _5006 = dot(_885.fa_ct_fwd.xyz, fa_world_pos) + _885.fa_ct_fwd.w;\n        float4 _5014 = float4(fa_world_pos, 1.0);\n        float _5020 = dot(_885.fa_ct_vpw, _5014);\n        if (_5020 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5039 = float2(dot(_885.fa_ct_vpx, _5014), dot(_885.fa_ct_vpy, _5014)) / float2(_5020);\n            float _5044 = (_5039.x * 0.5) + 0.5;\n            float _5048;\n            if (_885.fa_ct_a.y > 0.5)\n            {\n                _5048 = (_5039.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5048 = 0.5 - (_5039.y * 0.5);\n            }\n            bool _5064 = _5044 >= 0.0;\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5044 < 1.0;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5048 >= 0.0;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            bool _5082;\n            if (_5076)\n            {\n                _5082 = _5048 < 1.0;\n            }\n            else\n            {\n                _5082 = _5076;\n            }\n            if (_5082)\n            {\n                float4 _5107 = fa_screen_tex.read(uint2(clamp(int2(float2(_5044, _5048) * _885.fa_ct_a.zw), int2(0), int2(_885.fa_ct_a.zw) - int2(1))), 0);\n                bool _5110 = _5107.w > 0.5;\n                bool _5126;\n                if (_5110)\n                {\n                    _5126 = abs(_5006 - _5107.x) <= (((0.00200000009499490261077880859375 * _5006) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5126 = _5110;\n                }\n                if (_5126)\n                {\n                    rt_hit = true;\n                    rt_vis = _5107.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5133 = !rt_hit;\n    bool _5140;\n    if (!_5133)\n    {\n        _5140 = _885.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5140 = _5133;\n    }\n    if (_5140)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5149 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _885, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2574, fa_shadow_tex);\n        sun = _5149;\n    }\n    if (rt_hit)\n    {\n        float _5156;\n        if (_885.fa_ct_b.z > 0.5)\n        {\n            _5156 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5156 = rt_vis;\n        }\n        return _5156;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5179 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5182 = _5179.w > 0.5;\n    bool _5192;\n    if (_5182)\n    {\n        _5192 = abs(d - _5179.x) <= tol;\n    }\n    else\n    {\n        _5192 = _5182;\n    }\n    if (_5192)\n    {\n        best = fast::min(best, mod(floor(_5179.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2574)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3409 = int(face.y + 0.5);\n    int _3420 = 32 >> _3409;\n    int _3423 = 32 >> ((want < _3409) ? _3409 : want);\n    int n = _3423;\n    float2 _3435 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3447 = int2(fast::clamp(floor(_3435 * float(_3423)), float2(0.0), float2(float(_3423 - 1))));\n    int2 page = _3447;\n    int _3465 = (((((_3420 * _3420) - (_3423 * _3423)) * 4) / 3) + (_3447.y * _3423)) + _3447.x;\n    int param = int(face.x + 0.5) + (_3465 >> 2);\n    float4 _3475 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3478 = _3465 & 3;\n    float _3482;\n    if (_3478 == 0)\n    {\n        _3482 = _3475.x;\n    }\n    else\n    {\n        float _3490;\n        if (_3478 == 1)\n        {\n            _3490 = _3475.y;\n        }\n        else\n        {\n            float _3498;\n            if (_3478 == 2)\n            {\n                _3498 = _3475.z;\n            }\n            else\n            {\n                _3498 = _3475.w;\n            }\n            _3490 = _3498;\n        }\n        _3482 = _3490;\n    }\n    if (_3482 < 0.5)\n    {\n        return -1;\n    }\n    int _3517 = int(_3482 + 0.5);\n    int _3521 = (_3517 >> 14) & 15;\n    int _3523 = 32 >> _3521;\n    n = _3523;\n    float _3526 = float(_3523);\n    page = int2(fast::clamp(floor(_3435 * _3526), float2(0.0), float2(float(_3523 - 1))));\n    int _3538 = (_3517 & 16383) - 1;\n    int _3543 = int(_2574.fa_vsm_az.w + 0.5);\n    float _3554 = ((2.0 * face.z) * q.z) / (_3526 * 128.0);\n    float _3559;\n    if (biases.y > 0.0)\n    {\n        _3559 = biases.y;\n    }\n    else\n    {\n        _3559 = 1.5 * _3554;\n    }\n    float3 _3573 = q + (dq * _3559);\n    float _3581 = _3573.z;\n    int _3601 = _3538 / _3543;\n    float2 _3611 = float2(float(_3538 - (_3601 * _3543)), float(_3601)) * 136.0;\n    uv = ((_3611 + float2(4.0)) + fast::clamp(((((_3573.xy / float2((2.0 * face.z) * fast::max(_3581, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2574.fa_vsm_atlas.xy;\n    rect = float4((_3611 + float2(0.5)) / _2574.fa_vsm_atlas.xy, (_3611 + float2(135.5)) / _2574.fa_vsm_atlas.xy);\n    float _3641;\n    if (biases.x > 0.0)\n    {\n        _3641 = biases.x;\n    }\n    else\n    {\n        _3641 = 1.5 * _3554;\n    }\n    z = float4(_3581 - (_3641 * (1.0 + (0.5 * biases.z))), _3554, (_3554 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3517 >> 18);\n    return _3521;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_shadow_tex)\n{\n    bool _3675 = _885.fa_pbr.z < 0.5;\n    bool _3682;\n    if (!_3675)\n    {\n        _3682 = _2574.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3682 = _3675;\n    }\n    if (_3682)\n    {\n        return 1.0;\n    }\n    int param = (int(_2574.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3695 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3696 = _3695.x;\n    if (_3696 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3705 = int(_3696 + 0.5);\n    int param_1 = _3705;\n    float4 _3709 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3705 + 1;\n    float4 _3714 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3717 = _3709.y;\n    if (_3717 > 0.0)\n    {\n        float _3734 = 1.0 - smoothstep(0.75 * _3717, _3717, length(world - _2574.fa_shadow_eye.xyz));\n        fade = _3734;\n        if (_3734 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3742 = _3709.x;\n    bool _3743 = _3742 > 2.5;\n    int face = 0;\n    bool _3747 = _3742 > 3.5;\n    bool _3759;\n    if (!_3747)\n    {\n        bool _3752 = !_3743;\n        bool _3758;\n        if (_3752)\n        {\n            _3758 = _3742 > 1.5;\n        }\n        else\n        {\n            _3758 = _3752;\n        }\n        _3759 = _3758;\n    }\n    else\n    {\n        _3759 = _3747;\n    }\n    if (_3759)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3773 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3779 = sqrt(1.0 - (_3773 * _3773));\n    int _3784 = int(_3709.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3743)\n    {\n        int param_4 = _3705 + 2;\n        float4 _3803 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3705 + 3) + face;\n        float4 _3810 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3810.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3821 = world - lpos;\n        float3 axis;\n        if (_3747)\n        {\n            int param_6 = face;\n            float3 param_7 = _3821;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3779;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3705 + 4;\n            float3 _3851 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3705 + 5;\n            float3 _3857 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3705 + 6;\n            float3 _3863 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3821, _3851), dot(_3821, _3857), dot(_3821, _3863));\n            float3 _3883 = float3(dot(n, _3851), dot(n, _3857), dot(n, _3863));\n            axis = _3883;\n            dq = _3883 * _3779;\n        }\n        planes = _3803.xy;\n        bool _3893 = q.z < _3803.x;\n        bool _3902;\n        if (!_3893)\n        {\n            _3902 = q.z > planes.y;\n        }\n        else\n        {\n            _3902 = _3893;\n        }\n        bool _3915;\n        if (!_3902)\n        {\n            _3915 = abs(q.x) > (_3803.w * q.z);\n        }\n        else\n        {\n            _3915 = _3902;\n        }\n        bool _3928;\n        if (!_3915)\n        {\n            _3928 = abs(q.y) > (_3803.w * q.z);\n        }\n        else\n        {\n            _3928 = _3915;\n        }\n        if (_3928)\n        {\n            return 1.0;\n        }\n        float _3935 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3714.xy, fast::min(sqrt(1.0 - (_3935 * _3935)) / fast::max(abs(dot(n, _3821)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3810.xy, _3803.w, 0.0);\n        int _4008 = clamp(int(floor(log2(fast::max(fast::max((_2574.fa_vsm_sel.x * dot(world - _2574.fa_shadow_eye.xyz, _2574.fa_shadow_fwd.xyz)) + _2574.fa_vsm_sel.y, 0.0) / fast::max(_3803.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3714.z)), int(_3810.z + 0.5), 5);\n        own = _4008;\n        bool _4013 = (_3784 == 2) && (_4008 < 5);\n        wide = _4013;\n        tries = _4013 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4022 = (_3705 + 2) + (face * 6);\n        int param_15 = _4022;\n        int param_16 = _4022 + 1;\n        int param_17 = _4022 + 3;\n        float4 _4036 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4022 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4022 + 5;\n        float4 _4045 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4057 = _4045.x * fast::max(dot(_4036, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4074 = fast::clamp(dot(n, _4036.xyz), -1.0, 1.0);\n        float _4093 = fast::min(sqrt(1.0 - (_4074 * _4074)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4036, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4096 = _3714.y;\n        float _4098;\n        if (_4096 > 0.0)\n        {\n            _4098 = _4096;\n        }\n        else\n        {\n            _4098 = 1.5 * _4057;\n        }\n        float4 _4118 = float4(world + (n * (_4098 * _3779)), 1.0);\n        float _4122 = dot(_4036, _4118);\n        if (_4122 < _4045.y)\n        {\n            return 1.0;\n        }\n        float2 _4139 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4118), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4118)) / float2(_4122);\n        uv = _4139;\n        bool _4144 = _4139.x < rect.x;\n        bool _4153;\n        if (!_4144)\n        {\n            _4153 = uv.x > rect.z;\n        }\n        else\n        {\n            _4153 = _4144;\n        }\n        bool _4162;\n        if (!_4153)\n        {\n            _4162 = uv.y < rect.y;\n        }\n        else\n        {\n            _4162 = _4153;\n        }\n        bool _4171;\n        if (!_4162)\n        {\n            _4171 = uv.y > rect.w;\n        }\n        else\n        {\n            _4171 = _4162;\n        }\n        if (_4171)\n        {\n            return 1.0;\n        }\n        float _4177 = _3714.x;\n        float _4179;\n        if (_4177 > 0.0)\n        {\n            _4179 = _4177;\n        }\n        else\n        {\n            _4179 = 1.5 * _4057;\n        }\n        z = float4(_4122 - (_4179 * (1.0 + (0.5 * _4093))), _4057, (_4057 * fast::min(_4093, 3.0)) * 0.5, 0.0);\n        planes = _4045.yz;\n    }\n    float s = -1.0;\n    int _4219;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4251;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3743)\n        {\n            if (wide)\n            {\n                _4219 = min((own + 2), 5);\n            }\n            else\n            {\n                _4219 = own;\n            }\n            int param_20 = _4219;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4240 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2574);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4240;\n            if (_4240 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4251 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4251 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3784;\n        float param_37 = _3709.w;\n        float param_38 = _4251;\n        float _4294 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _885, fa_shadow_smp, gl_FragCoord, _2574, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4294 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4294;\n        if (_3743)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4314;\n    if (s < 0.0)\n    {\n        _4314 = 1.0;\n    }\n    else\n    {\n        _4314 = mix(1.0, s, fade);\n    }\n    return _4314;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5212 = _885.fa_ct_b.w > 0.5;\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = _885.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    bool _5224;\n    if (_5218)\n    {\n        _5224 = _2574.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5224 = _5218;\n    }\n    if (_5224)\n    {\n        int param = (int(_2574.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5236 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5237 = _5236.z;\n        if (_5237 > 0.5)\n        {\n            traced = true;\n            float _5250 = dot(_885.fa_ct_fwd.xyz, world) + _885.fa_ct_fwd.w;\n            float _5256 = ((0.00200000009499490261077880859375 * _5250) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5262 = float4(world, 1.0);\n            float _5267 = dot(_885.fa_ct_vpw, _5262);\n            if (_5267 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5284 = float2(dot(_885.fa_ct_vpx, _5262), dot(_885.fa_ct_vpy, _5262)) / float2(_5267);\n                float _5289 = (_5284.x * 0.5) + 0.5;\n                float _5293;\n                if (_885.fa_ct_a.y > 0.5)\n                {\n                    _5293 = (_5284.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5293 = 0.5 - (_5284.y * 0.5);\n                }\n                bool _5309 = _5289 >= 0.0;\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5289 < 1.0;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5293 >= 0.0;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                bool _5327;\n                if (_5321)\n                {\n                    _5327 = _5293 < 1.0;\n                }\n                else\n                {\n                    _5327 = _5321;\n                }\n                if (_5327)\n                {\n                    int2 _5334 = int2(_885.fa_ct_a.zw);\n                    int2 _5345 = clamp(int2(float2(_5289, _5293) * _885.fa_ct_a.zw), int2(0), _5334 - int2(1));\n                    float _5349;\n                    if (_5237 < 1.5)\n                    {\n                        _5349 = 1.0;\n                    }\n                    else\n                    {\n                        _5349 = (_5237 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5364 = fa_screen_tex.read(uint2(_5345), 0);\n                    bool _5367 = _5364.w > 0.5;\n                    bool _5377;\n                    if (_5367)\n                    {\n                        _5377 = abs(_5250 - _5364.x) <= _5256;\n                    }\n                    else\n                    {\n                        _5377 = _5367;\n                    }\n                    if (_5377)\n                    {\n                        best = mod(floor(_5364.z / _5349), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5345 + int2(-1);\n                        int2 param_2 = _5334;\n                        float param_3 = _5250;\n                        float param_4 = _5256;\n                        float param_5 = _5349;\n                        float param_6 = best;\n                        float _5402 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5402;\n                        int2 param_7 = _5345 + int2(0, -1);\n                        int2 param_8 = _5334;\n                        float param_9 = _5250;\n                        float param_10 = _5256;\n                        float param_11 = _5349;\n                        float param_12 = _5402;\n                        float _5417 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5417;\n                        int2 param_13 = _5345 + int2(1, -1);\n                        int2 param_14 = _5334;\n                        float param_15 = _5250;\n                        float param_16 = _5256;\n                        float param_17 = _5349;\n                        float param_18 = _5417;\n                        float _5432 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5432;\n                        int2 param_19 = _5345 + int2(-1, 0);\n                        int2 param_20 = _5334;\n                        float param_21 = _5250;\n                        float param_22 = _5256;\n                        float param_23 = _5349;\n                        float param_24 = _5432;\n                        float _5447 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5447;\n                        int2 param_25 = _5345 + int2(1, 0);\n                        int2 param_26 = _5334;\n                        float param_27 = _5250;\n                        float param_28 = _5256;\n                        float param_29 = _5349;\n                        float param_30 = _5447;\n                        float _5462 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5462;\n                        int2 param_31 = _5345 + int2(-1, 1);\n                        int2 param_32 = _5334;\n                        float param_33 = _5250;\n                        float param_34 = _5256;\n                        float param_35 = _5349;\n                        float param_36 = _5462;\n                        float _5477 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5477;\n                        int2 param_37 = _5345 + int2(0, 1);\n                        int2 param_38 = _5334;\n                        float param_39 = _5250;\n                        float param_40 = _5256;\n                        float param_41 = _5349;\n                        float param_42 = _5477;\n                        float _5492 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5492;\n                        int2 param_43 = _5345 + int2(1);\n                        int2 param_44 = _5334;\n                        float param_45 = _5250;\n                        float param_46 = _5256;\n                        float param_47 = _5349;\n                        float param_48 = _5492;\n                        float _5507 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5507;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5510 = !traced;\n    bool _5517;\n    if (!_5510)\n    {\n        _5517 = _885.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5517 = _5510;\n    }\n    if (_5517)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5530 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _885, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2574, fa_shadow_tex);\n        m = _5530;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_screen_tex)\n{\n    bool _7662 = _885.fa_ct_a.x < 0.5;\n    bool _7669;\n    if (!_7662)\n    {\n        _7669 = _2574.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7669 = _7662;\n    }\n    if (_7669)\n    {\n        return 1.0;\n    }\n    int param = (int(_2574.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7682 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7683 = _7682.y;\n    float len = _7683;\n    if (_7683 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7693 = _885.fa_stereo_px.x > 0.0;\n    bool _7701;\n    if (_7693)\n    {\n        _7701 = gl_FragCoord.x >= _885.fa_stereo_px.x;\n    }\n    else\n    {\n        _7701 = _7693;\n    }\n    float4 _7702;\n    if (_7701)\n    {\n        _7702 = _885.fa_camera_pos_r;\n    }\n    else\n    {\n        _7702 = _885.fa_camera_pos;\n    }\n    float _7713 = length(world - _7702.xyz);\n    float _7722 = 1.0 - smoothstep(0.5 * _885.fa_ct_b.x, _885.fa_ct_b.x, _7713);\n    if (_7722 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7728 = len;\n    float _7731 = fast::min(_7728, 0.89999997615814208984375 * dist);\n    len = _7731;\n    float _7736 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7713);\n    float _7741 = _7736 + (0.5 * _7731);\n    float3 _7747 = world + (gn * _7736);\n    float _7749 = fa_shadow_noise(_885, gl_FragCoord);\n    float occ = 0.0;\n    float _7810;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7764 = (float(k) + _7749) * 0.083333335816860198974609375;\n        float3 _7772 = _7747 + (l * (_7764 * len));\n        float4 _7778 = float4(_7772, 1.0);\n        float _7783 = dot(_885.fa_ct_vpw, _7778);\n        if (_7783 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7801 = float2(dot(_885.fa_ct_vpx, _7778), dot(_885.fa_ct_vpy, _7778)) / float2(_7783);\n        float _7805 = _7801.x * 0.5;\n        float _7806 = _7805 + 0.5;\n        if (_885.fa_ct_a.y > 0.5)\n        {\n            _7810 = (_7801.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7810 = 0.5 - (_7801.y * 0.5);\n        }\n        bool _7826 = _7806 < 0.0;\n        bool _7833;\n        if (!_7826)\n        {\n            _7833 = _7806 >= 1.0;\n        }\n        else\n        {\n            _7833 = _7826;\n        }\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7810 < 0.0;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7810 >= 1.0;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        if (_7847)\n        {\n            break;\n        }\n        float4 _7871 = fa_screen_tex.read(uint2(clamp(int2(float2(_7806, _7810) * _885.fa_ct_a.zw), int2(0), int2(_885.fa_ct_a.zw) - int2(1))), 0);\n        if (_7871.w < 0.5)\n        {\n            continue;\n        }\n        float _7889 = (dot(_885.fa_ct_fwd.xyz, _7772) + _885.fa_ct_fwd.w) - _7871.x;\n        if ((_7889 > _7736) && (_7889 < _7741))\n        {\n            occ = fast::max(occ, (1.0 - (_7764 * _7764)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7806, 0.5 - _7805), fast::min(_7810, 1.0 - _7810))));\n        }\n    }\n    return 1.0 - (occ * _7722);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2574, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8585 = fa_baked_keep(param, _885, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8585 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _885, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8611 = fa_light_sample_n(param_2, param_3, param_4, _885, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14013 = _8611.color;\n    float _14014 = _8611.attenuation;\n    float _14015 = _8611.shadow;\n    bool _8615 = shadow_always || fa_light_is_area;\n    bool _8622;\n    if (!_8615)\n    {\n        _8622 = _2574.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8622 = _8615;\n    }\n    bool _8631;\n    if (!_8622)\n    {\n        _8631 = dot(seen, _8611.direction) > 0.0;\n    }\n    else\n    {\n        _8631 = _8622;\n    }\n    bool _8640;\n    if (!_8631)\n    {\n        _8640 = dot(coat, _8611.direction) > 0.0;\n    }\n    else\n    {\n        _8640 = _8631;\n    }\n    bool _8647;\n    if (_8640)\n    {\n        _8647 = _8611.type == 0;\n    }\n    else\n    {\n        _8647 = _8640;\n    }\n    if (_8647 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8611.direction;\n        float _8658 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _885, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2574, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14015 = _8658;\n        _14013 *= _8658;\n    }\n    else\n    {\n        bool _8673;\n        if (_8640)\n        {\n            _8673 = _8611.type != 0;\n        }\n        else\n        {\n            _8673 = _8640;\n        }\n        bool _8679;\n        if (_8673)\n        {\n            _8679 = _14014 > 0.0;\n        }\n        else\n        {\n            _8679 = _8673;\n        }\n        if (_8679)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _885);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8611.direction;\n            float _8698 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _885, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2574, fa_shadow_tex, fa_screen_tex);\n            _14015 = _8698;\n            _14013 *= _8698;\n        }\n    }\n    bool _8712;\n    if (_8640)\n    {\n        _8712 = _885.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8712 = _8640;\n    }\n    bool _8718;\n    if (_8712)\n    {\n        _8718 = _14014 > 0.0;\n    }\n    else\n    {\n        _8718 = _8712;\n    }\n    if (_8718)\n    {\n        float _8725;\n        if (_8611.type == 0)\n        {\n            _8725 = 1000000000.0;\n        }\n        else\n        {\n            _8725 = _8611._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8611.direction;\n        float param_18 = _8725;\n        float _8743 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _885, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2574, fa_screen_tex);\n        _14015 *= _8743;\n        _14013 *= _8743;\n    }\n    float _8756 = _14014;\n    float _8757 = _8756 * _8585;\n    _14014 = _8757;\n    float3 _8761 = _14013;\n    float3 _8762 = _8761 * _8585;\n    _14013 = _8762;\n    return LightSample{ _8611.direction, _8762, _8757, _14015, _8611._distance, _8611.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8833 = v - (n * dot(v, n));\n    float3 t = _8833;\n    float _8837 = dot(_8833, _8833);\n    float l2 = _8837;\n    if (_8837 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8847;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8847 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8847 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8847;\n        l2 = dot(_8847, _8847);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9234;\n    if ((j == 0) || (j == 7))\n    {\n        _9234 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 3) || (j == 4))\n        {\n            _9244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9244 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9234 = _9244;\n    }\n    float _9265;\n    if ((j == 1) || (j == 2))\n    {\n        _9265 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9274;\n        if ((j == 5) || (j == 6))\n        {\n            _9274 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9274 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9265 = _9274;\n    }\n    return (pc + (ex * _9234)) + (ey * _9265);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8882 = dot(a, a);\n    float _8886 = dot(b, b);\n    if ((_8882 < 1.0000000195414813782625560981111e-24) || (_8886 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8900 = a * rsqrt(_8882);\n    float3 _8905 = b * rsqrt(_8886);\n    float _8909 = dot(_8900, _8905);\n    float _8912 = abs(_8909);\n    float g = (((((((((((0.0416471660137176513671875 * _8912) - 0.1924748718738555908203125) * _8912) + 0.4179156124591827392578125) * _8912) - 0.616057217121124267578125) * _8912) + 0.777722418308258056640625) * _8912) - 0.999542415142059326171875) * _8912) + 1.570791721343994140625;\n    if (_8909 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8909 * _8909), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8900, _8905) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8969 = a.z > 0.0;\n    bool _8973 = b.z > 0.0;\n    if (_8969 && _8973)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8969 != _8973)\n        {\n            float3 _9008 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9008.z = 0.0;\n            if (_8969)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9008;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9008;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9008;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9008;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9057 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9083 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9109 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9135 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9057;\n    float3 param_1 = _9083;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9083;\n    float3 param_7 = _9109;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9109;\n    float3 param_13 = _9135;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9135;\n    float3 param_19 = _9057;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9303 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9321;\n    for (int k = 0; k < (2 * _9303); k++)\n    {\n        bool _9318 = k >= _9303;\n        if (_9318)\n        {\n            _9321 = k - _9303;\n        }\n        else\n        {\n            _9321 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9303 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9367 = 2 * _9321;\n            int param_4 = _9367 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9367 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9367 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9318));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9415 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9318)\n        {\n            float2 _14339 = sum;\n            _14339.y = _14339.y + _9415;\n            sum = _14339;\n        }\n        else\n        {\n            float2 _14342 = sum;\n            _14342.x = _14342.x + _9415;\n            sum = _14342;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9439 = fa_light_base(param, _885);\n    int param_1 = _9439;\n    int param_2 = _9439 + 1;\n    int param_3 = _9439 + 2;\n    int param_4 = _9439 + 4;\n    float4 _9461 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9439 + 5;\n    float4 _9466 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9439 + 6;\n    float4 _9471 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9472 = _9471.w;\n    float3 _9477 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9479 = _9472 < 1.5;\n    bool _9486;\n    if (_9479)\n    {\n        _9486 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9477) >= 0.0;\n    }\n    else\n    {\n        _9486 = _9479;\n    }\n    if (_9486)\n    {\n        return float3(0.0);\n    }\n    bool _9495 = (_9472 > 0.5) && _9479;\n    float _9499 = _9495 ? 1.0539000034332275390625 : 1.0;\n    float3 _9502 = _9461.xyz;\n    float _9504 = _9461.w;\n    float3 _9510 = _9466.xyz;\n    float _9512 = _9466.w;\n    float3 up = _9510 * (_9512 * _9499);\n    float _9518;\n    if (_9495)\n    {\n        _9518 = (3.1415927410125732421875 * _9504) * _9504;\n    }\n    else\n    {\n        _9518 = (4.0 * _9504) * _9512;\n    }\n    if (_9472 > 1.5)\n    {\n        float3 _9544 = cross(_9502, -_9477);\n        float3 perp = _9544;\n        float _9548 = dot(_9544, _9544);\n        float3 _9551;\n        if (_9548 > 1.0000000133514319600180897396058e-10)\n        {\n            _9551 = perp * rsqrt(_9548);\n        }\n        else\n        {\n            _9551 = _9510;\n        }\n        perp = _9551;\n        up = _9551 * _9512;\n    }\n    float _9572 = fast::max(_9518, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9582 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9582;\n    float3 param_10 = n;\n    float3 param_11 = _9477;\n    float3 param_12 = _9582;\n    float3 param_13 = n;\n    float3 param_14 = _9502 * (_9504 * _9499);\n    float3 param_15 = _9582;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9613 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9613;\n    float2 param_21 = _9613 + float2(64.0, 0.0);\n    float4 _9623 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9472;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9635 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9635.x) + (((f0 * _9623.x) + ((float3(f90) - f0) * _9623.y)) * _9635.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9477, _9477)) + _9572) / _9572) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _885) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7273 = 1.0 / alpha;\n    return ((2.0 + _7273) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7273)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7308 = fast::max(dot(L.nc, l), 0.0);\n    float _7314 = fast::max(dot(L.nc, h), 0.0);\n    float _7323 = ((_7314 * _7314) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7323) * _7323)) * (0.5 / fast::max(mix((2.0 * _7308) * L.coat_ndv, _7308 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7308)) * _7308;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _885, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9672;\n    if (bool(L.sheen_on))\n    {\n        _9672 = L.sheen_scale;\n    }\n    else\n    {\n        _9672 = 1.0;\n    }\n    float3 result = base * (L.keep * _9672);\n    float3 _9685 = fast::normalize(l + v);\n    int param = li;\n    float3 _9696 = fa_light_rgb(param, _885, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9705 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9685), 0.0);\n        float param_3 = _9705;\n        float param_4 = ndv;\n        result += ((L.sheen * _9696) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9705)) * _9705) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9685;\n        float param_8 = fast::max(dot(v, _9685), 0.0);\n        result += (_9696 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7176 = tdh / at;\n    float _7180 = bdh / ab;\n    float _7192 = ((_7176 * _7176) + (_7180 * _7180)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7192) * _7192);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7376 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7380 = fast::max(_7376 * 0.25, 1.0);\n    float _7402 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7406 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7402) * powr(sqrt(fast::max(1.0 - (_7402 * _7402), 0.0)), _7376)) * (_7376 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7406) * powr(sqrt(fast::max(1.0 - (_7406 * _7406), 0.0)), _7380)) * (_7380 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7453 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7466 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7532 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7532) * _7532);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7466 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7453);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7466;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7466 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7453, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7453));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6440 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6443 = _6440.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6443 * _6443, exp2((-9.27999973297119140625) * ndv)) * _6443) + _6440.y)) + _6440.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5875 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5882 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5889 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5895 = dot(bx.xyz, d);\n    float _5899 = dot(by.xyz, d);\n    float _5903 = dot(bz.xyz, d);\n    float _5909;\n    if (_5895 > 9.9999999747524270787835121154785e-07)\n    {\n        _5909 = (1.0 - _5875) / _5895;\n    }\n    else\n    {\n        float _5923;\n        if (_5895 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5923 = ((-1.0) - _5875) / _5895;\n        }\n        else\n        {\n            _5923 = 1000000015047466219876688855040.0;\n        }\n        _5909 = _5923;\n    }\n    float tx = _5909;\n    float _5940;\n    if (_5899 > 9.9999999747524270787835121154785e-07)\n    {\n        _5940 = (1.0 - _5882) / _5899;\n    }\n    else\n    {\n        float _5953;\n        if (_5899 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5953 = ((-1.0) - _5882) / _5899;\n        }\n        else\n        {\n            _5953 = 1000000015047466219876688855040.0;\n        }\n        _5940 = _5953;\n    }\n    float ty = _5940;\n    float _5969;\n    if (_5903 > 9.9999999747524270787835121154785e-07)\n    {\n        _5969 = (1.0 - _5889) / _5903;\n    }\n    else\n    {\n        float _5982;\n        if (_5903 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5982 = ((-1.0) - _5889) / _5903;\n        }\n        else\n        {\n            _5982 = 1000000015047466219876688855040.0;\n        }\n        _5969 = _5982;\n    }\n    float _5994 = tx;\n    float _5997 = (_5994 > 0.0) ? _5994 : 1000000015047466219876688855040.0;\n    tx = _5997;\n    float _5998 = ty;\n    float _6001 = (_5998 > 0.0) ? _5998 : 1000000015047466219876688855040.0;\n    ty = _6001;\n    float _6011 = fast::min(_5997, fast::min(_6001, (_5969 > 0.0) ? _5969 : 1000000015047466219876688855040.0));\n    if (_6011 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6027 = (fa_world_pos + (d * _6011)) - posw.xyz;\n    float3 _6032;\n    if (dot(_6027, _6027) > 1.0000000133514319600180897396058e-10)\n    {\n        _6032 = fast::normalize(_6027);\n    }\n    else\n    {\n        _6032 = d;\n    }\n    return _6032;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5708;\n    if (lv == 0)\n    {\n        _5708 = 0.0;\n    }\n    else\n    {\n        _5708 = res + 2.0;\n    }\n    float _5718;\n    if (lv == 0)\n    {\n        _5718 = 0.0;\n    }\n    else\n    {\n        _5718 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5708, _5718)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5764;\n    if (res > 64.5)\n    {\n        _5764 = 5.0;\n    }\n    else\n    {\n        _5764 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5779 = fast::clamp(rough, 0.0, 1.0) * (_5764 - 1.0);\n    int _5786 = int(fast::min(floor(_5779), _5764 - 2.0));\n    float _5791 = _5779 - float(_5786);\n    float3 param = d;\n    float2 _5795 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5786;\n    float2 param_4 = _5795;\n    float3 _5805 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5791 < 0.00200000009499490261077880859375)\n    {\n        return _5805;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5786 + 1;\n    float2 param_8 = _5795;\n    return mix(_5805, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5791));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _885, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6058 = (1.0 - _885.fa_rpa_tile.w) - _885.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6062 = _6058 > 0.0005000000237487256526947021484375;\n    bool _6068;\n    if (_6062)\n    {\n        _6068 = _885.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6068 = _6062;\n    }\n    if (_6068)\n    {\n        float _6074 = rough * rough;\n        float _6103 = 0.60000002384185791015625 * _6074;\n        outc = mix(mix(_885.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_885.fa_env_horizon.xyz, _885.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6074)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6103, 0.0500000007450580596923828125 + _6103, d.y))), ((_885.fa_env_sky.xyz + _885.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6074 * 0.60000002384185791015625)) * _6058;\n    }\n    float4 _6167;\n    float4 _6188;\n    float4 _6202;\n    float4 _6216;\n    float4 _6230;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _885.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6058;\n        bool _6157;\n        if (_6062)\n        {\n            _6157 = _885.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6157 = _6062;\n        }\n        bool run = _6157;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6167 = _885.fa_rpa_tile;\n            }\n            else\n            {\n                _6167 = _885.fa_rpb_tile;\n            }\n            origin = _6167.xy;\n            res = _6167.z;\n            wgt = _6167.w;\n            run = _6167.w > 0.0;\n            if (t == 1)\n            {\n                _6188 = _885.fa_rpa_pos;\n            }\n            else\n            {\n                _6188 = _885.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6202 = _885.fa_rpa_bx;\n            }\n            else\n            {\n                _6202 = _885.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6216 = _885.fa_rpa_by;\n            }\n            else\n            {\n                _6216 = _885.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6230 = _885.fa_rpa_bz;\n            }\n            else\n            {\n                _6230 = _885.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6188;\n                float4 param_2 = _6202;\n                float4 param_3 = _6216;\n                float4 param_4 = _6230;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_885);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _885, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6996 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6996, _6996) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6996), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7024;\n            if (L.aniso >= 0.0)\n            {\n                _7024 = L.b;\n            }\n            else\n            {\n                _7024 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7024, v), _7024), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7055 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7055.x) + (float3(L.f90) * _7055.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7125 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7125.x) + _7125.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _885, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _885)\n{\n    return fast::max(floor(_885.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _885)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _885).y;\n    }\n    return float2(_885.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _885, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7992 = fa_xm_size(param, _885);\n    int param_1 = k;\n    float2 _7996 = fa_xm_origin(param_1, _885);\n    float2 _8002 = (uv * _7992) - float2(0.5);\n    float2 _8005 = fract(_8002);\n    float2 _8008 = floor(_8002);\n    float2 param_2 = _7992;\n    float2 param_3 = _7996;\n    float2 param_4 = _8008;\n    float2 param_5 = _7992;\n    float2 param_6 = _7996;\n    float2 param_7 = _8008 + float2(1.0, 0.0);\n    float2 param_8 = _7992;\n    float2 param_9 = _7996;\n    float2 param_10 = _8008 + float2(0.0, 1.0);\n    float2 param_11 = _7992;\n    float2 param_12 = _7996;\n    float2 param_13 = _8008 + float2(1.0);\n    float3 _8050 = float3(_8005.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8050), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8050), float3(_8005.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _885, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8069 = fast::max(_885.fa_tr_b.w - 1.0, 0.0);\n    float _8073 = fast::clamp(lod, 0.0, _8069);\n    int _8077 = int(floor(_8073));\n    int param = _8077;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _885, fa_shadow_smp, fa_screen_tex);\n    float _8087 = float(_8077);\n    float _8088 = _8073 - _8087;\n    bool _8090 = _8088 > 0.001000000047497451305389404296875;\n    bool _8097;\n    if (_8090)\n    {\n        _8097 = _8087 < _8069;\n    }\n    else\n    {\n        _8097 = _8090;\n    }\n    if (_8097)\n    {\n        int param_2 = _8077 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _885, fa_shadow_smp, fa_screen_tex), float3(_8088));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _885, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8123 = fa_env_brdf(param, param_1);\n    float3 _8147 = ((float3(1.0) - fast::clamp((f0 * _8123.x) + (float3(f90) * _8123.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8147;\n    float _8153 = fast::max(s.thickness, 0.0);\n    bool _8158 = _8153 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8158)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8153);\n    }\n    bool _8183 = _885.fa_tr_a.w > 1.5;\n    bool _8189;\n    if (_8183)\n    {\n        _8189 = _885.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8189 = _8183;\n    }\n    bool _8196;\n    if (!_8189)\n    {\n        _8196 = _885.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8196 = _8189;\n    }\n    if (_8196)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8211 = float4(fa_world_pos, 1.0);\n    float _8216 = dot(_885.fa_ct_vpw, _8211);\n    float2 uv0 = float2(0.5);\n    if (_8216 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8234 = float2(dot(_885.fa_ct_vpx, _8211), dot(_885.fa_ct_vpy, _8211)) / float2(_8216);\n        float _8242;\n        if (_885.fa_ct_a.y > 0.5)\n        {\n            _8242 = (_8234.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8242 = 0.5 - (_8234.y * 0.5);\n        }\n        uv0 = float2((_8234.x * 0.5) + 0.5, _8242);\n    }\n    if (_885.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8263 = fa_xm_size(param_2, _885);\n        float2 _8271 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8263);\n        if (fa_screen_tex.read(uint2(int2(_8271)), 0).w > 0.5)\n        {\n            int _8291 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8314 = abs(dx) > _8291;\n                    bool _8322;\n                    if (!_8314)\n                    {\n                        _8322 = abs(dy) > _8291;\n                    }\n                    else\n                    {\n                        _8322 = _8314;\n                    }\n                    if (_8322)\n                    {\n                        continue;\n                    }\n                    float4 _8343 = fa_screen_tex.read(uint2(int2(fast::clamp(_8271 + float2(float(dx), float(dy)), float2(0.0), _8263 - float2(1.0)))), 0);\n                    if (_8343.w > 0.5)\n                    {\n                        acc += _8343.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8147 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8158)\n    {\n        float4 _8391 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8153), 1.0);\n        float _8396 = dot(_885.fa_ct_vpw, _8391);\n        uv = float2(0.5);\n        if (_8396 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8413 = float2(dot(_885.fa_ct_vpx, _8391), dot(_885.fa_ct_vpy, _8391)) / float2(_8396);\n            float _8421;\n            if (_885.fa_ct_a.y > 0.5)\n            {\n                _8421 = (_8413.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8421 = 0.5 - (_8413.y * 0.5);\n            }\n            uv = float2((_8413.x * 0.5) + 0.5, _8421);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_885.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _885, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2574)\n{\n    if (_2574.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2574.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4858 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4861;\n            if (_4858 == 0)\n            {\n                _4861 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4869;\n                if (_4858 == 1)\n                {\n                    _4869 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4877;\n                    if (_4858 == 2)\n                    {\n                        _4877 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4885;\n                        if (_4858 == 3)\n                        {\n                            _4885 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4885 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4858 == 4));\n                        }\n                        _4877 = _4885;\n                    }\n                    _4869 = _4877;\n                }\n                _4861 = _4869;\n            }\n            paint = mix(_4861, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4917 = int(_2574.fa_shadow_cfg.x + 0.5);\n    float _4927 = dot(world - _2574.fa_shadow_eye.xyz, _2574.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4930 = _4917 > 0;\n    bool _4939;\n    if (_4930)\n    {\n        int param = _4917 - 1;\n        _4939 = _4927 <= fa_shadow_split_at(param, _2574);\n    }\n    else\n    {\n        _4939 = _4930;\n    }\n    if (_4939)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4943 = _4917 > 1;\n        bool _4950;\n        if (_4943)\n        {\n            _4950 = _4927 > _2574.fa_shadow_split.x;\n        }\n        else\n        {\n            _4950 = _4943;\n        }\n        if (_4950)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4954 = _4917 > 2;\n        bool _4961;\n        if (_4954)\n        {\n            _4961 = _4927 > _2574.fa_shadow_split.y;\n        }\n        else\n        {\n            _4961 = _4954;\n        }\n        if (_4961)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4965 = _4917 > 3;\n        bool _4972;\n        if (_4965)\n        {\n            _4972 = _4927 > _2574.fa_shadow_split.z;\n        }\n        else\n        {\n            _4972 = _4965;\n        }\n        if (_4972)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10243 = int2(frag) & int2(3);\n    int _10246 = _10243.x;\n    int _10249 = _10243.y;\n    int _10250 = _10249 & 1;\n    int _10263 = _10249 >> 1;\n    return (float((4 * ((2 * ((_10246 & 1) ^ _10250)) + _10250)) + ((2 * ((_10246 >> 1) ^ _10263)) + _10263)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _885, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10286 = _885.fa_retro.z > 0.5;\n    if (_10286)\n    {\n        float3 param = c;\n        float3 _10291 = fa_linear_to_srgb(param);\n        c = _10291;\n    }\n    float _10296 = exp2(_885.fa_retro.x) - 1.0;\n    float _10301;\n    if (_885.fa_retro.y > 0.5)\n    {\n        float _10311;\n        if (gl_FragCoord.x >= _885.fa_stereo_px.x)\n        {\n            _10311 = _885.fa_stereo_px.x;\n        }\n        else\n        {\n            _10311 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10311, 0.0);\n        _10301 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10301 = 0.5;\n    }\n    c = floor((c * _10296) + float3(_10301)) / float3(_10296);\n    if (_10286)\n    {\n        float3 param_2 = c;\n        float3 _10341 = fa_srgb_to_linear(param_2);\n        c = _10341;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _885 [[buffer(1)]], constant fa_material& _9773 [[buffer(5)]], constant fa_shadows& _2574 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13534 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13534 = -_13534;\n    }\n    float2 param = in.fa_uv;\n    float2 _12640 = fa_retro_uv(param, _885, gl_FragCoord);\n    bool _12647 = _885.fa_stereo_px.x > 0.0;\n    bool _12655;\n    if (_12647)\n    {\n        _12655 = gl_FragCoord.x >= _885.fa_stereo_px.x;\n    }\n    else\n    {\n        _12655 = _12647;\n    }\n    float4 _12656;\n    if (_12655)\n    {\n        _12656 = _885.fa_camera_pos_r;\n    }\n    else\n    {\n        _12656 = _885.fa_camera_pos;\n    }\n    float3 _12668 = fast::normalize(_12656.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _885, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13534, in.fa_world_tangent, _12640, in.fa_vertex_color, _12668, short(gl_FrontFacing) };\n    Surface _12676 = fa_standard_surface(param_2, _885, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13565 = _12676.albedo;\n    float _13566 = _12676.alpha;\n    float3 _13567 = _12676.normal;\n    float _13568 = _12676.metallic;\n    float _13569 = _12676.roughness;\n    float _13570 = _12676.occlusion;\n    float3 _13571 = _12676.emission;\n    float _13572 = _12676.clearcoat;\n    float _13573 = _12676.clearcoat_roughness;\n    float3 _13574 = _12676.sheen_color;\n    float _13575 = _12676.sheen_roughness;\n    float _13576 = _12676.anisotropy;\n    float _13577 = _12676.anisotropy_rotation;\n    float _13578 = _12676.specular;\n    float _13579 = _12676.ior;\n    float3 _13580 = _12676.specular_color;\n    float _13581 = _12676.transmission;\n    float _13582 = _12676.thickness;\n    float3 _13583 = _12676.attenuation_color;\n    float _13584 = _12676.attenuation_distance;\n    float _13585 = _12676.hair;\n    float _13586 = _12676.hair_shift;\n    float _13587 = _12676.hair_secondary_shift;\n    float3 _13588 = _12676.hair_secondary_color;\n    float _13589 = _12676.hair_wrap;\n    float2 _13590 = _12676.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13534, in.fa_world_tangent, _12640, in.fa_vertex_color, _12668, short(gl_FrontFacing) };\n    Surface param_4 = _12676;\n    surface(param_3, param_4, tint, _9773);\n    _13565 = param_4.albedo;\n    _13566 = param_4.alpha;\n    _13567 = param_4.normal;\n    _13568 = param_4.metallic;\n    _13569 = param_4.roughness;\n    _13570 = param_4.occlusion;\n    _13571 = param_4.emission;\n    _13572 = param_4.clearcoat;\n    _13573 = param_4.clearcoat_roughness;\n    _13574 = param_4.sheen_color;\n    _13575 = param_4.sheen_roughness;\n    _13576 = param_4.anisotropy;\n    _13577 = param_4.anisotropy_rotation;\n    _13578 = param_4.specular;\n    _13579 = param_4.ior;\n    _13580 = param_4.specular_color;\n    _13581 = param_4.transmission;\n    _13582 = param_4.thickness;\n    _13583 = param_4.attenuation_color;\n    _13584 = param_4.attenuation_distance;\n    _13585 = param_4.hair;\n    _13586 = param_4.hair_shift;\n    _13587 = param_4.hair_secondary_shift;\n    _13588 = param_4.hair_secondary_color;\n    _13589 = param_4.hair_wrap;\n    _13590 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13534;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _885, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13565 = param_7;\n    _13567 = param_8;\n    if (_885.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590 };\n        float3 param_10 = _13534;\n        fa_apply_weather(param_9, param_10, fa_footprint, _885, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13565 = param_9.albedo;\n        _13566 = param_9.alpha;\n        _13567 = param_9.normal;\n        _13568 = param_9.metallic;\n        _13569 = param_9.roughness;\n        _13570 = param_9.occlusion;\n        _13571 = param_9.emission;\n        _13572 = param_9.clearcoat;\n        _13573 = param_9.clearcoat_roughness;\n        _13574 = param_9.sheen_color;\n        _13575 = param_9.sheen_roughness;\n        _13576 = param_9.anisotropy;\n        _13577 = param_9.anisotropy_rotation;\n        _13578 = param_9.specular;\n        _13579 = param_9.ior;\n        _13580 = param_9.specular_color;\n        _13581 = param_9.transmission;\n        _13582 = param_9.thickness;\n        _13583 = param_9.attenuation_color;\n        _13584 = param_9.attenuation_distance;\n        _13585 = param_9.hair;\n        _13586 = param_9.hair_shift;\n        _13587 = param_9.hair_secondary_shift;\n        _13588 = param_9.hair_secondary_color;\n        _13589 = param_9.hair_wrap;\n        _13590 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_885.fa_emissive.w > 0.5)\n    {\n        result = _13565;\n    }\n    else\n    {\n        float3 _12728 = fast::normalize(_13567);\n        float _12735 = fast::clamp(_13568, 0.0, 1.0);\n        float _12739 = fast::clamp(_13569, 0.0500000007450580596923828125, 1.0);\n        float _12743 = _12739 * _12739;\n        float _12747 = _12743 * _12743;\n        float _12752 = fast::max(dot(_12728, _12668), 9.9999997473787516355514526367188e-05);\n        float _12758 = 1.0 - _12735;\n        float _12759 = fast::clamp(_13581, 0.0, 1.0) * _12758;\n        float3 _12768 = (_13565 * _12758) * (1.0 - _12759);\n        float3 _12775 = mix(float3(0.039999999105930328369140625), _13565, float3(_12735));\n        float3 f0 = _12775;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _13534, in.fa_world_tangent, _12640, in.fa_vertex_color, _12668, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590 };\n        float3 param_13 = _12728;\n        float3 param_14 = _12668;\n        float param_15 = _12735;\n        float param_16 = _12739;\n        float3 param_17 = _12775;\n        FaLayers _12791 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _12728;\n        float3 lit = (fa_indirect_diffuse(param_18, _885, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12768) * _13570;\n        if (_12791.on)\n        {\n            lit *= _12791.base_scale;\n        }\n        int _12813 = fa_cl_ndir + fa_cl_local;\n        float3 _12866;\n        float _12937;\n        for (int ln = 0; ln < _12813; ln++)\n        {\n            int param_19 = ln;\n            int _12826 = fa_cl_light(param_19, _885, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _12826;\n            if (fa_baked_keep(param_20, _885, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _13534;\n            bool _12839 = _885.fa_leaf_a.x > 0.0;\n            bool _12846;\n            if (_12839)\n            {\n                int param_21 = _12826;\n                _12846 = fa_light_type(param_21, _885, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _12846 = _12839;\n            }\n            if (_12846)\n            {\n                int param_22 = _12826;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _13534;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _885, fa_light_tex, fa_shadow_smp);\n            }\n            bool _12865;\n            if (_12791.on)\n            {\n                _12865 = _12791.coat > 0.0;\n            }\n            else\n            {\n                _12865 = _12791.on;\n            }\n            if (_12865)\n            {\n                _12866 = _12791.nc;\n            }\n            else\n            {\n                _12866 = _12728;\n            }\n            bool _12886;\n            if (!_12839)\n            {\n                _12886 = _12791.on && _12791.hair_on;\n            }\n            else\n            {\n                _12886 = _12839;\n            }\n            int param_25 = _12826;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _12728;\n            float3 param_29 = _12866;\n            bool param_30 = _12886;\n            LightSample _12901 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _885, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2574, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _12908 = dot(_12728, _12901.direction);\n            float _12909 = fast::max(_12908, 0.0);\n            float _12915 = _12901.attenuation * _12901.shadow;\n            float3 _12920 = fast::normalize(_12901.direction + _12668);\n            float _12925 = fast::max(dot(_12728, _12920), 0.0);\n            float _12930 = fast::max(dot(_12668, _12920), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12791.on)\n                {\n                    _12937 = _12791.f90;\n                }\n                else\n                {\n                    _12937 = 1.0;\n                }\n                int param_31 = _12826;\n                float3 param_32 = in.fa_world_pos;\n                float3 param_33 = _12728;\n                float3 param_34 = _12668;\n                float3 param_35 = _12768;\n                float3 param_36 = f0;\n                float param_37 = _12937;\n                float param_38 = _12739;\n                float param_39 = _12752;\n                float param_40 = _12915;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, _885, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_12791.on)\n                {\n                    FaLayers param_41 = _12791;\n                    float3 param_42 = area;\n                    int param_43 = _12826;\n                    float3 param_44 = _12728;\n                    float3 param_45 = _12668;\n                    float3 param_46 = _12901.direction;\n                    float param_47 = _12752;\n                    float param_48 = _12915;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, _885, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12791.on)\n                {\n                    FaLayers param_49 = _12791;\n                    float3 param_50 = _12768;\n                    float3 param_51 = f0;\n                    float3 param_52 = _12728;\n                    float3 param_53 = _12668;\n                    float3 param_54 = _12901.direction;\n                    float3 param_55 = _12920;\n                    float param_56 = _12909;\n                    float param_57 = _12752;\n                    float param_58 = _12925;\n                    float param_59 = _12930;\n                    float param_60 = _12743;\n                    float param_61 = _12747;\n                    int param_62 = _12826;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62, _885, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12915));\n                }\n                else\n                {\n                    float _13039 = ((_12925 * _12925) * (_12747 - 1.0)) + 1.0;\n                    int param_63 = _12826;\n                    lit += (((_12768 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12930, 5.0))) * (((_12747 / ((3.1415927410125732421875 * _13039) * _13039)) * (0.5 / fast::max(mix((2.0 * _12909) * _12752, _12909 + _12752, _12743), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12909))) * (fa_light_rgb(param_63, _885, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12909 * _12915));\n                }\n            }\n            if (_12839 && (!fa_light_is_area))\n            {\n                float _13107 = fast::clamp(-_12908, 0.0, 1.0);\n                if (_13107 > 0.0)\n                {\n                    int param_64 = _12826;\n                    lit += (((_12768 * _885.fa_leaf_b.xyz) * (fa_light_rgb(param_64, _885, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12915 * _13107) * powr(fast::clamp(dot(_12668, -_12901.direction), 9.9999997473787516355514526367188e-05, 1.0), _885.fa_leaf_a.y)) * _885.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _12791;\n        float3 param_66 = _12728;\n        float3 param_67 = _12668;\n        float3 param_68 = f0;\n        float param_69 = _12739;\n        float param_70 = _13570;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70, _885, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_12759 > 0.0)\n        {\n            float _13168;\n            if (_12791.on)\n            {\n                _13168 = _12791.f90;\n            }\n            else\n            {\n                _13168 = 1.0;\n            }\n            float _13176;\n            if (_12791.on)\n            {\n                _13176 = _12791.base_scale;\n            }\n            else\n            {\n                _13176 = 1.0;\n            }\n            Surface param_71 = Surface{ _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590 };\n            float3 param_72 = _12728;\n            float3 param_73 = _12668;\n            float param_74 = _12739;\n            float3 param_75 = f0;\n            float param_76 = _13168;\n            float param_77 = _13176;\n            float param_78 = _12759;\n            float param_79 = fa_tr_blend;\n            float3 _13200 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, _885, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_79;\n            lit += _13200;\n        }\n        result = lit;\n    }\n    float3 _13207 = result;\n    float3 _13208 = _13207 + _13571;\n    result = _13208;\n    float3 param_80 = _13208;\n    float3 param_81 = in.fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81, fa_vsm_level, fa_vsm_fresh, _2574);\n    bool _13217 = _885.fa_fog.w > 0.0;\n    bool _13224;\n    if (!_13217)\n    {\n        _13224 = _885.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13224 = _13217;\n    }\n    if (_13224)\n    {\n        bool _13240;\n        if (_12647)\n        {\n            _13240 = gl_FragCoord.x >= _885.fa_stereo_px.x;\n        }\n        else\n        {\n            _13240 = _12647;\n        }\n        float4 _13241;\n        if (_13240)\n        {\n            _13241 = _885.fa_camera_pos_r;\n        }\n        else\n        {\n            _13241 = _885.fa_camera_pos;\n        }\n        float3 _13251 = in.fa_world_pos - _13241.xyz;\n        float _13257 = dot(_13251, _885.fa_fog_c.xyz);\n        bool _13261 = _885.fa_fog_c.w > 0.5;\n        float _13262;\n        if (_13261)\n        {\n            _13262 = _13257;\n        }\n        else\n        {\n            _13262 = length(_13251);\n        }\n        float _13274 = _13262 - _885.fa_fog_b.x;\n        if (_13274 > 0.0)\n        {\n            float _13283 = _885.fa_fog.w * _13274;\n            float tau = _13283 * _13283;\n            if (_885.fa_fog_b.y > 0.0)\n            {\n                float _13299;\n                if (_13261)\n                {\n                    _13299 = in.fa_world_pos.y - (_885.fa_fog_c.y * _13257);\n                }\n                else\n                {\n                    bool _13319;\n                    if (_12647)\n                    {\n                        _13319 = gl_FragCoord.x >= _885.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13319 = _12647;\n                    }\n                    float4 _13320;\n                    if (_13319)\n                    {\n                        _13320 = _885.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13320 = _885.fa_camera_pos;\n                    }\n                    _13299 = _13320.y;\n                }\n                float _13339 = mix(_13299, in.fa_world_pos.y, fast::clamp(_885.fa_fog_b.x / _13262, 0.0, 1.0));\n                float _13343 = in.fa_world_pos.y - _13339;\n                float _13348 = _13339 - _885.fa_fog_b.z;\n                float _13353 = in.fa_world_pos.y - _885.fa_fog_b.z;\n                bool _13356 = _13348 <= 0.0;\n                bool _13357 = !_13356;\n                bool _13363;\n                if (_13357)\n                {\n                    _13363 = _885.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13363 = _13356;\n                }\n                float _13364;\n                if (_13363)\n                {\n                    _13364 = _885.fa_fog_b.y;\n                }\n                else\n                {\n                    _13364 = _885.fa_fog_b.y * exp(-fast::min(_885.fa_fog_b.w * _13348, 80.0));\n                }\n                bool _13391;\n                if (_13357)\n                {\n                    _13391 = _885.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13391 = _13356;\n                }\n                float _13392;\n                if (_13391)\n                {\n                    _13392 = _885.fa_fog_b.y * _13348;\n                }\n                else\n                {\n                    _13392 = (_885.fa_fog_b.y * (1.0 - exp(-fast::min(_885.fa_fog_b.w * _13348, 80.0)))) / _885.fa_fog_b.w;\n                }\n                bool _13417 = _13353 <= 0.0;\n                bool _13424;\n                if (!_13417)\n                {\n                    _13424 = _885.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13424 = _13417;\n                }\n                float _13425;\n                if (_13424)\n                {\n                    _13425 = _885.fa_fog_b.y * _13353;\n                }\n                else\n                {\n                    _13425 = (_885.fa_fog_b.y * (1.0 - exp(-fast::min(_885.fa_fog_b.w * _13353, 80.0)))) / _885.fa_fog_b.w;\n                }\n                float _13452;\n                if (abs(_13343) < 0.001000000047497451305389404296875)\n                {\n                    _13452 = _13364;\n                }\n                else\n                {\n                    _13452 = (_13425 - _13392) / _13343;\n                }\n                tau += (_13274 * fast::max(_13452, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_885.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13262 - _885.fa_retro_b.x) / fast::max(_885.fa_retro_b.y - _885.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _885.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13505 = 1.0 - fa_tr_blend;\n        result /= float3(_13505);\n        _13566 *= _13505;\n    }\n    if (_885.fa_retro.x > 0.0)\n    {\n        float3 param_82 = result;\n        float3 _13522 = fa_retro_depth(param_82, _885, gl_FragCoord);\n        result = _13522;\n    }\n    out.fa_frag_color = float4(result, _13566);\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2574",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9773",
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _197 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_197 >> 16) & 255), float((_197 >> 8) & 255), float(_197 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _89)\n{\n    return _89.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _98 = _89.fa_stereo.x > 0.5;\n    bool _108;\n    if (_98)\n    {\n        _108 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _108 = _98;\n    }\n    float4x4 _110;\n    if (_108)\n    {\n        _110 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _110 = _89.fa_view_proj;\n    }\n    return _110;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _126 = _89.fa_retro.x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _146 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _147 = p;\n        float _150 = p.w;\n        float _161 = p.w;\n        float2 _162 = (floor(((_147.xy / float2(_150)) * _146) + float2(0.5)) / _146) * _161;\n        p.x = _162.x;\n        p.y = _162.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _174;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _174 = uv * p.w;\n    }\n    else\n    {\n        _174 = uv;\n    }\n    return _174;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, thread float& raise, constant fa_vel_params& _393, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _397;\n    if (has_prev)\n    {\n        _397 = _393.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _397 = has_prev;\n    }\n    fa_vtime = fa_time_now(_89);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _412 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float3 _678 = _412.world_pos;\n    float2 _681 = _412.uv;\n    VertexData param_6 = _412;\n    vertex0(param_6, raise);\n    _678 = param_6.world_pos;\n    _681 = param_6.uv;\n    float4 _426 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _444 = fa_view_proj_eye(_89, gl_InstanceIndex) * _426;\n    float4 clip = _444;\n    float4 param_7 = _444;\n    float4 _450 = fa_retro_snap(param_7, _89);\n    clip = _450;\n    float2 param_8 = _681;\n    float4 param_9 = _450;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    fa_pre_depth = -(_89.fa_light_vp * float4(_678, 1.0)).z;\n    fa_pre_r0 = float3(_89.fa_light_vp[0].x, _89.fa_light_vp[1].x, _89.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_89.fa_light_vp[0].y, _89.fa_light_vp[1].y, _89.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_89.fa_light_vp[0].z, _89.fa_light_vp[1].z, _89.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_397)\n    {\n        fa_vtime.x = _393.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _89);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_393.fa_vel_vp * _426).xyw);\n        fa_vel_prev = float3((_393.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_vel_params& _393 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _89, gl_InstanceIndex, raise, _393, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _687, thread float4& gl_FragCoord)\n{\n    float2 _692;\n    if (_687.fa_retro_b.z > 0.5)\n    {\n        _692 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _692 = uv;\n    }\n    return _692;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _223;\n    if (info.x < 0.0)\n    {\n        _223 = (-1.0) - info.x;\n    }\n    else\n    {\n        _223 = info.x;\n    }\n    int _235 = int(_223);\n    int param = _235 + (level0 >> 1);\n    float4 _242 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _247;\n    if ((level0 & 1) == 0)\n    {\n        _247 = _242.xy;\n    }\n    else\n    {\n        _247 = _242.zw;\n    }\n    float2 _266 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _269 = fract(uv);\n    float2 _284 = fast::min(floor((_269 * _266) * float2(0.0078125)), ceil(_266 * float2(0.0078125)) - float2(1.0));\n    int _300 = (int(_247.x) + (int(_284.y) * int(_247.y))) + int(_284.x);\n    int param_1 = (_235 + 8) + (_300 >> 2);\n    float4 _309 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _313 = _300 & 3;\n    float _317;\n    if (_313 == 0)\n    {\n        _317 = _309.x;\n    }\n    else\n    {\n        float _325;\n        if (_313 == 1)\n        {\n            _325 = _309.y;\n        }\n        else\n        {\n            float _333;\n            if (_313 == 2)\n            {\n                _333 = _309.z;\n            }\n            else\n            {\n                _333 = _309.w;\n            }\n            _325 = _333;\n        }\n        _317 = _325;\n    }\n    float _347 = fast::max(_317 - 1.0, 0.0);\n    float _352 = floor(_347 * 0.000244140625);\n    float _357 = _347 - (_352 * 4096.0);\n    float _362 = floor(_357 * 0.015625);\n    float2 _378 = fast::max(floor(info.yz * exp2(-_352)), float2(1.0));\n    return float4((((float2(_357 - (_362 * 64.0), _362) * 136.0) + float2(4.0)) + fast::clamp((_269 * _378) - (fast::min(floor(_284 * exp2(float(level0) - _352)), ceil(_378 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _378 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _435 = dx * info.yz;\n    float2 _440 = dy * info.yz;\n    float _444 = dot(_435, _435);\n    float _448 = dot(_440, _440);\n    float _470 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _481 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_444, _448), fast::max(_444, _448) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _470);\n    float _484 = floor(_481);\n    weight = _481 - _484;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_484);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_484 + 1.0, _470));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _511 = dx * tap.zw;\n    float2 _516 = dy * tap.zw;\n    float _524 = fast::max(length(_511), length(_516)) * side;\n    float _528;\n    if (_524 > 4.0)\n    {\n        _528 = 4.0 / _524;\n    }\n    else\n    {\n        _528 = 1.0;\n    }\n    return float4(_511 * _528, _516 * _528);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _570 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _576 = fast::min(_570, float2(128.0) - _570);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_576.x, _576.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _669 = fa_linear_to_srgb(param);\n        c = _669;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _677 = fa_srgb_to_linear(param_1);\n            c = _677;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _109;\n    if (bool(i.front_facing))\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = fast::normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = fast::normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (bool(i.front_facing))\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _687, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _718 = dfdx(i.uv);\n    float2 _722 = dfdy(i.uv);\n    float4 base_t;\n    if (_687.fa_vt[0].z > 0.5)\n    {\n        float4 param = _687.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _718;\n        float2 param_3 = _722;\n        float param_4 = _687.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _718;\n        float2 param_9 = _722;\n        float4 param_10 = param_5;\n        float param_11 = _687.fa_vt[0].w;\n        float4 _764 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _718;\n        float2 param_13 = _722;\n        float4 param_14 = param_6;\n        float param_15 = _687.fa_vt[0].w;\n        float4 _775 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_764.xy, _764.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_775.xy, _775.zw)), float4(param_7));\n        if (_687.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _687.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_687.fa_env_horizon.w));\n    }\n    float param_19 = _687.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _834 = fa_tex_fix(param_21, param_22);\n    float4 _1936 = base_t;\n    _1936.x = _834.x;\n    _1936.y = _834.y;\n    _1936.z = _834.z;\n    base_t = _1936;\n    float4 _849 = (_1936 * _687.fa_base_color) * i.vertex_color;\n    float3 _1868 = i.world_normal;\n    float2 _1891 = float2(0.0);\n    if (_687.fa_maps.z > 0.5)\n    {\n        float2 _871 = dfdx(i.uv);\n        float2 _875 = dfdy(i.uv);\n        float4 normal_t;\n        if (_687.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _687.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _871;\n            float2 param_26 = _875;\n            float param_27 = _687.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _871;\n            float2 param_32 = _875;\n            float4 param_33 = param_28;\n            float param_34 = _687.fa_vt[1].w;\n            float4 _914 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _871;\n            float2 param_36 = _875;\n            float4 param_37 = param_29;\n            float param_38 = _687.fa_vt[1].w;\n            float4 _925 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_914.xy, _914.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_925.xy, _925.zw)), float4(param_30));\n            if (_687.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _687.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_687.fa_env_horizon.w));\n        }\n        float param_42 = _687.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _984 = fa_tex_fix(param_44, param_45);\n        float3 m = (_984 * 2.0) - float3(1.0);\n        bool _991 = _687.fa_layers_f.w > 0.5;\n        bool _998;\n        if (_991)\n        {\n            _998 = _687.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _998 = _991;\n        }\n        if (_998)\n        {\n            _1891 = m.xy;\n        }\n        else\n        {\n            float3 _1007 = m;\n            float2 _1009 = _1007.xy * _687.fa_maps.x;\n            float3 _1945 = _1007;\n            _1945.x = _1009.x;\n            _1945.y = _1009.y;\n            m = _1945;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1945;\n            _1868 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1023 = dfdx(i.uv);\n    float2 _1027 = dfdy(i.uv);\n    float4 mrt;\n    if (_687.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _687.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1023;\n        float2 param_51 = _1027;\n        float param_52 = _687.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1023;\n        float2 param_57 = _1027;\n        float4 param_58 = param_53;\n        float param_59 = _687.fa_vt[2].w;\n        float4 _1066 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1023;\n        float2 param_61 = _1027;\n        float4 param_62 = param_54;\n        float param_63 = _687.fa_vt[2].w;\n        float4 _1077 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1066.xy, _1066.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1077.xy, _1077.zw)), float4(param_55));\n        if (_687.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _687.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_687.fa_env_horizon.w));\n    }\n    float param_67 = _687.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1135 = fa_tex_fix(param_69, param_70);\n    float4 _1949 = mrt;\n    _1949.x = _1135.x;\n    _1949.y = _1135.y;\n    _1949.z = _1135.z;\n    mrt = _1949;\n    float2 _1161 = dfdx(i.uv);\n    float2 _1165 = dfdy(i.uv);\n    float4 occ_t;\n    if (_687.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _687.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1161;\n        float2 param_74 = _1165;\n        float param_75 = _687.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1161;\n        float2 param_80 = _1165;\n        float4 param_81 = param_76;\n        float param_82 = _687.fa_vt[3].w;\n        float4 _1204 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1161;\n        float2 param_84 = _1165;\n        float4 param_85 = param_77;\n        float param_86 = _687.fa_vt[3].w;\n        float4 _1215 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1204.xy, _1204.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1215.xy, _1215.zw)), float4(param_78));\n        if (_687.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _687.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_687.fa_env_horizon.w));\n    }\n    float param_90 = _687.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1275 = fa_tex_fix(param_92, param_93);\n    float2 _1287 = dfdx(i.uv);\n    float2 _1291 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_687.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _687.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1287;\n        float2 param_97 = _1291;\n        float param_98 = _687.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1287;\n        float2 param_103 = _1291;\n        float4 param_104 = param_99;\n        float param_105 = _687.fa_vt[4].w;\n        float4 _1330 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1287;\n        float2 param_107 = _1291;\n        float4 param_108 = param_100;\n        float param_109 = _687.fa_vt[4].w;\n        float4 _1341 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1330.xy, _1330.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1341.xy, _1341.zw)), float4(param_101));\n        if (_687.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _687.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_687.fa_env_horizon.w));\n    }\n    float param_113 = _687.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1405 = fa_tex_fix(param_115, param_116);\n    float _1873 = _687.fa_layers_a.x;\n    float _1874 = _687.fa_layers_a.y;\n    float _1877 = _687.fa_layers_a.z;\n    float _1876 = _687.fa_layers_b.w;\n    float _1879 = _687.fa_layers_c.x;\n    if (_687.fa_layers_c.z > 0.5)\n    {\n        if (mod(_687.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1873 *= _1275.y;\n            _1874 *= _1275.z;\n            _1876 *= occ_t.w;\n        }\n        if (_687.fa_layers_c.z > 1.5)\n        {\n            _1877 *= mrt.x;\n            _1879 *= mrt.w;\n        }\n    }\n    return Surface{ _849.xyz, _849.w, _1868, fast::clamp(_687.fa_pbr.x * _1135.z, 0.0, 1.0), fast::clamp(_687.fa_pbr.y * _1135.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_687.fa_maps.y * (_1275.x - 1.0)), _687.fa_emissive.xyz + (_687.fa_model_emissive.xyz * _1405), _1873, _1874, _687.fa_layers_b.xyz, _1876, _1877, _687.fa_layers_a.w, _1879, _687.fa_layers_c.y, _687.fa_layers_d.xyz, _687.fa_tr_a.x, _687.fa_tr_a.y, _687.fa_tr_b.xyz, _687.fa_tr_a.z, _687.fa_layers_e.x, _687.fa_layers_e.y, _687.fa_layers_e.z, _687.fa_layers_f.xyz, _687.fa_layers_e.w, _1891 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _187)\n{\n    s.emission += ((tint.xyz * tint.w) * _187.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _687 [[buffer(1)]], constant fa_material& _187 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1739 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1739 = -_1739;\n    }\n    float2 param = in.fa_uv;\n    float2 _1573 = fa_retro_uv(param, _687, gl_FragCoord);\n    bool _1581 = _687.fa_stereo_px.x > 0.0;\n    bool _1589;\n    if (_1581)\n    {\n        _1589 = gl_FragCoord.x >= _687.fa_stereo_px.x;\n    }\n    else\n    {\n        _1589 = _1581;\n    }\n    float4 _1590;\n    if (_1589)\n    {\n        _1590 = _687.fa_camera_pos_r;\n    }\n    else\n    {\n        _1590 = _687.fa_camera_pos;\n    }\n    float3 _1603 = fast::normalize(_1590.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1739, in.fa_world_tangent, _1573, in.fa_vertex_color, _1603, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1739, in.fa_world_tangent, _1573, in.fa_vertex_color, _1603, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _687, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _187);\n    float3 _1618 = fast::normalize(param_3.normal);\n    float3 _1633 = fast::normalize(float3(dot(in.fa_pre_r0, _1618), dot(in.fa_pre_r1, _1618), dot(in.fa_pre_r2, _1618)));\n    float _1645 = _1633.z;\n    float2 e = _1633.xy / float2((abs(_1633.x) + abs(_1633.y)) + abs(_1645));\n    if (_1645 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1688 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1695;\n    if (_1688)\n    {\n        _1695 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1695 = _1688;\n    }\n    if (_1695)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_187",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
