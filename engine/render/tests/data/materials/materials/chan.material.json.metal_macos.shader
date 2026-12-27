{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex)\n{\n    bool _76 = _67.fa_stereo.x > 0.5;\n    bool _86;\n    if (_76)\n    {\n        _86 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67.fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67.fa_view_proj;\n    }\n    return _88;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _67)\n{\n    bool _105 = _67.fa_retro.x > 0.0;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67.fa_retro.x * _67.fa_retro.y, _67.fa_retro.x) * 0.5;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / float2(_129)) * _125) + float2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _67)\n{\n    float2 _153;\n    if (_67.fa_retro.z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67);\n    float2 _511 = _321.uv;\n    VertexData param_6 = _321;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _511 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _350 = fa_view_proj_eye(_67, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _350;\n    float4 param_7 = _350;\n    float4 _353 = fa_retro_snap(param_7, _67);\n    clip = _353;\n    float2 param_8 = _511;\n    float4 param_9 = _353;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _67);\n    float inside = 1.0;\n    if (_67.fa_stereo.x > 0.5)\n    {\n        float _372 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _533 = clip;\n        inside = _533.w + (_372 * _533.x);\n        _533.x = (0.5 * _533.x) + ((0.5 * _372) * _533.w);\n        clip = _533;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67, gl_InstanceIndex, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3((in.fa_attr_uv1 * _67.fa_lm_so.xy) + _67.fa_lm_so.zw, float(_67.fa_lm_so.x > 0.0));\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _7017 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _923, thread float4& gl_FragCoord)\n{\n    float2 _10298;\n    if (_923.fa_retro_b.z > 0.5)\n    {\n        _10298 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10298 = uv;\n    }\n    return _10298;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1881 = _923.fa_cl_info.x < 0.0;\n    bool _1888;\n    if (!_1881)\n    {\n        _1888 = _923.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1888 = _1881;\n    }\n    bool _1896;\n    if (!_1888)\n    {\n        _1896 = _923.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1896 = _1888;\n    }\n    bool _1903;\n    if (!_1896)\n    {\n        _1903 = _923.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1903 = _1896;\n    }\n    bool _1910;\n    if (!_1903)\n    {\n        _1910 = _923.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1910 = _1903;\n    }\n    if (_1910)\n    {\n        return float4(0.0);\n    }\n    float4 _1920 = float4(world_pos, 1.0);\n    float _1926 = dot(_923.fa_cl_vpw, _1920);\n    if (!(_1926 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1948 = float2(dot(_923.fa_cl_vpx, _1920), dot(_923.fa_cl_vpy, _1920)) / float2(_1926);\n    int _1952 = int(_923.fa_cl_grid.x);\n    int _1956 = int(_923.fa_cl_grid.y);\n    int param = (int(_923.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_923.fa_cl_fwd.xyz, world_pos) + _923.fa_cl_fwd.w, _923.fa_cl_grid.w) / _923.fa_cl_grid.w) * _923.fa_cl_grid.z)), 0, int(_923.fa_cl_info.y) - 1) * _1956) + clamp(int(floor(((_1948.y * 0.5) + 0.5) * _923.fa_cl_grid.y)), 0, _1956 - 1)) * _1952)) + clamp(int(floor(((_1948.x * 0.5) + 0.5) * _923.fa_cl_grid.x)), 0, _1952 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2032 = fa_cluster_texel(param, _923, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2032.x), int(_2032.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8999 = dot(_923.fa_ct_fwd.xyz, world_pos) + _923.fa_ct_fwd.w;\n    float _9002 = fwidth(_8999);\n    bool _9005 = _923.fa_ct_b.y > 0.5;\n    bool _9012;\n    if (!_9005)\n    {\n        _9012 = _923.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9012 = _9005;\n    }\n    if (_9012)\n    {\n        fa_rt_slope = fast::min(1.5 * _9002, 0.100000001490116119384765625 * _8999);\n    }\n    fa_cl_ndir = int(_923.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9027 = fa_cluster_lookup(param, _923, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _9027.x;\n    fa_cl_local = _9027.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10282 = fa_linear_to_srgb(param);\n        c = _10282;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10290 = fa_srgb_to_linear(param_1);\n            c = _10290;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _732;\n    if (bool(i.front_facing))\n    {\n        _732 = i.world_normal;\n    }\n    else\n    {\n        _732 = -i.world_normal;\n    }\n    float3 _756 = fast::normalize(i.world_tangent.xyz - (_732 * dot(_732, i.world_tangent.xyz)));\n    float3 _783 = fast::normalize(((_756 * m.x) + ((cross(_732, _756) * i.world_tangent.w) * m.y)) + (_732 * m.z));\n    float3 _786;\n    if (bool(i.front_facing))\n    {\n        _786 = _783;\n    }\n    else\n    {\n        _786 = -_783;\n    }\n    return _786;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _923, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_923.fa_env_horizon.w));\n    float param = _923.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10444 = fa_tex_fix(param_2, param_3);\n    float4 _15335 = base_t;\n    _15335.x = _10444.x;\n    _15335.y = _10444.y;\n    _15335.z = _10444.z;\n    base_t = _15335;\n    float4 _10458 = (_15335 * _923.fa_base_color) * i.vertex_color;\n    float3 _14995 = i.world_normal;\n    float2 _15018 = float2(0.0);\n    if (_923.fa_maps.z > 0.5)\n    {\n        float param_4 = _923.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_923.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10493 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10493 * 2.0) - float3(1.0);\n        bool _10500 = _923.fa_layers_f.w > 0.5;\n        bool _10507;\n        if (_10500)\n        {\n            _10507 = _923.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10507 = _10500;\n        }\n        if (_10507)\n        {\n            _15018 = m.xy;\n        }\n        else\n        {\n            float3 _10516 = m;\n            float2 _10518 = _10516.xy * _923.fa_maps.x;\n            float3 _15343 = _10516;\n            _15343.x = _10518.x;\n            _15343.y = _10518.y;\n            m = _15343;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _15343;\n            _14995 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_923.fa_env_horizon.w));\n    float param_10 = _923.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10548 = fa_tex_fix(param_12, param_13);\n    float4 _15346 = mrt;\n    _15346.x = _10548.x;\n    _15346.y = _10548.y;\n    _15346.z = _10548.z;\n    mrt = _15346;\n    float4 _10578 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_923.fa_env_horizon.w));\n    float param_14 = _923.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10578.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10589 = fa_tex_fix(param_16, param_17);\n    float param_18 = _923.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_923.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10621 = fa_tex_fix(param_20, param_21);\n    float _15000 = _923.fa_layers_a.x;\n    float _15001 = _923.fa_layers_a.y;\n    float _15004 = _923.fa_layers_a.z;\n    float _15003 = _923.fa_layers_b.w;\n    float _15006 = _923.fa_layers_c.x;\n    if (_923.fa_layers_c.z > 0.5)\n    {\n        if (mod(_923.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _15000 *= _10589.y;\n            _15001 *= _10589.z;\n            _15003 *= _10578.w;\n        }\n        if (_923.fa_layers_c.z > 1.5)\n        {\n            _15004 *= mrt.x;\n            _15006 *= mrt.w;\n        }\n    }\n    return Surface{ _10458.xyz, _10458.w, _14995, fast::clamp(_923.fa_pbr.x * _10548.z, 0.0, 1.0), fast::clamp(_923.fa_pbr.y * _10548.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_923.fa_maps.y * (_10589.x - 1.0)), _923.fa_emissive.xyz + (_923.fa_model_emissive.xyz * _10621), _15000, _15001, _923.fa_layers_b.xyz, _15003, _15004, _923.fa_layers_a.w, _15006, _923.fa_layers_c.y, _923.fa_layers_d.xyz, _923.fa_tr_a.x, _923.fa_tr_a.y, _923.fa_tr_b.xyz, _923.fa_tr_a.z, _923.fa_layers_e.x, _923.fa_layers_e.y, _923.fa_layers_e.z, _923.fa_layers_f.xyz, _923.fa_layers_e.w, _15018 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2112 = rect.zw - rect.xy;\n    float2 _2116 = _2112 * atlas;\n    float2 _2120 = ddx * _2116;\n    float2 _2124 = ddy * _2116;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2112)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2120, _2120), dot(_2124, _2124)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2157 = _923.fa_counts.y < 0.5;\n    bool _2164;\n    if (!_2157)\n    {\n        _2164 = _923.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2164 = _2157;\n    }\n    if (_2164)\n    {\n        return;\n    }\n    float3 _2170 = dfdx(world_pos);\n    float3 _2173 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2177 = fa_cluster_texel(param, _923, fa_light_tex, fa_shadow_smp);\n    int _2181 = int(_2177.w);\n    if (_2181 < 1)\n    {\n        return;\n    }\n    int _2191 = int(_923.fa_counts.y + 0.5);\n    int param_1 = _2191;\n    float4 _2195 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2198 = _2195.yz;\n    int _2202 = int(_2195.w);\n    int param_2 = _2191 + 1;\n    float4 _2207 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2208 = _2207.x;\n    int _2214 = int(_923.fa_counts.w + 0.5) - 1;\n    int _2218 = int(_2177.z);\n    float3 _2483;\n    for (int k = 0; k < _2181; k++)\n    {\n        int _2231 = _2218 + k;\n        int param_3 = _2202 + (_2231 >> 2);\n        int _2248 = (_2191 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2231 & 3]) * 7);\n        int param_4 = _2248 + 6;\n        float4 _2253 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2253.w + 0.5) >> _2214) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2248;\n        float4 _2268 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2248 + 1;\n        float4 _2273 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2248 + 2;\n        float4 _2278 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2281 = _2268.xyz;\n        float _2286 = dot(_2281, world_pos) + _2268.w;\n        float3 _2288 = _2273.xyz;\n        float _2293 = dot(_2288, world_pos) + _2273.w;\n        float3 _2295 = _2278.xyz;\n        float _2300 = dot(_2295, world_pos) + _2278.w;\n        bool _2305 = abs(_2286) > 0.5;\n        bool _2313;\n        if (!_2305)\n        {\n            _2313 = abs(_2293) > 0.5;\n        }\n        else\n        {\n            _2313 = _2305;\n        }\n        bool _2321;\n        if (!_2313)\n        {\n            _2321 = abs(_2300) > 0.5;\n        }\n        else\n        {\n            _2321 = _2313;\n        }\n        if (_2321)\n        {\n            continue;\n        }\n        float _2336 = fast::clamp(dot(geo_normal, fast::normalize(_2295)) * _2253.z, 0.0, 1.0);\n        if (_2336 <= 0.0)\n        {\n            continue;\n        }\n        float _2356 = (fast::clamp((0.5 - abs(_2300)) * 10.0, 0.0, 1.0) * _2336) * _2253.x;\n        float2 _2364 = float2(_2286 + 0.5, 0.5 - _2293);\n        float2 _2374 = float2(dot(_2281, _2170), dot(_2288, _2170));\n        float2 _2384 = float2(dot(_2281, _2173), dot(_2288, _2173));\n        int param_8 = _2248 + 5;\n        float4 _2389 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2248 + 3;\n        float4 _2394 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2248 + 4;\n        float4 _2399 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2389.xyz;\n        bool _2409 = _2394.z > _2394.x;\n        if (_2409)\n        {\n            float4 param_11 = _2394;\n            float2 param_12 = _2364;\n            float2 param_13 = _2198;\n            float2 param_14 = _2374;\n            float2 param_15 = _2384;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2208 > 0.5) && (_2208 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2435 = fa_dc_to_linear(param_16);\n                float4 _15096 = tx;\n                _15096.x = _2435.x;\n                _15096.y = _2435.y;\n                _15096.z = _2435.z;\n                tx = _15096;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2356 * tex_a) * _2389.w, 0.0, 1.0)));\n        if (_2399.z > _2399.x)\n        {\n            float4 param_17 = _2399;\n            float2 param_18 = _2364;\n            float2 param_19 = _2198;\n            float2 param_20 = _2374;\n            float2 param_21 = _2384;\n            float4 _2479 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2208 > 1.5)\n            {\n                float3 param_22 = _2479.xyz;\n                float3 _2489 = fa_dc_to_srgb(param_22);\n                _2483 = _2489;\n            }\n            else\n            {\n                _2483 = _2479.xyz;\n            }\n            float3 _2498 = (_2483 * 2.0) - float3(1.0);\n            float2 _2503 = _2498.xy * _2253.y;\n            float3 _2525 = (fast::normalize(_2281) * _2503.x) + (fast::normalize(_2288) * _2503.y);\n            float3 _2528 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2528, fast::normalize((_2528 * fast::max(_2498.z, 0.0500000007450580596923828125)) + (_2525 - (_2528 * dot(_2528, _2525)))), float3(fast::clamp(_2356 * (_2409 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10950 = ix < org.x;\n    bool _10959;\n    if (!_10950)\n    {\n        _10959 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10959 = _10950;\n    }\n    bool _10967;\n    if (!_10959)\n    {\n        _10967 = iz < org.y;\n    }\n    else\n    {\n        _10967 = _10959;\n    }\n    bool _10976;\n    if (!_10967)\n    {\n        _10976 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10976 = _10967;\n    }\n    if (_10976)\n    {\n        return 0.0;\n    }\n    int _10986 = ((ix & 31) * 32) + (iz & 31);\n    int _10991 = base + (_10986 >> 2);\n    float4 _11002 = fa_light_tex.read(uint2(int2(_10991 & 1023, _10991 >> 10)), 0);\n    int _11005 = _10986 & 3;\n    float _11009;\n    if (_11005 == 0)\n    {\n        _11009 = _11002.x;\n    }\n    else\n    {\n        float _11017;\n        if (_11005 == 1)\n        {\n            _11017 = _11002.y;\n        }\n        else\n        {\n            float _11025;\n            if (_11005 == 2)\n            {\n                _11025 = _11002.z;\n            }\n            else\n            {\n                _11025 = _11002.w;\n            }\n            _11017 = _11025;\n        }\n        _11009 = _11017;\n    }\n    return float(y < (_11009 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_923.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11055 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11060 = _11055.xz - float2(0.5);\n    float2 _11063 = floor(_11060);\n    float2 _11067 = _11060 - _11063;\n    int _11071 = int(_11063.x);\n    int _11075 = int(_11063.y);\n    int _11079 = int(_923.fa_weather3.x);\n    int2 _11087 = int2(int(_923.fa_weather3.y), int(_923.fa_weather3.z));\n    int param = _11071;\n    int param_1 = _11075;\n    float _11095 = _11055.y;\n    float param_2 = _11095;\n    int param_3 = _11079;\n    int2 param_4 = _11087;\n    int _11103 = _11071 + 1;\n    int param_5 = _11103;\n    int param_6 = _11075;\n    float param_7 = _11095;\n    int param_8 = _11079;\n    int2 param_9 = _11087;\n    int _11117 = _11075 + 1;\n    int param_10 = _11071;\n    int param_11 = _11117;\n    float param_12 = _11095;\n    int param_13 = _11079;\n    int2 param_14 = _11087;\n    int param_15 = _11103;\n    int param_16 = _11117;\n    float param_17 = _11095;\n    int param_18 = _11079;\n    int2 param_19 = _11087;\n    float _11147 = _11067.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _11147), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _11147), _11067.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _923)\n{\n    return _923.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10737 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10747 = _10737 + float3(dot(_10737, _10737.yzx + float3(33.3300018310546875)));\n    return fract((_10747.x + _10747.y) * _10747.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10761 = floor(p);\n    float2 _10764 = fract(p);\n    float2 _10772 = (_10764 * _10764) * (float2(3.0) - (_10764 * 2.0));\n    float2 _10777 = mod(_10761, float2(period));\n    float2 _10784 = mod(_10761 + float2(1.0), float2(period));\n    float2 param = _10777;\n    float2 param_1 = float2(_10784.x, _10777.y);\n    float _10796 = _10772.x;\n    float2 param_2 = float2(_10777.x, _10784.y);\n    float2 param_3 = _10784;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10796), mix(fa_hash21(param_2), fa_hash21(param_3), _10796), _10772.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _923)\n{\n    float _10839 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10839 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10847 = xz * 3.0;\n    float2 _10853 = mod(floor(_10847), float2(3840.0));\n    float2 param = _10853 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10871 = fract(_10847) - float2(0.5);\n    float2 param_1 = _10853 + float2(3.0);\n    float2 param_2 = _10853 + float2(29.0);\n    float2 _10889 = _10871 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10853 + float2(17.0);\n    float _10901 = fract((_923.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10904 = length(_10889);\n    float _10909 = _10904 - (_10901 * 0.3499999940395355224609375);\n    return (_10889 / float2(fast::max(_10904, 9.9999997473787516355514526367188e-05))) * ((sin(_10909 * 70.0) * (((1.0 - _10901) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10909)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10871.x), abs(_10871.y))))) * _10839);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _11163 = fast::clamp(_923.fa_weather.x, 0.0, 1.0);\n    float wet = _11163;\n    float _11167 = fast::clamp(_923.fa_weather.y, 0.0, 1.0);\n    float snow = _11167;\n    float _11171 = fast::clamp(_923.fa_weather.w, 0.0, 1.0);\n    float pud = _11171;\n    if (((_11163 <= 0.0) && (_11167 <= 0.0)) && (_11171 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11189 = 1.0 - fa_shelter(param, _923, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _11191 = wet;\n    float _11192 = _11191 * _11189;\n    wet = _11192;\n    float _11194 = snow;\n    float _11195 = _11194 * _11189;\n    snow = _11195;\n    float _11197 = pud;\n    float _11198 = _11197 * _11189;\n    pud = _11198;\n    if (((_11192 <= 0.0) && (_11195 <= 0.0)) && (_11198 <= 0.0))\n    {\n        return;\n    }\n    float3 _11213 = s.normal;\n    float _11217 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_11213).y);\n    float _11220 = s.metallic;\n    float _11222 = 1.0 - fast::clamp(_11220, 0.0, 1.0);\n    float _11226 = 1.0 - _11217;\n    float _11227 = wet * _11226;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11227) * _11222));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _11227);\n    float _11250 = (0.300000011920928955078125 * _11227) * _11222;\n    if (_11250 > s.clearcoat)\n    {\n        s.clearcoat = _11250;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11263;\n    if (pud > 0.0)\n    {\n        _11263 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11263 = 0.0;\n    }\n    if (_11263 > 0.0)\n    {\n        float2 _11281 = fa_world_pos.xz + fa_weather_origin(_923);\n        float2 param_1 = _11281 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_11281 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11314 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11263) * _11226;\n        if (_11314 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_11314));\n            float _11329 = fast::clamp(_923.fa_weather2.x, 0.0, 1.0);\n            if (_11329 > 0.0)\n            {\n                float2 param_5 = _11281;\n                float param_6 = _11329;\n                float param_7 = fa_footprint;\n                float2 _11341 = fa_ripples(param_5, param_6, param_7, _923);\n                n += (float3(_11341.x, 0.0, _11341.y) * _11314);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11314));\n            s.metallic *= (1.0 - _11314);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11314);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11314);\n            s.clearcoat = fast::max(s.clearcoat, _11314);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_923.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_11217 * 0.949999988079071044921875));\n    s.metallic *= _11226;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11217);\n    s.clearcoat *= _11226;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _12043 = float(3 << rootLevel);\n    float span = _12043;\n    float3 _12049 = floor(rel / float3(_12043));\n    bool _12052 = any(_12049 < float3(0.0));\n    bool _12060;\n    if (!_12052)\n    {\n        _12060 = any(_12049 >= dims);\n    }\n    else\n    {\n        _12060 = _12052;\n    }\n    if (_12060)\n    {\n        return 0;\n    }\n    int _12080 = int((_12049.x + (dims.x * (_12049.y + (dims.y * _12049.z)))) + 0.5);\n    int param = base + (_12080 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_12080 & 3]);\n    float3 org = _12049 * span;\n    int _12098 = rootLevel + 2;\n    for (int k = 0; (k < _12098) && (code > 0); k++)\n    {\n        float _12111 = span;\n        float _12112 = _12111 * 0.5;\n        span = _12112;\n        float3 _12114 = org;\n        float3 _12119 = step(_12114 + float3(_12112), rel);\n        org = _12114 + (_12119 * _12112);\n        int _12137 = int(((_12119.x + (2.0 * _12119.y)) + (4.0 * _12119.z)) + 0.5);\n        int param_1 = (base + code) + (_12137 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_12137 & 3]);\n    }\n    int _12154;\n    if (code < 0)\n    {\n        _12154 = -code;\n    }\n    else\n    {\n        _12154 = 0;\n    }\n    return _12154;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6123 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6126 = _6123.x;\n    float _6128 = _6123.z;\n    float2 e = float2(_6126, _6128);\n    if (_6123.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6128)) * ((_6126 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6126)) * ((_6128 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _12169 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _12177 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _12185 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _12189 = fast::max(_12169.w, 9.9999997473787516355514526367188e-05);\n    float3 _12197 = (fa_world_pos - _12169.xyz) / float3(_12189);\n    int _12204 = region + int(_12185.x + 0.5);\n    int param_3 = _12204;\n    float3 param_4 = _12197;\n    float3 param_5 = _12177.xyz;\n    int param_6 = int(_12177.w + 0.5);\n    int _12218 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_12218 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _12232 = _12197 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _12236 = _12204 + _12218;\n    int param_7 = _12236;\n    float4 _12238 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _12242 = _12238.x < 0.0;\n    int _12245;\n    if (_12242)\n    {\n        _12245 = min(int(_12238.y + 0.5), 8);\n    }\n    else\n    {\n        _12245 = 1;\n    }\n    float _12259 = 0.3257350027561187744140625 * n.y;\n    float _12263 = 0.3257350027561187744140625 * n.z;\n    float _12267 = 0.3257350027561187744140625 * n.x;\n    float _12274 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12281 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12290 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12297 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12310 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _12320 = 8 + int(_12185.w);\n    int _12332;\n    float _12488;\n    float _12501;\n    float _12515;\n    for (int i = 0; i < _12245; i++)\n    {\n        if (_12242)\n        {\n            int param_8 = (_12236 + 1) + (i / 4);\n            _12332 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _12332 = _12218;\n        }\n        float4 brick = _12238;\n        if (_12242)\n        {\n            int param_9 = _12204 + _12332;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _12365 = int(brick.x + 0.5);\n        int _12368 = _12365 & 15;\n        float _12372 = float(1 << _12368);\n        bool _12375 = !_12242;\n        bool _12381;\n        if (_12375)\n        {\n            _12381 = (_12365 & 16) != 0;\n        }\n        else\n        {\n            _12381 = _12375;\n        }\n        bool _12385 = (_12365 & 32) != 0;\n        float3 spot = _12197;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_12242)\n        {\n            float3 _12394 = spot;\n            float3 _12403 = fast::clamp(_12394, brick.yzw, brick.yzw + float3(3.0 * _12372));\n            float _12410 = 1.0 - (length(_12394 - _12403) / _12372);\n            within = _12410;\n            spot = _12403;\n            if (!(_12410 > 0.0))\n            {\n                continue;\n            }\n            float _12420 = 1.0 - within;\n            pull = within / fast::max(_12420 * _12420, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _12189 * _12372;\n            info.x = float(_12368);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _12447 = (spot - brick.yzw) / float3(_12372);\n        float3 _12450 = floor(_12447);\n        float3 _12451 = fast::clamp(_12450, float3(0.0), float3(2.0));\n        float3 _12456 = fast::clamp(_12447 - _12451, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _12320; k++)\n        {\n            float _12474 = float(k & 1);\n            float _12478 = float((k >> 1) & 1);\n            float _12482 = float((k >> 2) & 1);\n            if (_12474 > 0.5)\n            {\n                _12488 = _12456.x;\n            }\n            else\n            {\n                _12488 = 1.0 - _12456.x;\n            }\n            if (_12478 > 0.5)\n            {\n                _12501 = _12456.y;\n            }\n            else\n            {\n                _12501 = 1.0 - _12456.y;\n            }\n            if (_12482 > 0.5)\n            {\n                _12515 = _12456.z;\n            }\n            else\n            {\n                _12515 = 1.0 - _12456.z;\n            }\n            float w = (_12488 * _12501) * _12515;\n            float3 _12529 = _12451 + float3(_12474, _12478, _12482);\n            int _12542 = int(((_12529.x + (4.0 * _12529.y)) + (16.0 * _12529.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12204 + _12332) + 1) + (_12542 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _12562 = int(blocks[_12542 & 3]);\n            if (_12562 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12562 < 0))\n            {\n                continue;\n            }\n            float2 _12589 = float2(float(_12562 % 102) * 10.0, 1024.0 + (float(_12562 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_12385)\n            {\n                float2 param_11 = _12589 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _12612 = ((_12232 - (brick.yzw + (_12529 * _12372))) * _12189) - moved;\n            float _12615 = length(_12612);\n            if (_12615 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _12624 = _12612 / float3(_12615);\n                float _12631 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12624, n)) * 0.5);\n                w *= (_12631 * _12631);\n                if (!_12381)\n                {\n                    float3 param_12 = _12624;\n                    float2 param_13 = (_12589 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _12652 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _12659 = fast::min(_12615 / _12185.y, 1.0);\n                    float _12662 = _12652.x;\n                    if (_12659 > _12662)\n                    {\n                        float _12675 = fast::max(_12652.y - (_12662 * _12662), 0.0);\n                        float _12680 = _12659 - _12662;\n                        float _12689 = _12675 / fast::max(_12675 + (_12680 * _12680), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12689 * _12689) * _12689);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _12589 + float2(0.5, 10.5);\n            float4 _12709 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _12589 + float2(1.5, 10.5);\n            float4 _12714 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _12589 + float2(2.5, 10.5);\n            float4 _12719 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _12589 + float2(3.5, 10.5);\n            float4 _12724 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _12589 + float2(4.5, 10.5);\n            float4 _12729 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _12589 + float2(5.5, 10.5);\n            float4 _12734 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _12589 + float2(6.5, 10.5);\n            here += ((((((((((_12709.xyz * 0.2820948064327239990234375) + (float3(_12709.w, _12714.xy) * _12259)) + (float3(_12714.zw, _12719.x) * _12263)) + (_12719.yzw * _12267)) + (_12724.xyz * _12274)) + (float3(_12724.w, _12729.xy) * _12281)) + (float3(_12729.zw, _12734.x) * _12290)) + (_12734.yzw * _12297)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _12310)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12825 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12825 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12825 / total));\n        weights += _12825;\n        if (_12375 || (_12825 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12450, float3(1.0)), 2.0);\n        }\n        if (_12242 && (_12825 > strongest))\n        {\n            strongest = _12825;\n            spacing = _12189 * _12372;\n            info.x = float(_12368);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _12185.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _12899 = !moving;\n    bool _12906;\n    if (_12899)\n    {\n        _12906 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12906 = _12899;\n    }\n    if (_12906)\n    {\n        return;\n    }\n    float4 _12911 = slot;\n    float _12913 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12911;\n    spacing = _12913;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _12922 = left * layer.w;\n    bool _12925 = !(left > 0.001000000047497451305389404296875);\n    bool _12932;\n    if (!_12925)\n    {\n        _12932 = !(_12922 > 0.0);\n    }\n    else\n    {\n        _12932 = _12925;\n    }\n    if (_12932)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12922);\n    left -= _12922;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _12950 = int(_923.fa_pv.x + 0.5);\n    int _12955 = int(_923.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12955) && (i < 8); i++)\n    {\n        int param = _12950;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12997 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _12997;\n        if (!(_12997.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12955 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6943 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6951 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6954 = int(_6943);\n    int _6957 = int(_6951);\n    float _6967 = _6951 - float(_6957);\n    int _7021 = (_6954 * 9) + _6957;\n    int _7041 = ((_6954 + 1) * 9) + _6957;\n    return mix(mix(_7017[_7021], _7017[_7021 + 1], _6967), mix(_7017[_7041], _7017[_7041 + 1], _6967), _6943 - float(_6954));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _14904 = false;\n    float _14905 = 1.0;\n    float _14906 = 1.0;\n    float _14907 = 1.0;\n    float _14908 = 0.0;\n    float _14909 = 0.0;\n    float _14910 = 0.0;\n    float _14911 = 0.0;\n    float _14913 = 1.0;\n    bool _14914 = false;\n    float3 _14915 = float3(0.0);\n    float _14916 = 1.0;\n    float _14917 = 1.0;\n    float _14918 = 1.0;\n    float _14919 = 0.0;\n    float _14920 = 0.0;\n    float3 _14921 = float3(1.0, 0.0, 0.0);\n    float3 _14922 = float3(0.0, 0.0, 1.0);\n    float _14923 = 1.0;\n    float _14924 = 1.0;\n    bool _14925 = false;\n    float _14926 = 0.0;\n    float3 _14927 = float3(1.0, 0.0, 0.0);\n    float _14928 = 0.0;\n    float _14929 = 0.0;\n    float3 _14930 = float3(1.0);\n    float _14931 = 0.0;\n    float _7100 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7104 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7109 = (_7100 != 1.0) || (_7104 != 1.5);\n    bool _7117;\n    if (!_7109)\n    {\n        _7117 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7117 = _7109;\n    }\n    if (_7117)\n    {\n        float _7125 = (_7104 - 1.0) / (_7104 + 1.0);\n        f0 = mix(fast::min(float3(_7125 * _7125) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7100, s.albedo, float3(metallic));\n        _14905 = mix(_7100, 1.0, metallic);\n        _14904 = true;\n    }\n    float _7152 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7152 > 0.0)\n    {\n        float _7160 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14908 = _7152;\n        _14909 = _7160;\n        float _7167 = _7160 * _7160;\n        _14910 = _7167;\n        _14911 = _7167 * _7167;\n        float _7179 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14913 = _7179;\n        _14906 = 1.0 - (_7152 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7179, 0.0, 1.0), 5.0))));\n        _14904 = true;\n    }\n    float3 _7198 = fast::max(s.sheen_color, float3(0.0));\n    float _7207 = fast::max(_7198.x, fast::max(_7198.y, _7198.z));\n    if (_7207 > 0.0)\n    {\n        float _7215 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14914 = true;\n        _14915 = _7198;\n        _14916 = _7215;\n        _14917 = _7215 * _7215;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7215;\n        float _7232 = fa_sheen_albedo(param, param_1);\n        _14919 = _7232;\n        _14918 = 1.0 - fast::min(_7207 * _7232, 1.0);\n        _14904 = true;\n    }\n    _14907 = _14906 * _14918;\n    float _7251 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7251 != 0.0)\n    {\n        float3 _7266 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7266;\n        if (dot(_7266, _7266) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7282 = t;\n        float3 _7283 = fast::normalize(_7282);\n        t = _7283;\n        float3 _7308 = fast::normalize((_7283 * cos(s.anisotropy_rotation)) + ((cross(n, _7283) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14921 = _7308;\n        _14922 = cross(n, _7308);\n        float _7318 = roughness * roughness;\n        float _7324 = mix(_7318, 1.0, _7251 * _7251);\n        bool _7326 = _7251 > 0.0;\n        _14923 = _7326 ? _7324 : _7318;\n        _14924 = _7326 ? _7318 : _7324;\n        _14920 = _7251;\n        _14904 = true;\n    }\n    float _7343 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7343 > 0.0)\n    {\n        float3 _7358 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7358;\n        if (dot(_7358, _7358) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7373 = t_1;\n        float3 _7374 = fast::normalize(_7373);\n        t_1 = _7374;\n        float3 _7383 = cross(n, _7374) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14927 = fast::normalize((t_1 * s.hair_flow.x) + (_7383 * s.hair_flow.y));\n        }\n        else\n        {\n            _14927 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7383 * sin(s.anisotropy_rotation)));\n        }\n        _14925 = true;\n        _14926 = _7343;\n        _14928 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _14929 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14930 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _14931 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7343;\n        _14904 = true;\n    }\n    return FaLayers{ short(_14904), _14905, _14906, _14907, _14908, _14909, _14910, _14911, i.world_normal, _14913, short(_14914), _14915, _14916, _14917, _14918, _14919, _14920, _14921, _14922, _14923, _14924, short(_14925), _14926, _14927, _14928, _14929, _14930, _14931 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _923, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_923.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6103 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _923)\n{\n    return 1.0 + (3.0 * fast::clamp(_923.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _923, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6755 = (1.0 - _923.fa_rpa_tile.w) - _923.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6760 = _923.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6755 > 0.0005000000237487256526947021484375)\n    {\n        if (_6760)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _923.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _923, fa_env_smp, fa_probe_atlas) * _6755;\n            }\n        }\n        else\n        {\n            amb = _923.fa_ambient.xyz * _6755;\n        }\n    }\n    bool _6810 = _923.fa_rpa_tile.w > 0.0;\n    if (_6810)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _923.fa_rpa_tile.xy;\n            float param_4 = _923.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _923, fa_env_smp, fa_probe_atlas) * _923.fa_rpa_tile.w);\n        }\n    }\n    bool _6841 = _923.fa_rpb_tile.w > 0.0;\n    if (_6841)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _923.fa_rpb_tile.xy;\n            float param_7 = _923.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _923, fa_env_smp, fa_probe_atlas) * _923.fa_rpb_tile.w);\n        }\n    }\n    if ((_6760 || _6810) || _6841)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_923);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _11429 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _11434 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _11439 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11444 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11447 = _11444.z < 0.5;\n    bool _11455;\n    if (!_11447)\n    {\n        _11455 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11455 = _11447;\n    }\n    if (_11455)\n    {\n        return float3(0.0);\n    }\n    float _11462 = fast::max(_11429.w, 9.9999997473787516355514526367188e-05);\n    float3 _11465 = _11434.xyz;\n    float3 _11469 = _11429.xyz;\n    float3 _11473 = (fa_world_pos - _11469) / float3(_11462);\n    float3 _11482 = fast::min(_11473 + float3(0.5), (_11465 - float3(0.5)) - _11473);\n    float _11491 = fast::min(_11482.x, fast::min(_11482.y, _11482.z));\n    if (!(_11491 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11506 = _11465 - float3(1.0);\n    float3 _11507 = fast::clamp(_11473, float3(0.0), _11506);\n    float3 _11515 = fast::min(floor(_11507), fast::max(_11465 - float3(2.0), float3(0.0)));\n    float3 _11519 = _11507 - _11515;\n    float3 _11530 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11462));\n    int _11535 = int(_11439.y + 0.5);\n    float _11540 = 0.3257350027561187744140625 * n.y;\n    float _11544 = 0.3257350027561187744140625 * n.z;\n    float _11548 = 0.3257350027561187744140625 * n.x;\n    float _11555 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11562 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11571 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11578 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11591 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11598 = 8 + int(_11444.w);\n    float _11625;\n    float _11638;\n    float _11652;\n    for (int k = 0; k < _11598; k++)\n    {\n        float _11611 = float(k & 1);\n        float _11615 = float((k >> 1) & 1);\n        float _11619 = float((k >> 2) & 1);\n        if (_11611 > 0.5)\n        {\n            _11625 = _11519.x;\n        }\n        else\n        {\n            _11625 = 1.0 - _11519.x;\n        }\n        if (_11615 > 0.5)\n        {\n            _11638 = _11519.y;\n        }\n        else\n        {\n            _11638 = 1.0 - _11519.y;\n        }\n        if (_11619 > 0.5)\n        {\n            _11652 = _11519.z;\n        }\n        else\n        {\n            _11652 = 1.0 - _11519.z;\n        }\n        float _11662 = (_11625 * _11638) * _11652;\n        if (!(_11662 > 0.0))\n        {\n            continue;\n        }\n        float3 _11675 = fast::min(_11515 + float3(_11611, _11615, _11619), _11506);\n        int _11695 = int(((_11439.x + _11675.x) + (_11434.x * (_11675.y + (_11434.y * _11675.z)))) + 0.5);\n        float2 _11709 = float2(float(_11695 % _11535) * 10.0, 1024.0 + (float(_11695 / _11535) * 11.0));\n        float2 param_4 = _11709 + float2(9.5, 10.5);\n        float4 _11717 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11720 = _11717.y < 0.5;\n        bool _11729;\n        if (!_11720)\n        {\n            _11729 = _11717.x > _11444.y;\n        }\n        else\n        {\n            _11729 = _11720;\n        }\n        if (_11729)\n        {\n            continue;\n        }\n        float3 _11741 = _11530 - (_11469 + (_11675 * _11462));\n        float _11744 = length(_11741);\n        float3 _11750 = _11741 / float3(fast::max(_11744, 9.9999997473787516355514526367188e-05));\n        float _11760 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11750, n) + 1.0) * 0.5);\n        float w = _11662 * (_11760 * _11760);\n        float3 param_5 = _11750;\n        float2 param_6 = (_11709 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11779 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11786 = _11744 / fast::max(_11439.z, 9.9999997473787516355514526367188e-05);\n        float _11789 = _11779.x;\n        if (_11786 > _11789)\n        {\n            float _11802 = fast::max(_11779.y - (_11789 * _11789), 0.0);\n            float _11807 = _11786 - _11789;\n            float _11816 = _11802 / fast::max(_11802 + (_11807 * _11807), 9.9999999600419720025001879548654e-13);\n            w *= ((_11816 * _11816) * _11816);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11709 + float2(0.5, 10.5);\n        float2 param_8 = _11709 + float2(1.5, 10.5);\n        float2 param_9 = _11709 + float2(2.5, 10.5);\n        float2 param_10 = _11709 + float2(3.5, 10.5);\n        float2 param_11 = _11709 + float2(4.5, 10.5);\n        float2 param_12 = _11709 + float2(5.5, 10.5);\n        float2 param_13 = _11709 + float2(6.5, 10.5);\n        float2 param_14 = _11709 + float2(7.5, 10.5);\n        float2 param_15 = _11709 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11540)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11544)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11548)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11555)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11562)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11571)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11578)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11591)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11491 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11940;\n    if (_923.fa_gi.z > 0.5)\n    {\n        _11940 = _11444.x;\n    }\n    else\n    {\n        _11940 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_11439.w * _11940);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _11960 = _923.fa_stereo_px.x > 0.0;\n    bool _11968;\n    if (_11960)\n    {\n        _11968 = gl_FragCoord.x >= _923.fa_stereo_px.x;\n    }\n    else\n    {\n        _11968 = _11960;\n    }\n    float4 _11969;\n    if (_11968)\n    {\n        _11969 = _923.fa_camera_pos_r;\n    }\n    else\n    {\n        _11969 = _923.fa_camera_pos;\n    }\n    float3 _11981 = fast::normalize(_11969.xyz - fa_world_pos);\n    int _11986 = int(_923.fa_gi.x + 0.5);\n    int _11991 = int(_923.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11991) && (k < 8); k++)\n    {\n        int param = _11986 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11981;\n        float3 _12016 = fa_gi_grid(param, param_1, param_2, param_3, _923, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12021 = param_3 * left;\n        acc += (_12016 * _12021);\n        left -= _12021;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _13334 = 1.0 - fa_pv_cover;\n    float left = _13334;\n    if ((_923.fa_gi.y > 0.5) && (_13334 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _13349 = fa_gi_light(param, param_1, param_2, _923, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _13349;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _923, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_923.fa_gi_px.x > 0.5)\n    {\n        float4 _13390 = float4(fa_world_pos, 1.0);\n        float2 _13409 = float2(dot(_923.fa_ct_vpx, _13390), dot(_923.fa_ct_vpy, _13390)) / float2(fast::max(dot(_923.fa_ct_vpw, _13390), 9.9999997473787516355514526367188e-05));\n        float _13418;\n        if (_923.fa_ct_a.y > 0.5)\n        {\n            _13418 = (_13409.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _13418 = 0.5 - (_13409.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_13409.x * 0.5) + 0.5, _13418) * _923.fa_ct_a.zw), int2(0), int2(_923.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_923.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _923.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _923, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_923.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _923, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_923.fa_cl_info.x) + int(_923.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _923, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _923)\n{\n    return li * ((_923.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8929;\n    if (fa_lm.z > 0.5)\n    {\n        _8929 = 0.0;\n    }\n    else\n    {\n        _8929 = (1.0 - fast::clamp(_923.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8945 = _923.fa_gi_px.y > 0.5;\n    if ((_8929 >= 1.0) && (!_8945))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _923) + 3;\n    float4 _8960 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8975;\n    if (_8945)\n    {\n        _8975 = (int(_8960.y + 0.5) & (int(_923.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8975 = _8945;\n    }\n    if (_8975)\n    {\n        return 0.0;\n    }\n    bool _8980 = _8929 < 1.0;\n    bool _8986;\n    if (_8980)\n    {\n        _8986 = _8960.w > 0.5;\n    }\n    else\n    {\n        _8986 = _8980;\n    }\n    return _8986 ? _8929 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _923) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _923) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _923);\n    float3 _9248 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _9254;\n    if (fa_light_type(param_2, _923, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _9254 = fast::normalize(_9248);\n    }\n    else\n    {\n        _9254 = fast::normalize(_9248 - world_pos);\n    }\n    float3 _9269;\n    if (dot(gn, _9254) < 0.0)\n    {\n        _9269 = -gn;\n    }\n    else\n    {\n        _9269 = gn;\n    }\n    return _9269;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1110 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1123 = (c - (ru * hx)) - p;\n        float3 _1129 = ru * (2.0 * hx);\n        float _1135 = fast::max(dot(_1129, _1129), 9.9999999392252902907785028219223e-09);\n        float _1139 = dot(_1123, _1129);\n        float t = fast::clamp((-_1139) / _1135, 0.0, 1.0);\n        if (_1110)\n        {\n            float _1154 = dot(r, _1129);\n            float _1160 = _1135 - (_1154 * _1154);\n            if (abs(_1160) > (9.9999997473787516355514526367188e-06 * _1135))\n            {\n                t = fast::clamp(((dot(r, _1123) * _1154) - _1139) / _1160, 0.0, 1.0);\n            }\n        }\n        return (p + _1123) + (_1129 * t);\n    }\n    float3 q = p;\n    float _1192 = dot(r, axis);\n    bool _1200;\n    if (_1110)\n    {\n        _1200 = abs(_1192) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1200 = _1110;\n    }\n    if (_1200)\n    {\n        float _1210 = dot(c - p, axis) / _1192;\n        if (_1210 > 0.0)\n        {\n            q = p + (r * _1210);\n        }\n    }\n    float3 _1223 = q - c;\n    float2 xy = float2(dot(_1223, ru), dot(_1223, uu));\n    if (shape > 0.5)\n    {\n        float _1238 = length(xy);\n        if (_1238 > hx)\n        {\n            xy *= (hx / _1238);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _798 = abs(d);\n    float _800 = _798.x;\n    float _802 = _798.y;\n    bool _803 = _800 >= _802;\n    bool _811;\n    if (_803)\n    {\n        _811 = _800 >= _798.z;\n    }\n    else\n    {\n        _811 = _803;\n    }\n    int _812;\n    if (_811)\n    {\n        _812 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _825;\n        if (_802 >= _798.z)\n        {\n            _825 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _825 = (d.z > 0.0) ? 4 : 5;\n        }\n        _812 = _825;\n    }\n    return _812;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1029 = dot(d, right);\n    float _1033 = dot(d, up);\n    float _1044;\n    if (((_1029 * _1029) + (_1033 * _1033)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1044 = precise::atan2(_1033, _1029) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1044 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1044 - floor(_1044)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1276 = fa_light_base(param, _923);\n    bool _1280 = _923.fa_ambient.w > 4.5;\n    int param_1 = _1276;\n    float4 _1284 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1276 + 1;\n    float4 _1289 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1292 = _1289.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1302 = _1280 && (_1292 > 2.5);\n    fa_light_is_area = _1302;\n    bool _1304 = _1292 < 0.5;\n    float3 l;\n    if (_1304)\n    {\n        l = fast::normalize(_1284.xyz);\n        if (_1280)\n        {\n            int param_3 = _1276 + 6;\n            float4 _1318 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1318.z > 0.5)\n            {\n                int param_4 = _1276 + 4;\n                float4 _1328 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1276 + 5;\n                float4 _1333 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1318.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1328.xyz) * _1328.w, (-dot(world_pos, _1333.xyz)) * _1333.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1363 = _1284.xyz;\n        float3 _1365 = _1363 - world_pos;\n        float3 to_light = _1365;\n        float _1368 = length(_1365);\n        float reach = _1368;\n        bool front = true;\n        if (_1302)\n        {\n            int param_8 = _1276 + 7;\n            reach = fast::max(_1368 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1276 + 4;\n            float4 _1392 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1276 + 5;\n            float4 _1397 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1276 + 6;\n            float4 _1402 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1403 = _1402.w;\n            int param_12 = _1276 + 2;\n            float3 _1410 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1412 = _1403 > 1.5;\n            bool _1420;\n            if (!_1412)\n            {\n                _1420 = dot(_1410, to_light) < 0.0;\n            }\n            else\n            {\n                _1420 = _1412;\n            }\n            front = _1420;\n            float3 r = float3(0.0);\n            bool _1426 = _923.fa_stereo_px.x > 0.0;\n            bool _1437;\n            if (_1426)\n            {\n                _1437 = gl_FragCoord.x >= _923.fa_stereo_px.x;\n            }\n            else\n            {\n                _1437 = _1426;\n            }\n            float4 _1438;\n            if (_1437)\n            {\n                _1438 = _923.fa_camera_pos_r;\n            }\n            else\n            {\n                _1438 = _923.fa_camera_pos;\n            }\n            float3 _1451 = _1438.xyz - world_pos;\n            bool _1455 = dot(n, n) > 0.5;\n            bool _1463;\n            if (_1455)\n            {\n                _1463 = dot(_1451, _1451) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1463 = _1455;\n            }\n            if (_1463)\n            {\n                r = reflect(-fast::normalize(_1451), fast::normalize(n));\n            }\n            float3 param_13 = _1363;\n            float3 param_14 = _1410;\n            float3 param_15 = _1392.xyz;\n            float3 param_16 = _1397.xyz;\n            float param_17 = _1392.w;\n            float param_18 = _1397.w;\n            float param_19 = _1403;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1499 = length(to_light);\n        dist = _1499;\n        l = to_light / float3(fast::max(_1499, 9.9999997473787516355514526367188e-05));\n        float _1513 = reach / fast::max(_1284.w, 0.001000000047497451305389404296875);\n        float _1519 = fast::clamp(1.0 - (_1513 * _1513), 0.0, 1.0);\n        float _1521;\n        if (front)\n        {\n            _1521 = _1519 * _1519;\n        }\n        else\n        {\n            _1521 = 0.0;\n        }\n        atten = _1521;\n        bool _1532 = _1292 < 2.5;\n        if ((_1292 > 1.5) && _1532)\n        {\n            int param_22 = _1276 + 2;\n            float4 _1540 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1550 = _1540.w;\n            int param_23 = _1276 + 3;\n            float4 _1555 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1556 = _1555.x;\n            float cos_inner = _1556;\n            if (_1556 > 1.5)\n            {\n                cos_inner = mix(_1550, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1550, cos_inner, dot(-l, fast::normalize(_1540.xyz)));\n        }\n        if (_1280 && (_1292 < 1.5))\n        {\n            int param_24 = _1276 + 6;\n            float4 _1580 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1580.z > 0.5)\n            {\n                float3 _1588 = -to_light;\n                int param_25 = _1276 + 4;\n                int param_26 = _1276 + 5;\n                float3 _1602 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1606 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1615 = float3(dot(_1588, _1602), dot(_1588, _1606), dot(_1588, cross(_1602, _1606)));\n                float3 param_27 = _1615;\n                int _1619 = fa_cube_face(param_27);\n                int param_28 = _1619;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1646 = float2(dot(_1615, cross(param_29, param_30)), dot(_1615, param_30)) / float2(fast::max(dot(_1615, param_29), 9.9999997473787516355514526367188e-05));\n                int _1650 = _1619 / 3;\n                float2 param_31 = _1580.xy + (float2(float(_1619 - (_1650 * 3)), float(_1650)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1646.x), 0.5 - (0.5 * _1646.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1276 + 7;\n            float4 _1680 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1680.z > 0.5)\n            {\n                int param_34 = _1276 + 2;\n                int param_35 = _1276 + 4;\n                int param_36 = _1276 + 5;\n                float2 param_37 = _1680.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1280 && _1532)\n            {\n                int param_42 = _1276 + 6;\n                float4 _1727 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1276 + 7;\n                float4 _1732 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1735 = _1727.z > 0.5;\n                bool _1742;\n                if (!_1735)\n                {\n                    _1742 = _1732.z > 0.5;\n                }\n                else\n                {\n                    _1742 = _1735;\n                }\n                if (_1742)\n                {\n                    int param_44 = _1276 + 2;\n                    float4 _1749 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1753 = fast::normalize(_1749.xyz);\n                    int param_45 = _1276 + 4;\n                    float4 _1758 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1276 + 5;\n                    float4 _1763 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1735)\n                    {\n                        float3 _1771 = -to_light;\n                        float _1778 = _1749.w;\n                        float _1794 = 0.5 / fast::max(dot(_1771, _1753) * (sqrt(fast::max(1.0 - (_1778 * _1778), 0.0)) / fast::max(_1778, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1727.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1771, _1758.xyz) * _1794), 0.5 - (dot(_1771, _1763.xyz) * _1794));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1732.z > 0.5)\n                    {\n                        float2 param_49 = _1732.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1753;\n                        float3 param_52 = _1758.xyz;\n                        float3 param_53 = _1763.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14892 = _1289.xyz * atten;\n    if (_1280)\n    {\n        _14892 *= fa_light_tint;\n    }\n    int _1863;\n    if (_1304)\n    {\n        _1863 = 0;\n    }\n    else\n    {\n        _1863 = ((_1292 > 1.5) && (_1292 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _14892, atten, 1.0, dist, _1863 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2619)\n{\n    float _2607;\n    if (i == 0)\n    {\n        _2607 = _2619.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2625;\n        if (i == 1)\n        {\n            _2625 = _2619.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2633;\n            if (i == 2)\n            {\n                _2633 = _2619.fa_shadow_split.z;\n            }\n            else\n            {\n                _2633 = _2619.fa_shadow_split.w;\n            }\n            _2625 = _2633;\n        }\n        _2607 = _2625;\n    }\n    return _2607;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2619)\n{\n    int param = (int(_2619.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2619)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3075 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2619);\n    int _3078 = entry & 3;\n    float _3081;\n    if (_3078 == 0)\n    {\n        _3081 = _3075.x;\n    }\n    else\n    {\n        float _3089;\n        if (_3078 == 1)\n        {\n            _3089 = _3075.y;\n        }\n        else\n        {\n            float _3097;\n            if (_3078 == 2)\n            {\n                _3097 = _3075.z;\n            }\n            else\n            {\n                _3097 = _3075.w;\n            }\n            _3089 = _3097;\n        }\n        _3081 = _3089;\n    }\n    return _3081;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2619)\n{\n    float _3124 = 0.125 * exp2(float(level0));\n    float _3130 = exp2(float(got - level0));\n    float _3153 = _3124 * _3130;\n    return float4(_2619.fa_vsm_win[got].xy + (floor((page + floor(((_2619.fa_vsm_win[level0].xy - _2619.fa_vsm_win[got].xy) / float2(_3124)) + float2(0.5))) / float2(_3130)) * _3153), _3153, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2619)\n{\n    float _3172 = 0.125 * exp2(float(level0));\n    float2 _3181 = floor((at - _2619.fa_vsm_win[level0].xy) / float2(_3172));\n    float _3183 = _3181.x;\n    bool _3184 = _3183 < 0.0;\n    bool _3191;\n    if (!_3184)\n    {\n        _3191 = _3181.y < 0.0;\n    }\n    else\n    {\n        _3191 = _3184;\n    }\n    bool _3198;\n    if (!_3191)\n    {\n        _3198 = _3183 >= 64.0;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    bool _3205;\n    if (!_3198)\n    {\n        _3205 = _3181.y >= 64.0;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3221 = (int2(_2619.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3181)) & int2(63);\n    int param = level0;\n    int param_1 = (_3221.y * 64) + _3221.x;\n    float _3233 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2619);\n    if (_3233 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3245 = (int(_3233 + 0.5) >> 14) & 15;\n    if (_3245 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3245;\n        float2 param_4 = _3181;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2619).xyz, _3233);\n    }\n    return float4(_2619.fa_vsm_win[level0].xy + (_3181 * _3172), _3172, _3233);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2619)\n{\n    int _3282 = int(found.w + 0.5);\n    int _3290 = (_3282 & 16383) - 1;\n    int _3296 = int(_2619.fa_vsm_az.w + 0.5);\n    float _3300 = found.z * 0.0078125;\n    float _3305;\n    if (_2619.fa_shadow_bias.y > 0.0)\n    {\n        _3305 = _2619.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3305 = found.z * 0.01171875;\n    }\n    float _3318 = _3305 * b.z;\n    int _3344 = _3290 / _3296;\n    float2 _3355 = float2(float(_3290 - (_3344 * _3296)), float(_3344)) * 136.0;\n    uv = ((_3355 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3318)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2619.fa_vsm_atlas.xy;\n    rect = float4((_3355 + float2(0.5)) / _2619.fa_vsm_atlas.xy, (_3355 + float2(135.5)) / _2619.fa_vsm_atlas.xy);\n    float _3389 = fast::max(_2619.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3394;\n    if (_2619.fa_shadow_bias.x > 0.0)\n    {\n        _3394 = _2619.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3394 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3318)) - _2619.fa_vsm_ax.w) * _2619.fa_vsm_ay.w, 0.0, 1.0) - ((_3394 * (1.0 + (0.5 * b.w))) / _3389), _3300, _3389, ((_3300 * fast::min(b.w, 3.0)) * 0.5) / _3389);\n    fa_vsm_fresh = float(_3282 >> 18);\n    return (_3282 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2619)\n{\n    float _2922 = fast::max(_2619.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2927 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2933 = sqrt(1.0 - (_2927 * _2927));\n    float _2941 = fast::min(_2933 / fast::max(_2927, 0.20000000298023223876953125), 4.0);\n    float _2946;\n    if (_2619.fa_shadow_bias.y > 0.0)\n    {\n        _2946 = _2619.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2946 = 1.5 * _2619.fa_shadow_info[ci].x;\n    }\n    float4 _2971 = _2619.fa_shadow_mat[ci] * float4(world + (n * (_2946 * _2933)), 1.0);\n    rect = _2619.fa_shadow_rect[ci];\n    uv = _2971.xy;\n    z = float4(0.0);\n    float _2979 = _2971.x;\n    bool _2982 = _2979 < rect.x;\n    bool _2991;\n    if (!_2982)\n    {\n        _2991 = _2979 > rect.z;\n    }\n    else\n    {\n        _2991 = _2982;\n    }\n    bool _3000;\n    if (!_2991)\n    {\n        _3000 = _2971.y < rect.y;\n    }\n    else\n    {\n        _3000 = _2991;\n    }\n    bool _3009;\n    if (!_3000)\n    {\n        _3009 = _2971.y > rect.w;\n    }\n    else\n    {\n        _3009 = _3000;\n    }\n    bool _3016;\n    if (!_3009)\n    {\n        _3016 = _2971.z > 1.0;\n    }\n    else\n    {\n        _3016 = _3009;\n    }\n    if (_3016)\n    {\n        return false;\n    }\n    float _3025;\n    if (_2619.fa_shadow_bias.x > 0.0)\n    {\n        _3025 = _2619.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3025 = 1.5 * _2619.fa_shadow_info[ci].x;\n    }\n    z = float4(_2971.z - ((_3025 * (1.0 + (0.5 * _2941))) / _2922), _2619.fa_shadow_info[ci].x, _2922, ((_2619.fa_shadow_info[ci].x * fast::min(_2941, 3.0)) * 0.5) / _2922);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2666 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2670;\n    if (conv.x < 0.5)\n    {\n        _2670 = _2666;\n    }\n    else\n    {\n        _2670 = (conv.y * conv.z) / (conv.z - (_2666 * (conv.z - conv.y)));\n    }\n    return _2670;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _923, thread float4& gl_FragCoord)\n{\n    float _2568;\n    if (gl_FragCoord.x >= _923.fa_stereo_px.x)\n    {\n        _2568 = _923.fa_stereo_px.x;\n    }\n    else\n    {\n        _2568 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2568, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _923, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2716 = fa_shadow_noise(_923, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2722 = float2(cos(_2716), sin(_2716));\n    float2 dir = _2722;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2731;\n        if (k < 0.0)\n        {\n            _2731 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2731 = k;\n        }\n        float _2753 = fast::clamp((_2731 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2771 = sqrt((float(i) + 0.5) * 0.0625) * _2753;\n            float2 param_3 = uv + (dir * (_2619.fa_shadow_bias.zw * _2771));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2785 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2785 < (zr - (_2771 * plane)))\n            {\n                sum += _2785;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2813 = sum / cnt;\n        float _2823;\n        if (k < 0.0)\n        {\n            _2823 = (-k) / fast::max(_2813, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2823 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2813, 0.0) * unit) * _2823) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2722;\n    }\n    float lit = 0.0;\n    int _2857 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2857; i_1++)\n    {\n        float _2876 = sqrt((float(i_1) + 0.5) / float(_2857)) * radius;\n        float2 param_7 = uv + (dir * (_2619.fa_shadow_bias.zw * _2876));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2876 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2857);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_shadow_tex)\n{\n    if (_923.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4378 = int(_2619.fa_shadow_cfg.x + 0.5);\n    if (_4378 < 1)\n    {\n        return 1.0;\n    }\n    bool _4387 = _2619.fa_shadow_lcfg.y > 0.5;\n    float _4397 = dot(world - _2619.fa_shadow_eye.xyz, _2619.fa_shadow_fwd.xyz);\n    float _4400;\n    if (_4387)\n    {\n        _4400 = _2619.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4378 - 1;\n        _4400 = fa_shadow_split_at(param, _2619);\n    }\n    if (_4397 > _4400)\n    {\n        return 1.0;\n    }\n    int _4422 = int(_2619.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4387)\n    {\n        int _4439 = int(_2619.fa_vsm_sel.w + 0.5);\n        float _4454 = log2(fast::max(((_2619.fa_vsm_sel.x * _4397) + _2619.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2619.fa_vsm_sel.z;\n        int _4459 = clamp(int(floor(_4454)), 0, _4439);\n        own = _4459;\n        if (((_2619.fa_shadow_cfg.y > 0.0) && (_4454 > 0.0)) && (_4459 < _4439))\n        {\n            t = fast::clamp((fract(_4454) - (1.0 - _2619.fa_shadow_cfg.y)) / _2619.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4484 = (_4422 == 2) && (own < _4439);\n        wide = _4484;\n        int _4486;\n        if (_4484)\n        {\n            _4486 = min((own + 2), _4439);\n        }\n        else\n        {\n            _4486 = own;\n        }\n        m = _4486;\n        end = _4439 + 1;\n        tries = _4439 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4502 = _4378 > 1;\n        bool _4509;\n        if (_4502)\n        {\n            _4509 = _4397 > _2619.fa_shadow_split.x;\n        }\n        else\n        {\n            _4509 = _4502;\n        }\n        if (_4509)\n        {\n            m = 1;\n        }\n        bool _4513 = _4378 > 2;\n        bool _4520;\n        if (_4513)\n        {\n            _4520 = _4397 > _2619.fa_shadow_split.y;\n        }\n        else\n        {\n            _4520 = _4513;\n        }\n        if (_4520)\n        {\n            m = 2;\n        }\n        bool _4524 = _4378 > 3;\n        bool _4531;\n        if (_4524)\n        {\n            _4531 = _4397 > _2619.fa_shadow_split.z;\n        }\n        else\n        {\n            _4531 = _4524;\n        }\n        if (_4531)\n        {\n            m = 3;\n        }\n        int _4535 = min(_4378, 4);\n        end = _4535;\n        tries = _4535;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4387)\n    {\n        pa = float4(dot(world, _2619.fa_vsm_ax.xyz), dot(world, _2619.fa_vsm_ay.xyz), dot(n, _2619.fa_vsm_ax.xyz), dot(n, _2619.fa_vsm_ay.xyz));\n        float _4571 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4577 = sqrt(1.0 - (_4571 * _4571));\n        pb = float4(dot(world, _2619.fa_vsm_az.xyz), dot(n, _2619.fa_vsm_az.xyz), _4577, fast::min(_4577 / fast::max(_4571, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4670;\n    int _4741;\n    float _4769;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4387)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4624 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2619);\n            float _4626 = _4624.w;\n            bool _4627 = _4626 >= 0.0;\n            has = _4627;\n            none = (_4626 > (-1.5)) && (!_4627);\n            if (_4627)\n            {\n                float4 param_3 = _4624;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4647 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2619);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4647;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4663 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2619);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4663;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4670 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4670 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4422;\n            float param_25 = _2619.fa_shadow_cfg.w;\n            float param_26 = _4670;\n            float _4712 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _923, fa_shadow_smp, gl_FragCoord, _2619, fa_shadow_tex);\n            v = _4712;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4741 = end;\n            }\n            else\n            {\n                _4741 = m + 1;\n            }\n            m = _4741;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4387)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2619.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4769 = fa_shadow_split_at(param_27, _2619);\n                }\n                else\n                {\n                    _4769 = _2619.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4788 = _2619.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2619) - _4769, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4397 - (fa_shadow_split_at(param_29, _2619) - _4788)) / _4788, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4387)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4387)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4837 = fast::max(_2619.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2619.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4397 - (_2619.fa_shadow_split.x - _4837)) / _4837, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4858;\n        if ((found + 1) < _4378)\n        {\n            _4858 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4858 = 1.0;\n        }\n        s = mix(s, _4858, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5048 = _923.fa_ct_b.y > 0.5;\n    bool _5054;\n    if (_5048)\n    {\n        _5054 = _923.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5054 = _5048;\n    }\n    if (_5054)\n    {\n        float _5068 = dot(_923.fa_ct_fwd.xyz, fa_world_pos) + _923.fa_ct_fwd.w;\n        float4 _5076 = float4(fa_world_pos, 1.0);\n        float _5082 = dot(_923.fa_ct_vpw, _5076);\n        if (_5082 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5101 = float2(dot(_923.fa_ct_vpx, _5076), dot(_923.fa_ct_vpy, _5076)) / float2(_5082);\n            float _5106 = (_5101.x * 0.5) + 0.5;\n            float _5110;\n            if (_923.fa_ct_a.y > 0.5)\n            {\n                _5110 = (_5101.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5110 = 0.5 - (_5101.y * 0.5);\n            }\n            bool _5126 = _5106 >= 0.0;\n            bool _5132;\n            if (_5126)\n            {\n                _5132 = _5106 < 1.0;\n            }\n            else\n            {\n                _5132 = _5126;\n            }\n            bool _5138;\n            if (_5132)\n            {\n                _5138 = _5110 >= 0.0;\n            }\n            else\n            {\n                _5138 = _5132;\n            }\n            bool _5144;\n            if (_5138)\n            {\n                _5144 = _5110 < 1.0;\n            }\n            else\n            {\n                _5144 = _5138;\n            }\n            if (_5144)\n            {\n                int2 _5160 = clamp(int2(float2(_5106, _5110) * _923.fa_ct_a.zw), int2(0), int2(_923.fa_ct_a.zw) - int2(1));\n                float4 _5168 = fa_screen_tex.read(uint2(_5160), 0);\n                bool _5171 = _5168.w > 0.5;\n                bool _5187;\n                if (_5171)\n                {\n                    _5187 = abs(_5068 - _5168.x) <= (((0.00200000009499490261077880859375 * _5068) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5187 = _5171;\n                }\n                if (_5187)\n                {\n                    rt_hit = true;\n                    rt_vis = _5168.y;\n                    if (_923.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5207 = fa_screen_tex.read(uint2((_5160 + int2(int(_923.fa_ct_a.z), 0))), 0);\n                        float _5208 = _5207.x;\n                        if (_5208 < 16777214.0)\n                        {\n                            float param = _5208;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5221 = _923.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5221)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5234 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _923, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2619, fa_shadow_tex);\n        sun = _5234;\n    }\n    if (rt_hit)\n    {\n        float _5239;\n        if (_5221)\n        {\n            _5239 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5239 = rt_vis;\n        }\n        return _5239;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5257 = clamp(p, int2(0), size - int2(1));\n    float4 _5264 = fa_screen_tex.read(uint2(_5257), 0);\n    bool _5267 = _5264.w > 0.5;\n    bool _5277;\n    if (_5267)\n    {\n        _5277 = abs(d - _5264.x) <= tol;\n    }\n    else\n    {\n        _5277 = _5267;\n    }\n    if (_5277)\n    {\n        best = fast::min(best, mod(floor(_5264.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5257;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2619)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3453 = int(face.y + 0.5);\n    int _3464 = 32 >> _3453;\n    int _3467 = 32 >> ((want < _3453) ? _3453 : want);\n    int n = _3467;\n    float2 _3479 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3491 = int2(fast::clamp(floor(_3479 * float(_3467)), float2(0.0), float2(float(_3467 - 1))));\n    int2 page = _3491;\n    int _3509 = (((((_3464 * _3464) - (_3467 * _3467)) * 4) / 3) + (_3491.y * _3467)) + _3491.x;\n    int param = int(face.x + 0.5) + (_3509 >> 2);\n    float4 _3519 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3522 = _3509 & 3;\n    float _3526;\n    if (_3522 == 0)\n    {\n        _3526 = _3519.x;\n    }\n    else\n    {\n        float _3534;\n        if (_3522 == 1)\n        {\n            _3534 = _3519.y;\n        }\n        else\n        {\n            float _3542;\n            if (_3522 == 2)\n            {\n                _3542 = _3519.z;\n            }\n            else\n            {\n                _3542 = _3519.w;\n            }\n            _3534 = _3542;\n        }\n        _3526 = _3534;\n    }\n    if (_3526 < 0.5)\n    {\n        return -1;\n    }\n    int _3561 = int(_3526 + 0.5);\n    int _3565 = (_3561 >> 14) & 15;\n    int _3567 = 32 >> _3565;\n    n = _3567;\n    float _3570 = float(_3567);\n    page = int2(fast::clamp(floor(_3479 * _3570), float2(0.0), float2(float(_3567 - 1))));\n    int _3582 = (_3561 & 16383) - 1;\n    int _3587 = int(_2619.fa_vsm_az.w + 0.5);\n    float _3598 = ((2.0 * face.z) * q.z) / (_3570 * 128.0);\n    float _3603;\n    if (biases.y > 0.0)\n    {\n        _3603 = biases.y;\n    }\n    else\n    {\n        _3603 = 1.5 * _3598;\n    }\n    float3 _3617 = q + (dq * _3603);\n    float _3625 = _3617.z;\n    int _3645 = _3582 / _3587;\n    float2 _3655 = float2(float(_3582 - (_3645 * _3587)), float(_3645)) * 136.0;\n    uv = ((_3655 + float2(4.0)) + fast::clamp(((((_3617.xy / float2((2.0 * face.z) * fast::max(_3625, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2619.fa_vsm_atlas.xy;\n    rect = float4((_3655 + float2(0.5)) / _2619.fa_vsm_atlas.xy, (_3655 + float2(135.5)) / _2619.fa_vsm_atlas.xy);\n    float _3685;\n    if (biases.x > 0.0)\n    {\n        _3685 = biases.x;\n    }\n    else\n    {\n        _3685 = 1.5 * _3598;\n    }\n    z = float4(_3625 - (_3685 * (1.0 + (0.5 * biases.z))), _3598, (_3598 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3561 >> 18);\n    return _3565;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_shadow_tex)\n{\n    bool _3719 = _923.fa_pbr.z < 0.5;\n    bool _3726;\n    if (!_3719)\n    {\n        _3726 = _2619.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3726 = _3719;\n    }\n    if (_3726)\n    {\n        return 1.0;\n    }\n    int param = (int(_2619.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3739 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3740 = _3739.x;\n    if (_3740 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3749 = int(_3740 + 0.5);\n    int param_1 = _3749;\n    float4 _3753 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3749 + 1;\n    float4 _3758 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3761 = _3753.y;\n    if (_3761 > 0.0)\n    {\n        float _3778 = 1.0 - smoothstep(0.75 * _3761, _3761, length(world - _2619.fa_shadow_eye.xyz));\n        fade = _3778;\n        if (_3778 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3786 = _3753.x;\n    bool _3787 = _3786 > 2.5;\n    int face = 0;\n    bool _3791 = _3786 > 3.5;\n    bool _3803;\n    if (!_3791)\n    {\n        bool _3796 = !_3787;\n        bool _3802;\n        if (_3796)\n        {\n            _3802 = _3786 > 1.5;\n        }\n        else\n        {\n            _3802 = _3796;\n        }\n        _3803 = _3802;\n    }\n    else\n    {\n        _3803 = _3791;\n    }\n    if (_3803)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3817 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3823 = sqrt(1.0 - (_3817 * _3817));\n    int _3828 = int(_3753.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3787)\n    {\n        int param_4 = _3749 + 2;\n        float4 _3847 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3749 + 3) + face;\n        float4 _3854 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3854.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3865 = world - lpos;\n        float3 axis;\n        if (_3791)\n        {\n            int param_6 = face;\n            float3 param_7 = _3865;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3823;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3749 + 4;\n            float3 _3895 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3749 + 5;\n            float3 _3901 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3749 + 6;\n            float3 _3907 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3865, _3895), dot(_3865, _3901), dot(_3865, _3907));\n            float3 _3927 = float3(dot(n, _3895), dot(n, _3901), dot(n, _3907));\n            axis = _3927;\n            dq = _3927 * _3823;\n        }\n        planes = _3847.xy;\n        bool _3937 = q.z < _3847.x;\n        bool _3946;\n        if (!_3937)\n        {\n            _3946 = q.z > planes.y;\n        }\n        else\n        {\n            _3946 = _3937;\n        }\n        bool _3959;\n        if (!_3946)\n        {\n            _3959 = abs(q.x) > (_3847.w * q.z);\n        }\n        else\n        {\n            _3959 = _3946;\n        }\n        bool _3972;\n        if (!_3959)\n        {\n            _3972 = abs(q.y) > (_3847.w * q.z);\n        }\n        else\n        {\n            _3972 = _3959;\n        }\n        if (_3972)\n        {\n            return 1.0;\n        }\n        float _3979 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3758.xy, fast::min(sqrt(1.0 - (_3979 * _3979)) / fast::max(abs(dot(n, _3865)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3854.xy, _3847.w, 0.0);\n        int _4052 = clamp(int(floor(log2(fast::max(fast::max((_2619.fa_vsm_sel.x * dot(world - _2619.fa_shadow_eye.xyz, _2619.fa_shadow_fwd.xyz)) + _2619.fa_vsm_sel.y, 0.0) / fast::max(_3847.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3758.z)), int(_3854.z + 0.5), 5);\n        own = _4052;\n        bool _4057 = (_3828 == 2) && (_4052 < 5);\n        wide = _4057;\n        tries = _4057 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4066 = (_3749 + 2) + (face * 6);\n        int param_15 = _4066;\n        int param_16 = _4066 + 1;\n        int param_17 = _4066 + 3;\n        float4 _4080 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4066 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4066 + 5;\n        float4 _4089 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4101 = _4089.x * fast::max(dot(_4080, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4118 = fast::clamp(dot(n, _4080.xyz), -1.0, 1.0);\n        float _4137 = fast::min(sqrt(1.0 - (_4118 * _4118)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4080, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4140 = _3758.y;\n        float _4142;\n        if (_4140 > 0.0)\n        {\n            _4142 = _4140;\n        }\n        else\n        {\n            _4142 = 1.5 * _4101;\n        }\n        float4 _4162 = float4(world + (n * (_4142 * _3823)), 1.0);\n        float _4166 = dot(_4080, _4162);\n        if (_4166 < _4089.y)\n        {\n            return 1.0;\n        }\n        float2 _4183 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4162), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4162)) / float2(_4166);\n        uv = _4183;\n        bool _4188 = _4183.x < rect.x;\n        bool _4197;\n        if (!_4188)\n        {\n            _4197 = uv.x > rect.z;\n        }\n        else\n        {\n            _4197 = _4188;\n        }\n        bool _4206;\n        if (!_4197)\n        {\n            _4206 = uv.y < rect.y;\n        }\n        else\n        {\n            _4206 = _4197;\n        }\n        bool _4215;\n        if (!_4206)\n        {\n            _4215 = uv.y > rect.w;\n        }\n        else\n        {\n            _4215 = _4206;\n        }\n        if (_4215)\n        {\n            return 1.0;\n        }\n        float _4221 = _3758.x;\n        float _4223;\n        if (_4221 > 0.0)\n        {\n            _4223 = _4221;\n        }\n        else\n        {\n            _4223 = 1.5 * _4101;\n        }\n        z = float4(_4166 - (_4223 * (1.0 + (0.5 * _4137))), _4101, (_4101 * fast::min(_4137, 3.0)) * 0.5, 0.0);\n        planes = _4089.yz;\n    }\n    float s = -1.0;\n    int _4263;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4295;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3787)\n        {\n            if (wide)\n            {\n                _4263 = min((own + 2), 5);\n            }\n            else\n            {\n                _4263 = own;\n            }\n            int param_20 = _4263;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4284 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2619);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4284;\n            if (_4284 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4295 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4295 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3828;\n        float param_37 = _3753.w;\n        float param_38 = _4295;\n        float _4338 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _923, fa_shadow_smp, gl_FragCoord, _2619, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4338 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4338;\n        if (_3787)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4358;\n    if (s < 0.0)\n    {\n        _4358 = 1.0;\n    }\n    else\n    {\n        _4358 = mix(1.0, s, fade);\n    }\n    return _4358;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5640 = _923.fa_ct_b.w > 0.5;\n    bool _5646;\n    if (_5640)\n    {\n        _5646 = _923.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5646 = _5640;\n    }\n    bool _5652;\n    if (_5646)\n    {\n        _5652 = _2619.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5652 = _5646;\n    }\n    if (_5652)\n    {\n        int param = (int(_2619.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5664 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5665 = _5664.z;\n        if (_5665 > 0.5)\n        {\n            traced = true;\n            float _5678 = dot(_923.fa_ct_fwd.xyz, world) + _923.fa_ct_fwd.w;\n            float _5684 = ((0.00200000009499490261077880859375 * _5678) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5690 = float4(world, 1.0);\n            float _5695 = dot(_923.fa_ct_vpw, _5690);\n            if (_5695 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5712 = float2(dot(_923.fa_ct_vpx, _5690), dot(_923.fa_ct_vpy, _5690)) / float2(_5695);\n                float _5717 = (_5712.x * 0.5) + 0.5;\n                float _5721;\n                if (_923.fa_ct_a.y > 0.5)\n                {\n                    _5721 = (_5712.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5721 = 0.5 - (_5712.y * 0.5);\n                }\n                bool _5737 = _5717 >= 0.0;\n                bool _5743;\n                if (_5737)\n                {\n                    _5743 = _5717 < 1.0;\n                }\n                else\n                {\n                    _5743 = _5737;\n                }\n                bool _5749;\n                if (_5743)\n                {\n                    _5749 = _5721 >= 0.0;\n                }\n                else\n                {\n                    _5749 = _5743;\n                }\n                bool _5755;\n                if (_5749)\n                {\n                    _5755 = _5721 < 1.0;\n                }\n                else\n                {\n                    _5755 = _5749;\n                }\n                if (_5755)\n                {\n                    int2 _5762 = int2(_923.fa_ct_a.zw);\n                    int2 _5773 = clamp(int2(float2(_5717, _5721) * _923.fa_ct_a.zw), int2(0), _5762 - int2(1));\n                    bool _5776 = _5665 < 1.5;\n                    float _5777;\n                    if (_5776)\n                    {\n                        _5777 = 1.0;\n                    }\n                    else\n                    {\n                        _5777 = (_5665 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5791 = fa_screen_tex.read(uint2(_5773), 0);\n                    bool _5794 = _5791.w > 0.5;\n                    bool _5804;\n                    if (_5794)\n                    {\n                        _5804 = abs(_5678 - _5791.x) <= _5684;\n                    }\n                    else\n                    {\n                        _5804 = _5794;\n                    }\n                    if (_5804)\n                    {\n                        best = mod(floor(_5791.z / _5777), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5773;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5773 + int2(-1);\n                        int2 param_2 = _5762;\n                        float param_3 = _5678;\n                        float param_4 = _5684;\n                        float param_5 = _5777;\n                        float param_6 = best;\n                        float _5829 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5829;\n                        int2 param_7 = _5773 + int2(0, -1);\n                        int2 param_8 = _5762;\n                        float param_9 = _5678;\n                        float param_10 = _5684;\n                        float param_11 = _5777;\n                        float param_12 = _5829;\n                        float _5843 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5843;\n                        int2 param_13 = _5773 + int2(1, -1);\n                        int2 param_14 = _5762;\n                        float param_15 = _5678;\n                        float param_16 = _5684;\n                        float param_17 = _5777;\n                        float param_18 = _5843;\n                        float _5857 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5857;\n                        int2 param_19 = _5773 + int2(-1, 0);\n                        int2 param_20 = _5762;\n                        float param_21 = _5678;\n                        float param_22 = _5684;\n                        float param_23 = _5777;\n                        float param_24 = _5857;\n                        float _5871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5871;\n                        int2 param_25 = _5773 + int2(1, 0);\n                        int2 param_26 = _5762;\n                        float param_27 = _5678;\n                        float param_28 = _5684;\n                        float param_29 = _5777;\n                        float param_30 = _5871;\n                        float _5885 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5885;\n                        int2 param_31 = _5773 + int2(-1, 1);\n                        int2 param_32 = _5762;\n                        float param_33 = _5678;\n                        float param_34 = _5684;\n                        float param_35 = _5777;\n                        float param_36 = _5885;\n                        float _5899 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5899;\n                        int2 param_37 = _5773 + int2(0, 1);\n                        int2 param_38 = _5762;\n                        float param_39 = _5678;\n                        float param_40 = _5684;\n                        float param_41 = _5777;\n                        float param_42 = _5899;\n                        float _5913 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5913;\n                        int2 param_43 = _5773 + int2(1);\n                        int2 param_44 = _5762;\n                        float param_45 = _5678;\n                        float param_46 = _5684;\n                        float param_47 = _5777;\n                        float param_48 = _5913;\n                        float _5927 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5927;\n                    }\n                    if ((_923.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5946 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5762.x, 0))), 0);\n                        float _5950;\n                        if (_5776)\n                        {\n                            _5950 = _5946.y;\n                        }\n                        else\n                        {\n                            float _5958;\n                            if (_5665 < 2.5)\n                            {\n                                _5958 = _5946.z;\n                            }\n                            else\n                            {\n                                _5958 = _5946.w;\n                            }\n                            _5950 = _5958;\n                        }\n                        if (_5950 < 16777214.0)\n                        {\n                            float param_49 = _5950;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5977 = !traced;\n    bool _5984;\n    if (!_5977)\n    {\n        _5984 = _923.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5984 = _5977;\n    }\n    if (_5984)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5997 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _923, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2619, fa_shadow_tex);\n        m = _5997;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_screen_tex)\n{\n    bool _8128 = _923.fa_ct_a.x < 0.5;\n    bool _8135;\n    if (!_8128)\n    {\n        _8135 = _2619.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8135 = _8128;\n    }\n    if (_8135)\n    {\n        return 1.0;\n    }\n    int param = (int(_2619.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8148 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _8149 = _8148.y;\n    float len = _8149;\n    if (_8149 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8159 = _923.fa_stereo_px.x > 0.0;\n    bool _8167;\n    if (_8159)\n    {\n        _8167 = gl_FragCoord.x >= _923.fa_stereo_px.x;\n    }\n    else\n    {\n        _8167 = _8159;\n    }\n    float4 _8168;\n    if (_8167)\n    {\n        _8168 = _923.fa_camera_pos_r;\n    }\n    else\n    {\n        _8168 = _923.fa_camera_pos;\n    }\n    float _8179 = length(world - _8168.xyz);\n    float _8188 = 1.0 - smoothstep(0.5 * _923.fa_ct_b.x, _923.fa_ct_b.x, _8179);\n    if (_8188 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8194 = len;\n    float _8197 = fast::min(_8194, 0.89999997615814208984375 * dist);\n    len = _8197;\n    float _8202 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8179);\n    float _8207 = _8202 + (0.5 * _8197);\n    float3 _8213 = world + (gn * _8202);\n    float _8215 = fa_shadow_noise(_923, gl_FragCoord);\n    float occ = 0.0;\n    float _8276;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8230 = (float(k) + _8215) * 0.083333335816860198974609375;\n        float3 _8238 = _8213 + (l * (_8230 * len));\n        float4 _8244 = float4(_8238, 1.0);\n        float _8249 = dot(_923.fa_ct_vpw, _8244);\n        if (_8249 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8267 = float2(dot(_923.fa_ct_vpx, _8244), dot(_923.fa_ct_vpy, _8244)) / float2(_8249);\n        float _8271 = _8267.x * 0.5;\n        float _8272 = _8271 + 0.5;\n        if (_923.fa_ct_a.y > 0.5)\n        {\n            _8276 = (_8267.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8276 = 0.5 - (_8267.y * 0.5);\n        }\n        bool _8292 = _8272 < 0.0;\n        bool _8299;\n        if (!_8292)\n        {\n            _8299 = _8272 >= 1.0;\n        }\n        else\n        {\n            _8299 = _8292;\n        }\n        bool _8306;\n        if (!_8299)\n        {\n            _8306 = _8276 < 0.0;\n        }\n        else\n        {\n            _8306 = _8299;\n        }\n        bool _8313;\n        if (!_8306)\n        {\n            _8313 = _8276 >= 1.0;\n        }\n        else\n        {\n            _8313 = _8306;\n        }\n        if (_8313)\n        {\n            break;\n        }\n        float4 _8337 = fa_screen_tex.read(uint2(clamp(int2(float2(_8272, _8276) * _923.fa_ct_a.zw), int2(0), int2(_923.fa_ct_a.zw) - int2(1))), 0);\n        if (_8337.w < 0.5)\n        {\n            continue;\n        }\n        float _8355 = (dot(_923.fa_ct_fwd.xyz, _8238) + _923.fa_ct_fwd.w) - _8337.x;\n        if ((_8355 > _8202) && (_8355 < _8207))\n        {\n            occ = fast::max(occ, (1.0 - (_8230 * _8230)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8272, 0.5 - _8271), fast::min(_8276, 1.0 - _8276))));\n        }\n    }\n    return 1.0 - (occ * _8188);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2619, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _9053 = fa_baked_keep(param, fa_pv_cover, _923, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_9053 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _923, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9079 = fa_light_sample_n(param_2, param_3, param_4, _923, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14975 = _9079.color;\n    float _14976 = _9079.attenuation;\n    float _14977 = _9079.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9083 = shadow_always || fa_light_is_area;\n    bool _9090;\n    if (!_9083)\n    {\n        _9090 = _2619.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9090 = _9083;\n    }\n    bool _9099;\n    if (!_9090)\n    {\n        _9099 = dot(seen, _9079.direction) > 0.0;\n    }\n    else\n    {\n        _9099 = _9090;\n    }\n    bool _9108;\n    if (!_9099)\n    {\n        _9108 = dot(coat, _9079.direction) > 0.0;\n    }\n    else\n    {\n        _9108 = _9099;\n    }\n    bool _9115;\n    if (_9108)\n    {\n        _9115 = _9079.type == 0;\n    }\n    else\n    {\n        _9115 = _9108;\n    }\n    if (_9115 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9079.direction;\n        float _9126 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _923, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2619, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14977 = _9126;\n        _14975 = (_14975 * _9126) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9143;\n        if (_9108)\n        {\n            _9143 = _9079.type != 0;\n        }\n        else\n        {\n            _9143 = _9108;\n        }\n        bool _9149;\n        if (_9143)\n        {\n            _9149 = _14976 > 0.0;\n        }\n        else\n        {\n            _9149 = _9143;\n        }\n        if (_9149)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _923);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9079.direction;\n            float _9168 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _923, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2619, fa_shadow_tex, fa_screen_tex);\n            _14977 = _9168;\n            _14975 = (_14975 * _9168) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9187;\n    if (_9108)\n    {\n        _9187 = _923.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9187 = _9108;\n    }\n    bool _9193;\n    if (_9187)\n    {\n        _9193 = _14976 > 0.0;\n    }\n    else\n    {\n        _9193 = _9187;\n    }\n    if (_9193)\n    {\n        float _9200;\n        if (_9079.type == 0)\n        {\n            _9200 = 1000000000.0;\n        }\n        else\n        {\n            _9200 = _9079._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9079.direction;\n        float param_18 = _9200;\n        float _9218 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _923, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2619, fa_screen_tex);\n        _14977 *= _9218;\n        _14975 *= _9218;\n    }\n    float _9231 = _14976;\n    float _9232 = _9231 * _9053;\n    _14976 = _9232;\n    float3 _9236 = _14975;\n    float3 _9237 = _9236 * _9053;\n    _14975 = _9237;\n    return LightSample{ _9079.direction, _9237, _9232, _14977, _9079._distance, _9079.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9308 = v - (n * dot(v, n));\n    float3 t = _9308;\n    float _9312 = dot(_9308, _9308);\n    float l2 = _9312;\n    if (_9312 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9322;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9322 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9322 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9322;\n        l2 = dot(_9322, _9322);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9709;\n    if ((j == 0) || (j == 7))\n    {\n        _9709 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9719;\n        if ((j == 3) || (j == 4))\n        {\n            _9719 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9719 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9709 = _9719;\n    }\n    float _9740;\n    if ((j == 1) || (j == 2))\n    {\n        _9740 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9749;\n        if ((j == 5) || (j == 6))\n        {\n            _9749 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9749 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9740 = _9749;\n    }\n    return (pc + (ex * _9709)) + (ey * _9740);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9357 = dot(a, a);\n    float _9361 = dot(b, b);\n    if ((_9357 < 1.0000000195414813782625560981111e-24) || (_9361 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9375 = a * rsqrt(_9357);\n    float3 _9380 = b * rsqrt(_9361);\n    float _9384 = dot(_9375, _9380);\n    float _9387 = abs(_9384);\n    float g = (((((((((((0.0416471660137176513671875 * _9387) - 0.1924748718738555908203125) * _9387) + 0.4179156124591827392578125) * _9387) - 0.616057217121124267578125) * _9387) + 0.777722418308258056640625) * _9387) - 0.999542415142059326171875) * _9387) + 1.570791721343994140625;\n    if (_9384 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9384 * _9384), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9375, _9380) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9444 = a.z > 0.0;\n    bool _9448 = b.z > 0.0;\n    if (_9444 && _9448)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9444 != _9448)\n        {\n            float3 _9483 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9483.z = 0.0;\n            if (_9444)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9483;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9483;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9483;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9483;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9532 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9558 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9584 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9610 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9532;\n    float3 param_1 = _9558;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9558;\n    float3 param_7 = _9584;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9584;\n    float3 param_13 = _9610;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9610;\n    float3 param_19 = _9532;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9778 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9796;\n    for (int k = 0; k < (2 * _9778); k++)\n    {\n        bool _9793 = k >= _9778;\n        if (_9793)\n        {\n            _9796 = k - _9778;\n        }\n        else\n        {\n            _9796 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9778 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9842 = 2 * _9796;\n            int param_4 = _9842 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9842 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9842 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9793));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9890 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9793)\n        {\n            float2 _15312 = sum;\n            _15312.y = _15312.y + _9890;\n            sum = _15312;\n        }\n        else\n        {\n            float2 _15315 = sum;\n            _15315.x = _15315.x + _9890;\n            sum = _15315;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9914 = fa_light_base(param, _923);\n    int param_1 = _9914;\n    int param_2 = _9914 + 1;\n    int param_3 = _9914 + 2;\n    int param_4 = _9914 + 4;\n    float4 _9936 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9914 + 5;\n    float4 _9941 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9914 + 6;\n    float4 _9946 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9947 = _9946.w;\n    float3 _9952 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9954 = _9947 < 1.5;\n    bool _9961;\n    if (_9954)\n    {\n        _9961 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9952) >= 0.0;\n    }\n    else\n    {\n        _9961 = _9954;\n    }\n    if (_9961)\n    {\n        return float3(0.0);\n    }\n    bool _9970 = (_9947 > 0.5) && _9954;\n    float _9974 = _9970 ? 1.0539000034332275390625 : 1.0;\n    float3 _9977 = _9936.xyz;\n    float _9979 = _9936.w;\n    float3 _9985 = _9941.xyz;\n    float _9987 = _9941.w;\n    float3 up = _9985 * (_9987 * _9974);\n    float _9993;\n    if (_9970)\n    {\n        _9993 = (3.1415927410125732421875 * _9979) * _9979;\n    }\n    else\n    {\n        _9993 = (4.0 * _9979) * _9987;\n    }\n    if (_9947 > 1.5)\n    {\n        float3 _10019 = cross(_9977, -_9952);\n        float3 perp = _10019;\n        float _10023 = dot(_10019, _10019);\n        float3 _10026;\n        if (_10023 > 1.0000000133514319600180897396058e-10)\n        {\n            _10026 = perp * rsqrt(_10023);\n        }\n        else\n        {\n            _10026 = _9985;\n        }\n        perp = _10026;\n        up = _10026 * _9987;\n    }\n    float _10047 = fast::max(_9993, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10057 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10057;\n    float3 param_10 = n;\n    float3 param_11 = _9952;\n    float3 param_12 = _10057;\n    float3 param_13 = n;\n    float3 param_14 = _9977 * (_9979 * _9974);\n    float3 param_15 = _10057;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10088 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10088;\n    float2 param_21 = _10088 + float2(64.0, 0.0);\n    float4 _10098 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9947;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10110 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10110.x) + (((f0 * _10098.x) + ((float3(f90) - f0) * _10098.y)) * _10110.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9952, _9952)) + _10047) / _10047) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _923) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7739 = 1.0 / alpha;\n    return ((2.0 + _7739) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7739)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7774 = fast::max(dot(L.nc, l), 0.0);\n    float _7780 = fast::max(dot(L.nc, h), 0.0);\n    float _7789 = ((_7780 * _7780) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7789) * _7789)) * (0.5 / fast::max(mix((2.0 * _7774) * L.coat_ndv, _7774 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7774)) * _7774;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _923, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10147;\n    if (bool(L.sheen_on))\n    {\n        _10147 = L.sheen_scale;\n    }\n    else\n    {\n        _10147 = 1.0;\n    }\n    float3 result = base * (L.keep * _10147);\n    float3 _10160 = fast::normalize(l + v);\n    int param = li;\n    float3 _10171 = fa_light_rgb(param, _923, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10180 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10160), 0.0);\n        float param_3 = _10180;\n        float param_4 = ndv;\n        result += ((L.sheen * _10171) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10180)) * _10180) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10160;\n        float param_8 = fast::max(dot(v, _10160), 0.0);\n        result += (_10171 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7642 = tdh / at;\n    float _7646 = bdh / ab;\n    float _7658 = ((_7642 * _7642) + (_7646 * _7646)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7658) * _7658);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7842 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7846 = fast::max(_7842 * 0.25, 1.0);\n    float _7868 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7872 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7868) * powr(sqrt(fast::max(1.0 - (_7868 * _7868), 0.0)), _7842)) * (_7842 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7872) * powr(sqrt(fast::max(1.0 - (_7872 * _7872), 0.0)), _7846)) * (_7846 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7919 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7932 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7998 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7998) * _7998);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7932 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7919);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7932;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7932 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7919, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7919));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5298 = clamp(p, int2(0), size - int2(1));\n    float4 _5305 = fa_screen_tex.read(uint2(_5298), 0);\n    float _5311 = abs(d - _5305.x);\n    if ((_5305.w > 0.5) && (_5311 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5311;\n        fa_rt_many_px = _5298;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _923, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5328 = float4(world, 1.0);\n    float2 _5347 = float2(dot(_923.fa_ct_vpx, _5328), dot(_923.fa_ct_vpy, _5328)) / float2(fast::max(dot(_923.fa_ct_vpw, _5328), 9.9999997473787516355514526367188e-05));\n    float _5356;\n    if (_923.fa_ct_a.y > 0.5)\n    {\n        _5356 = (_5347.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5356 = 0.5 - (_5347.y * 0.5);\n    }\n    int2 _5374 = int2(_923.fa_ct_a.zw);\n    int2 _5385 = clamp(int2(float2((_5347.x * 0.5) + 0.5, _5356) * _923.fa_ct_a.zw), int2(0), _5374 - int2(1));\n    float _5394 = dot(_923.fa_ct_fwd.xyz, world) + _923.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5385;\n    int2 param_1 = _5374;\n    float param_2 = _5394;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5394)))\n    {\n        int2 param_3 = _5385 + int2(-1, 0);\n        int2 param_4 = _5374;\n        float param_5 = _5394;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _5385 + int2(1, 0);\n        int2 param_7 = _5374;\n        float param_8 = _5394;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _5385 + int2(0, -1);\n        int2 param_10 = _5374;\n        float param_11 = _5394;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _5385 + int2(0, 1);\n        int2 param_13 = _5374;\n        float param_14 = _5394;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _5385 + int2(-1);\n        int2 param_16 = _5374;\n        float param_17 = _5394;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _5385 + int2(1, -1);\n        int2 param_19 = _5374;\n        float param_20 = _5394;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _5385 + int2(-1, 1);\n        int2 param_22 = _5374;\n        float param_23 = _5394;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _5385 + int2(1);\n        int2 param_25 = _5374;\n        float param_26 = _5394;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5385 + int2(-2, 0);\n        int2 param_28 = _5374;\n        float param_29 = _5394;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _5385 + int2(2, 0);\n        int2 param_31 = _5374;\n        float param_32 = _5394;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _5385 + int2(0, -2);\n        int2 param_34 = _5374;\n        float param_35 = _5394;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _5385 + int2(0, 2);\n        int2 param_37 = _5374;\n        float param_38 = _5394;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _5385 + int2(-2);\n        int2 param_40 = _5374;\n        float param_41 = _5394;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _5385 + int2(2, -2);\n        int2 param_43 = _5374;\n        float param_44 = _5394;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _5385 + int2(-2, 2);\n        int2 param_46 = _5374;\n        float param_47 = _5394;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _5385 + int2(2);\n        int2 param_49 = _5374;\n        float param_50 = _5394;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _5385 + int2(-3, 0);\n        int2 param_52 = _5374;\n        float param_53 = _5394;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _5385 + int2(3, 0);\n        int2 param_55 = _5374;\n        float param_56 = _5394;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _5385 + int2(0, -3);\n        int2 param_58 = _5374;\n        float param_59 = _5394;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _5385 + int2(0, 3);\n        int2 param_61 = _5374;\n        float param_62 = _5394;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _5608 = _5374.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _5608, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_5608, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6907 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6910 = _6907.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6910 * _6910, exp2((-9.27999973297119140625) * ndv)) * _6910) + _6907.y)) + _6907.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6362 = dot(bx.xyz, d);\n    float _6366 = dot(by.xyz, d);\n    float _6370 = dot(bz.xyz, d);\n    float _6376;\n    if (_6362 > 9.9999999747524270787835121154785e-07)\n    {\n        _6376 = (1.0 - _6342) / _6362;\n    }\n    else\n    {\n        float _6390;\n        if (_6362 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6390 = ((-1.0) - _6342) / _6362;\n        }\n        else\n        {\n            _6390 = 1000000015047466219876688855040.0;\n        }\n        _6376 = _6390;\n    }\n    float tx = _6376;\n    float _6407;\n    if (_6366 > 9.9999999747524270787835121154785e-07)\n    {\n        _6407 = (1.0 - _6349) / _6366;\n    }\n    else\n    {\n        float _6420;\n        if (_6366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6420 = ((-1.0) - _6349) / _6366;\n        }\n        else\n        {\n            _6420 = 1000000015047466219876688855040.0;\n        }\n        _6407 = _6420;\n    }\n    float ty = _6407;\n    float _6436;\n    if (_6370 > 9.9999999747524270787835121154785e-07)\n    {\n        _6436 = (1.0 - _6356) / _6370;\n    }\n    else\n    {\n        float _6449;\n        if (_6370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6449 = ((-1.0) - _6356) / _6370;\n        }\n        else\n        {\n            _6449 = 1000000015047466219876688855040.0;\n        }\n        _6436 = _6449;\n    }\n    float _6461 = tx;\n    float _6464 = (_6461 > 0.0) ? _6461 : 1000000015047466219876688855040.0;\n    tx = _6464;\n    float _6465 = ty;\n    float _6468 = (_6465 > 0.0) ? _6465 : 1000000015047466219876688855040.0;\n    ty = _6468;\n    float _6478 = fast::min(_6464, fast::min(_6468, (_6436 > 0.0) ? _6436 : 1000000015047466219876688855040.0));\n    if (_6478 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6494 = (fa_world_pos + (d * _6478)) - posw.xyz;\n    float3 _6499;\n    if (dot(_6494, _6494) > 1.0000000133514319600180897396058e-10)\n    {\n        _6499 = fast::normalize(_6494);\n    }\n    else\n    {\n        _6499 = d;\n    }\n    return _6499;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6175;\n    if (lv == 0)\n    {\n        _6175 = 0.0;\n    }\n    else\n    {\n        _6175 = res + 2.0;\n    }\n    float _6185;\n    if (lv == 0)\n    {\n        _6185 = 0.0;\n    }\n    else\n    {\n        _6185 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6175, _6185)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6231;\n    if (res > 64.5)\n    {\n        _6231 = 5.0;\n    }\n    else\n    {\n        _6231 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6246 = fast::clamp(rough, 0.0, 1.0) * (_6231 - 1.0);\n    int _6253 = int(fast::min(floor(_6246), _6231 - 2.0));\n    float _6258 = _6246 - float(_6253);\n    float3 param = d;\n    float2 _6262 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6253;\n    float2 param_4 = _6262;\n    float3 _6272 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6258 < 0.00200000009499490261077880859375)\n    {\n        return _6272;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6253 + 1;\n    float2 param_8 = _6262;\n    return mix(_6272, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6258));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _923, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6525 = (1.0 - _923.fa_rpa_tile.w) - _923.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6529 = _6525 > 0.0005000000237487256526947021484375;\n    bool _6535;\n    if (_6529)\n    {\n        _6535 = _923.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6535 = _6529;\n    }\n    if (_6535)\n    {\n        float _6541 = rough * rough;\n        float _6570 = 0.60000002384185791015625 * _6541;\n        outc = mix(mix(_923.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_923.fa_env_horizon.xyz, _923.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6541)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6570, 0.0500000007450580596923828125 + _6570, d.y))), ((_923.fa_env_sky.xyz + _923.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6541 * 0.60000002384185791015625)) * _6525;\n    }\n    float4 _6634;\n    float4 _6655;\n    float4 _6669;\n    float4 _6683;\n    float4 _6697;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _923.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6525;\n        bool _6624;\n        if (_6529)\n        {\n            _6624 = _923.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6624 = _6529;\n        }\n        bool run = _6624;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6634 = _923.fa_rpa_tile;\n            }\n            else\n            {\n                _6634 = _923.fa_rpb_tile;\n            }\n            origin = _6634.xy;\n            res = _6634.z;\n            wgt = _6634.w;\n            run = _6634.w > 0.0;\n            if (t == 1)\n            {\n                _6655 = _923.fa_rpa_pos;\n            }\n            else\n            {\n                _6655 = _923.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6669 = _923.fa_rpa_bx;\n            }\n            else\n            {\n                _6669 = _923.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6683 = _923.fa_rpa_by;\n            }\n            else\n            {\n                _6683 = _923.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6697 = _923.fa_rpa_bz;\n            }\n            else\n            {\n                _6697 = _923.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6655;\n                float4 param_2 = _6669;\n                float4 param_3 = _6683;\n                float4 param_4 = _6697;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_923);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _923, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7462 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7462, _7462) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7462), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7490;\n            if (L.aniso >= 0.0)\n            {\n                _7490 = L.b;\n            }\n            else\n            {\n                _7490 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7490, v), _7490), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7521 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7521.x) + (float3(L.f90) * _7521.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7591 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7591.x) + _7591.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _923, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _923, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _13231 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_13231 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _923, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _13231);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _923)\n{\n    return fast::max(floor(_923.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _923)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _923).y;\n    }\n    return float2(_923.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _923, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8458 = fa_xm_size(param, _923);\n    int param_1 = k;\n    float2 _8462 = fa_xm_origin(param_1, _923);\n    float2 _8468 = (uv * _8458) - float2(0.5);\n    float2 _8471 = fract(_8468);\n    float2 _8474 = floor(_8468);\n    float2 param_2 = _8458;\n    float2 param_3 = _8462;\n    float2 param_4 = _8474;\n    float2 param_5 = _8458;\n    float2 param_6 = _8462;\n    float2 param_7 = _8474 + float2(1.0, 0.0);\n    float2 param_8 = _8458;\n    float2 param_9 = _8462;\n    float2 param_10 = _8474 + float2(0.0, 1.0);\n    float2 param_11 = _8458;\n    float2 param_12 = _8462;\n    float2 param_13 = _8474 + float2(1.0);\n    float3 _8516 = float3(_8471.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8516), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8516), float3(_8471.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _923, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8535 = fast::max(_923.fa_tr_b.w - 1.0, 0.0);\n    float _8539 = fast::clamp(lod, 0.0, _8535);\n    int _8543 = int(floor(_8539));\n    int param = _8543;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _923, fa_shadow_smp, fa_screen_tex);\n    float _8553 = float(_8543);\n    float _8554 = _8539 - _8553;\n    bool _8556 = _8554 > 0.001000000047497451305389404296875;\n    bool _8563;\n    if (_8556)\n    {\n        _8563 = _8553 < _8535;\n    }\n    else\n    {\n        _8563 = _8556;\n    }\n    if (_8563)\n    {\n        int param_2 = _8543 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _923, fa_shadow_smp, fa_screen_tex), float3(_8554));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _923, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8589 = fa_env_brdf(param, param_1);\n    float3 _8613 = ((float3(1.0) - fast::clamp((f0 * _8589.x) + (float3(f90) * _8589.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8613;\n    float _8619 = fast::max(s.thickness, 0.0);\n    bool _8624 = _8619 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8624)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8619);\n    }\n    bool _8649 = _923.fa_tr_a.w > 1.5;\n    bool _8655;\n    if (_8649)\n    {\n        _8655 = _923.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8655 = _8649;\n    }\n    bool _8662;\n    if (!_8655)\n    {\n        _8662 = _923.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8662 = _8655;\n    }\n    if (_8662)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8677 = float4(fa_world_pos, 1.0);\n    float _8682 = dot(_923.fa_ct_vpw, _8677);\n    float2 uv0 = float2(0.5);\n    if (_8682 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8700 = float2(dot(_923.fa_ct_vpx, _8677), dot(_923.fa_ct_vpy, _8677)) / float2(_8682);\n        float _8708;\n        if (_923.fa_ct_a.y > 0.5)\n        {\n            _8708 = (_8700.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8708 = 0.5 - (_8700.y * 0.5);\n        }\n        uv0 = float2((_8700.x * 0.5) + 0.5, _8708);\n    }\n    if (_923.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8729 = fa_xm_size(param_2, _923);\n        float2 _8737 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8729);\n        if (fa_screen_tex.read(uint2(int2(_8737)), 0).w > 0.5)\n        {\n            int _8757 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8779 = abs(dx) > _8757;\n                    bool _8787;\n                    if (!_8779)\n                    {\n                        _8787 = abs(dy) > _8757;\n                    }\n                    else\n                    {\n                        _8787 = _8779;\n                    }\n                    if (_8787)\n                    {\n                        continue;\n                    }\n                    float4 _8808 = fa_screen_tex.read(uint2(int2(fast::clamp(_8737 + float2(float(dx), float(dy)), float2(0.0), _8729 - float2(1.0)))), 0);\n                    if (_8808.w > 0.5)\n                    {\n                        acc += _8808.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8613 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8624)\n    {\n        float4 _8856 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8619), 1.0);\n        float _8861 = dot(_923.fa_ct_vpw, _8856);\n        uv = float2(0.5);\n        if (_8861 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8878 = float2(dot(_923.fa_ct_vpx, _8856), dot(_923.fa_ct_vpy, _8856)) / float2(_8861);\n            float _8886;\n            if (_923.fa_ct_a.y > 0.5)\n            {\n                _8886 = (_8878.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8886 = 0.5 - (_8878.y * 0.5);\n            }\n            uv = float2((_8878.x * 0.5) + 0.5, _8886);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_923.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _923, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2619)\n{\n    if (_2619.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2619.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4902 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4905;\n            if (_4902 == 0)\n            {\n                _4905 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4913;\n                if (_4902 == 1)\n                {\n                    _4913 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4921;\n                    if (_4902 == 2)\n                    {\n                        _4921 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4929;\n                        if (_4902 == 3)\n                        {\n                            _4929 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4929 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4902 == 4));\n                        }\n                        _4921 = _4929;\n                    }\n                    _4913 = _4921;\n                }\n                _4905 = _4913;\n            }\n            paint = mix(_4905, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4961 = int(_2619.fa_shadow_cfg.x + 0.5);\n    float _4971 = dot(world - _2619.fa_shadow_eye.xyz, _2619.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4974 = _4961 > 0;\n    bool _4983;\n    if (_4974)\n    {\n        int param = _4961 - 1;\n        _4983 = _4971 <= fa_shadow_split_at(param, _2619);\n    }\n    else\n    {\n        _4983 = _4974;\n    }\n    if (_4983)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4987 = _4961 > 1;\n        bool _4994;\n        if (_4987)\n        {\n            _4994 = _4971 > _2619.fa_shadow_split.x;\n        }\n        else\n        {\n            _4994 = _4987;\n        }\n        if (_4994)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4998 = _4961 > 2;\n        bool _5005;\n        if (_4998)\n        {\n            _5005 = _4971 > _2619.fa_shadow_split.y;\n        }\n        else\n        {\n            _5005 = _4998;\n        }\n        if (_5005)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5009 = _4961 > 3;\n        bool _5016;\n        if (_5009)\n        {\n            _5016 = _4971 > _2619.fa_shadow_split.z;\n        }\n        else\n        {\n            _5016 = _5009;\n        }\n        if (_5016)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _923)\n{\n    if (_923.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _13283 = int(fa_pv_info.x + 0.5);\n    float3 _13287;\n    if (_13283 == 0)\n    {\n        _13287 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _13294;\n        if (_13283 == 1)\n        {\n            _13294 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _13294 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_13283 == 2));\n        }\n        _13287 = _13294;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _13287 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10314 = int2(frag) & int2(3);\n    int _10317 = _10314.x;\n    int _10320 = _10314.y;\n    int _10321 = _10320 & 1;\n    int _10334 = _10320 >> 1;\n    return (float((4 * ((2 * ((_10317 & 1) ^ _10321)) + _10321)) + ((2 * ((_10317 >> 1) ^ _10334)) + _10334)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _923, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10357 = _923.fa_retro.z > 0.5;\n    if (_10357)\n    {\n        float3 param = c;\n        float3 _10362 = fa_linear_to_srgb(param);\n        c = _10362;\n    }\n    float _10367 = exp2(_923.fa_retro.x) - 1.0;\n    float _10372;\n    if (_923.fa_retro.y > 0.5)\n    {\n        float _10382;\n        if (gl_FragCoord.x >= _923.fa_stereo_px.x)\n        {\n            _10382 = _923.fa_stereo_px.x;\n        }\n        else\n        {\n            _10382 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10382, 0.0);\n        _10372 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10372 = 0.5;\n    }\n    c = floor((c * _10367) + float3(_10372)) / float3(_10367);\n    if (_10357)\n    {\n        float3 param_2 = c;\n        float3 _10412 = fa_srgb_to_linear(param_2);\n        c = _10412;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _923 [[buffer(1)]], constant fa_shadows& _2619 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _14496 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _14496 = -_14496;\n    }\n    float2 param = in.fa_uv;\n    float2 _13536 = fa_retro_uv(param, _923, gl_FragCoord);\n    bool _13543 = _923.fa_stereo_px.x > 0.0;\n    bool _13551;\n    if (_13543)\n    {\n        _13551 = gl_FragCoord.x >= _923.fa_stereo_px.x;\n    }\n    else\n    {\n        _13551 = _13543;\n    }\n    float4 _13552;\n    if (_13551)\n    {\n        _13552 = _923.fa_camera_pos_r;\n    }\n    else\n    {\n        _13552 = _923.fa_camera_pos;\n    }\n    float3 _13564 = fast::normalize(_13552.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _923, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _14496, in.fa_world_tangent, _13536, in.fa_vertex_color, _13564, short(gl_FrontFacing) };\n    Surface _13572 = fa_standard_surface(param_2, _923, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _14527 = _13572.albedo;\n    float _14528 = _13572.alpha;\n    float3 _14529 = _13572.normal;\n    float _14530 = _13572.metallic;\n    float _14531 = _13572.roughness;\n    float _14532 = _13572.occlusion;\n    float3 _14533 = _13572.emission;\n    float _14534 = _13572.clearcoat;\n    float _14535 = _13572.clearcoat_roughness;\n    float3 _14536 = _13572.sheen_color;\n    float _14537 = _13572.sheen_roughness;\n    float _14538 = _13572.anisotropy;\n    float _14539 = _13572.anisotropy_rotation;\n    float _14540 = _13572.specular;\n    float _14541 = _13572.ior;\n    float3 _14542 = _13572.specular_color;\n    float _14543 = _13572.transmission;\n    float _14544 = _13572.thickness;\n    float3 _14545 = _13572.attenuation_color;\n    float _14546 = _13572.attenuation_distance;\n    float _14547 = _13572.hair;\n    float _14548 = _13572.hair_shift;\n    float _14549 = _13572.hair_secondary_shift;\n    float3 _14550 = _13572.hair_secondary_color;\n    float _14551 = _13572.hair_wrap;\n    float2 _14552 = _13572.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _14496, in.fa_world_tangent, _13536, in.fa_vertex_color, _13564, short(gl_FrontFacing) };\n    Surface param_4 = _13572;\n    surface(param_3, param_4);\n    _14527 = param_4.albedo;\n    _14528 = param_4.alpha;\n    _14529 = param_4.normal;\n    _14530 = param_4.metallic;\n    _14531 = param_4.roughness;\n    _14532 = param_4.occlusion;\n    _14533 = param_4.emission;\n    _14534 = param_4.clearcoat;\n    _14535 = param_4.clearcoat_roughness;\n    _14536 = param_4.sheen_color;\n    _14537 = param_4.sheen_roughness;\n    _14538 = param_4.anisotropy;\n    _14539 = param_4.anisotropy_rotation;\n    _14540 = param_4.specular;\n    _14541 = param_4.ior;\n    _14542 = param_4.specular_color;\n    _14543 = param_4.transmission;\n    _14544 = param_4.thickness;\n    _14545 = param_4.attenuation_color;\n    _14546 = param_4.attenuation_distance;\n    _14547 = param_4.hair;\n    _14548 = param_4.hair_shift;\n    _14549 = param_4.hair_secondary_shift;\n    _14550 = param_4.hair_secondary_color;\n    _14551 = param_4.hair_wrap;\n    _14552 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _14496;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _923, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _14527 = param_7;\n    _14529 = param_8;\n    if (_923.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544, _14545, _14546, _14547, _14548, _14549, _14550, _14551, _14552 };\n        float3 param_10 = _14496;\n        fa_apply_weather(param_9, param_10, fa_footprint, _923, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _14527 = param_9.albedo;\n        _14528 = param_9.alpha;\n        _14529 = param_9.normal;\n        _14530 = param_9.metallic;\n        _14531 = param_9.roughness;\n        _14532 = param_9.occlusion;\n        _14533 = param_9.emission;\n        _14534 = param_9.clearcoat;\n        _14535 = param_9.clearcoat_roughness;\n        _14536 = param_9.sheen_color;\n        _14537 = param_9.sheen_roughness;\n        _14538 = param_9.anisotropy;\n        _14539 = param_9.anisotropy_rotation;\n        _14540 = param_9.specular;\n        _14541 = param_9.ior;\n        _14542 = param_9.specular_color;\n        _14543 = param_9.transmission;\n        _14544 = param_9.thickness;\n        _14545 = param_9.attenuation_color;\n        _14546 = param_9.attenuation_distance;\n        _14547 = param_9.hair;\n        _14548 = param_9.hair_shift;\n        _14549 = param_9.hair_secondary_shift;\n        _14550 = param_9.hair_secondary_color;\n        _14551 = param_9.hair_wrap;\n        _14552 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_923.fa_emissive.w > 0.5)\n    {\n        result = _14527;\n    }\n    else\n    {\n        float3 _13624 = fast::normalize(_14529);\n        bool _13630 = _923.fa_pv.y > 0.5;\n        bool _13636;\n        if (_13630)\n        {\n            _13636 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13636 = _13630;\n        }\n        if (_13636)\n        {\n            float3 param_11 = _13624;\n            float3 param_12 = _13564;\n            fa_pv_apply(param_11, param_12, fa_pv_light, fa_pv_cover, fa_pv_info, _923, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _13647 = fast::clamp(_14530, 0.0, 1.0);\n        float _13651 = fast::clamp(_14531, 0.0500000007450580596923828125, 1.0);\n        float _13655 = _13651 * _13651;\n        float _13659 = _13655 * _13655;\n        float _13664 = fast::max(dot(_13624, _13564), 9.9999997473787516355514526367188e-05);\n        float _13670 = 1.0 - _13647;\n        float _13671 = fast::clamp(_14543, 0.0, 1.0) * _13670;\n        float3 _13680 = (_14527 * _13670) * (1.0 - _13671);\n        float3 _13687 = mix(float3(0.039999999105930328369140625), _14527, float3(_13647));\n        float3 f0 = _13687;\n        SurfaceInput param_13 = SurfaceInput{ in.fa_world_pos, _14496, in.fa_world_tangent, _13536, in.fa_vertex_color, _13564, short(gl_FrontFacing) };\n        Surface param_14 = Surface{ _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544, _14545, _14546, _14547, _14548, _14549, _14550, _14551, _14552 };\n        float3 param_15 = _13624;\n        float3 param_16 = _13564;\n        float param_17 = _13647;\n        float param_18 = _13651;\n        float3 param_19 = _13687;\n        FaLayers _13703 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _13624;\n        float3 lit = (fa_indirect_diffuse(param_20, fa_pv_light, fa_pv_cover, _923, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _13680) * _14532;\n        if (_13703.on)\n        {\n            lit *= _13703.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_923.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _13801;\n        float _13872;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _13744 = fa_cl_light(param_21, _923, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_22 = _13744;\n            if (fa_baked_keep(param_22, fa_pv_cover, _923, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _13758 = (_923.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _13765;\n            if (_13758)\n            {\n                int param_23 = _13744;\n                _13765 = !fa_light_looped(param_23, _923, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _13765 = _13758;\n            }\n            if (_13765)\n            {\n                continue;\n            }\n            float3 sgn = _14496;\n            bool _13774 = _923.fa_leaf_a.x > 0.0;\n            bool _13781;\n            if (_13774)\n            {\n                int param_24 = _13744;\n                _13781 = fa_light_type(param_24, _923, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _13781 = _13774;\n            }\n            if (_13781)\n            {\n                int param_25 = _13744;\n                float3 param_26 = in.fa_world_pos;\n                float3 param_27 = _14496;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27, _923, fa_light_tex, fa_shadow_smp);\n            }\n            bool _13800;\n            if (_13703.on)\n            {\n                _13800 = _13703.coat > 0.0;\n            }\n            else\n            {\n                _13800 = _13703.on;\n            }\n            if (_13800)\n            {\n                _13801 = _13703.nc;\n            }\n            else\n            {\n                _13801 = _13624;\n            }\n            bool _13821;\n            if (!_13774)\n            {\n                _13821 = _13703.on && _13703.hair_on;\n            }\n            else\n            {\n                _13821 = _13774;\n            }\n            int param_28 = _13744;\n            float3 param_29 = in.fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _13624;\n            float3 param_32 = _13801;\n            bool param_33 = _13821;\n            LightSample _13836 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _923, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2619, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _13843 = dot(_13624, _13836.direction);\n            float _13844 = fast::max(_13843, 0.0);\n            float _13850 = _13836.attenuation * _13836.shadow;\n            float3 _13855 = fast::normalize(_13836.direction + _13564);\n            float _13860 = fast::max(dot(_13624, _13855), 0.0);\n            float _13865 = fast::max(dot(_13564, _13855), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13703.on)\n                {\n                    _13872 = _13703.f90;\n                }\n                else\n                {\n                    _13872 = 1.0;\n                }\n                int param_34 = _13744;\n                float3 param_35 = in.fa_world_pos;\n                float3 param_36 = _13624;\n                float3 param_37 = _13564;\n                float3 param_38 = _13680;\n                float3 param_39 = f0;\n                float param_40 = _13872;\n                float param_41 = _13651;\n                float param_42 = _13664;\n                float param_43 = _13850;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, _923, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_13703.on)\n                {\n                    FaLayers param_44 = _13703;\n                    float3 param_45 = area;\n                    int param_46 = _13744;\n                    float3 param_47 = _13624;\n                    float3 param_48 = _13564;\n                    float3 param_49 = _13836.direction;\n                    float param_50 = _13664;\n                    float param_51 = _13850;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, _923, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13703.on)\n                {\n                    FaLayers param_52 = _13703;\n                    float3 param_53 = _13680;\n                    float3 param_54 = f0;\n                    float3 param_55 = _13624;\n                    float3 param_56 = _13564;\n                    float3 param_57 = _13836.direction;\n                    float3 param_58 = _13855;\n                    float param_59 = _13844;\n                    float param_60 = _13664;\n                    float param_61 = _13860;\n                    float param_62 = _13865;\n                    float param_63 = _13655;\n                    float param_64 = _13659;\n                    int param_65 = _13744;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65, _923, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _13850));\n                }\n                else\n                {\n                    float _13976 = ((_13860 * _13860) * (_13659 - 1.0)) + 1.0;\n                    int param_66 = _13744;\n                    lit += (((_13680 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _13865, 5.0))) * (((_13659 / ((3.1415927410125732421875 * _13976) * _13976)) * (0.5 / fast::max(mix((2.0 * _13844) * _13664, _13844 + _13664, _13655), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13844))) * (fa_light_rgb(param_66, _923, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_13844 * _13850));\n                }\n            }\n            if (_13774 && (!fa_light_is_area))\n            {\n                float _14044 = fast::clamp(-_13843, 0.0, 1.0);\n                if (_14044 > 0.0)\n                {\n                    int param_67 = _13744;\n                    lit += (((_13680 * _923.fa_leaf_b.xyz) * (fa_light_rgb(param_67, _923, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_13850 * _14044) * powr(fast::clamp(dot(_13564, -_13836.direction), 9.9999997473787516355514526367188e-05, 1.0), _923.fa_leaf_a.y)) * _923.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_923.fa_gi_px.z > 0.5)\n        {\n            float3 param_68 = in.fa_world_pos;\n            float3 param_69 = _13680;\n            float3 param_70 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _14096 = fa_rt_many(param_68, param_69, param_70, fa_rt_many_px, fa_rt_many_err, _923, fa_shadow_smp, fa_screen_tex);\n            lit += _14096;\n        }\n        FaLayers param_71 = _13703;\n        float3 param_72 = _13624;\n        float3 param_73 = _13564;\n        float3 param_74 = f0;\n        float param_75 = _13651;\n        float param_76 = _14532;\n        float3 param_77 = _13624;\n        float param_78 = _13651;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76, _923, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_77, param_78, fa_pv_light, fa_pv_cover, _923, fa_env_smp, fa_probe_atlas));\n        if (_13671 > 0.0)\n        {\n            float _14127;\n            if (_13703.on)\n            {\n                _14127 = _13703.f90;\n            }\n            else\n            {\n                _14127 = 1.0;\n            }\n            float _14135;\n            if (_13703.on)\n            {\n                _14135 = _13703.base_scale;\n            }\n            else\n            {\n                _14135 = 1.0;\n            }\n            Surface param_79 = Surface{ _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544, _14545, _14546, _14547, _14548, _14549, _14550, _14551, _14552 };\n            float3 param_80 = _13624;\n            float3 param_81 = _13564;\n            float param_82 = _13651;\n            float3 param_83 = f0;\n            float param_84 = _14127;\n            float param_85 = _14135;\n            float param_86 = _13671;\n            float param_87 = fa_tr_blend;\n            float3 _14159 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, _923, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_87;\n            lit += _14159;\n        }\n        result = lit;\n    }\n    float3 _14166 = result;\n    float3 _14167 = _14166 + _14533;\n    result = _14167;\n    float3 param_88 = _14167;\n    float3 param_89 = in.fa_world_pos;\n    float3 _14173 = fa_shadow_debug(param_88, param_89, fa_vsm_level, fa_vsm_fresh, _2619);\n    result = _14173;\n    float3 param_90 = _14173;\n    result = fa_pv_debug(param_90, fa_pv_cover, fa_pv_info, _923);\n    bool _14179 = _923.fa_fog.w > 0.0;\n    bool _14186;\n    if (!_14179)\n    {\n        _14186 = _923.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _14186 = _14179;\n    }\n    if (_14186)\n    {\n        bool _14202;\n        if (_13543)\n        {\n            _14202 = gl_FragCoord.x >= _923.fa_stereo_px.x;\n        }\n        else\n        {\n            _14202 = _13543;\n        }\n        float4 _14203;\n        if (_14202)\n        {\n            _14203 = _923.fa_camera_pos_r;\n        }\n        else\n        {\n            _14203 = _923.fa_camera_pos;\n        }\n        float3 _14213 = in.fa_world_pos - _14203.xyz;\n        float _14219 = dot(_14213, _923.fa_fog_c.xyz);\n        bool _14223 = _923.fa_fog_c.w > 0.5;\n        float _14224;\n        if (_14223)\n        {\n            _14224 = _14219;\n        }\n        else\n        {\n            _14224 = length(_14213);\n        }\n        float _14236 = _14224 - _923.fa_fog_b.x;\n        if (_14236 > 0.0)\n        {\n            float _14245 = _923.fa_fog.w * _14236;\n            float tau = _14245 * _14245;\n            if (_923.fa_fog_b.y > 0.0)\n            {\n                float _14261;\n                if (_14223)\n                {\n                    _14261 = in.fa_world_pos.y - (_923.fa_fog_c.y * _14219);\n                }\n                else\n                {\n                    bool _14281;\n                    if (_13543)\n                    {\n                        _14281 = gl_FragCoord.x >= _923.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _14281 = _13543;\n                    }\n                    float4 _14282;\n                    if (_14281)\n                    {\n                        _14282 = _923.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _14282 = _923.fa_camera_pos;\n                    }\n                    _14261 = _14282.y;\n                }\n                float _14301 = mix(_14261, in.fa_world_pos.y, fast::clamp(_923.fa_fog_b.x / _14224, 0.0, 1.0));\n                float _14305 = in.fa_world_pos.y - _14301;\n                float _14310 = _14301 - _923.fa_fog_b.z;\n                float _14315 = in.fa_world_pos.y - _923.fa_fog_b.z;\n                bool _14318 = _14310 <= 0.0;\n                bool _14319 = !_14318;\n                bool _14325;\n                if (_14319)\n                {\n                    _14325 = _923.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14325 = _14318;\n                }\n                float _14326;\n                if (_14325)\n                {\n                    _14326 = _923.fa_fog_b.y;\n                }\n                else\n                {\n                    _14326 = _923.fa_fog_b.y * exp(-fast::min(_923.fa_fog_b.w * _14310, 80.0));\n                }\n                bool _14353;\n                if (_14319)\n                {\n                    _14353 = _923.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14353 = _14318;\n                }\n                float _14354;\n                if (_14353)\n                {\n                    _14354 = _923.fa_fog_b.y * _14310;\n                }\n                else\n                {\n                    _14354 = (_923.fa_fog_b.y * (1.0 - exp(-fast::min(_923.fa_fog_b.w * _14310, 80.0)))) / _923.fa_fog_b.w;\n                }\n                bool _14379 = _14315 <= 0.0;\n                bool _14386;\n                if (!_14379)\n                {\n                    _14386 = _923.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _14386 = _14379;\n                }\n                float _14387;\n                if (_14386)\n                {\n                    _14387 = _923.fa_fog_b.y * _14315;\n                }\n                else\n                {\n                    _14387 = (_923.fa_fog_b.y * (1.0 - exp(-fast::min(_923.fa_fog_b.w * _14315, 80.0)))) / _923.fa_fog_b.w;\n                }\n                float _14414;\n                if (abs(_14305) < 0.001000000047497451305389404296875)\n                {\n                    _14414 = _14326;\n                }\n                else\n                {\n                    _14414 = (_14387 - _14354) / _14305;\n                }\n                tau += (_14236 * fast::max(_14414, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_923.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_14224 - _923.fa_retro_b.x) / fast::max(_923.fa_retro_b.y - _923.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _923.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _14467 = 1.0 - fa_tr_blend;\n        result /= float3(_14467);\n        _14528 *= _14467;\n    }\n    if (_923.fa_retro.x > 0.0)\n    {\n        float3 param_91 = result;\n        float3 _14484 = fa_retro_depth(param_91, _923, gl_FragCoord);\n        result = _14484;\n    }\n    out.fa_frag_color = float4(result, _14528);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_62",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _376)\n{\n    int _379 = int(_376.fa_skin_info.y);\n    return (_379 == (-2)) ? fa_anim_header : _379;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _376, thread uint& gl_VertexIndex)\n{\n    int _389 = fa_morph_header(fa_anim_header, _376);\n    if (_389 < 0)\n    {\n        return;\n    }\n    int param = _389;\n    float4 _398 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _404 = min(int(_398.x), 64);\n    int _408 = int(_398.y);\n    int _413 = max(int(_398.z), 1);\n    int _417 = int(_398.w);\n    int _420 = _417 & 1;\n    int _421 = 1 + _420;\n    int _425 = _421 + ((_417 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _408)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _464;\n    for (int i = 0; i < _404; i++)\n    {\n        int param_1 = (_389 + 1) + (i >> 1);\n        float4 _459 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _464 = _459.xy;\n        }\n        else\n        {\n            _464 = _459.zw;\n        }\n        int _482 = ((int(_464.x) * _408) + int(gl_VertexIndex)) * _425;\n        int param_2 = _482;\n        int param_3 = _413;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _464.y);\n        if (shading)\n        {\n            if (_420 != 0)\n            {\n                int param_4 = _482 + 1;\n                int param_5 = _413;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _464.y);\n            }\n            if ((_417 & 2) != 0)\n            {\n                int param_6 = _482 + _421;\n                int param_7 = _413;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _464.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _541 = tangent;\n    float3 _543 = _541.xyz + dt;\n    tangent.x = _543.x;\n    tangent.y = _543.y;\n    tangent.z = _543.z;\n    bool _557;\n    if (shading)\n    {\n        _557 = int(_376.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _557 = shading;\n    }\n    if (_557)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_417 & 2) != 0)\n        {\n            float4 _573 = tangent;\n            float4 _575 = tangent;\n            float4 _580 = tangent;\n            float3 _582 = _580.xyz * rsqrt(fast::max(dot(_573.xyz, _575.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _582.x;\n            tangent.y = _582.y;\n            tangent.z = _582.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _376, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _376, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98)\n{\n    float3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * _98.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex)\n{\n    bool _106 = _98.fa_stereo.x > 0.5;\n    bool _116;\n    if (_106)\n    {\n        _116 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98.fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98.fa_view_proj;\n    }\n    return _118;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _98)\n{\n    bool _135 = _98.fa_retro.x > 0.0;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98.fa_retro.x * _98.fa_retro.y, _98.fa_retro.x) * 0.5;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / float2(_159)) * _155) + float2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _98)\n{\n    float2 _183;\n    if (_98.fa_retro.z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _614 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _98);\n    float2 _823 = _614.uv;\n    VertexData param_6 = _614;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _823 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _643 = fa_view_proj_eye(_98, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _643;\n    float4 param_7 = _643;\n    float4 _646 = fa_retro_snap(param_7, _98);\n    clip = _646;\n    float2 param_8 = _823;\n    float4 param_9 = _646;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _98);\n    float inside = 1.0;\n    if (_98.fa_stereo.x > 0.5)\n    {\n        float _665 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _853 = clip;\n        inside = _853.w + (_665 * _853.x);\n        _853.x = (0.5 * _853.x) + ((0.5 * _665) * _853.w);\n        clip = _853;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _98 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _376, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _98, gl_InstanceIndex, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3((in.fa_attr_uv1 * _98.fa_lm_so.xy) + _98.fa_lm_so.zw, float(_98.fa_lm_so.x > 0.0));\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_94",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_347",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _388)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_388.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _401 = int(_388.fa_skin_layout.x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = as_type<float>(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            float4 _534 = float4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _96 = _89.fa_stereo.x > 0.5;\n    bool _106;\n    if (_96)\n    {\n        _106 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89.fa_view_proj;\n    }\n    return _108;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _125 = _89.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _173;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _608 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float2 _796 = _608.uv;\n    VertexData param_6 = _608;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _796 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _637 = fa_view_proj_eye(_89, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _637;\n    float4 param_7 = _637;\n    float4 _640 = fa_retro_snap(param_7, _89);\n    clip = _640;\n    float2 param_8 = _796;\n    float4 param_9 = _640;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    float inside = 1.0;\n    if (_89.fa_stereo.x > 0.5)\n    {\n        float _659 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _830 = clip;\n        inside = _830.w + (_659 * _830.x);\n        _830.x = (0.5 * _830.x) + ((0.5 * _659) * _830.w);\n        clip = _830;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _388 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _758 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _388);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _758;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, gl_InstanceIndex, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_84",
            "msl_buffer_n": 0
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _413)\n{\n    int _638 = int(_413.fa_skin_info.y);\n    return (_638 == (-2)) ? fa_anim_header : _638;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _413, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _648 = fa_morph_header(fa_anim_header, _413);\n    if (_648 < 0)\n    {\n        return;\n    }\n    int param = _648;\n    float4 _657 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _663 = min(int(_657.x), 64);\n    int _667 = int(_657.y);\n    int _672 = max(int(_657.z), 1);\n    int _676 = int(_657.w);\n    int _679 = _676 & 1;\n    int _680 = 1 + _679;\n    int _684 = _680 + ((_676 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _667)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _723;\n    for (int i = 0; i < _663; i++)\n    {\n        int param_1 = (_648 + 1) + (i >> 1);\n        float4 _718 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _723 = _718.xy;\n        }\n        else\n        {\n            _723 = _718.zw;\n        }\n        int _741 = ((int(_723.x) * _667) + int(gl_VertexIndex)) * _684;\n        int param_2 = _741;\n        int param_3 = _672;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _723.y);\n        if (shading)\n        {\n            if (_679 != 0)\n            {\n                int param_4 = _741 + 1;\n                int param_5 = _672;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _723.y);\n            }\n            if ((_676 & 2) != 0)\n            {\n                int param_6 = _741 + _680;\n                int param_7 = _672;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _723.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _800 = tangent;\n    float3 _802 = _800.xyz + dt;\n    tangent.x = _802.x;\n    tangent.y = _802.y;\n    tangent.z = _802.z;\n    bool _816;\n    if (shading)\n    {\n        _816 = int(_413.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _816 = shading;\n    }\n    if (_816)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_676 & 2) != 0)\n        {\n            float4 _832 = tangent;\n            float4 _834 = tangent;\n            float4 _839 = tangent;\n            float3 _841 = _839.xyz * rsqrt(fast::max(dot(_832.xyz, _834.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _841.x;\n            tangent.y = _841.y;\n            tangent.z = _841.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _413, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _413, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _379 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _379) & 65535u);\n    return float((weights[i >> 1] >> _379) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _413)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_413.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _426 = int(_413.fa_skin_layout.x);\n    if (_426 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _443 = as_type<float>(weights[i]);\n            int _456 = base + ((int(joints[i]) + ((_443 < 0.0) ? 256 : 0)) * 3);\n            float _459 = abs(_443);\n            int param = _456;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _459);\n            int param_1 = _456 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _459);\n            int param_2 = _456 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _459);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _426)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _510 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_510 == 0.0)\n            {\n                break;\n            }\n            int _521 = base + (param_6 * 3);\n            total += _510;\n            int param_7 = _521;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _510);\n            int param_8 = _521 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _510);\n            int param_9 = _521 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _510);\n        }\n        if ((_426 < 8) && (total > 0.0))\n        {\n            float4 _559 = float4(total);\n            r0 /= _559;\n            r1 /= _559;\n            r2 /= _559;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114)\n{\n    float3 _278 = cross(model[1].xyz, model[2].xyz);\n    float _282 = (dot(model[0].xyz, _278) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_278 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _282, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _282), texcoord0 * _114.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex)\n{\n    bool _121 = _114.fa_stereo.x > 0.5;\n    bool _131;\n    if (_121)\n    {\n        _131 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114.fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114.fa_view_proj;\n    }\n    return _133;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _114)\n{\n    bool _150 = _114.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114.fa_retro.x * _114.fa_retro.y, _114.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _114)\n{\n    float2 _198;\n    if (_114.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _873 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _114);\n    float2 _1076 = _873.uv;\n    VertexData param_6 = _873;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1076 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _902 = fa_view_proj_eye(_114, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _902;\n    float4 param_7 = _902;\n    float4 _905 = fa_retro_snap(param_7, _114);\n    clip = _905;\n    float2 param_8 = _1076;\n    float4 param_9 = _905;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _114);\n    float inside = 1.0;\n    if (_114.fa_stereo.x > 0.5)\n    {\n        float _924 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1118 = clip;\n        inside = _1118.w + (_924 * _1118.x);\n        _1118.x = (0.5 * _1118.x) + ((0.5 * _924) * _1118.w);\n        clip = _1118;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _114 [[buffer(0)]], constant fa_skin& _413 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _413, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1043 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _413);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1043;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _114, gl_InstanceIndex, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_110",
            "msl_buffer_n": 0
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
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _83)\n{\n    return _83.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _83)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _83.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex)\n{\n    bool _92 = _83.fa_stereo.x > 0.5;\n    bool _102;\n    if (_92)\n    {\n        _102 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83.fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83.fa_view_proj;\n    }\n    return _104;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _83)\n{\n    bool _120 = _83.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83.fa_retro.x * _83.fa_retro.y, _83.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _83)\n{\n    float2 _168;\n    if (_83.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, constant fa_vel_params& _383, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _387;\n    if (has_prev)\n    {\n        _387 = _383.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _387 = has_prev;\n    }\n    fa_vtime = fa_time_now(_83);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _402 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _83);\n    float3 _658 = _402.world_pos;\n    float2 _661 = _402.uv;\n    VertexData param_6 = _402;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _658 = param_6.world_pos;\n    _661 = param_6.uv;\n    float4 _416 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _434 = fa_view_proj_eye(_83, gl_InstanceIndex) * _416;\n    float4 clip = _434;\n    float4 param_7 = _434;\n    float4 _440 = fa_retro_snap(param_7, _83);\n    clip = _440;\n    float2 param_8 = _661;\n    float4 param_9 = _440;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _83);\n    fa_pre_depth = -(_83.fa_light_vp * float4(_658, 1.0)).z;\n    fa_pre_r0 = float3(_83.fa_light_vp[0].x, _83.fa_light_vp[1].x, _83.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83.fa_light_vp[0].y, _83.fa_light_vp[1].y, _83.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83.fa_light_vp[0].z, _83.fa_light_vp[1].z, _83.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_387)\n    {\n        fa_vtime.x = _383.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _83);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_383.fa_vel_vp * _416).xyw);\n        fa_vel_prev = float3((_383.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _83 [[buffer(0)]], constant fa_vel_params& _383 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _83, gl_InstanceIndex, vertex_color1, vertex_uv1, _383, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _217, thread float4& gl_FragCoord)\n{\n    float2 _223;\n    if (_217.fa_retro_b.z > 0.5)\n    {\n        _223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _223 = uv;\n    }\n    return _223;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _72;\n    if (bool(i.front_facing))\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = fast::normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = fast::normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (bool(i.front_facing))\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _217, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w));\n    float param = _217.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _275 = fa_tex_fix(param_2, param_3);\n    float4 _985 = base_t;\n    _985.x = _275.x;\n    _985.y = _275.y;\n    _985.z = _275.z;\n    base_t = _985;\n    float4 _290 = (_985 * _217.fa_base_color) * i.vertex_color;\n    float3 _928 = i.world_normal;\n    float2 _951 = float2(0.0);\n    if (_217.fa_maps.z > 0.5)\n    {\n        float param_4 = _217.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _329 = fa_tex_fix(param_6, param_7);\n        float3 m = (_329 * 2.0) - float3(1.0);\n        bool _336 = _217.fa_layers_f.w > 0.5;\n        bool _343;\n        if (_336)\n        {\n            _343 = _217.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _343 = _336;\n        }\n        if (_343)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            float3 _352 = m;\n            float2 _354 = _352.xy * _217.fa_maps.x;\n            float3 _993 = _352;\n            _993.x = _354.x;\n            _993.y = _354.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w));\n    float param_10 = _217.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _385 = fa_tex_fix(param_12, param_13);\n    float4 _996 = mrt;\n    _996.x = _385.x;\n    _996.y = _385.y;\n    _996.z = _385.z;\n    mrt = _996;\n    float4 _417 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w));\n    float param_14 = _217.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _417.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _429 = fa_tex_fix(param_16, param_17);\n    float param_18 = _217.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_217.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _461 = fa_tex_fix(param_20, param_21);\n    float _933 = _217.fa_layers_a.x;\n    float _934 = _217.fa_layers_a.y;\n    float _937 = _217.fa_layers_a.z;\n    float _936 = _217.fa_layers_b.w;\n    float _939 = _217.fa_layers_c.x;\n    if (_217.fa_layers_c.z > 0.5)\n    {\n        if (mod(_217.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _933 *= _429.y;\n            _934 *= _429.z;\n            _936 *= _417.w;\n        }\n        if (_217.fa_layers_c.z > 1.5)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    return Surface{ _290.xyz, _290.w, _928, fast::clamp(_217.fa_pbr.x * _385.z, 0.0, 1.0), fast::clamp(_217.fa_pbr.y * _385.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_217.fa_maps.y * (_429.x - 1.0)), _217.fa_emissive.xyz + (_217.fa_model_emissive.xyz * _461), _933, _934, _217.fa_layers_b.xyz, _936, _937, _217.fa_layers_a.w, _939, _217.fa_layers_c.y, _217.fa_layers_d.xyz, _217.fa_tr_a.x, _217.fa_tr_a.y, _217.fa_tr_b.xyz, _217.fa_tr_a.z, _217.fa_layers_e.x, _217.fa_layers_e.y, _217.fa_layers_e.z, _217.fa_layers_f.xyz, _217.fa_layers_e.w, _951 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _217 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _799 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    float2 param = in.fa_uv;\n    float2 _631 = fa_retro_uv(param, _217, gl_FragCoord);\n    bool _639 = _217.fa_stereo_px.x > 0.0;\n    bool _647;\n    if (_639)\n    {\n        _647 = gl_FragCoord.x >= _217.fa_stereo_px.x;\n    }\n    else\n    {\n        _647 = _639;\n    }\n    float4 _648;\n    if (_647)\n    {\n        _648 = _217.fa_camera_pos_r;\n    }\n    else\n    {\n        _648 = _217.fa_camera_pos;\n    }\n    float3 _661 = fast::normalize(_648.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _799, in.fa_world_tangent, _631, in.fa_vertex_color, _661, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _799, in.fa_world_tangent, _631, in.fa_vertex_color, _661, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _217, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _676 = fast::normalize(param_3.normal);\n    float3 _691 = fast::normalize(float3(dot(in.fa_pre_r0, _676), dot(in.fa_pre_r1, _676), dot(in.fa_pre_r2, _676)));\n    float _703 = _691.z;\n    float2 e = _691.xy / float2((abs(_691.x) + abs(_691.y)) + abs(_703));\n    if (_703 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _746 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _753;\n    if (_746)\n    {\n        _753 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _753 = _746;\n    }\n    if (_753)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_80",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_354",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _400)\n{\n    int _403 = int(_400.fa_skin_info.y);\n    return (_403 == (-2)) ? fa_anim_header : _403;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _400, thread uint& gl_VertexIndex)\n{\n    int _413 = fa_morph_header(fa_anim_header, _400);\n    if (_413 < 0)\n    {\n        return;\n    }\n    int param = _413;\n    float4 _422 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _428 = min(int(_422.x), 64);\n    int _432 = int(_422.y);\n    int _437 = max(int(_422.z), 1);\n    int _441 = int(_422.w);\n    int _444 = _441 & 1;\n    int _445 = 1 + _444;\n    int _449 = _445 + ((_441 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _432)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _488;\n    for (int i = 0; i < _428; i++)\n    {\n        int param_1 = (_413 + 1) + (i >> 1);\n        float4 _483 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _488 = _483.xy;\n        }\n        else\n        {\n            _488 = _483.zw;\n        }\n        int _506 = ((int(_488.x) * _432) + int(gl_VertexIndex)) * _449;\n        int param_2 = _506;\n        int param_3 = _437;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _488.y);\n        if (shading)\n        {\n            if (_444 != 0)\n            {\n                int param_4 = _506 + 1;\n                int param_5 = _437;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _488.y);\n            }\n            if ((_441 & 2) != 0)\n            {\n                int param_6 = _506 + _445;\n                int param_7 = _437;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _488.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _565 = tangent;\n    float3 _567 = _565.xyz + dt;\n    tangent.x = _567.x;\n    tangent.y = _567.y;\n    tangent.z = _567.z;\n    bool _581;\n    if (shading)\n    {\n        _581 = int(_400.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _581 = shading;\n    }\n    if (_581)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_441 & 2) != 0)\n        {\n            float4 _597 = tangent;\n            float4 _599 = tangent;\n            float4 _604 = tangent;\n            float3 _606 = _604.xyz * rsqrt(fast::max(dot(_597.xyz, _599.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _606.x;\n            tangent.y = _606.y;\n            tangent.z = _606.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _400, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _400, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _120)\n{\n    return _120.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _288 = cross(model[1].xyz, model[2].xyz);\n    float _292 = (dot(model[0].xyz, _288) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_288 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _292, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _292), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _128 = _120.fa_stereo.x > 0.5;\n    bool _138;\n    if (_128)\n    {\n        _138 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120.fa_view_proj;\n    }\n    return _140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _633 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _638 = min(int(_633.x), 64);\n    int _642 = int(_633.y);\n    int _647 = max(int(_633.z), 1);\n    int _651 = int(_633.w);\n    int _659 = (1 + (_651 & 1)) + ((_651 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _642)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _690;\n    for (int i = 0; i < _638; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _685 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _690 = _685.xy;\n        }\n        else\n        {\n            _690 = _685.zw;\n        }\n        int param_2 = ((int(_690.x) * _642) + int(gl_VertexIndex)) * _659;\n        int param_3 = _647;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _690.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _400, thread uint& gl_VertexIndex)\n{\n    int _726 = int(_400.fa_skin_info.z);\n    int hp = _726;\n    if (_726 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _400);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _400, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _400, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _400, thread uint& gl_VertexIndex, constant fa_vel_params& _835, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _839;\n    if (has_prev)\n    {\n        _839 = _835.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _839 = has_prev;\n    }\n    fa_vtime = fa_time_now(_120);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float3 _1132 = _854.world_pos;\n    float2 _1135 = _854.uv;\n    VertexData param_6 = _854;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1132 = param_6.world_pos;\n    _1135 = param_6.uv;\n    float4 _868 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _886 = fa_view_proj_eye(_120, gl_InstanceIndex) * _868;\n    float4 clip = _886;\n    float4 param_7 = _886;\n    float4 _892 = fa_retro_snap(param_7, _120);\n    clip = _892;\n    float2 param_8 = _1135;\n    float4 param_9 = _892;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    fa_pre_depth = -(_120.fa_light_vp * float4(_1132, 1.0)).z;\n    fa_pre_r0 = float3(_120.fa_light_vp[0].x, _120.fa_light_vp[1].x, _120.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120.fa_light_vp[0].y, _120.fa_light_vp[1].y, _120.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120.fa_light_vp[0].z, _120.fa_light_vp[1].z, _120.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_839)\n    {\n        fa_vtime.x = _835.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _400, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _120);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_835.fa_vel_vp * _868).xyw);\n        fa_vel_prev = float3((_835.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_vel_params& _835 [[buffer(2)]], constant fa_skin& _400 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _400, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _120, gl_InstanceIndex, vertex_color1, vertex_uv1, fa_pal_tex, fa_pal_smp, fa_morph_tex, _400, gl_VertexIndex, _835, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_117",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_372",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_808",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _380 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _380) & 65535u);\n    return float((weights[i >> 1] >> _380) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _414)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_414.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _426 = int(_414.fa_skin_layout.x);\n    if (_426 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _443 = as_type<float>(weights[i]);\n            int _456 = base + ((int(joints[i]) + ((_443 < 0.0) ? 256 : 0)) * 3);\n            float _459 = abs(_443);\n            int param = _456;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _459);\n            int param_1 = _456 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _459);\n            int param_2 = _456 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _459);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _426)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _510 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_510 == 0.0)\n            {\n                break;\n            }\n            int _521 = base + (param_6 * 3);\n            total += _510;\n            int param_7 = _521;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _510);\n            int param_8 = _521 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _510);\n            int param_9 = _521 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _510);\n        }\n        if ((_426 < 8) && (total > 0.0))\n        {\n            float4 _559 = float4(total);\n            r0 /= _559;\n            r1 /= _559;\n            r2 /= _559;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _113)\n{\n    return _113.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _148 = _113.fa_retro.x > 0.0;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / float2(_172)) * _168) + float2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _196;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _414, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_414.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _644 = int(_414.fa_skin_layout.x);\n    if (_644 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _661 = as_type<float>(weights[i]);\n            int _673 = base + ((int(joints[i]) + ((_661 < 0.0) ? 256 : 0)) * 3);\n            float _676 = abs(_661);\n            int param = _673;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _676);\n            int param_1 = _673 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _676);\n            int param_2 = _673 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _676);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _644)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _727 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_727 == 0.0)\n            {\n                break;\n            }\n            int _738 = base + (param_6 * 3);\n            total += _727;\n            int param_7 = _738;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _727);\n            int param_8 = _738 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _727);\n            int param_9 = _738 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _727);\n        }\n        if ((_644 < 8) && (total > 0.0))\n        {\n            float4 _776 = float4(total);\n            r0 /= _776;\n            r1 /= _776;\n            r2 /= _776;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _414, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1097 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _414, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1097;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, sampler fa_pal_smp, constant fa_skin& _414, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _894, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _898;\n    if (has_prev)\n    {\n        _898 = _894.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _898 = has_prev;\n    }\n    fa_vtime = fa_time_now(_113);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _913 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1195 = _913.world_pos;\n    float2 _1198 = _913.uv;\n    VertexData param_6 = _913;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1195 = param_6.world_pos;\n    _1198 = param_6.uv;\n    float4 _927 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _945 = fa_view_proj_eye(_113, gl_InstanceIndex) * _927;\n    float4 clip = _945;\n    float4 param_7 = _945;\n    float4 _951 = fa_retro_snap(param_7, _113);\n    clip = _951;\n    float2 param_8 = _1198;\n    float4 param_9 = _951;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _113);\n    fa_pre_depth = -(_113.fa_light_vp * float4(_1195, 1.0)).z;\n    fa_pre_r0 = float3(_113.fa_light_vp[0].x, _113.fa_light_vp[1].x, _113.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113.fa_light_vp[0].y, _113.fa_light_vp[1].y, _113.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113.fa_light_vp[0].z, _113.fa_light_vp[1].z, _113.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_898)\n    {\n        fa_vtime.x = _894.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _414, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _113);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_894.fa_vel_vp * _927).xyw);\n        fa_vel_prev = float3((_894.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_vel_params& _894 [[buffer(2)]], constant fa_skin& _414 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1157 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _414);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1157;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _113, gl_InstanceIndex, vertex_color1, vertex_uv1, fa_pal_smp, _414, fa_prev_pal_tex, _894, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_386",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_866",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _445)\n{\n    int _886 = int(_445.fa_skin_info.y);\n    return (_886 == (-2)) ? fa_anim_header : _886;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _896 = fa_morph_header(fa_anim_header, _445);\n    if (_896 < 0)\n    {\n        return;\n    }\n    int param = _896;\n    float4 _905 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _911 = min(int(_905.x), 64);\n    int _915 = int(_905.y);\n    int _920 = max(int(_905.z), 1);\n    int _924 = int(_905.w);\n    int _927 = _924 & 1;\n    int _928 = 1 + _927;\n    int _932 = _928 + ((_924 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _915)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _971;\n    for (int i = 0; i < _911; i++)\n    {\n        int param_1 = (_896 + 1) + (i >> 1);\n        float4 _966 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _971 = _966.xy;\n        }\n        else\n        {\n            _971 = _966.zw;\n        }\n        int _989 = ((int(_971.x) * _915) + int(gl_VertexIndex)) * _932;\n        int param_2 = _989;\n        int param_3 = _920;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _971.y);\n        if (shading)\n        {\n            if (_927 != 0)\n            {\n                int param_4 = _989 + 1;\n                int param_5 = _920;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _971.y);\n            }\n            if ((_924 & 2) != 0)\n            {\n                int param_6 = _989 + _928;\n                int param_7 = _920;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _971.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1048 = tangent;\n    float3 _1050 = _1048.xyz + dt;\n    tangent.x = _1050.x;\n    tangent.y = _1050.y;\n    tangent.z = _1050.z;\n    bool _1064;\n    if (shading)\n    {\n        _1064 = int(_445.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1064 = shading;\n    }\n    if (_1064)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_924 & 2) != 0)\n        {\n            float4 _1080 = tangent;\n            float4 _1082 = tangent;\n            float4 _1087 = tangent;\n            float3 _1089 = _1087.xyz * rsqrt(fast::max(dot(_1080.xyz, _1082.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1089.x;\n            tangent.y = _1089.y;\n            tangent.z = _1089.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _445, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _411 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _411) & 65535u);\n    return float((weights[i >> 1] >> _411) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_445.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _457 = int(_445.fa_skin_layout.x);\n    if (_457 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _474 = as_type<float>(weights[i]);\n            int _487 = base + ((int(joints[i]) + ((_474 < 0.0) ? 256 : 0)) * 3);\n            float _490 = abs(_474);\n            int param = _487;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _490);\n            int param_1 = _487 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _490);\n            int param_2 = _487 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _490);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _457)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _541 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_541 == 0.0)\n            {\n                break;\n            }\n            int _552 = base + (param_6 * 3);\n            total += _541;\n            int param_7 = _552;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _541);\n            int param_8 = _552 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _541);\n            int param_9 = _552 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _541);\n        }\n        if ((_457 < 8) && (total > 0.0))\n        {\n            float4 _590 = float4(total);\n            r0 /= _590;\n            r1 /= _590;\n            r2 /= _590;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _144)\n{\n    return _144.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _144)\n{\n    float3 _311 = cross(model[1].xyz, model[2].xyz);\n    float _315 = (dot(model[0].xyz, _311) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_311 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _315, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _315), texcoord0 * _144.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex)\n{\n    bool _151 = _144.fa_stereo.x > 0.5;\n    bool _161;\n    if (_151)\n    {\n        _161 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144.fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144.fa_view_proj;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _144)\n{\n    bool _179 = _144.fa_retro.x > 0.0;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144.fa_retro.x * _144.fa_retro.y, _144.fa_retro.x) * 0.5;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / float2(_203)) * _199) + float2(0.5)) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _144)\n{\n    float2 _227;\n    if (_144.fa_retro.z > 0.5)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_445.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _675 = int(_445.fa_skin_layout.x);\n    if (_675 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _692 = as_type<float>(weights[i]);\n            int _704 = base + ((int(joints[i]) + ((_692 < 0.0) ? 256 : 0)) * 3);\n            float _707 = abs(_692);\n            int param = _704;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _707);\n            int param_1 = _704 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _707);\n            int param_2 = _704 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _707);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _675)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _758 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_758 == 0.0)\n            {\n                break;\n            }\n            int _769 = base + (param_6 * 3);\n            total += _758;\n            int param_7 = _769;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _758);\n            int param_8 = _769 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _758);\n            int param_9 = _769 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _758);\n        }\n        if ((_675 < 8) && (total > 0.0))\n        {\n            float4 _807 = float4(total);\n            r0 /= _807;\n            r1 /= _807;\n            r2 /= _807;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1116 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1121 = min(int(_1116.x), 64);\n    int _1125 = int(_1116.y);\n    int _1130 = max(int(_1116.z), 1);\n    int _1134 = int(_1116.w);\n    int _1142 = (1 + (_1134 & 1)) + ((_1134 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1125)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1173;\n    for (int i = 0; i < _1121; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1168 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1173 = _1168.xy;\n        }\n        else\n        {\n            _1173 = _1168.zw;\n        }\n        int param_2 = ((int(_1173.x) * _1125) + int(gl_VertexIndex)) * _1142;\n        int param_3 = _1130;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1173.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1209 = int(_445.fa_skin_info.z);\n    int hp = _1209;\n    if (_1209 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _445);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1515 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _445, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1515) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _445, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _445, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1313, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1317;\n    if (has_prev)\n    {\n        _1317 = _1313.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1317 = has_prev;\n    }\n    fa_vtime = fa_time_now(_144);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _144);\n    float3 _1631 = _1332.world_pos;\n    float2 _1634 = _1332.uv;\n    VertexData param_6 = _1332;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1631 = param_6.world_pos;\n    _1634 = param_6.uv;\n    float4 _1346 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1364 = fa_view_proj_eye(_144, gl_InstanceIndex) * _1346;\n    float4 clip = _1364;\n    float4 param_7 = _1364;\n    float4 _1370 = fa_retro_snap(param_7, _144);\n    clip = _1370;\n    float2 param_8 = _1634;\n    float4 param_9 = _1370;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _144);\n    fa_pre_depth = -(_144.fa_light_vp * float4(_1631, 1.0)).z;\n    fa_pre_r0 = float3(_144.fa_light_vp[0].x, _144.fa_light_vp[1].x, _144.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144.fa_light_vp[0].y, _144.fa_light_vp[1].y, _144.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144.fa_light_vp[0].z, _144.fa_light_vp[1].z, _144.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1317)\n    {\n        fa_vtime.x = _1313.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _445, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _144);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_1313.fa_vel_vp * _1346).xyw);\n        fa_vel_prev = float3((_1313.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _144 [[buffer(0)]], constant fa_vel_params& _1313 [[buffer(2)]], constant fa_skin& _445 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _445, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1597 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _445);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1597;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _144, gl_InstanceIndex, vertex_color1, vertex_uv1, fa_pal_tex, fa_pal_smp, _445, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1313, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_141",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_417",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1286",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _175)\n{\n    float3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * _175.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _175 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _175);\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    out.gl_Position = _175.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_175",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _269)\n{\n    int _273 = int(_269.fa_skin_info.y);\n    return (_273 == (-2)) ? fa_anim_header : _273;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _269, thread uint& gl_VertexIndex)\n{\n    int _283 = fa_morph_header(fa_anim_header, _269);\n    if (_283 < 0)\n    {\n        return;\n    }\n    int param = _283;\n    float4 _292 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _298 = min(int(_292.x), 64);\n    int _302 = int(_292.y);\n    int _307 = max(int(_292.z), 1);\n    int _311 = int(_292.w);\n    int _314 = _311 & 1;\n    int _315 = 1 + _314;\n    int _319 = _315 + ((_311 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _302)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _359;\n    for (int i = 0; i < _298; i++)\n    {\n        int param_1 = (_283 + 1) + (i >> 1);\n        float4 _354 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _359 = _354.xy;\n        }\n        else\n        {\n            _359 = _354.zw;\n        }\n        int _377 = ((int(_359.x) * _302) + int(gl_VertexIndex)) * _319;\n        int param_2 = _377;\n        int param_3 = _307;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _359.y);\n        if (shading)\n        {\n            if (_314 != 0)\n            {\n                int param_4 = _377 + 1;\n                int param_5 = _307;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _359.y);\n            }\n            if ((_311 & 2) != 0)\n            {\n                int param_6 = _377 + _315;\n                int param_7 = _307;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _359.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _436 = tangent;\n    float3 _438 = _436.xyz + dt;\n    tangent.x = _438.x;\n    tangent.y = _438.y;\n    tangent.z = _438.z;\n    bool _452;\n    if (shading)\n    {\n        _452 = int(_269.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _452 = shading;\n    }\n    if (_452)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_311 & 2) != 0)\n        {\n            float4 _468 = tangent;\n            float4 _470 = tangent;\n            float4 _475 = tangent;\n            float3 _477 = _475.xyz * rsqrt(fast::max(dot(_468.xyz, _470.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _477.x;\n            tangent.y = _477.y;\n            tangent.z = _477.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _269, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _269, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _205)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * _205.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _205 [[buffer(0)]], constant fa_skin& _269 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _269, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _205);\n    vertex0(param_9, vertex_color1, vertex_uv1);\n    out.gl_Position = _205.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_205",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_269",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _246 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _246) & 65535u);\n    return float((weights[i >> 1] >> _246) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _280)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_280.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _294 = int(_280.fa_skin_layout.x);\n    if (_294 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _311 = as_type<float>(weights[i]);\n            int _324 = base + ((int(joints[i]) + ((_311 < 0.0) ? 256 : 0)) * 3);\n            float _327 = abs(_311);\n            int param = _324;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _327);\n            int param_1 = _324 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _327);\n            int param_2 = _324 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _327);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _294)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _378 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_378 == 0.0)\n            {\n                break;\n            }\n            int _389 = base + (param_6 * 3);\n            total += _378;\n            int param_7 = _389;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _378);\n            int param_8 = _389 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _378);\n            int param_9 = _389 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _378);\n        }\n        if ((_294 < 8) && (total > 0.0))\n        {\n            float4 _427 = float4(total);\n            r0 /= _427;\n            r1 /= _427;\n            r2 /= _427;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _194)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * _194.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _194 [[buffer(0)]], constant fa_skin& _280 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _560 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _280);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _560;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _194);\n    vertex0(param_9, vertex_color1, vertex_uv1);\n    out.gl_Position = _194.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_194",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_280",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _272 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _272) & 65535u);\n    return float((weights[i >> 1] >> _272) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _306)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_306.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _320 = int(_306.fa_skin_layout.x);\n    if (_320 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _337 = as_type<float>(weights[i]);\n            int _350 = base + ((int(joints[i]) + ((_337 < 0.0) ? 256 : 0)) * 3);\n            float _353 = abs(_337);\n            int param = _350;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _353);\n            int param_1 = _350 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _353);\n            int param_2 = _350 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _353);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _320)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _404 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_404 == 0.0)\n            {\n                break;\n            }\n            int _415 = base + (param_6 * 3);\n            total += _404;\n            int param_7 = _415;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _404);\n            int param_8 = _415 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _404);\n            int param_9 = _415 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _404);\n        }\n        if ((_320 < 8) && (total > 0.0))\n        {\n            float4 _453 = float4(total);\n            r0 /= _453;\n            r1 /= _453;\n            r2 /= _453;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _306)\n{\n    int _532 = int(_306.fa_skin_info.y);\n    return (_532 == (-2)) ? fa_anim_header : _532;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _306, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _542 = fa_morph_header(fa_anim_header, _306);\n    if (_542 < 0)\n    {\n        return;\n    }\n    int param = _542;\n    float4 _551 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _557 = min(int(_551.x), 64);\n    int _561 = int(_551.y);\n    int _566 = max(int(_551.z), 1);\n    int _570 = int(_551.w);\n    int _573 = _570 & 1;\n    int _574 = 1 + _573;\n    int _578 = _574 + ((_570 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _561)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _618;\n    for (int i = 0; i < _557; i++)\n    {\n        int param_1 = (_542 + 1) + (i >> 1);\n        float4 _613 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _618 = _613.xy;\n        }\n        else\n        {\n            _618 = _613.zw;\n        }\n        int _636 = ((int(_618.x) * _561) + int(gl_VertexIndex)) * _578;\n        int param_2 = _636;\n        int param_3 = _566;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _618.y);\n        if (shading)\n        {\n            if (_573 != 0)\n            {\n                int param_4 = _636 + 1;\n                int param_5 = _566;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _618.y);\n            }\n            if ((_570 & 2) != 0)\n            {\n                int param_6 = _636 + _574;\n                int param_7 = _566;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _618.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _695 = tangent;\n    float3 _697 = _695.xyz + dt;\n    tangent.x = _697.x;\n    tangent.y = _697.y;\n    tangent.z = _697.z;\n    bool _711;\n    if (shading)\n    {\n        _711 = int(_306.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _711 = shading;\n    }\n    if (_711)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_570 & 2) != 0)\n        {\n            float4 _727 = tangent;\n            float4 _729 = tangent;\n            float4 _734 = tangent;\n            float3 _736 = _734.xyz * rsqrt(fast::max(dot(_727.xyz, _729.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _736.x;\n            tangent.y = _736.y;\n            tangent.z = _736.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _306, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _306, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _220)\n{\n    float3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * _220.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _220 [[buffer(0)]], constant fa_skin& _306 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _827 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _306);\n    float3 p = in.fa_position;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _306, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _827;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _220);\n    vertex0(param_12, vertex_color1, vertex_uv1);\n    out.gl_Position = _220.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "inst_name": "_220",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_306",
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
