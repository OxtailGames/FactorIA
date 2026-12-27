{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _6564 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _890, thread float4& gl_FragCoord)\n{\n    float2 _9819;\n    if (_890.fa_retro_b.z > 0.5)\n    {\n        _9819 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9819 = uv;\n    }\n    return _9819;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1849 = _890.fa_cl_info.x < 0.0;\n    bool _1856;\n    if (!_1849)\n    {\n        _1856 = _890.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1856 = _1849;\n    }\n    bool _1864;\n    if (!_1856)\n    {\n        _1864 = _890.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1864 = _1856;\n    }\n    bool _1871;\n    if (!_1864)\n    {\n        _1871 = _890.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1871 = _1864;\n    }\n    bool _1878;\n    if (!_1871)\n    {\n        _1878 = _890.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1878 = _1871;\n    }\n    if (_1878)\n    {\n        return float4(0.0);\n    }\n    float4 _1888 = float4(world_pos, 1.0);\n    float _1894 = dot(_890.fa_cl_vpw, _1888);\n    if (!(_1894 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1916 = float2(dot(_890.fa_cl_vpx, _1888), dot(_890.fa_cl_vpy, _1888)) / float2(_1894);\n    int _1920 = int(_890.fa_cl_grid.x);\n    int _1924 = int(_890.fa_cl_grid.y);\n    int param = (int(_890.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_890.fa_cl_fwd.xyz, world_pos) + _890.fa_cl_fwd.w, _890.fa_cl_grid.w) / _890.fa_cl_grid.w) * _890.fa_cl_grid.z)), 0, int(_890.fa_cl_info.y) - 1) * _1924) + clamp(int(floor(((_1916.y * 0.5) + 0.5) * _890.fa_cl_grid.y)), 0, _1924 - 1)) * _1920)) + clamp(int(floor(((_1916.x * 0.5) + 0.5) * _890.fa_cl_grid.x)), 0, _1920 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2000 = fa_cluster_texel(param, _890, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2000.x), int(_2000.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8509 = dot(_890.fa_ct_fwd.xyz, world_pos) + _890.fa_ct_fwd.w;\n    float _8512 = fwidth(_8509);\n    bool _8515 = _890.fa_ct_b.y > 0.5;\n    bool _8522;\n    if (!_8515)\n    {\n        _8522 = _890.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8522 = _8515;\n    }\n    if (_8522)\n    {\n        fa_rt_slope = fast::min(1.5 * _8512, 0.100000001490116119384765625 * _8509);\n    }\n    fa_cl_ndir = int(_890.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8537 = fa_cluster_lookup(param, _890, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8537.x;\n    fa_cl_local = _8537.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9803 = fa_linear_to_srgb(param);\n        c = _9803;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9811 = fa_srgb_to_linear(param_1);\n            c = _9811;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _698;\n    if (bool(i.front_facing))\n    {\n        _698 = i.world_normal;\n    }\n    else\n    {\n        _698 = -i.world_normal;\n    }\n    float3 _722 = fast::normalize(i.world_tangent.xyz - (_698 * dot(_698, i.world_tangent.xyz)));\n    float3 _749 = fast::normalize(((_722 * m.x) + ((cross(_698, _722) * i.world_tangent.w) * m.y)) + (_698 * m.z));\n    float3 _752;\n    if (bool(i.front_facing))\n    {\n        _752 = _749;\n    }\n    else\n    {\n        _752 = -_749;\n    }\n    return _752;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _890, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_890.fa_env_horizon.w));\n    float param = _890.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9965 = fa_tex_fix(param_2, param_3);\n    float4 _14561 = base_t;\n    _14561.x = _9965.x;\n    _14561.y = _9965.y;\n    _14561.z = _9965.z;\n    base_t = _14561;\n    float4 _9979 = (_14561 * _890.fa_base_color) * i.vertex_color;\n    float3 _14234 = i.world_normal;\n    float2 _14257 = float2(0.0);\n    if (_890.fa_maps.z > 0.5)\n    {\n        float param_4 = _890.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_890.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10014 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10014 * 2.0) - float3(1.0);\n        bool _10021 = _890.fa_layers_f.w > 0.5;\n        bool _10028;\n        if (_10021)\n        {\n            _10028 = _890.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10028 = _10021;\n        }\n        if (_10028)\n        {\n            _14257 = m.xy;\n        }\n        else\n        {\n            float3 _10037 = m;\n            float2 _10039 = _10037.xy * _890.fa_maps.x;\n            float3 _14569 = _10037;\n            _14569.x = _10039.x;\n            _14569.y = _10039.y;\n            m = _14569;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14569;\n            _14234 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_890.fa_env_horizon.w));\n    float param_10 = _890.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10069 = fa_tex_fix(param_12, param_13);\n    float4 _14572 = mrt;\n    _14572.x = _10069.x;\n    _14572.y = _10069.y;\n    _14572.z = _10069.z;\n    mrt = _14572;\n    float4 _10099 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_890.fa_env_horizon.w));\n    float param_14 = _890.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10099.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10110 = fa_tex_fix(param_16, param_17);\n    float param_18 = _890.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_890.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10142 = fa_tex_fix(param_20, param_21);\n    float _14239 = _890.fa_layers_a.x;\n    float _14240 = _890.fa_layers_a.y;\n    float _14243 = _890.fa_layers_a.z;\n    float _14242 = _890.fa_layers_b.w;\n    float _14245 = _890.fa_layers_c.x;\n    if (_890.fa_layers_c.z > 0.5)\n    {\n        if (mod(_890.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14239 *= _10110.y;\n            _14240 *= _10110.z;\n            _14242 *= _10099.w;\n        }\n        if (_890.fa_layers_c.z > 1.5)\n        {\n            _14243 *= mrt.x;\n            _14245 *= mrt.w;\n        }\n    }\n    return Surface{ _9979.xyz, _9979.w, _14234, fast::clamp(_890.fa_pbr.x * _10069.z, 0.0, 1.0), fast::clamp(_890.fa_pbr.y * _10069.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_890.fa_maps.y * (_10110.x - 1.0)), _890.fa_emissive.xyz + (_890.fa_model_emissive.xyz * _10142), _14239, _14240, _890.fa_layers_b.xyz, _14242, _14243, _890.fa_layers_a.w, _14245, _890.fa_layers_c.y, _890.fa_layers_d.xyz, _890.fa_tr_a.x, _890.fa_tr_a.y, _890.fa_tr_b.xyz, _890.fa_tr_a.z, _890.fa_layers_e.x, _890.fa_layers_e.y, _890.fa_layers_e.z, _890.fa_layers_f.xyz, _890.fa_layers_e.w, _14257 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _9751)\n{\n    s.emission += ((tint.xyz * tint.w) * _9751.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2080 = rect.zw - rect.xy;\n    float2 _2084 = _2080 * atlas;\n    float2 _2088 = ddx * _2084;\n    float2 _2092 = ddy * _2084;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2080)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2088, _2088), dot(_2092, _2092)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2125 = _890.fa_counts.y < 0.5;\n    bool _2132;\n    if (!_2125)\n    {\n        _2132 = _890.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2132 = _2125;\n    }\n    if (_2132)\n    {\n        return;\n    }\n    float3 _2138 = dfdx(world_pos);\n    float3 _2141 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2145 = fa_cluster_texel(param, _890, fa_light_tex, fa_shadow_smp);\n    int _2149 = int(_2145.w);\n    if (_2149 < 1)\n    {\n        return;\n    }\n    int _2159 = int(_890.fa_counts.y + 0.5);\n    int param_1 = _2159;\n    float4 _2163 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2166 = _2163.yz;\n    int _2170 = int(_2163.w);\n    int param_2 = _2159 + 1;\n    float4 _2175 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2176 = _2175.x;\n    int _2182 = int(_890.fa_counts.w + 0.5) - 1;\n    int _2186 = int(_2145.z);\n    float3 _2451;\n    for (int k = 0; k < _2149; k++)\n    {\n        int _2199 = _2186 + k;\n        int param_3 = _2170 + (_2199 >> 2);\n        int _2216 = (_2159 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2199 & 3]) * 7);\n        int param_4 = _2216 + 6;\n        float4 _2221 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2221.w + 0.5) >> _2182) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2216;\n        float4 _2236 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2216 + 1;\n        float4 _2241 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2216 + 2;\n        float4 _2246 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2249 = _2236.xyz;\n        float _2254 = dot(_2249, world_pos) + _2236.w;\n        float3 _2256 = _2241.xyz;\n        float _2261 = dot(_2256, world_pos) + _2241.w;\n        float3 _2263 = _2246.xyz;\n        float _2268 = dot(_2263, world_pos) + _2246.w;\n        bool _2273 = abs(_2254) > 0.5;\n        bool _2281;\n        if (!_2273)\n        {\n            _2281 = abs(_2261) > 0.5;\n        }\n        else\n        {\n            _2281 = _2273;\n        }\n        bool _2289;\n        if (!_2281)\n        {\n            _2289 = abs(_2268) > 0.5;\n        }\n        else\n        {\n            _2289 = _2281;\n        }\n        if (_2289)\n        {\n            continue;\n        }\n        float _2304 = fast::clamp(dot(geo_normal, fast::normalize(_2263)) * _2221.z, 0.0, 1.0);\n        if (_2304 <= 0.0)\n        {\n            continue;\n        }\n        float _2324 = (fast::clamp((0.5 - abs(_2268)) * 10.0, 0.0, 1.0) * _2304) * _2221.x;\n        float2 _2332 = float2(_2254 + 0.5, 0.5 - _2261);\n        float2 _2342 = float2(dot(_2249, _2138), dot(_2256, _2138));\n        float2 _2352 = float2(dot(_2249, _2141), dot(_2256, _2141));\n        int param_8 = _2216 + 5;\n        float4 _2357 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2216 + 3;\n        float4 _2362 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2216 + 4;\n        float4 _2367 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2357.xyz;\n        bool _2377 = _2362.z > _2362.x;\n        if (_2377)\n        {\n            float4 param_11 = _2362;\n            float2 param_12 = _2332;\n            float2 param_13 = _2166;\n            float2 param_14 = _2342;\n            float2 param_15 = _2352;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2176 > 0.5) && (_2176 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2403 = fa_dc_to_linear(param_16);\n                float4 _14335 = tx;\n                _14335.x = _2403.x;\n                _14335.y = _2403.y;\n                _14335.z = _2403.z;\n                tx = _14335;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2324 * tex_a) * _2357.w, 0.0, 1.0)));\n        if (_2367.z > _2367.x)\n        {\n            float4 param_17 = _2367;\n            float2 param_18 = _2332;\n            float2 param_19 = _2166;\n            float2 param_20 = _2342;\n            float2 param_21 = _2352;\n            float4 _2447 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2176 > 1.5)\n            {\n                float3 param_22 = _2447.xyz;\n                float3 _2457 = fa_dc_to_srgb(param_22);\n                _2451 = _2457;\n            }\n            else\n            {\n                _2451 = _2447.xyz;\n            }\n            float3 _2466 = (_2451 * 2.0) - float3(1.0);\n            float2 _2471 = _2466.xy * _2221.y;\n            float3 _2493 = (fast::normalize(_2249) * _2471.x) + (fast::normalize(_2256) * _2471.y);\n            float3 _2496 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2496, fast::normalize((_2496 * fast::max(_2466.z, 0.0500000007450580596923828125)) + (_2493 - (_2496 * dot(_2496, _2493)))), float3(fast::clamp(_2324 * (_2377 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10471 = ix < org.x;\n    bool _10480;\n    if (!_10471)\n    {\n        _10480 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10480 = _10471;\n    }\n    bool _10488;\n    if (!_10480)\n    {\n        _10488 = iz < org.y;\n    }\n    else\n    {\n        _10488 = _10480;\n    }\n    bool _10497;\n    if (!_10488)\n    {\n        _10497 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10497 = _10488;\n    }\n    if (_10497)\n    {\n        return 0.0;\n    }\n    int _10507 = ((ix & 31) * 32) + (iz & 31);\n    int _10512 = base + (_10507 >> 2);\n    float4 _10523 = fa_light_tex.read(uint2(int2(_10512 & 1023, _10512 >> 10)), 0);\n    int _10526 = _10507 & 3;\n    float _10530;\n    if (_10526 == 0)\n    {\n        _10530 = _10523.x;\n    }\n    else\n    {\n        float _10538;\n        if (_10526 == 1)\n        {\n            _10538 = _10523.y;\n        }\n        else\n        {\n            float _10546;\n            if (_10526 == 2)\n            {\n                _10546 = _10523.z;\n            }\n            else\n            {\n                _10546 = _10523.w;\n            }\n            _10538 = _10546;\n        }\n        _10530 = _10538;\n    }\n    return float(y < (_10530 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_890.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10576 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10581 = _10576.xz - float2(0.5);\n    float2 _10584 = floor(_10581);\n    float2 _10588 = _10581 - _10584;\n    int _10592 = int(_10584.x);\n    int _10596 = int(_10584.y);\n    int _10600 = int(_890.fa_weather3.x);\n    int2 _10608 = int2(int(_890.fa_weather3.y), int(_890.fa_weather3.z));\n    int param = _10592;\n    int param_1 = _10596;\n    float _10616 = _10576.y;\n    float param_2 = _10616;\n    int param_3 = _10600;\n    int2 param_4 = _10608;\n    int _10624 = _10592 + 1;\n    int param_5 = _10624;\n    int param_6 = _10596;\n    float param_7 = _10616;\n    int param_8 = _10600;\n    int2 param_9 = _10608;\n    int _10638 = _10596 + 1;\n    int param_10 = _10592;\n    int param_11 = _10638;\n    float param_12 = _10616;\n    int param_13 = _10600;\n    int2 param_14 = _10608;\n    int param_15 = _10624;\n    int param_16 = _10638;\n    float param_17 = _10616;\n    int param_18 = _10600;\n    int2 param_19 = _10608;\n    float _10668 = _10588.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10668), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10668), _10588.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _890)\n{\n    return _890.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10258 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10268 = _10258 + float3(dot(_10258, _10258.yzx + float3(33.3300018310546875)));\n    return fract((_10268.x + _10268.y) * _10268.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10282 = floor(p);\n    float2 _10285 = fract(p);\n    float2 _10293 = (_10285 * _10285) * (float2(3.0) - (_10285 * 2.0));\n    float2 _10298 = mod(_10282, float2(period));\n    float2 _10305 = mod(_10282 + float2(1.0), float2(period));\n    float2 param = _10298;\n    float2 param_1 = float2(_10305.x, _10298.y);\n    float _10317 = _10293.x;\n    float2 param_2 = float2(_10298.x, _10305.y);\n    float2 param_3 = _10305;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10317), mix(fa_hash21(param_2), fa_hash21(param_3), _10317), _10293.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _890)\n{\n    float _10360 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10360 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10368 = xz * 3.0;\n    float2 _10374 = mod(floor(_10368), float2(3840.0));\n    float2 param = _10374 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10392 = fract(_10368) - float2(0.5);\n    float2 param_1 = _10374 + float2(3.0);\n    float2 param_2 = _10374 + float2(29.0);\n    float2 _10410 = _10392 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10374 + float2(17.0);\n    float _10422 = fract((_890.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10425 = length(_10410);\n    float _10430 = _10425 - (_10422 * 0.3499999940395355224609375);\n    return (_10410 / float2(fast::max(_10425, 9.9999997473787516355514526367188e-05))) * ((sin(_10430 * 70.0) * (((1.0 - _10422) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10430)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10392.x), abs(_10392.y))))) * _10360);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10684 = fast::clamp(_890.fa_weather.x, 0.0, 1.0);\n    float wet = _10684;\n    float _10688 = fast::clamp(_890.fa_weather.y, 0.0, 1.0);\n    float snow = _10688;\n    float _10692 = fast::clamp(_890.fa_weather.w, 0.0, 1.0);\n    float pud = _10692;\n    if (((_10684 <= 0.0) && (_10688 <= 0.0)) && (_10692 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10710 = 1.0 - fa_shelter(param, _890, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10712 = wet;\n    float _10713 = _10712 * _10710;\n    wet = _10713;\n    float _10715 = snow;\n    float _10716 = _10715 * _10710;\n    snow = _10716;\n    float _10718 = pud;\n    float _10719 = _10718 * _10710;\n    pud = _10719;\n    if (((_10713 <= 0.0) && (_10716 <= 0.0)) && (_10719 <= 0.0))\n    {\n        return;\n    }\n    float3 _10734 = s.normal;\n    float _10738 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10734).y);\n    float _10741 = s.metallic;\n    float _10743 = 1.0 - fast::clamp(_10741, 0.0, 1.0);\n    float _10747 = 1.0 - _10738;\n    float _10748 = wet * _10747;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10748) * _10743));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10748);\n    float _10771 = (0.300000011920928955078125 * _10748) * _10743;\n    if (_10771 > s.clearcoat)\n    {\n        s.clearcoat = _10771;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10784;\n    if (pud > 0.0)\n    {\n        _10784 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10784 = 0.0;\n    }\n    if (_10784 > 0.0)\n    {\n        float2 _10802 = fa_world_pos.xz + fa_weather_origin(_890);\n        float2 param_1 = _10802 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10802 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10835 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10784) * _10747;\n        if (_10835 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10835));\n            float _10850 = fast::clamp(_890.fa_weather2.x, 0.0, 1.0);\n            if (_10850 > 0.0)\n            {\n                float2 param_5 = _10802;\n                float param_6 = _10850;\n                float param_7 = fa_footprint;\n                float2 _10862 = fa_ripples(param_5, param_6, param_7, _890);\n                n += (float3(_10862.x, 0.0, _10862.y) * _10835);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10835));\n            s.metallic *= (1.0 - _10835);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10835);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10835);\n            s.clearcoat = fast::max(s.clearcoat, _10835);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_890.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10738 * 0.949999988079071044921875));\n    s.metallic *= _10747;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10738);\n    s.clearcoat *= _10747;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _11564 = float(3 << rootLevel);\n    float span = _11564;\n    float3 _11570 = floor(rel / float3(_11564));\n    bool _11573 = any(_11570 < float3(0.0));\n    bool _11581;\n    if (!_11573)\n    {\n        _11581 = any(_11570 >= dims);\n    }\n    else\n    {\n        _11581 = _11573;\n    }\n    if (_11581)\n    {\n        return 0;\n    }\n    int _11601 = int((_11570.x + (dims.x * (_11570.y + (dims.y * _11570.z)))) + 0.5);\n    int param = base + (_11601 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_11601 & 3]);\n    float3 org = _11570 * span;\n    int _11619 = rootLevel + 2;\n    for (int k = 0; (k < _11619) && (code > 0); k++)\n    {\n        float _11632 = span;\n        float _11633 = _11632 * 0.5;\n        span = _11633;\n        float3 _11635 = org;\n        float3 _11640 = step(_11635 + float3(_11633), rel);\n        org = _11635 + (_11640 * _11633);\n        int _11658 = int(((_11640.x + (2.0 * _11640.y)) + (4.0 * _11640.z)) + 0.5);\n        int param_1 = (base + code) + (_11658 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_11658 & 3]);\n    }\n    int _11675;\n    if (code < 0)\n    {\n        _11675 = -code;\n    }\n    else\n    {\n        _11675 = 0;\n    }\n    return _11675;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5669 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5672 = _5669.x;\n    float _5674 = _5669.z;\n    float2 e = float2(_5672, _5674);\n    if (_5669.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5674)) * ((_5672 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5672)) * ((_5674 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _11690 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11698 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11706 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _11710 = fast::max(_11690.w, 9.9999997473787516355514526367188e-05);\n    float3 _11718 = (fa_world_pos - _11690.xyz) / float3(_11710);\n    int _11725 = region + int(_11706.x + 0.5);\n    int param_3 = _11725;\n    float3 param_4 = _11718;\n    float3 param_5 = _11698.xyz;\n    int param_6 = int(_11698.w + 0.5);\n    int _11739 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_11739 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _11753 = _11718 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11757 = _11725 + _11739;\n    int param_7 = _11757;\n    float4 _11759 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _11763 = _11759.x < 0.0;\n    int _11766;\n    if (_11763)\n    {\n        _11766 = min(int(_11759.y + 0.5), 8);\n    }\n    else\n    {\n        _11766 = 1;\n    }\n    float _11780 = 0.3257350027561187744140625 * n.y;\n    float _11784 = 0.3257350027561187744140625 * n.z;\n    float _11788 = 0.3257350027561187744140625 * n.x;\n    float _11795 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11802 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11811 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11818 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11831 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11841 = 8 + int(_11706.w);\n    int _11853;\n    float _11987;\n    float _12000;\n    float _12014;\n    for (int i = 0; i < _11766; i++)\n    {\n        if (_11763)\n        {\n            int param_8 = (_11757 + 1) + (i / 4);\n            _11853 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _11853 = _11739;\n        }\n        int _11875 = _11725 + _11853;\n        int param_9 = _11875;\n        float4 _11877 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int _11882 = int(_11877.x + 0.5);\n        float _11886 = float(1 << _11882);\n        float3 spot = _11718;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11763)\n        {\n            float3 _11895 = spot;\n            float3 _11897 = _11877.yzw;\n            float3 _11904 = fast::clamp(_11895, _11897, _11897 + float3(3.0 * _11886));\n            float _11911 = 1.0 - (length(_11895 - _11904) / _11886);\n            within = _11911;\n            spot = _11904;\n            if (!(_11911 > 0.0))\n            {\n                continue;\n            }\n            float _11921 = 1.0 - within;\n            pull = within / fast::max(_11921 * _11921, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11710 * _11886;\n            info.x = float(_11882);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _11944 = _11877.yzw;\n        float3 _11948 = (spot - _11944) / float3(_11886);\n        float3 _11951 = floor(_11948);\n        float3 _11952 = fast::clamp(_11951, float3(0.0), float3(2.0));\n        float3 _11957 = fast::clamp(_11948 - _11952, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _11841; k++)\n        {\n            float _11973 = float(k & 1);\n            float _11977 = float((k >> 1) & 1);\n            float _11981 = float((k >> 2) & 1);\n            if (_11973 > 0.5)\n            {\n                _11987 = _11957.x;\n            }\n            else\n            {\n                _11987 = 1.0 - _11957.x;\n            }\n            if (_11977 > 0.5)\n            {\n                _12000 = _11957.y;\n            }\n            else\n            {\n                _12000 = 1.0 - _11957.y;\n            }\n            if (_11981 > 0.5)\n            {\n                _12014 = _11957.z;\n            }\n            else\n            {\n                _12014 = 1.0 - _11957.z;\n            }\n            float w = (_11987 * _12000) * _12014;\n            float3 _12028 = _11952 + float3(_11973, _11977, _11981);\n            int _12041 = int(((_12028.x + (4.0 * _12028.y)) + (16.0 * _12028.z)) + 0.5);\n            int param_10 = (_11875 + 1) + (_12041 / 4);\n            int _12055 = int(fa_light_texel(param_10, fa_light_tex, fa_shadow_smp)[_12041 & 3]);\n            if (_12055 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12055 < 0))\n            {\n                continue;\n            }\n            float2 _12082 = float2(float(_12055 % 102) * 10.0, 1024.0 + (float(_12055 / 102) * 11.0));\n            float2 param_11 = _12082 + float2(9.5, 10.5);\n            float3 _12101 = ((_11753 - (_11944 + (_12028 * _11886))) * _11710) - fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            float _12104 = length(_12101);\n            if (_12104 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _12113 = _12101 / float3(_12104);\n                float _12120 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12113, n)) * 0.5);\n                w *= (_12120 * _12120);\n                float3 param_12 = _12113;\n                float2 param_13 = (_12082 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                float4 _12137 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                float _12144 = fast::min(_12104 / _11706.y, 1.0);\n                float _12147 = _12137.x;\n                if (_12144 > _12147)\n                {\n                    float _12160 = fast::max(_12137.y - (_12147 * _12147), 0.0);\n                    float _12165 = _12144 - _12147;\n                    float _12174 = _12160 / fast::max(_12160 + (_12165 * _12165), 9.9999999600419720025001879548654e-13);\n                    w *= ((_12174 * _12174) * _12174);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _12082 + float2(0.5, 10.5);\n            float2 param_15 = _12082 + float2(1.5, 10.5);\n            float2 param_16 = _12082 + float2(2.5, 10.5);\n            float2 param_17 = _12082 + float2(3.5, 10.5);\n            float2 param_18 = _12082 + float2(4.5, 10.5);\n            float2 param_19 = _12082 + float2(5.5, 10.5);\n            float2 param_20 = _12082 + float2(6.5, 10.5);\n            float2 param_21 = _12082 + float2(7.5, 10.5);\n            float2 param_22 = _12082 + float2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11780)) + (fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas).xyz * _11784)) + (fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas).xyz * _11788)) + (fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas).xyz * _11795)) + (fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas).xyz * _11802)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _11811)) + (fa_gi_fetch(param_21, fa_env_smp, fa_probe_atlas).xyz * _11818)) + (fa_gi_fetch(param_22, fa_env_smp, fa_probe_atlas).xyz * _11831)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12282 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12282 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12282 / total));\n        weights += _12282;\n        if ((!_11763) || (_12282 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11951, float3(1.0)), 2.0);\n        }\n        if (_11763 && (_12282 > strongest))\n        {\n            strongest = _12282;\n            spacing = _11710 * _11886;\n            info.x = float(_11882);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _11706.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _12360 = int(_890.fa_gi_px.y + 0.5);\n    int _12365 = int(_890.fa_gi_px.z + 0.5);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    spvUnsafeArray<float, 8> spacings;\n    spvUnsafeArray<float4, 8> found;\n    for (int i = 0; (i < _12365) && (i < 8); i++)\n    {\n        int param = _12360;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12392 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        if (!(_12392.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12432 = j - 1;\n            found[j] = found[_12432];\n            spacings[j] = spacings[_12432];\n            at = _12432;\n        }\n        found[at] = _12392;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    float3 acc = float3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _12477 = left * found[k].w;\n        bool _12480 = !(left > 0.001000000047497451305389404296875);\n        bool _12487;\n        if (!_12480)\n        {\n            _12487 = !(_12477 > 0.0);\n        }\n        else\n        {\n            _12487 = _12480;\n        }\n        if (_12487)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12477);\n        left -= _12477;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6489 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6497 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6500 = int(_6489);\n    int _6503 = int(_6497);\n    float _6513 = _6497 - float(_6503);\n    int _6568 = (_6500 * 9) + _6503;\n    int _6588 = ((_6500 + 1) * 9) + _6503;\n    return mix(mix(_6564[_6568], _6564[_6568 + 1], _6513), mix(_6564[_6588], _6564[_6588 + 1], _6513), _6489 - float(_6500));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _14143 = false;\n    float _14144 = 1.0;\n    float _14145 = 1.0;\n    float _14146 = 1.0;\n    float _14147 = 0.0;\n    float _14148 = 0.0;\n    float _14149 = 0.0;\n    float _14150 = 0.0;\n    float _14152 = 1.0;\n    bool _14153 = false;\n    float3 _14154 = float3(0.0);\n    float _14155 = 1.0;\n    float _14156 = 1.0;\n    float _14157 = 1.0;\n    float _14158 = 0.0;\n    float _14159 = 0.0;\n    float3 _14160 = float3(1.0, 0.0, 0.0);\n    float3 _14161 = float3(0.0, 0.0, 1.0);\n    float _14162 = 1.0;\n    float _14163 = 1.0;\n    bool _14164 = false;\n    float _14165 = 0.0;\n    float3 _14166 = float3(1.0, 0.0, 0.0);\n    float _14167 = 0.0;\n    float _14168 = 0.0;\n    float3 _14169 = float3(1.0);\n    float _14170 = 0.0;\n    float _6647 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6651 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6656 = (_6647 != 1.0) || (_6651 != 1.5);\n    bool _6664;\n    if (!_6656)\n    {\n        _6664 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6664 = _6656;\n    }\n    if (_6664)\n    {\n        float _6672 = (_6651 - 1.0) / (_6651 + 1.0);\n        f0 = mix(fast::min(float3(_6672 * _6672) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6647, s.albedo, float3(metallic));\n        _14144 = mix(_6647, 1.0, metallic);\n        _14143 = true;\n    }\n    float _6699 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6699 > 0.0)\n    {\n        float _6707 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14147 = _6699;\n        _14148 = _6707;\n        float _6714 = _6707 * _6707;\n        _14149 = _6714;\n        _14150 = _6714 * _6714;\n        float _6726 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14152 = _6726;\n        _14145 = 1.0 - (_6699 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6726, 0.0, 1.0), 5.0))));\n        _14143 = true;\n    }\n    float3 _6745 = fast::max(s.sheen_color, float3(0.0));\n    float _6754 = fast::max(_6745.x, fast::max(_6745.y, _6745.z));\n    if (_6754 > 0.0)\n    {\n        float _6762 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14153 = true;\n        _14154 = _6745;\n        _14155 = _6762;\n        _14156 = _6762 * _6762;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6762;\n        float _6779 = fa_sheen_albedo(param, param_1);\n        _14158 = _6779;\n        _14157 = 1.0 - fast::min(_6754 * _6779, 1.0);\n        _14143 = true;\n    }\n    _14146 = _14145 * _14157;\n    float _6798 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6798 != 0.0)\n    {\n        float3 _6813 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6813;\n        if (dot(_6813, _6813) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6829 = t;\n        float3 _6830 = fast::normalize(_6829);\n        t = _6830;\n        float3 _6855 = fast::normalize((_6830 * cos(s.anisotropy_rotation)) + ((cross(n, _6830) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14160 = _6855;\n        _14161 = cross(n, _6855);\n        float _6865 = roughness * roughness;\n        float _6871 = mix(_6865, 1.0, _6798 * _6798);\n        bool _6873 = _6798 > 0.0;\n        _14162 = _6873 ? _6871 : _6865;\n        _14163 = _6873 ? _6865 : _6871;\n        _14159 = _6798;\n        _14143 = true;\n    }\n    float _6890 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6890 > 0.0)\n    {\n        float3 _6905 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6905;\n        if (dot(_6905, _6905) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6920 = t_1;\n        float3 _6921 = fast::normalize(_6920);\n        t_1 = _6921;\n        float3 _6930 = cross(n, _6921) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14166 = fast::normalize((t_1 * s.hair_flow.x) + (_6930 * s.hair_flow.y));\n        }\n        else\n        {\n            _14166 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6930 * sin(s.anisotropy_rotation)));\n        }\n        _14164 = true;\n        _14165 = _6890;\n        _14167 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _14168 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14169 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _14170 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6890;\n        _14143 = true;\n    }\n    return FaLayers{ short(_14143), _14144, _14145, _14146, _14147, _14148, _14149, _14150, i.world_normal, _14152, short(_14153), _14154, _14155, _14156, _14157, _14158, _14159, _14160, _14161, _14162, _14163, short(_14164), _14165, _14166, _14167, _14168, _14169, _14170 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _890, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_890.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5649 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5649;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _890)\n{\n    return 1.0 + (3.0 * fast::clamp(_890.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _890, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6301 = (1.0 - _890.fa_rpa_tile.w) - _890.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6306 = _890.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6301 > 0.0005000000237487256526947021484375)\n    {\n        if (_6306)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _890.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _890, fa_env_smp, fa_probe_atlas) * _6301;\n            }\n        }\n        else\n        {\n            amb = _890.fa_ambient.xyz * _6301;\n        }\n    }\n    bool _6356 = _890.fa_rpa_tile.w > 0.0;\n    if (_6356)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _890.fa_rpa_tile.xy;\n            float param_4 = _890.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _890, fa_env_smp, fa_probe_atlas) * _890.fa_rpa_tile.w);\n        }\n    }\n    bool _6387 = _890.fa_rpb_tile.w > 0.0;\n    if (_6387)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _890.fa_rpb_tile.xy;\n            float param_7 = _890.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _890, fa_env_smp, fa_probe_atlas) * _890.fa_rpb_tile.w);\n        }\n    }\n    if ((_6306 || _6356) || _6387)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_890);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10950 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10955 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10960 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10965 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10968 = _10965.z < 0.5;\n    bool _10976;\n    if (!_10968)\n    {\n        _10976 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10976 = _10968;\n    }\n    if (_10976)\n    {\n        return float3(0.0);\n    }\n    float _10983 = fast::max(_10950.w, 9.9999997473787516355514526367188e-05);\n    float3 _10986 = _10955.xyz;\n    float3 _10990 = _10950.xyz;\n    float3 _10994 = (fa_world_pos - _10990) / float3(_10983);\n    float3 _11003 = fast::min(_10994 + float3(0.5), (_10986 - float3(0.5)) - _10994);\n    float _11012 = fast::min(_11003.x, fast::min(_11003.y, _11003.z));\n    if (!(_11012 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11027 = _10986 - float3(1.0);\n    float3 _11028 = fast::clamp(_10994, float3(0.0), _11027);\n    float3 _11036 = fast::min(floor(_11028), fast::max(_10986 - float3(2.0), float3(0.0)));\n    float3 _11040 = _11028 - _11036;\n    float3 _11051 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10983));\n    int _11056 = int(_10960.y + 0.5);\n    float _11061 = 0.3257350027561187744140625 * n.y;\n    float _11065 = 0.3257350027561187744140625 * n.z;\n    float _11069 = 0.3257350027561187744140625 * n.x;\n    float _11076 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11083 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11092 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11099 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11112 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11119 = 8 + int(_10965.w);\n    float _11146;\n    float _11159;\n    float _11173;\n    for (int k = 0; k < _11119; k++)\n    {\n        float _11132 = float(k & 1);\n        float _11136 = float((k >> 1) & 1);\n        float _11140 = float((k >> 2) & 1);\n        if (_11132 > 0.5)\n        {\n            _11146 = _11040.x;\n        }\n        else\n        {\n            _11146 = 1.0 - _11040.x;\n        }\n        if (_11136 > 0.5)\n        {\n            _11159 = _11040.y;\n        }\n        else\n        {\n            _11159 = 1.0 - _11040.y;\n        }\n        if (_11140 > 0.5)\n        {\n            _11173 = _11040.z;\n        }\n        else\n        {\n            _11173 = 1.0 - _11040.z;\n        }\n        float _11183 = (_11146 * _11159) * _11173;\n        if (!(_11183 > 0.0))\n        {\n            continue;\n        }\n        float3 _11196 = fast::min(_11036 + float3(_11132, _11136, _11140), _11027);\n        int _11216 = int(((_10960.x + _11196.x) + (_10955.x * (_11196.y + (_10955.y * _11196.z)))) + 0.5);\n        float2 _11230 = float2(float(_11216 % _11056) * 10.0, 1024.0 + (float(_11216 / _11056) * 11.0));\n        float2 param_4 = _11230 + float2(9.5, 10.5);\n        float4 _11238 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11241 = _11238.y < 0.5;\n        bool _11250;\n        if (!_11241)\n        {\n            _11250 = _11238.x > _10965.y;\n        }\n        else\n        {\n            _11250 = _11241;\n        }\n        if (_11250)\n        {\n            continue;\n        }\n        float3 _11262 = _11051 - (_10990 + (_11196 * _10983));\n        float _11265 = length(_11262);\n        float3 _11271 = _11262 / float3(fast::max(_11265, 9.9999997473787516355514526367188e-05));\n        float _11281 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11271, n) + 1.0) * 0.5);\n        float w = _11183 * (_11281 * _11281);\n        float3 param_5 = _11271;\n        float2 param_6 = (_11230 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11300 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11307 = _11265 / fast::max(_10960.z, 9.9999997473787516355514526367188e-05);\n        float _11310 = _11300.x;\n        if (_11307 > _11310)\n        {\n            float _11323 = fast::max(_11300.y - (_11310 * _11310), 0.0);\n            float _11328 = _11307 - _11310;\n            float _11337 = _11323 / fast::max(_11323 + (_11328 * _11328), 9.9999999600419720025001879548654e-13);\n            w *= ((_11337 * _11337) * _11337);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11230 + float2(0.5, 10.5);\n        float2 param_8 = _11230 + float2(1.5, 10.5);\n        float2 param_9 = _11230 + float2(2.5, 10.5);\n        float2 param_10 = _11230 + float2(3.5, 10.5);\n        float2 param_11 = _11230 + float2(4.5, 10.5);\n        float2 param_12 = _11230 + float2(5.5, 10.5);\n        float2 param_13 = _11230 + float2(6.5, 10.5);\n        float2 param_14 = _11230 + float2(7.5, 10.5);\n        float2 param_15 = _11230 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11061)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11065)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11069)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11076)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11083)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11092)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11099)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11112)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11012 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11461;\n    if (_890.fa_gi.z > 0.5)\n    {\n        _11461 = _10965.x;\n    }\n    else\n    {\n        _11461 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10960.w * _11461);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _11481 = _890.fa_stereo_px.x > 0.0;\n    bool _11489;\n    if (_11481)\n    {\n        _11489 = gl_FragCoord.x >= _890.fa_stereo_px.x;\n    }\n    else\n    {\n        _11489 = _11481;\n    }\n    float4 _11490;\n    if (_11489)\n    {\n        _11490 = _890.fa_camera_pos_r;\n    }\n    else\n    {\n        _11490 = _890.fa_camera_pos;\n    }\n    float3 _11502 = fast::normalize(_11490.xyz - fa_world_pos);\n    int _11507 = int(_890.fa_gi.x + 0.5);\n    int _11512 = int(_890.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11512) && (k < 8); k++)\n    {\n        int param = _11507 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11502;\n        float3 _11537 = fa_gi_grid(param, param_1, param_2, param_3, _890, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11542 = param_3 * left;\n        acc += (_11537 * _11542);\n        left -= _11542;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _12614 = 1.0 - fa_pv_cover;\n    float left = _12614;\n    if ((_890.fa_gi.y > 0.5) && (_12614 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12629 = fa_gi_light(param, param_1, param_2, _890, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _12629;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _890, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_890.fa_gi_px.x > 0.5)\n    {\n        float4 _12670 = float4(fa_world_pos, 1.0);\n        float2 _12689 = float2(dot(_890.fa_ct_vpx, _12670), dot(_890.fa_ct_vpy, _12670)) / float2(fast::max(dot(_890.fa_ct_vpw, _12670), 9.9999997473787516355514526367188e-05));\n        float _12698;\n        if (_890.fa_ct_a.y > 0.5)\n        {\n            _12698 = (_12689.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12698 = 0.5 - (_12689.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_12689.x * 0.5) + 0.5, _12698) * _890.fa_ct_a.zw), int2(0), int2(_890.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_890.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _890.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _890, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_890.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _890, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_890.fa_cl_info.x) + int(_890.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _890, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _890)\n{\n    return li * ((_890.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _890) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8477;\n    if (fa_lm.z > 0.5)\n    {\n        _8477 = 0.0;\n    }\n    else\n    {\n        _8477 = (1.0 - fast::clamp(_890.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8490 = _8477 < 1.0;\n    bool _8496;\n    if (_8490)\n    {\n        int param = li;\n        _8496 = fa_light_baked(param, _890, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _8496 = _8490;\n    }\n    return _8496 ? _8477 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _890) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _890);\n    float3 _8751 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8757;\n    if (fa_light_type(param_2, _890, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8757 = fast::normalize(_8751);\n    }\n    else\n    {\n        _8757 = fast::normalize(_8751 - world_pos);\n    }\n    float3 _8772;\n    if (dot(gn, _8757) < 0.0)\n    {\n        _8772 = -gn;\n    }\n    else\n    {\n        _8772 = gn;\n    }\n    return _8772;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1077 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1090 = (c - (ru * hx)) - p;\n        float3 _1096 = ru * (2.0 * hx);\n        float _1102 = fast::max(dot(_1096, _1096), 9.9999999392252902907785028219223e-09);\n        float _1106 = dot(_1090, _1096);\n        float t = fast::clamp((-_1106) / _1102, 0.0, 1.0);\n        if (_1077)\n        {\n            float _1121 = dot(r, _1096);\n            float _1127 = _1102 - (_1121 * _1121);\n            if (abs(_1127) > (9.9999997473787516355514526367188e-06 * _1102))\n            {\n                t = fast::clamp(((dot(r, _1090) * _1121) - _1106) / _1127, 0.0, 1.0);\n            }\n        }\n        return (p + _1090) + (_1096 * t);\n    }\n    float3 q = p;\n    float _1159 = dot(r, axis);\n    bool _1167;\n    if (_1077)\n    {\n        _1167 = abs(_1159) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1167 = _1077;\n    }\n    if (_1167)\n    {\n        float _1177 = dot(c - p, axis) / _1159;\n        if (_1177 > 0.0)\n        {\n            q = p + (r * _1177);\n        }\n    }\n    float3 _1190 = q - c;\n    float2 xy = float2(dot(_1190, ru), dot(_1190, uu));\n    if (shape > 0.5)\n    {\n        float _1205 = length(xy);\n        if (_1205 > hx)\n        {\n            xy *= (hx / _1205);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _764 = abs(d);\n    float _766 = _764.x;\n    float _768 = _764.y;\n    bool _769 = _766 >= _768;\n    bool _777;\n    if (_769)\n    {\n        _777 = _766 >= _764.z;\n    }\n    else\n    {\n        _777 = _769;\n    }\n    int _778;\n    if (_777)\n    {\n        _778 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _792;\n        if (_768 >= _764.z)\n        {\n            _792 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _792 = (d.z > 0.0) ? 4 : 5;\n        }\n        _778 = _792;\n    }\n    return _778;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _997 = dot(d, right);\n    float _1001 = dot(d, up);\n    float _1012;\n    if (((_997 * _997) + (_1001 * _1001)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1012 = precise::atan2(_1001, _997) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1012 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1012 - floor(_1012)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1243 = fa_light_base(param, _890);\n    bool _1247 = _890.fa_ambient.w > 4.5;\n    int param_1 = _1243;\n    float4 _1251 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1243 + 1;\n    float4 _1256 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1259 = _1256.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1270 = _1247 && (_1259 > 2.5);\n    fa_light_is_area = _1270;\n    bool _1272 = _1259 < 0.5;\n    float3 l;\n    if (_1272)\n    {\n        l = fast::normalize(_1251.xyz);\n        if (_1247)\n        {\n            int param_3 = _1243 + 6;\n            float4 _1286 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1286.z > 0.5)\n            {\n                int param_4 = _1243 + 4;\n                float4 _1296 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1243 + 5;\n                float4 _1301 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1286.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1296.xyz) * _1296.w, (-dot(world_pos, _1301.xyz)) * _1301.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1331 = _1251.xyz;\n        float3 _1333 = _1331 - world_pos;\n        float3 to_light = _1333;\n        float _1336 = length(_1333);\n        float reach = _1336;\n        bool front = true;\n        if (_1270)\n        {\n            int param_8 = _1243 + 7;\n            reach = fast::max(_1336 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1243 + 4;\n            float4 _1360 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1243 + 5;\n            float4 _1365 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1243 + 6;\n            float4 _1370 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1371 = _1370.w;\n            int param_12 = _1243 + 2;\n            float3 _1378 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1380 = _1371 > 1.5;\n            bool _1388;\n            if (!_1380)\n            {\n                _1388 = dot(_1378, to_light) < 0.0;\n            }\n            else\n            {\n                _1388 = _1380;\n            }\n            front = _1388;\n            float3 r = float3(0.0);\n            bool _1394 = _890.fa_stereo_px.x > 0.0;\n            bool _1405;\n            if (_1394)\n            {\n                _1405 = gl_FragCoord.x >= _890.fa_stereo_px.x;\n            }\n            else\n            {\n                _1405 = _1394;\n            }\n            float4 _1406;\n            if (_1405)\n            {\n                _1406 = _890.fa_camera_pos_r;\n            }\n            else\n            {\n                _1406 = _890.fa_camera_pos;\n            }\n            float3 _1419 = _1406.xyz - world_pos;\n            bool _1423 = dot(n, n) > 0.5;\n            bool _1431;\n            if (_1423)\n            {\n                _1431 = dot(_1419, _1419) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1431 = _1423;\n            }\n            if (_1431)\n            {\n                r = reflect(-fast::normalize(_1419), fast::normalize(n));\n            }\n            float3 param_13 = _1331;\n            float3 param_14 = _1378;\n            float3 param_15 = _1360.xyz;\n            float3 param_16 = _1365.xyz;\n            float param_17 = _1360.w;\n            float param_18 = _1365.w;\n            float param_19 = _1371;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1467 = length(to_light);\n        dist = _1467;\n        l = to_light / float3(fast::max(_1467, 9.9999997473787516355514526367188e-05));\n        float _1481 = reach / fast::max(_1251.w, 0.001000000047497451305389404296875);\n        float _1487 = fast::clamp(1.0 - (_1481 * _1481), 0.0, 1.0);\n        float _1489;\n        if (front)\n        {\n            _1489 = _1487 * _1487;\n        }\n        else\n        {\n            _1489 = 0.0;\n        }\n        atten = _1489;\n        bool _1500 = _1259 < 2.5;\n        if ((_1259 > 1.5) && _1500)\n        {\n            int param_22 = _1243 + 2;\n            float4 _1508 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1518 = _1508.w;\n            int param_23 = _1243 + 3;\n            float4 _1523 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1524 = _1523.x;\n            float cos_inner = _1524;\n            if (_1524 > 1.5)\n            {\n                cos_inner = mix(_1518, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1518, cos_inner, dot(-l, fast::normalize(_1508.xyz)));\n        }\n        if (_1247 && (_1259 < 1.5))\n        {\n            int param_24 = _1243 + 6;\n            float4 _1548 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1548.z > 0.5)\n            {\n                float3 _1556 = -to_light;\n                int param_25 = _1243 + 4;\n                int param_26 = _1243 + 5;\n                float3 _1570 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1574 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1583 = float3(dot(_1556, _1570), dot(_1556, _1574), dot(_1556, cross(_1570, _1574)));\n                float3 param_27 = _1583;\n                int _1587 = fa_cube_face(param_27);\n                int param_28 = _1587;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1614 = float2(dot(_1583, cross(param_29, param_30)), dot(_1583, param_30)) / float2(fast::max(dot(_1583, param_29), 9.9999997473787516355514526367188e-05));\n                int _1618 = _1587 / 3;\n                float2 param_31 = _1548.xy + (float2(float(_1587 - (_1618 * 3)), float(_1618)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1614.x), 0.5 - (0.5 * _1614.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1243 + 7;\n            float4 _1648 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1648.z > 0.5)\n            {\n                int param_34 = _1243 + 2;\n                int param_35 = _1243 + 4;\n                int param_36 = _1243 + 5;\n                float2 param_37 = _1648.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1247 && _1500)\n            {\n                int param_42 = _1243 + 6;\n                float4 _1695 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1243 + 7;\n                float4 _1700 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1703 = _1695.z > 0.5;\n                bool _1710;\n                if (!_1703)\n                {\n                    _1710 = _1700.z > 0.5;\n                }\n                else\n                {\n                    _1710 = _1703;\n                }\n                if (_1710)\n                {\n                    int param_44 = _1243 + 2;\n                    float4 _1717 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1721 = fast::normalize(_1717.xyz);\n                    int param_45 = _1243 + 4;\n                    float4 _1726 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1243 + 5;\n                    float4 _1731 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1703)\n                    {\n                        float3 _1739 = -to_light;\n                        float _1746 = _1717.w;\n                        float _1762 = 0.5 / fast::max(dot(_1739, _1721) * (sqrt(fast::max(1.0 - (_1746 * _1746), 0.0)) / fast::max(_1746, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1695.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1739, _1726.xyz) * _1762), 0.5 - (dot(_1739, _1731.xyz) * _1762));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1700.z > 0.5)\n                    {\n                        float2 param_49 = _1700.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1721;\n                        float3 param_52 = _1726.xyz;\n                        float3 param_53 = _1731.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14131 = _1256.xyz * atten;\n    if (_1247)\n    {\n        _14131 *= fa_light_tint;\n    }\n    int _1831;\n    if (_1272)\n    {\n        _1831 = 0;\n    }\n    else\n    {\n        _1831 = ((_1259 > 1.5) && (_1259 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _14131, atten, 1.0, dist, _1831 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2587)\n{\n    float _2575;\n    if (i == 0)\n    {\n        _2575 = _2587.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2593;\n        if (i == 1)\n        {\n            _2593 = _2587.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2601;\n            if (i == 2)\n            {\n                _2601 = _2587.fa_shadow_split.z;\n            }\n            else\n            {\n                _2601 = _2587.fa_shadow_split.w;\n            }\n            _2593 = _2601;\n        }\n        _2575 = _2593;\n    }\n    return _2575;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2587)\n{\n    int param = (int(_2587.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2587)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3044 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2587);\n    int _3047 = entry & 3;\n    float _3050;\n    if (_3047 == 0)\n    {\n        _3050 = _3044.x;\n    }\n    else\n    {\n        float _3058;\n        if (_3047 == 1)\n        {\n            _3058 = _3044.y;\n        }\n        else\n        {\n            float _3066;\n            if (_3047 == 2)\n            {\n                _3066 = _3044.z;\n            }\n            else\n            {\n                _3066 = _3044.w;\n            }\n            _3058 = _3066;\n        }\n        _3050 = _3058;\n    }\n    return _3050;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2587)\n{\n    float _3093 = 0.125 * exp2(float(level0));\n    float _3099 = exp2(float(got - level0));\n    float _3122 = _3093 * _3099;\n    return float4(_2587.fa_vsm_win[got].xy + (floor((page + floor(((_2587.fa_vsm_win[level0].xy - _2587.fa_vsm_win[got].xy) / float2(_3093)) + float2(0.5))) / float2(_3099)) * _3122), _3122, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2587)\n{\n    float _3141 = 0.125 * exp2(float(level0));\n    float2 _3150 = floor((at - _2587.fa_vsm_win[level0].xy) / float2(_3141));\n    float _3152 = _3150.x;\n    bool _3153 = _3152 < 0.0;\n    bool _3160;\n    if (!_3153)\n    {\n        _3160 = _3150.y < 0.0;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    bool _3167;\n    if (!_3160)\n    {\n        _3167 = _3152 >= 64.0;\n    }\n    else\n    {\n        _3167 = _3160;\n    }\n    bool _3174;\n    if (!_3167)\n    {\n        _3174 = _3150.y >= 64.0;\n    }\n    else\n    {\n        _3174 = _3167;\n    }\n    if (_3174)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3190 = (int2(_2587.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3150)) & int2(63);\n    int param = level0;\n    int param_1 = (_3190.y * 64) + _3190.x;\n    float _3202 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2587);\n    if (_3202 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3214 = (int(_3202 + 0.5) >> 14) & 15;\n    if (_3214 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3214;\n        float2 param_4 = _3150;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2587).xyz, _3202);\n    }\n    return float4(_2587.fa_vsm_win[level0].xy + (_3150 * _3141), _3141, _3202);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2587)\n{\n    int _3251 = int(found.w + 0.5);\n    int _3259 = (_3251 & 16383) - 1;\n    int _3265 = int(_2587.fa_vsm_az.w + 0.5);\n    float _3269 = found.z * 0.0078125;\n    float _3274;\n    if (_2587.fa_shadow_bias.y > 0.0)\n    {\n        _3274 = _2587.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3274 = found.z * 0.01171875;\n    }\n    float _3287 = _3274 * b.z;\n    int _3313 = _3259 / _3265;\n    float2 _3324 = float2(float(_3259 - (_3313 * _3265)), float(_3313)) * 136.0;\n    uv = ((_3324 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3287)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2587.fa_vsm_atlas.xy;\n    rect = float4((_3324 + float2(0.5)) / _2587.fa_vsm_atlas.xy, (_3324 + float2(135.5)) / _2587.fa_vsm_atlas.xy);\n    float _3358 = fast::max(_2587.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3363;\n    if (_2587.fa_shadow_bias.x > 0.0)\n    {\n        _3363 = _2587.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3363 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3287)) - _2587.fa_vsm_ax.w) * _2587.fa_vsm_ay.w, 0.0, 1.0) - ((_3363 * (1.0 + (0.5 * b.w))) / _3358), _3269, _3358, ((_3269 * fast::min(b.w, 3.0)) * 0.5) / _3358);\n    fa_vsm_fresh = float(_3251 >> 18);\n    return (_3251 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2587)\n{\n    float _2891 = fast::max(_2587.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2896 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2902 = sqrt(1.0 - (_2896 * _2896));\n    float _2910 = fast::min(_2902 / fast::max(_2896, 0.20000000298023223876953125), 4.0);\n    float _2915;\n    if (_2587.fa_shadow_bias.y > 0.0)\n    {\n        _2915 = _2587.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2915 = 1.5 * _2587.fa_shadow_info[ci].x;\n    }\n    float4 _2940 = _2587.fa_shadow_mat[ci] * float4(world + (n * (_2915 * _2902)), 1.0);\n    rect = _2587.fa_shadow_rect[ci];\n    uv = _2940.xy;\n    z = float4(0.0);\n    float _2948 = _2940.x;\n    bool _2951 = _2948 < rect.x;\n    bool _2960;\n    if (!_2951)\n    {\n        _2960 = _2948 > rect.z;\n    }\n    else\n    {\n        _2960 = _2951;\n    }\n    bool _2969;\n    if (!_2960)\n    {\n        _2969 = _2940.y < rect.y;\n    }\n    else\n    {\n        _2969 = _2960;\n    }\n    bool _2978;\n    if (!_2969)\n    {\n        _2978 = _2940.y > rect.w;\n    }\n    else\n    {\n        _2978 = _2969;\n    }\n    bool _2985;\n    if (!_2978)\n    {\n        _2985 = _2940.z > 1.0;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    if (_2985)\n    {\n        return false;\n    }\n    float _2994;\n    if (_2587.fa_shadow_bias.x > 0.0)\n    {\n        _2994 = _2587.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2994 = 1.5 * _2587.fa_shadow_info[ci].x;\n    }\n    z = float4(_2940.z - ((_2994 * (1.0 + (0.5 * _2910))) / _2891), _2587.fa_shadow_info[ci].x, _2891, ((_2587.fa_shadow_info[ci].x * fast::min(_2910, 3.0)) * 0.5) / _2891);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2634 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2638;\n    if (conv.x < 0.5)\n    {\n        _2638 = _2634;\n    }\n    else\n    {\n        _2638 = (conv.y * conv.z) / (conv.z - (_2634 * (conv.z - conv.y)));\n    }\n    return _2638;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _890, thread float4& gl_FragCoord)\n{\n    float _2536;\n    if (gl_FragCoord.x >= _890.fa_stereo_px.x)\n    {\n        _2536 = _890.fa_stereo_px.x;\n    }\n    else\n    {\n        _2536 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2536, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _890, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2684 = fa_shadow_noise(_890, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2690 = float2(cos(_2684), sin(_2684));\n    float2 dir = _2690;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2699;\n        if (k < 0.0)\n        {\n            _2699 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2699 = k;\n        }\n        float _2722 = fast::clamp((_2699 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2740 = sqrt((float(i) + 0.5) * 0.0625) * _2722;\n            float2 param_3 = uv + (dir * (_2587.fa_shadow_bias.zw * _2740));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2754 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2754 < (zr - (_2740 * plane)))\n            {\n                sum += _2754;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2782 = sum / cnt;\n        float _2792;\n        if (k < 0.0)\n        {\n            _2792 = (-k) / fast::max(_2782, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2792 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2782, 0.0) * unit) * _2792) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2690;\n    }\n    float lit = 0.0;\n    int _2826 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2826; i_1++)\n    {\n        float _2845 = sqrt((float(i_1) + 0.5) / float(_2826)) * radius;\n        float2 param_7 = uv + (dir * (_2587.fa_shadow_bias.zw * _2845));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2845 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2826);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_shadow_tex)\n{\n    if (_890.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4347 = int(_2587.fa_shadow_cfg.x + 0.5);\n    if (_4347 < 1)\n    {\n        return 1.0;\n    }\n    bool _4356 = _2587.fa_shadow_lcfg.y > 0.5;\n    float _4366 = dot(world - _2587.fa_shadow_eye.xyz, _2587.fa_shadow_fwd.xyz);\n    float _4369;\n    if (_4356)\n    {\n        _4369 = _2587.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4347 - 1;\n        _4369 = fa_shadow_split_at(param, _2587);\n    }\n    if (_4366 > _4369)\n    {\n        return 1.0;\n    }\n    int _4391 = int(_2587.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4356)\n    {\n        int _4408 = int(_2587.fa_vsm_sel.w + 0.5);\n        float _4423 = log2(fast::max(((_2587.fa_vsm_sel.x * _4366) + _2587.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2587.fa_vsm_sel.z;\n        int _4428 = clamp(int(floor(_4423)), 0, _4408);\n        own = _4428;\n        if (((_2587.fa_shadow_cfg.y > 0.0) && (_4423 > 0.0)) && (_4428 < _4408))\n        {\n            t = fast::clamp((fract(_4423) - (1.0 - _2587.fa_shadow_cfg.y)) / _2587.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4453 = (_4391 == 2) && (own < _4408);\n        wide = _4453;\n        int _4455;\n        if (_4453)\n        {\n            _4455 = min((own + 2), _4408);\n        }\n        else\n        {\n            _4455 = own;\n        }\n        m = _4455;\n        end = _4408 + 1;\n        tries = _4408 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4471 = _4347 > 1;\n        bool _4478;\n        if (_4471)\n        {\n            _4478 = _4366 > _2587.fa_shadow_split.x;\n        }\n        else\n        {\n            _4478 = _4471;\n        }\n        if (_4478)\n        {\n            m = 1;\n        }\n        bool _4482 = _4347 > 2;\n        bool _4489;\n        if (_4482)\n        {\n            _4489 = _4366 > _2587.fa_shadow_split.y;\n        }\n        else\n        {\n            _4489 = _4482;\n        }\n        if (_4489)\n        {\n            m = 2;\n        }\n        bool _4493 = _4347 > 3;\n        bool _4500;\n        if (_4493)\n        {\n            _4500 = _4366 > _2587.fa_shadow_split.z;\n        }\n        else\n        {\n            _4500 = _4493;\n        }\n        if (_4500)\n        {\n            m = 3;\n        }\n        int _4504 = min(_4347, 4);\n        end = _4504;\n        tries = _4504;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4356)\n    {\n        pa = float4(dot(world, _2587.fa_vsm_ax.xyz), dot(world, _2587.fa_vsm_ay.xyz), dot(n, _2587.fa_vsm_ax.xyz), dot(n, _2587.fa_vsm_ay.xyz));\n        float _4540 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4546 = sqrt(1.0 - (_4540 * _4540));\n        pb = float4(dot(world, _2587.fa_vsm_az.xyz), dot(n, _2587.fa_vsm_az.xyz), _4546, fast::min(_4546 / fast::max(_4540, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4639;\n    int _4710;\n    float _4738;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4356)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4593 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2587);\n            float _4595 = _4593.w;\n            bool _4596 = _4595 >= 0.0;\n            has = _4596;\n            none = (_4595 > (-1.5)) && (!_4596);\n            if (_4596)\n            {\n                float4 param_3 = _4593;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4616 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2587);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4616;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4632 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2587);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4632;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4639 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4639 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4391;\n            float param_25 = _2587.fa_shadow_cfg.w;\n            float param_26 = _4639;\n            float _4681 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _890, fa_shadow_smp, gl_FragCoord, _2587, fa_shadow_tex);\n            v = _4681;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4710 = end;\n            }\n            else\n            {\n                _4710 = m + 1;\n            }\n            m = _4710;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4356)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2587.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4738 = fa_shadow_split_at(param_27, _2587);\n                }\n                else\n                {\n                    _4738 = _2587.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4757 = _2587.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2587) - _4738, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4366 - (fa_shadow_split_at(param_29, _2587) - _4757)) / _4757, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4356)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4356)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4806 = fast::max(_2587.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2587.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4366 - (_2587.fa_shadow_split.x - _4806)) / _4806, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4827;\n        if ((found + 1) < _4347)\n        {\n            _4827 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4827 = 1.0;\n        }\n        s = mix(s, _4827, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4999 = _890.fa_ct_b.y > 0.5;\n    bool _5005;\n    if (_4999)\n    {\n        _5005 = _890.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5005 = _4999;\n    }\n    if (_5005)\n    {\n        float _5019 = dot(_890.fa_ct_fwd.xyz, fa_world_pos) + _890.fa_ct_fwd.w;\n        float4 _5027 = float4(fa_world_pos, 1.0);\n        float _5033 = dot(_890.fa_ct_vpw, _5027);\n        if (_5033 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5052 = float2(dot(_890.fa_ct_vpx, _5027), dot(_890.fa_ct_vpy, _5027)) / float2(_5033);\n            float _5057 = (_5052.x * 0.5) + 0.5;\n            float _5061;\n            if (_890.fa_ct_a.y > 0.5)\n            {\n                _5061 = (_5052.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5061 = 0.5 - (_5052.y * 0.5);\n            }\n            bool _5077 = _5057 >= 0.0;\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5057 < 1.0;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            bool _5089;\n            if (_5083)\n            {\n                _5089 = _5061 >= 0.0;\n            }\n            else\n            {\n                _5089 = _5083;\n            }\n            bool _5095;\n            if (_5089)\n            {\n                _5095 = _5061 < 1.0;\n            }\n            else\n            {\n                _5095 = _5089;\n            }\n            if (_5095)\n            {\n                float4 _5120 = fa_screen_tex.read(uint2(clamp(int2(float2(_5057, _5061) * _890.fa_ct_a.zw), int2(0), int2(_890.fa_ct_a.zw) - int2(1))), 0);\n                bool _5123 = _5120.w > 0.5;\n                bool _5139;\n                if (_5123)\n                {\n                    _5139 = abs(_5019 - _5120.x) <= (((0.00200000009499490261077880859375 * _5019) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5139 = _5123;\n                }\n                if (_5139)\n                {\n                    rt_hit = true;\n                    rt_vis = _5120.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5146 = !rt_hit;\n    bool _5153;\n    if (!_5146)\n    {\n        _5153 = _890.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5153 = _5146;\n    }\n    if (_5153)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5162 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _890, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2587, fa_shadow_tex);\n        sun = _5162;\n    }\n    if (rt_hit)\n    {\n        float _5169;\n        if (_890.fa_ct_b.z > 0.5)\n        {\n            _5169 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5169 = rt_vis;\n        }\n        return _5169;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5192 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5195 = _5192.w > 0.5;\n    bool _5205;\n    if (_5195)\n    {\n        _5205 = abs(d - _5192.x) <= tol;\n    }\n    else\n    {\n        _5205 = _5195;\n    }\n    if (_5205)\n    {\n        best = fast::min(best, mod(floor(_5192.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2587)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3422 = int(face.y + 0.5);\n    int _3433 = 32 >> _3422;\n    int _3436 = 32 >> ((want < _3422) ? _3422 : want);\n    int n = _3436;\n    float2 _3448 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3460 = int2(fast::clamp(floor(_3448 * float(_3436)), float2(0.0), float2(float(_3436 - 1))));\n    int2 page = _3460;\n    int _3478 = (((((_3433 * _3433) - (_3436 * _3436)) * 4) / 3) + (_3460.y * _3436)) + _3460.x;\n    int param = int(face.x + 0.5) + (_3478 >> 2);\n    float4 _3488 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3491 = _3478 & 3;\n    float _3495;\n    if (_3491 == 0)\n    {\n        _3495 = _3488.x;\n    }\n    else\n    {\n        float _3503;\n        if (_3491 == 1)\n        {\n            _3503 = _3488.y;\n        }\n        else\n        {\n            float _3511;\n            if (_3491 == 2)\n            {\n                _3511 = _3488.z;\n            }\n            else\n            {\n                _3511 = _3488.w;\n            }\n            _3503 = _3511;\n        }\n        _3495 = _3503;\n    }\n    if (_3495 < 0.5)\n    {\n        return -1;\n    }\n    int _3530 = int(_3495 + 0.5);\n    int _3534 = (_3530 >> 14) & 15;\n    int _3536 = 32 >> _3534;\n    n = _3536;\n    float _3539 = float(_3536);\n    page = int2(fast::clamp(floor(_3448 * _3539), float2(0.0), float2(float(_3536 - 1))));\n    int _3551 = (_3530 & 16383) - 1;\n    int _3556 = int(_2587.fa_vsm_az.w + 0.5);\n    float _3567 = ((2.0 * face.z) * q.z) / (_3539 * 128.0);\n    float _3572;\n    if (biases.y > 0.0)\n    {\n        _3572 = biases.y;\n    }\n    else\n    {\n        _3572 = 1.5 * _3567;\n    }\n    float3 _3586 = q + (dq * _3572);\n    float _3594 = _3586.z;\n    int _3614 = _3551 / _3556;\n    float2 _3624 = float2(float(_3551 - (_3614 * _3556)), float(_3614)) * 136.0;\n    uv = ((_3624 + float2(4.0)) + fast::clamp(((((_3586.xy / float2((2.0 * face.z) * fast::max(_3594, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2587.fa_vsm_atlas.xy;\n    rect = float4((_3624 + float2(0.5)) / _2587.fa_vsm_atlas.xy, (_3624 + float2(135.5)) / _2587.fa_vsm_atlas.xy);\n    float _3654;\n    if (biases.x > 0.0)\n    {\n        _3654 = biases.x;\n    }\n    else\n    {\n        _3654 = 1.5 * _3567;\n    }\n    z = float4(_3594 - (_3654 * (1.0 + (0.5 * biases.z))), _3567, (_3567 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3530 >> 18);\n    return _3534;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_shadow_tex)\n{\n    bool _3688 = _890.fa_pbr.z < 0.5;\n    bool _3695;\n    if (!_3688)\n    {\n        _3695 = _2587.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3695 = _3688;\n    }\n    if (_3695)\n    {\n        return 1.0;\n    }\n    int param = (int(_2587.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3708 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3709 = _3708.x;\n    if (_3709 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3718 = int(_3709 + 0.5);\n    int param_1 = _3718;\n    float4 _3722 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3718 + 1;\n    float4 _3727 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3730 = _3722.y;\n    if (_3730 > 0.0)\n    {\n        float _3747 = 1.0 - smoothstep(0.75 * _3730, _3730, length(world - _2587.fa_shadow_eye.xyz));\n        fade = _3747;\n        if (_3747 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3755 = _3722.x;\n    bool _3756 = _3755 > 2.5;\n    int face = 0;\n    bool _3760 = _3755 > 3.5;\n    bool _3772;\n    if (!_3760)\n    {\n        bool _3765 = !_3756;\n        bool _3771;\n        if (_3765)\n        {\n            _3771 = _3755 > 1.5;\n        }\n        else\n        {\n            _3771 = _3765;\n        }\n        _3772 = _3771;\n    }\n    else\n    {\n        _3772 = _3760;\n    }\n    if (_3772)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3786 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3792 = sqrt(1.0 - (_3786 * _3786));\n    int _3797 = int(_3722.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3756)\n    {\n        int param_4 = _3718 + 2;\n        float4 _3816 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3718 + 3) + face;\n        float4 _3823 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3823.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3834 = world - lpos;\n        float3 axis;\n        if (_3760)\n        {\n            int param_6 = face;\n            float3 param_7 = _3834;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3792;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3718 + 4;\n            float3 _3864 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3718 + 5;\n            float3 _3870 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3718 + 6;\n            float3 _3876 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3834, _3864), dot(_3834, _3870), dot(_3834, _3876));\n            float3 _3896 = float3(dot(n, _3864), dot(n, _3870), dot(n, _3876));\n            axis = _3896;\n            dq = _3896 * _3792;\n        }\n        planes = _3816.xy;\n        bool _3906 = q.z < _3816.x;\n        bool _3915;\n        if (!_3906)\n        {\n            _3915 = q.z > planes.y;\n        }\n        else\n        {\n            _3915 = _3906;\n        }\n        bool _3928;\n        if (!_3915)\n        {\n            _3928 = abs(q.x) > (_3816.w * q.z);\n        }\n        else\n        {\n            _3928 = _3915;\n        }\n        bool _3941;\n        if (!_3928)\n        {\n            _3941 = abs(q.y) > (_3816.w * q.z);\n        }\n        else\n        {\n            _3941 = _3928;\n        }\n        if (_3941)\n        {\n            return 1.0;\n        }\n        float _3948 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3727.xy, fast::min(sqrt(1.0 - (_3948 * _3948)) / fast::max(abs(dot(n, _3834)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3823.xy, _3816.w, 0.0);\n        int _4021 = clamp(int(floor(log2(fast::max(fast::max((_2587.fa_vsm_sel.x * dot(world - _2587.fa_shadow_eye.xyz, _2587.fa_shadow_fwd.xyz)) + _2587.fa_vsm_sel.y, 0.0) / fast::max(_3816.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3727.z)), int(_3823.z + 0.5), 5);\n        own = _4021;\n        bool _4026 = (_3797 == 2) && (_4021 < 5);\n        wide = _4026;\n        tries = _4026 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4035 = (_3718 + 2) + (face * 6);\n        int param_15 = _4035;\n        int param_16 = _4035 + 1;\n        int param_17 = _4035 + 3;\n        float4 _4049 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4035 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4035 + 5;\n        float4 _4058 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4070 = _4058.x * fast::max(dot(_4049, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4087 = fast::clamp(dot(n, _4049.xyz), -1.0, 1.0);\n        float _4106 = fast::min(sqrt(1.0 - (_4087 * _4087)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4049, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4109 = _3727.y;\n        float _4111;\n        if (_4109 > 0.0)\n        {\n            _4111 = _4109;\n        }\n        else\n        {\n            _4111 = 1.5 * _4070;\n        }\n        float4 _4131 = float4(world + (n * (_4111 * _3792)), 1.0);\n        float _4135 = dot(_4049, _4131);\n        if (_4135 < _4058.y)\n        {\n            return 1.0;\n        }\n        float2 _4152 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4131), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4131)) / float2(_4135);\n        uv = _4152;\n        bool _4157 = _4152.x < rect.x;\n        bool _4166;\n        if (!_4157)\n        {\n            _4166 = uv.x > rect.z;\n        }\n        else\n        {\n            _4166 = _4157;\n        }\n        bool _4175;\n        if (!_4166)\n        {\n            _4175 = uv.y < rect.y;\n        }\n        else\n        {\n            _4175 = _4166;\n        }\n        bool _4184;\n        if (!_4175)\n        {\n            _4184 = uv.y > rect.w;\n        }\n        else\n        {\n            _4184 = _4175;\n        }\n        if (_4184)\n        {\n            return 1.0;\n        }\n        float _4190 = _3727.x;\n        float _4192;\n        if (_4190 > 0.0)\n        {\n            _4192 = _4190;\n        }\n        else\n        {\n            _4192 = 1.5 * _4070;\n        }\n        z = float4(_4135 - (_4192 * (1.0 + (0.5 * _4106))), _4070, (_4070 * fast::min(_4106, 3.0)) * 0.5, 0.0);\n        planes = _4058.yz;\n    }\n    float s = -1.0;\n    int _4232;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4264;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3756)\n        {\n            if (wide)\n            {\n                _4232 = min((own + 2), 5);\n            }\n            else\n            {\n                _4232 = own;\n            }\n            int param_20 = _4232;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4253 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2587);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4253;\n            if (_4253 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4264 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4264 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3797;\n        float param_37 = _3722.w;\n        float param_38 = _4264;\n        float _4307 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _890, fa_shadow_smp, gl_FragCoord, _2587, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4307 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4307;\n        if (_3756)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4327;\n    if (s < 0.0)\n    {\n        _4327 = 1.0;\n    }\n    else\n    {\n        _4327 = mix(1.0, s, fade);\n    }\n    return _4327;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5225 = _890.fa_ct_b.w > 0.5;\n    bool _5231;\n    if (_5225)\n    {\n        _5231 = _890.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5231 = _5225;\n    }\n    bool _5237;\n    if (_5231)\n    {\n        _5237 = _2587.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5237 = _5231;\n    }\n    if (_5237)\n    {\n        int param = (int(_2587.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5249 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5250 = _5249.z;\n        if (_5250 > 0.5)\n        {\n            traced = true;\n            float _5263 = dot(_890.fa_ct_fwd.xyz, world) + _890.fa_ct_fwd.w;\n            float _5269 = ((0.00200000009499490261077880859375 * _5263) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5275 = float4(world, 1.0);\n            float _5280 = dot(_890.fa_ct_vpw, _5275);\n            if (_5280 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5297 = float2(dot(_890.fa_ct_vpx, _5275), dot(_890.fa_ct_vpy, _5275)) / float2(_5280);\n                float _5302 = (_5297.x * 0.5) + 0.5;\n                float _5306;\n                if (_890.fa_ct_a.y > 0.5)\n                {\n                    _5306 = (_5297.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5306 = 0.5 - (_5297.y * 0.5);\n                }\n                bool _5322 = _5302 >= 0.0;\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5302 < 1.0;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                bool _5334;\n                if (_5328)\n                {\n                    _5334 = _5306 >= 0.0;\n                }\n                else\n                {\n                    _5334 = _5328;\n                }\n                bool _5340;\n                if (_5334)\n                {\n                    _5340 = _5306 < 1.0;\n                }\n                else\n                {\n                    _5340 = _5334;\n                }\n                if (_5340)\n                {\n                    int2 _5347 = int2(_890.fa_ct_a.zw);\n                    int2 _5358 = clamp(int2(float2(_5302, _5306) * _890.fa_ct_a.zw), int2(0), _5347 - int2(1));\n                    float _5362;\n                    if (_5250 < 1.5)\n                    {\n                        _5362 = 1.0;\n                    }\n                    else\n                    {\n                        _5362 = (_5250 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5377 = fa_screen_tex.read(uint2(_5358), 0);\n                    bool _5380 = _5377.w > 0.5;\n                    bool _5390;\n                    if (_5380)\n                    {\n                        _5390 = abs(_5263 - _5377.x) <= _5269;\n                    }\n                    else\n                    {\n                        _5390 = _5380;\n                    }\n                    if (_5390)\n                    {\n                        best = mod(floor(_5377.z / _5362), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5358 + int2(-1);\n                        int2 param_2 = _5347;\n                        float param_3 = _5263;\n                        float param_4 = _5269;\n                        float param_5 = _5362;\n                        float param_6 = best;\n                        float _5415 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5415;\n                        int2 param_7 = _5358 + int2(0, -1);\n                        int2 param_8 = _5347;\n                        float param_9 = _5263;\n                        float param_10 = _5269;\n                        float param_11 = _5362;\n                        float param_12 = _5415;\n                        float _5430 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5430;\n                        int2 param_13 = _5358 + int2(1, -1);\n                        int2 param_14 = _5347;\n                        float param_15 = _5263;\n                        float param_16 = _5269;\n                        float param_17 = _5362;\n                        float param_18 = _5430;\n                        float _5445 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5445;\n                        int2 param_19 = _5358 + int2(-1, 0);\n                        int2 param_20 = _5347;\n                        float param_21 = _5263;\n                        float param_22 = _5269;\n                        float param_23 = _5362;\n                        float param_24 = _5445;\n                        float _5460 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5460;\n                        int2 param_25 = _5358 + int2(1, 0);\n                        int2 param_26 = _5347;\n                        float param_27 = _5263;\n                        float param_28 = _5269;\n                        float param_29 = _5362;\n                        float param_30 = _5460;\n                        float _5475 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5475;\n                        int2 param_31 = _5358 + int2(-1, 1);\n                        int2 param_32 = _5347;\n                        float param_33 = _5263;\n                        float param_34 = _5269;\n                        float param_35 = _5362;\n                        float param_36 = _5475;\n                        float _5490 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5490;\n                        int2 param_37 = _5358 + int2(0, 1);\n                        int2 param_38 = _5347;\n                        float param_39 = _5263;\n                        float param_40 = _5269;\n                        float param_41 = _5362;\n                        float param_42 = _5490;\n                        float _5505 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5505;\n                        int2 param_43 = _5358 + int2(1);\n                        int2 param_44 = _5347;\n                        float param_45 = _5263;\n                        float param_46 = _5269;\n                        float param_47 = _5362;\n                        float param_48 = _5505;\n                        float _5520 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5520;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5523 = !traced;\n    bool _5530;\n    if (!_5523)\n    {\n        _5530 = _890.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5530 = _5523;\n    }\n    if (_5530)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5543 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _890, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2587, fa_shadow_tex);\n        m = _5543;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_screen_tex)\n{\n    bool _7675 = _890.fa_ct_a.x < 0.5;\n    bool _7682;\n    if (!_7675)\n    {\n        _7682 = _2587.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7682 = _7675;\n    }\n    if (_7682)\n    {\n        return 1.0;\n    }\n    int param = (int(_2587.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7695 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7696 = _7695.y;\n    float len = _7696;\n    if (_7696 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7706 = _890.fa_stereo_px.x > 0.0;\n    bool _7714;\n    if (_7706)\n    {\n        _7714 = gl_FragCoord.x >= _890.fa_stereo_px.x;\n    }\n    else\n    {\n        _7714 = _7706;\n    }\n    float4 _7715;\n    if (_7714)\n    {\n        _7715 = _890.fa_camera_pos_r;\n    }\n    else\n    {\n        _7715 = _890.fa_camera_pos;\n    }\n    float _7726 = length(world - _7715.xyz);\n    float _7735 = 1.0 - smoothstep(0.5 * _890.fa_ct_b.x, _890.fa_ct_b.x, _7726);\n    if (_7735 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7741 = len;\n    float _7744 = fast::min(_7741, 0.89999997615814208984375 * dist);\n    len = _7744;\n    float _7749 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7726);\n    float _7754 = _7749 + (0.5 * _7744);\n    float3 _7760 = world + (gn * _7749);\n    float _7762 = fa_shadow_noise(_890, gl_FragCoord);\n    float occ = 0.0;\n    float _7823;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7777 = (float(k) + _7762) * 0.083333335816860198974609375;\n        float3 _7785 = _7760 + (l * (_7777 * len));\n        float4 _7791 = float4(_7785, 1.0);\n        float _7796 = dot(_890.fa_ct_vpw, _7791);\n        if (_7796 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7814 = float2(dot(_890.fa_ct_vpx, _7791), dot(_890.fa_ct_vpy, _7791)) / float2(_7796);\n        float _7818 = _7814.x * 0.5;\n        float _7819 = _7818 + 0.5;\n        if (_890.fa_ct_a.y > 0.5)\n        {\n            _7823 = (_7814.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7823 = 0.5 - (_7814.y * 0.5);\n        }\n        bool _7839 = _7819 < 0.0;\n        bool _7846;\n        if (!_7839)\n        {\n            _7846 = _7819 >= 1.0;\n        }\n        else\n        {\n            _7846 = _7839;\n        }\n        bool _7853;\n        if (!_7846)\n        {\n            _7853 = _7823 < 0.0;\n        }\n        else\n        {\n            _7853 = _7846;\n        }\n        bool _7860;\n        if (!_7853)\n        {\n            _7860 = _7823 >= 1.0;\n        }\n        else\n        {\n            _7860 = _7853;\n        }\n        if (_7860)\n        {\n            break;\n        }\n        float4 _7884 = fa_screen_tex.read(uint2(clamp(int2(float2(_7819, _7823) * _890.fa_ct_a.zw), int2(0), int2(_890.fa_ct_a.zw) - int2(1))), 0);\n        if (_7884.w < 0.5)\n        {\n            continue;\n        }\n        float _7902 = (dot(_890.fa_ct_fwd.xyz, _7785) + _890.fa_ct_fwd.w) - _7884.x;\n        if ((_7902 > _7749) && (_7902 < _7754))\n        {\n            occ = fast::max(occ, (1.0 - (_7777 * _7777)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7819, 0.5 - _7818), fast::min(_7823, 1.0 - _7823))));\n        }\n    }\n    return 1.0 - (occ * _7735);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2587, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8563 = fa_baked_keep(param, fa_pv_cover, _890, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8563 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _890, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8589 = fa_light_sample_n(param_2, param_3, param_4, _890, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14214 = _8589.color;\n    float _14215 = _8589.attenuation;\n    float _14216 = _8589.shadow;\n    bool _8593 = shadow_always || fa_light_is_area;\n    bool _8600;\n    if (!_8593)\n    {\n        _8600 = _2587.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8600 = _8593;\n    }\n    bool _8609;\n    if (!_8600)\n    {\n        _8609 = dot(seen, _8589.direction) > 0.0;\n    }\n    else\n    {\n        _8609 = _8600;\n    }\n    bool _8618;\n    if (!_8609)\n    {\n        _8618 = dot(coat, _8589.direction) > 0.0;\n    }\n    else\n    {\n        _8618 = _8609;\n    }\n    bool _8625;\n    if (_8618)\n    {\n        _8625 = _8589.type == 0;\n    }\n    else\n    {\n        _8625 = _8618;\n    }\n    if (_8625 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8589.direction;\n        float _8636 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _890, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2587, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14216 = _8636;\n        _14214 *= _8636;\n    }\n    else\n    {\n        bool _8651;\n        if (_8618)\n        {\n            _8651 = _8589.type != 0;\n        }\n        else\n        {\n            _8651 = _8618;\n        }\n        bool _8657;\n        if (_8651)\n        {\n            _8657 = _14215 > 0.0;\n        }\n        else\n        {\n            _8657 = _8651;\n        }\n        if (_8657)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _890);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8589.direction;\n            float _8676 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _890, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2587, fa_shadow_tex, fa_screen_tex);\n            _14216 = _8676;\n            _14214 *= _8676;\n        }\n    }\n    bool _8690;\n    if (_8618)\n    {\n        _8690 = _890.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8690 = _8618;\n    }\n    bool _8696;\n    if (_8690)\n    {\n        _8696 = _14215 > 0.0;\n    }\n    else\n    {\n        _8696 = _8690;\n    }\n    if (_8696)\n    {\n        float _8703;\n        if (_8589.type == 0)\n        {\n            _8703 = 1000000000.0;\n        }\n        else\n        {\n            _8703 = _8589._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8589.direction;\n        float param_18 = _8703;\n        float _8721 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _890, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2587, fa_screen_tex);\n        _14216 *= _8721;\n        _14214 *= _8721;\n    }\n    float _8734 = _14215;\n    float _8735 = _8734 * _8563;\n    _14215 = _8735;\n    float3 _8739 = _14214;\n    float3 _8740 = _8739 * _8563;\n    _14214 = _8740;\n    return LightSample{ _8589.direction, _8740, _8735, _14216, _8589._distance, _8589.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8811 = v - (n * dot(v, n));\n    float3 t = _8811;\n    float _8815 = dot(_8811, _8811);\n    float l2 = _8815;\n    if (_8815 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8825;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8825 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8825 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8825;\n        l2 = dot(_8825, _8825);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9212;\n    if ((j == 0) || (j == 7))\n    {\n        _9212 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9222;\n        if ((j == 3) || (j == 4))\n        {\n            _9222 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9222 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9212 = _9222;\n    }\n    float _9243;\n    if ((j == 1) || (j == 2))\n    {\n        _9243 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9252;\n        if ((j == 5) || (j == 6))\n        {\n            _9252 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9252 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9243 = _9252;\n    }\n    return (pc + (ex * _9212)) + (ey * _9243);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8860 = dot(a, a);\n    float _8864 = dot(b, b);\n    if ((_8860 < 1.0000000195414813782625560981111e-24) || (_8864 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8878 = a * rsqrt(_8860);\n    float3 _8883 = b * rsqrt(_8864);\n    float _8887 = dot(_8878, _8883);\n    float _8890 = abs(_8887);\n    float g = (((((((((((0.0416471660137176513671875 * _8890) - 0.1924748718738555908203125) * _8890) + 0.4179156124591827392578125) * _8890) - 0.616057217121124267578125) * _8890) + 0.777722418308258056640625) * _8890) - 0.999542415142059326171875) * _8890) + 1.570791721343994140625;\n    if (_8887 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8887 * _8887), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8878, _8883) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8947 = a.z > 0.0;\n    bool _8951 = b.z > 0.0;\n    if (_8947 && _8951)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8947 != _8951)\n        {\n            float3 _8986 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8986.z = 0.0;\n            if (_8947)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8986;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8986;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8986;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8986;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9035 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9061 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9087 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9113 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9035;\n    float3 param_1 = _9061;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9061;\n    float3 param_7 = _9087;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9087;\n    float3 param_13 = _9113;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9113;\n    float3 param_19 = _9035;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9281 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9299;\n    for (int k = 0; k < (2 * _9281); k++)\n    {\n        bool _9296 = k >= _9281;\n        if (_9296)\n        {\n            _9299 = k - _9281;\n        }\n        else\n        {\n            _9299 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9281 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9345 = 2 * _9299;\n            int param_4 = _9345 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9345 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9345 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9296));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9393 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9296)\n        {\n            float2 _14538 = sum;\n            _14538.y = _14538.y + _9393;\n            sum = _14538;\n        }\n        else\n        {\n            float2 _14541 = sum;\n            _14541.x = _14541.x + _9393;\n            sum = _14541;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9417 = fa_light_base(param, _890);\n    int param_1 = _9417;\n    int param_2 = _9417 + 1;\n    int param_3 = _9417 + 2;\n    int param_4 = _9417 + 4;\n    float4 _9439 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9417 + 5;\n    float4 _9444 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9417 + 6;\n    float4 _9449 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9450 = _9449.w;\n    float3 _9455 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9457 = _9450 < 1.5;\n    bool _9464;\n    if (_9457)\n    {\n        _9464 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9455) >= 0.0;\n    }\n    else\n    {\n        _9464 = _9457;\n    }\n    if (_9464)\n    {\n        return float3(0.0);\n    }\n    bool _9473 = (_9450 > 0.5) && _9457;\n    float _9477 = _9473 ? 1.0539000034332275390625 : 1.0;\n    float3 _9480 = _9439.xyz;\n    float _9482 = _9439.w;\n    float3 _9488 = _9444.xyz;\n    float _9490 = _9444.w;\n    float3 up = _9488 * (_9490 * _9477);\n    float _9496;\n    if (_9473)\n    {\n        _9496 = (3.1415927410125732421875 * _9482) * _9482;\n    }\n    else\n    {\n        _9496 = (4.0 * _9482) * _9490;\n    }\n    if (_9450 > 1.5)\n    {\n        float3 _9522 = cross(_9480, -_9455);\n        float3 perp = _9522;\n        float _9526 = dot(_9522, _9522);\n        float3 _9529;\n        if (_9526 > 1.0000000133514319600180897396058e-10)\n        {\n            _9529 = perp * rsqrt(_9526);\n        }\n        else\n        {\n            _9529 = _9488;\n        }\n        perp = _9529;\n        up = _9529 * _9490;\n    }\n    float _9550 = fast::max(_9496, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9560 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9560;\n    float3 param_10 = n;\n    float3 param_11 = _9455;\n    float3 param_12 = _9560;\n    float3 param_13 = n;\n    float3 param_14 = _9480 * (_9482 * _9477);\n    float3 param_15 = _9560;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9591 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9591;\n    float2 param_21 = _9591 + float2(64.0, 0.0);\n    float4 _9601 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9450;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9613 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9613.x) + (((f0 * _9601.x) + ((float3(f90) - f0) * _9601.y)) * _9613.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9455, _9455)) + _9550) / _9550) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _890) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7286 = 1.0 / alpha;\n    return ((2.0 + _7286) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7286)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7321 = fast::max(dot(L.nc, l), 0.0);\n    float _7327 = fast::max(dot(L.nc, h), 0.0);\n    float _7336 = ((_7327 * _7327) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7336) * _7336)) * (0.5 / fast::max(mix((2.0 * _7321) * L.coat_ndv, _7321 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7321)) * _7321;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _890, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9650;\n    if (bool(L.sheen_on))\n    {\n        _9650 = L.sheen_scale;\n    }\n    else\n    {\n        _9650 = 1.0;\n    }\n    float3 result = base * (L.keep * _9650);\n    float3 _9663 = fast::normalize(l + v);\n    int param = li;\n    float3 _9674 = fa_light_rgb(param, _890, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9683 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9663), 0.0);\n        float param_3 = _9683;\n        float param_4 = ndv;\n        result += ((L.sheen * _9674) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9683)) * _9683) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9663;\n        float param_8 = fast::max(dot(v, _9663), 0.0);\n        result += (_9674 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7189 = tdh / at;\n    float _7193 = bdh / ab;\n    float _7205 = ((_7189 * _7189) + (_7193 * _7193)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7205) * _7205);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7389 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7393 = fast::max(_7389 * 0.25, 1.0);\n    float _7415 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7419 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7415) * powr(sqrt(fast::max(1.0 - (_7415 * _7415), 0.0)), _7389)) * (_7389 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7419) * powr(sqrt(fast::max(1.0 - (_7419 * _7419), 0.0)), _7393)) * (_7393 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7466 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7479 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7545 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7545) * _7545);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7479 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7466);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7479;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7479 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7466, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7466));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6453 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6456 = _6453.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6456 * _6456, exp2((-9.27999973297119140625) * ndv)) * _6456) + _6453.y)) + _6453.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5888 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5895 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5902 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5908 = dot(bx.xyz, d);\n    float _5912 = dot(by.xyz, d);\n    float _5916 = dot(bz.xyz, d);\n    float _5922;\n    if (_5908 > 9.9999999747524270787835121154785e-07)\n    {\n        _5922 = (1.0 - _5888) / _5908;\n    }\n    else\n    {\n        float _5936;\n        if (_5908 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5936 = ((-1.0) - _5888) / _5908;\n        }\n        else\n        {\n            _5936 = 1000000015047466219876688855040.0;\n        }\n        _5922 = _5936;\n    }\n    float tx = _5922;\n    float _5953;\n    if (_5912 > 9.9999999747524270787835121154785e-07)\n    {\n        _5953 = (1.0 - _5895) / _5912;\n    }\n    else\n    {\n        float _5966;\n        if (_5912 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5966 = ((-1.0) - _5895) / _5912;\n        }\n        else\n        {\n            _5966 = 1000000015047466219876688855040.0;\n        }\n        _5953 = _5966;\n    }\n    float ty = _5953;\n    float _5982;\n    if (_5916 > 9.9999999747524270787835121154785e-07)\n    {\n        _5982 = (1.0 - _5902) / _5916;\n    }\n    else\n    {\n        float _5995;\n        if (_5916 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5995 = ((-1.0) - _5902) / _5916;\n        }\n        else\n        {\n            _5995 = 1000000015047466219876688855040.0;\n        }\n        _5982 = _5995;\n    }\n    float _6007 = tx;\n    float _6010 = (_6007 > 0.0) ? _6007 : 1000000015047466219876688855040.0;\n    tx = _6010;\n    float _6011 = ty;\n    float _6014 = (_6011 > 0.0) ? _6011 : 1000000015047466219876688855040.0;\n    ty = _6014;\n    float _6024 = fast::min(_6010, fast::min(_6014, (_5982 > 0.0) ? _5982 : 1000000015047466219876688855040.0));\n    if (_6024 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6040 = (fa_world_pos + (d * _6024)) - posw.xyz;\n    float3 _6045;\n    if (dot(_6040, _6040) > 1.0000000133514319600180897396058e-10)\n    {\n        _6045 = fast::normalize(_6040);\n    }\n    else\n    {\n        _6045 = d;\n    }\n    return _6045;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5721;\n    if (lv == 0)\n    {\n        _5721 = 0.0;\n    }\n    else\n    {\n        _5721 = res + 2.0;\n    }\n    float _5731;\n    if (lv == 0)\n    {\n        _5731 = 0.0;\n    }\n    else\n    {\n        _5731 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5721, _5731)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5777;\n    if (res > 64.5)\n    {\n        _5777 = 5.0;\n    }\n    else\n    {\n        _5777 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5792 = fast::clamp(rough, 0.0, 1.0) * (_5777 - 1.0);\n    int _5799 = int(fast::min(floor(_5792), _5777 - 2.0));\n    float _5804 = _5792 - float(_5799);\n    float3 param = d;\n    float2 _5808 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5799;\n    float2 param_4 = _5808;\n    float3 _5818 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5804 < 0.00200000009499490261077880859375)\n    {\n        return _5818;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5799 + 1;\n    float2 param_8 = _5808;\n    return mix(_5818, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5804));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _890, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6071 = (1.0 - _890.fa_rpa_tile.w) - _890.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6075 = _6071 > 0.0005000000237487256526947021484375;\n    bool _6081;\n    if (_6075)\n    {\n        _6081 = _890.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6081 = _6075;\n    }\n    if (_6081)\n    {\n        float _6087 = rough * rough;\n        float _6116 = 0.60000002384185791015625 * _6087;\n        outc = mix(mix(_890.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_890.fa_env_horizon.xyz, _890.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6087)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6116, 0.0500000007450580596923828125 + _6116, d.y))), ((_890.fa_env_sky.xyz + _890.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6087 * 0.60000002384185791015625)) * _6071;\n    }\n    float4 _6180;\n    float4 _6201;\n    float4 _6215;\n    float4 _6229;\n    float4 _6243;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _890.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6071;\n        bool _6170;\n        if (_6075)\n        {\n            _6170 = _890.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6170 = _6075;\n        }\n        bool run = _6170;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6180 = _890.fa_rpa_tile;\n            }\n            else\n            {\n                _6180 = _890.fa_rpb_tile;\n            }\n            origin = _6180.xy;\n            res = _6180.z;\n            wgt = _6180.w;\n            run = _6180.w > 0.0;\n            if (t == 1)\n            {\n                _6201 = _890.fa_rpa_pos;\n            }\n            else\n            {\n                _6201 = _890.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6215 = _890.fa_rpa_bx;\n            }\n            else\n            {\n                _6215 = _890.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6229 = _890.fa_rpa_by;\n            }\n            else\n            {\n                _6229 = _890.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6243 = _890.fa_rpa_bz;\n            }\n            else\n            {\n                _6243 = _890.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6201;\n                float4 param_2 = _6215;\n                float4 param_3 = _6229;\n                float4 param_4 = _6243;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_890);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _890, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7009 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7009, _7009) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7009), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7037;\n            if (L.aniso >= 0.0)\n            {\n                _7037 = L.b;\n            }\n            else\n            {\n                _7037 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7037, v), _7037), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7068 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7068.x) + (float3(L.f90) * _7068.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7138 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7138.x) + _7138.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _890, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _890, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _12511 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12511 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _890, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12511);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _890)\n{\n    return fast::max(floor(_890.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _890)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _890).y;\n    }\n    return float2(_890.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _890, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8005 = fa_xm_size(param, _890);\n    int param_1 = k;\n    float2 _8009 = fa_xm_origin(param_1, _890);\n    float2 _8015 = (uv * _8005) - float2(0.5);\n    float2 _8018 = fract(_8015);\n    float2 _8021 = floor(_8015);\n    float2 param_2 = _8005;\n    float2 param_3 = _8009;\n    float2 param_4 = _8021;\n    float2 param_5 = _8005;\n    float2 param_6 = _8009;\n    float2 param_7 = _8021 + float2(1.0, 0.0);\n    float2 param_8 = _8005;\n    float2 param_9 = _8009;\n    float2 param_10 = _8021 + float2(0.0, 1.0);\n    float2 param_11 = _8005;\n    float2 param_12 = _8009;\n    float2 param_13 = _8021 + float2(1.0);\n    float3 _8063 = float3(_8018.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8063), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8063), float3(_8018.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _890, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8082 = fast::max(_890.fa_tr_b.w - 1.0, 0.0);\n    float _8086 = fast::clamp(lod, 0.0, _8082);\n    int _8090 = int(floor(_8086));\n    int param = _8090;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _890, fa_shadow_smp, fa_screen_tex);\n    float _8100 = float(_8090);\n    float _8101 = _8086 - _8100;\n    bool _8103 = _8101 > 0.001000000047497451305389404296875;\n    bool _8110;\n    if (_8103)\n    {\n        _8110 = _8100 < _8082;\n    }\n    else\n    {\n        _8110 = _8103;\n    }\n    if (_8110)\n    {\n        int param_2 = _8090 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _890, fa_shadow_smp, fa_screen_tex), float3(_8101));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _890, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8136 = fa_env_brdf(param, param_1);\n    float3 _8160 = ((float3(1.0) - fast::clamp((f0 * _8136.x) + (float3(f90) * _8136.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8160;\n    float _8166 = fast::max(s.thickness, 0.0);\n    bool _8171 = _8166 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8171)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8166);\n    }\n    bool _8196 = _890.fa_tr_a.w > 1.5;\n    bool _8202;\n    if (_8196)\n    {\n        _8202 = _890.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8202 = _8196;\n    }\n    bool _8209;\n    if (!_8202)\n    {\n        _8209 = _890.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8209 = _8202;\n    }\n    if (_8209)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8224 = float4(fa_world_pos, 1.0);\n    float _8229 = dot(_890.fa_ct_vpw, _8224);\n    float2 uv0 = float2(0.5);\n    if (_8229 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8247 = float2(dot(_890.fa_ct_vpx, _8224), dot(_890.fa_ct_vpy, _8224)) / float2(_8229);\n        float _8255;\n        if (_890.fa_ct_a.y > 0.5)\n        {\n            _8255 = (_8247.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8255 = 0.5 - (_8247.y * 0.5);\n        }\n        uv0 = float2((_8247.x * 0.5) + 0.5, _8255);\n    }\n    if (_890.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8276 = fa_xm_size(param_2, _890);\n        float2 _8284 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8276);\n        if (fa_screen_tex.read(uint2(int2(_8284)), 0).w > 0.5)\n        {\n            int _8304 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8327 = abs(dx) > _8304;\n                    bool _8335;\n                    if (!_8327)\n                    {\n                        _8335 = abs(dy) > _8304;\n                    }\n                    else\n                    {\n                        _8335 = _8327;\n                    }\n                    if (_8335)\n                    {\n                        continue;\n                    }\n                    float4 _8356 = fa_screen_tex.read(uint2(int2(fast::clamp(_8284 + float2(float(dx), float(dy)), float2(0.0), _8276 - float2(1.0)))), 0);\n                    if (_8356.w > 0.5)\n                    {\n                        acc += _8356.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8160 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8171)\n    {\n        float4 _8404 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8166), 1.0);\n        float _8409 = dot(_890.fa_ct_vpw, _8404);\n        uv = float2(0.5);\n        if (_8409 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8426 = float2(dot(_890.fa_ct_vpx, _8404), dot(_890.fa_ct_vpy, _8404)) / float2(_8409);\n            float _8434;\n            if (_890.fa_ct_a.y > 0.5)\n            {\n                _8434 = (_8426.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8434 = 0.5 - (_8426.y * 0.5);\n            }\n            uv = float2((_8426.x * 0.5) + 0.5, _8434);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_890.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _890, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2587)\n{\n    if (_2587.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2587.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4871 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4874;\n            if (_4871 == 0)\n            {\n                _4874 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4882;\n                if (_4871 == 1)\n                {\n                    _4882 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4890;\n                    if (_4871 == 2)\n                    {\n                        _4890 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4898;\n                        if (_4871 == 3)\n                        {\n                            _4898 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4898 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4871 == 4));\n                        }\n                        _4890 = _4898;\n                    }\n                    _4882 = _4890;\n                }\n                _4874 = _4882;\n            }\n            paint = mix(_4874, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4930 = int(_2587.fa_shadow_cfg.x + 0.5);\n    float _4940 = dot(world - _2587.fa_shadow_eye.xyz, _2587.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4943 = _4930 > 0;\n    bool _4952;\n    if (_4943)\n    {\n        int param = _4930 - 1;\n        _4952 = _4940 <= fa_shadow_split_at(param, _2587);\n    }\n    else\n    {\n        _4952 = _4943;\n    }\n    if (_4952)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4956 = _4930 > 1;\n        bool _4963;\n        if (_4956)\n        {\n            _4963 = _4940 > _2587.fa_shadow_split.x;\n        }\n        else\n        {\n            _4963 = _4956;\n        }\n        if (_4963)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4967 = _4930 > 2;\n        bool _4974;\n        if (_4967)\n        {\n            _4974 = _4940 > _2587.fa_shadow_split.y;\n        }\n        else\n        {\n            _4974 = _4967;\n        }\n        if (_4974)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4978 = _4930 > 3;\n        bool _4985;\n        if (_4978)\n        {\n            _4985 = _4940 > _2587.fa_shadow_split.z;\n        }\n        else\n        {\n            _4985 = _4978;\n        }\n        if (_4985)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _890)\n{\n    if (_890.fa_gi_px.w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12563 = int(fa_pv_info.x + 0.5);\n    float3 _12567;\n    if (_12563 == 0)\n    {\n        _12567 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _12574;\n        if (_12563 == 1)\n        {\n            _12574 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _12574 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_12563 == 2));\n        }\n        _12567 = _12574;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12567 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9835 = int2(frag) & int2(3);\n    int _9838 = _9835.x;\n    int _9841 = _9835.y;\n    int _9842 = _9841 & 1;\n    int _9855 = _9841 >> 1;\n    return (float((4 * ((2 * ((_9838 & 1) ^ _9842)) + _9842)) + ((2 * ((_9838 >> 1) ^ _9855)) + _9855)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _890, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9878 = _890.fa_retro.z > 0.5;\n    if (_9878)\n    {\n        float3 param = c;\n        float3 _9883 = fa_linear_to_srgb(param);\n        c = _9883;\n    }\n    float _9888 = exp2(_890.fa_retro.x) - 1.0;\n    float _9893;\n    if (_890.fa_retro.y > 0.5)\n    {\n        float _9903;\n        if (gl_FragCoord.x >= _890.fa_stereo_px.x)\n        {\n            _9903 = _890.fa_stereo_px.x;\n        }\n        else\n        {\n            _9903 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9903, 0.0);\n        _9893 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9893 = 0.5;\n    }\n    c = floor((c * _9888) + float3(_9893)) / float3(_9888);\n    if (_9878)\n    {\n        float3 param_2 = c;\n        float3 _9933 = fa_srgb_to_linear(param_2);\n        c = _9933;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _890 [[buffer(1)]], constant fa_material& _9751 [[buffer(5)]], constant fa_shadows& _2587 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13735 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13735 = -_13735;\n    }\n    float2 param = in.fa_uv;\n    float2 _12816 = fa_retro_uv(param, _890, gl_FragCoord);\n    bool _12823 = _890.fa_stereo_px.x > 0.0;\n    bool _12831;\n    if (_12823)\n    {\n        _12831 = gl_FragCoord.x >= _890.fa_stereo_px.x;\n    }\n    else\n    {\n        _12831 = _12823;\n    }\n    float4 _12832;\n    if (_12831)\n    {\n        _12832 = _890.fa_camera_pos_r;\n    }\n    else\n    {\n        _12832 = _890.fa_camera_pos;\n    }\n    float3 _12844 = fast::normalize(_12832.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _890, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13735, in.fa_world_tangent, _12816, in.fa_vertex_color, _12844, short(gl_FrontFacing) };\n    Surface _12852 = fa_standard_surface(param_2, _890, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13766 = _12852.albedo;\n    float _13767 = _12852.alpha;\n    float3 _13768 = _12852.normal;\n    float _13769 = _12852.metallic;\n    float _13770 = _12852.roughness;\n    float _13771 = _12852.occlusion;\n    float3 _13772 = _12852.emission;\n    float _13773 = _12852.clearcoat;\n    float _13774 = _12852.clearcoat_roughness;\n    float3 _13775 = _12852.sheen_color;\n    float _13776 = _12852.sheen_roughness;\n    float _13777 = _12852.anisotropy;\n    float _13778 = _12852.anisotropy_rotation;\n    float _13779 = _12852.specular;\n    float _13780 = _12852.ior;\n    float3 _13781 = _12852.specular_color;\n    float _13782 = _12852.transmission;\n    float _13783 = _12852.thickness;\n    float3 _13784 = _12852.attenuation_color;\n    float _13785 = _12852.attenuation_distance;\n    float _13786 = _12852.hair;\n    float _13787 = _12852.hair_shift;\n    float _13788 = _12852.hair_secondary_shift;\n    float3 _13789 = _12852.hair_secondary_color;\n    float _13790 = _12852.hair_wrap;\n    float2 _13791 = _12852.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13735, in.fa_world_tangent, _12816, in.fa_vertex_color, _12844, short(gl_FrontFacing) };\n    Surface param_4 = _12852;\n    surface(param_3, param_4, tint, _9751);\n    _13766 = param_4.albedo;\n    _13767 = param_4.alpha;\n    _13768 = param_4.normal;\n    _13769 = param_4.metallic;\n    _13770 = param_4.roughness;\n    _13771 = param_4.occlusion;\n    _13772 = param_4.emission;\n    _13773 = param_4.clearcoat;\n    _13774 = param_4.clearcoat_roughness;\n    _13775 = param_4.sheen_color;\n    _13776 = param_4.sheen_roughness;\n    _13777 = param_4.anisotropy;\n    _13778 = param_4.anisotropy_rotation;\n    _13779 = param_4.specular;\n    _13780 = param_4.ior;\n    _13781 = param_4.specular_color;\n    _13782 = param_4.transmission;\n    _13783 = param_4.thickness;\n    _13784 = param_4.attenuation_color;\n    _13785 = param_4.attenuation_distance;\n    _13786 = param_4.hair;\n    _13787 = param_4.hair_shift;\n    _13788 = param_4.hair_secondary_shift;\n    _13789 = param_4.hair_secondary_color;\n    _13790 = param_4.hair_wrap;\n    _13791 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13735;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _890, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13766 = param_7;\n    _13768 = param_8;\n    if (_890.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773, _13774, _13775, _13776, _13777, _13778, _13779, _13780, _13781, _13782, _13783, _13784, _13785, _13786, _13787, _13788, _13789, _13790, _13791 };\n        float3 param_10 = _13735;\n        fa_apply_weather(param_9, param_10, fa_footprint, _890, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13766 = param_9.albedo;\n        _13767 = param_9.alpha;\n        _13768 = param_9.normal;\n        _13769 = param_9.metallic;\n        _13770 = param_9.roughness;\n        _13771 = param_9.occlusion;\n        _13772 = param_9.emission;\n        _13773 = param_9.clearcoat;\n        _13774 = param_9.clearcoat_roughness;\n        _13775 = param_9.sheen_color;\n        _13776 = param_9.sheen_roughness;\n        _13777 = param_9.anisotropy;\n        _13778 = param_9.anisotropy_rotation;\n        _13779 = param_9.specular;\n        _13780 = param_9.ior;\n        _13781 = param_9.specular_color;\n        _13782 = param_9.transmission;\n        _13783 = param_9.thickness;\n        _13784 = param_9.attenuation_color;\n        _13785 = param_9.attenuation_distance;\n        _13786 = param_9.hair;\n        _13787 = param_9.hair_shift;\n        _13788 = param_9.hair_secondary_shift;\n        _13789 = param_9.hair_secondary_color;\n        _13790 = param_9.hair_wrap;\n        _13791 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_890.fa_emissive.w > 0.5)\n    {\n        result = _13766;\n    }\n    else\n    {\n        float3 _12904 = fast::normalize(_13768);\n        bool _12910 = _890.fa_gi_px.z > 0.5;\n        bool _12916;\n        if (_12910)\n        {\n            _12916 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12916 = _12910;\n        }\n        if (_12916)\n        {\n            float3 param_11 = _12904;\n            float3 param_12 = _12844;\n            fa_pv_apply(param_11, param_12, fa_pv_light, fa_pv_cover, fa_pv_info, _890, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _12927 = fast::clamp(_13769, 0.0, 1.0);\n        float _12931 = fast::clamp(_13770, 0.0500000007450580596923828125, 1.0);\n        float _12935 = _12931 * _12931;\n        float _12939 = _12935 * _12935;\n        float _12944 = fast::max(dot(_12904, _12844), 9.9999997473787516355514526367188e-05);\n        float _12950 = 1.0 - _12927;\n        float _12951 = fast::clamp(_13782, 0.0, 1.0) * _12950;\n        float3 _12960 = (_13766 * _12950) * (1.0 - _12951);\n        float3 _12967 = mix(float3(0.039999999105930328369140625), _13766, float3(_12927));\n        float3 f0 = _12967;\n        SurfaceInput param_13 = SurfaceInput{ in.fa_world_pos, _13735, in.fa_world_tangent, _12816, in.fa_vertex_color, _12844, short(gl_FrontFacing) };\n        Surface param_14 = Surface{ _13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773, _13774, _13775, _13776, _13777, _13778, _13779, _13780, _13781, _13782, _13783, _13784, _13785, _13786, _13787, _13788, _13789, _13790, _13791 };\n        float3 param_15 = _12904;\n        float3 param_16 = _12844;\n        float param_17 = _12927;\n        float param_18 = _12931;\n        float3 param_19 = _12967;\n        FaLayers _12983 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _12904;\n        float3 lit = (fa_indirect_diffuse(param_20, fa_pv_light, fa_pv_cover, _890, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12960) * _13771;\n        if (_12983.on)\n        {\n            lit *= _12983.base_scale;\n        }\n        int _13005 = fa_cl_ndir + fa_cl_local;\n        float3 _13058;\n        float _13129;\n        for (int ln = 0; ln < _13005; ln++)\n        {\n            int param_21 = ln;\n            int _13018 = fa_cl_light(param_21, _890, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_22 = _13018;\n            if (fa_baked_keep(param_22, fa_pv_cover, _890, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _13735;\n            bool _13031 = _890.fa_leaf_a.x > 0.0;\n            bool _13038;\n            if (_13031)\n            {\n                int param_23 = _13018;\n                _13038 = fa_light_type(param_23, _890, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _13038 = _13031;\n            }\n            if (_13038)\n            {\n                int param_24 = _13018;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _13735;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26, _890, fa_light_tex, fa_shadow_smp);\n            }\n            bool _13057;\n            if (_12983.on)\n            {\n                _13057 = _12983.coat > 0.0;\n            }\n            else\n            {\n                _13057 = _12983.on;\n            }\n            if (_13057)\n            {\n                _13058 = _12983.nc;\n            }\n            else\n            {\n                _13058 = _12904;\n            }\n            bool _13078;\n            if (!_13031)\n            {\n                _13078 = _12983.on && _12983.hair_on;\n            }\n            else\n            {\n                _13078 = _13031;\n            }\n            int param_27 = _13018;\n            float3 param_28 = in.fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12904;\n            float3 param_31 = _13058;\n            bool param_32 = _13078;\n            LightSample _13093 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _890, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2587, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _13100 = dot(_12904, _13093.direction);\n            float _13101 = fast::max(_13100, 0.0);\n            float _13107 = _13093.attenuation * _13093.shadow;\n            float3 _13112 = fast::normalize(_13093.direction + _12844);\n            float _13117 = fast::max(dot(_12904, _13112), 0.0);\n            float _13122 = fast::max(dot(_12844, _13112), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12983.on)\n                {\n                    _13129 = _12983.f90;\n                }\n                else\n                {\n                    _13129 = 1.0;\n                }\n                int param_33 = _13018;\n                float3 param_34 = in.fa_world_pos;\n                float3 param_35 = _12904;\n                float3 param_36 = _12844;\n                float3 param_37 = _12960;\n                float3 param_38 = f0;\n                float param_39 = _13129;\n                float param_40 = _12931;\n                float param_41 = _12944;\n                float param_42 = _13107;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, _890, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_12983.on)\n                {\n                    FaLayers param_43 = _12983;\n                    float3 param_44 = area;\n                    int param_45 = _13018;\n                    float3 param_46 = _12904;\n                    float3 param_47 = _12844;\n                    float3 param_48 = _13093.direction;\n                    float param_49 = _12944;\n                    float param_50 = _13107;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, _890, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12983.on)\n                {\n                    FaLayers param_51 = _12983;\n                    float3 param_52 = _12960;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12904;\n                    float3 param_55 = _12844;\n                    float3 param_56 = _13093.direction;\n                    float3 param_57 = _13112;\n                    float param_58 = _13101;\n                    float param_59 = _12944;\n                    float param_60 = _13117;\n                    float param_61 = _13122;\n                    float param_62 = _12935;\n                    float param_63 = _12939;\n                    int param_64 = _13018;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64, _890, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _13107));\n                }\n                else\n                {\n                    float _13231 = ((_13117 * _13117) * (_12939 - 1.0)) + 1.0;\n                    int param_65 = _13018;\n                    lit += (((_12960 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _13122, 5.0))) * (((_12939 / ((3.1415927410125732421875 * _13231) * _13231)) * (0.5 / fast::max(mix((2.0 * _13101) * _12944, _13101 + _12944, _12935), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13101))) * (fa_light_rgb(param_65, _890, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_13101 * _13107));\n                }\n            }\n            if (_13031 && (!fa_light_is_area))\n            {\n                float _13299 = fast::clamp(-_13100, 0.0, 1.0);\n                if (_13299 > 0.0)\n                {\n                    int param_66 = _13018;\n                    lit += (((_12960 * _890.fa_leaf_b.xyz) * (fa_light_rgb(param_66, _890, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_13107 * _13299) * powr(fast::clamp(dot(_12844, -_13093.direction), 9.9999997473787516355514526367188e-05, 1.0), _890.fa_leaf_a.y)) * _890.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _12983;\n        float3 param_68 = _12904;\n        float3 param_69 = _12844;\n        float3 param_70 = f0;\n        float param_71 = _12931;\n        float param_72 = _13771;\n        float3 param_73 = _12904;\n        float param_74 = _12931;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72, _890, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_73, param_74, fa_pv_light, fa_pv_cover, _890, fa_env_smp, fa_probe_atlas));\n        if (_12951 > 0.0)\n        {\n            float _13366;\n            if (_12983.on)\n            {\n                _13366 = _12983.f90;\n            }\n            else\n            {\n                _13366 = 1.0;\n            }\n            float _13374;\n            if (_12983.on)\n            {\n                _13374 = _12983.base_scale;\n            }\n            else\n            {\n                _13374 = 1.0;\n            }\n            Surface param_75 = Surface{ _13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773, _13774, _13775, _13776, _13777, _13778, _13779, _13780, _13781, _13782, _13783, _13784, _13785, _13786, _13787, _13788, _13789, _13790, _13791 };\n            float3 param_76 = _12904;\n            float3 param_77 = _12844;\n            float param_78 = _12931;\n            float3 param_79 = f0;\n            float param_80 = _13366;\n            float param_81 = _13374;\n            float param_82 = _12951;\n            float param_83 = fa_tr_blend;\n            float3 _13398 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, _890, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_83;\n            lit += _13398;\n        }\n        result = lit;\n    }\n    float3 _13405 = result;\n    float3 _13406 = _13405 + _13772;\n    result = _13406;\n    float3 param_84 = _13406;\n    float3 param_85 = in.fa_world_pos;\n    float3 _13412 = fa_shadow_debug(param_84, param_85, fa_vsm_level, fa_vsm_fresh, _2587);\n    result = _13412;\n    float3 param_86 = _13412;\n    result = fa_pv_debug(param_86, fa_pv_cover, fa_pv_info, _890);\n    bool _13418 = _890.fa_fog.w > 0.0;\n    bool _13425;\n    if (!_13418)\n    {\n        _13425 = _890.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13425 = _13418;\n    }\n    if (_13425)\n    {\n        bool _13441;\n        if (_12823)\n        {\n            _13441 = gl_FragCoord.x >= _890.fa_stereo_px.x;\n        }\n        else\n        {\n            _13441 = _12823;\n        }\n        float4 _13442;\n        if (_13441)\n        {\n            _13442 = _890.fa_camera_pos_r;\n        }\n        else\n        {\n            _13442 = _890.fa_camera_pos;\n        }\n        float3 _13452 = in.fa_world_pos - _13442.xyz;\n        float _13458 = dot(_13452, _890.fa_fog_c.xyz);\n        bool _13462 = _890.fa_fog_c.w > 0.5;\n        float _13463;\n        if (_13462)\n        {\n            _13463 = _13458;\n        }\n        else\n        {\n            _13463 = length(_13452);\n        }\n        float _13475 = _13463 - _890.fa_fog_b.x;\n        if (_13475 > 0.0)\n        {\n            float _13484 = _890.fa_fog.w * _13475;\n            float tau = _13484 * _13484;\n            if (_890.fa_fog_b.y > 0.0)\n            {\n                float _13500;\n                if (_13462)\n                {\n                    _13500 = in.fa_world_pos.y - (_890.fa_fog_c.y * _13458);\n                }\n                else\n                {\n                    bool _13520;\n                    if (_12823)\n                    {\n                        _13520 = gl_FragCoord.x >= _890.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13520 = _12823;\n                    }\n                    float4 _13521;\n                    if (_13520)\n                    {\n                        _13521 = _890.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13521 = _890.fa_camera_pos;\n                    }\n                    _13500 = _13521.y;\n                }\n                float _13540 = mix(_13500, in.fa_world_pos.y, fast::clamp(_890.fa_fog_b.x / _13463, 0.0, 1.0));\n                float _13544 = in.fa_world_pos.y - _13540;\n                float _13549 = _13540 - _890.fa_fog_b.z;\n                float _13554 = in.fa_world_pos.y - _890.fa_fog_b.z;\n                bool _13557 = _13549 <= 0.0;\n                bool _13558 = !_13557;\n                bool _13564;\n                if (_13558)\n                {\n                    _13564 = _890.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13564 = _13557;\n                }\n                float _13565;\n                if (_13564)\n                {\n                    _13565 = _890.fa_fog_b.y;\n                }\n                else\n                {\n                    _13565 = _890.fa_fog_b.y * exp(-fast::min(_890.fa_fog_b.w * _13549, 80.0));\n                }\n                bool _13592;\n                if (_13558)\n                {\n                    _13592 = _890.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13592 = _13557;\n                }\n                float _13593;\n                if (_13592)\n                {\n                    _13593 = _890.fa_fog_b.y * _13549;\n                }\n                else\n                {\n                    _13593 = (_890.fa_fog_b.y * (1.0 - exp(-fast::min(_890.fa_fog_b.w * _13549, 80.0)))) / _890.fa_fog_b.w;\n                }\n                bool _13618 = _13554 <= 0.0;\n                bool _13625;\n                if (!_13618)\n                {\n                    _13625 = _890.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13625 = _13618;\n                }\n                float _13626;\n                if (_13625)\n                {\n                    _13626 = _890.fa_fog_b.y * _13554;\n                }\n                else\n                {\n                    _13626 = (_890.fa_fog_b.y * (1.0 - exp(-fast::min(_890.fa_fog_b.w * _13554, 80.0)))) / _890.fa_fog_b.w;\n                }\n                float _13653;\n                if (abs(_13544) < 0.001000000047497451305389404296875)\n                {\n                    _13653 = _13565;\n                }\n                else\n                {\n                    _13653 = (_13626 - _13593) / _13544;\n                }\n                tau += (_13475 * fast::max(_13653, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_890.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13463 - _890.fa_retro_b.x) / fast::max(_890.fa_retro_b.y - _890.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _890.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13706 = 1.0 - fa_tr_blend;\n        result /= float3(_13706);\n        _13767 *= _13706;\n    }\n    if (_890.fa_retro.x > 0.0)\n    {\n        float3 param_87 = result;\n        float3 _13723 = fa_retro_depth(param_87, _890, gl_FragCoord);\n        result = _13723;\n    }\n    out.fa_frag_color = float4(result, _13767);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2587",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9751",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2587",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9751",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2587",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9751",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2587",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9751",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _242, thread float4& gl_FragCoord)\n{\n    float2 _247;\n    if (_242.fa_retro_b.z > 0.5)\n    {\n        _247 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _247 = uv;\n    }\n    return _247;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _225 = fa_linear_to_srgb(param);\n        c = _225;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _234 = fa_srgb_to_linear(param_1);\n            c = _234;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _79;\n    if (bool(i.front_facing))\n    {\n        _79 = i.world_normal;\n    }\n    else\n    {\n        _79 = -i.world_normal;\n    }\n    float3 _103 = fast::normalize(i.world_tangent.xyz - (_79 * dot(_79, i.world_tangent.xyz)));\n    float3 _131 = fast::normalize(((_103 * m.x) + ((cross(_79, _103) * i.world_tangent.w) * m.y)) + (_79 * m.z));\n    float3 _134;\n    if (bool(i.front_facing))\n    {\n        _134 = _131;\n    }\n    else\n    {\n        _134 = -_131;\n    }\n    return _134;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _242, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_242.fa_env_horizon.w));\n    float param = _242.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _299 = fa_tex_fix(param_2, param_3);\n    float4 _1010 = base_t;\n    _1010.x = _299.x;\n    _1010.y = _299.y;\n    _1010.z = _299.z;\n    base_t = _1010;\n    float4 _315 = (_1010 * _242.fa_base_color) * i.vertex_color;\n    float3 _953 = i.world_normal;\n    float2 _976 = float2(0.0);\n    if (_242.fa_maps.z > 0.5)\n    {\n        float param_4 = _242.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_242.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _353 = fa_tex_fix(param_6, param_7);\n        float3 m = (_353 * 2.0) - float3(1.0);\n        bool _361 = _242.fa_layers_f.w > 0.5;\n        bool _368;\n        if (_361)\n        {\n            _368 = _242.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _368 = _361;\n        }\n        if (_368)\n        {\n            _976 = m.xy;\n        }\n        else\n        {\n            float3 _377 = m;\n            float2 _379 = _377.xy * _242.fa_maps.x;\n            float3 _1018 = _377;\n            _1018.x = _379.x;\n            _1018.y = _379.y;\n            m = _1018;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1018;\n            _953 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_242.fa_env_horizon.w));\n    float param_10 = _242.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _410 = fa_tex_fix(param_12, param_13);\n    float4 _1021 = mrt;\n    _1021.x = _410.x;\n    _1021.y = _410.y;\n    _1021.z = _410.z;\n    mrt = _1021;\n    float4 _442 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_242.fa_env_horizon.w));\n    float param_14 = _242.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _442.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _454 = fa_tex_fix(param_16, param_17);\n    float param_18 = _242.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_242.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _486 = fa_tex_fix(param_20, param_21);\n    float _958 = _242.fa_layers_a.x;\n    float _959 = _242.fa_layers_a.y;\n    float _962 = _242.fa_layers_a.z;\n    float _961 = _242.fa_layers_b.w;\n    float _964 = _242.fa_layers_c.x;\n    if (_242.fa_layers_c.z > 0.5)\n    {\n        if (mod(_242.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _958 *= _454.y;\n            _959 *= _454.z;\n            _961 *= _442.w;\n        }\n        if (_242.fa_layers_c.z > 1.5)\n        {\n            _962 *= mrt.x;\n            _964 *= mrt.w;\n        }\n    }\n    return Surface{ _315.xyz, _315.w, _953, fast::clamp(_242.fa_pbr.x * _410.z, 0.0, 1.0), fast::clamp(_242.fa_pbr.y * _410.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_242.fa_maps.y * (_454.x - 1.0)), _242.fa_emissive.xyz + (_242.fa_model_emissive.xyz * _486), _958, _959, _242.fa_layers_b.xyz, _961, _962, _242.fa_layers_a.w, _964, _242.fa_layers_c.y, _242.fa_layers_d.xyz, _242.fa_tr_a.x, _242.fa_tr_a.y, _242.fa_tr_b.xyz, _242.fa_tr_a.z, _242.fa_layers_e.x, _242.fa_layers_e.y, _242.fa_layers_e.z, _242.fa_layers_f.xyz, _242.fa_layers_e.w, _976 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _157)\n{\n    s.emission += ((tint.xyz * tint.w) * _157.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _242 [[buffer(1)]], constant fa_material& _157 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _824 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _824 = -_824;\n    }\n    float2 param = in.fa_uv;\n    float2 _656 = fa_retro_uv(param, _242, gl_FragCoord);\n    bool _664 = _242.fa_stereo_px.x > 0.0;\n    bool _672;\n    if (_664)\n    {\n        _672 = gl_FragCoord.x >= _242.fa_stereo_px.x;\n    }\n    else\n    {\n        _672 = _664;\n    }\n    float4 _673;\n    if (_672)\n    {\n        _673 = _242.fa_camera_pos_r;\n    }\n    else\n    {\n        _673 = _242.fa_camera_pos;\n    }\n    float3 _686 = fast::normalize(_673.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _824, in.fa_world_tangent, _656, in.fa_vertex_color, _686, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _824, in.fa_world_tangent, _656, in.fa_vertex_color, _686, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _242, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _157);\n    float3 _701 = fast::normalize(param_3.normal);\n    float3 _716 = fast::normalize(float3(dot(in.fa_pre_r0, _701), dot(in.fa_pre_r1, _701), dot(in.fa_pre_r2, _701)));\n    float _728 = _716.z;\n    float2 e = _716.xy / float2((abs(_716.x) + abs(_716.y)) + abs(_728));\n    if (_728 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _771 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _778;\n    if (_771)\n    {\n        _778 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _778 = _771;\n    }\n    if (_778)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_157",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
          }
        ],
        "samplers": [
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 4,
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
            "inst_name": "_157",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
            "inst_name": "_157",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
            "inst_name": "_157",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
