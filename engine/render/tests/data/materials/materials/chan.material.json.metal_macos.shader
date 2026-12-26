{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _5022 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _715, thread float4& gl_FragCoord)\n{\n    float2 _8242;\n    if (_715.fa_retro_b.z > 0.5)\n    {\n        _8242 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8242 = uv;\n    }\n    return _8242;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1676 = _715.fa_cl_info.x < 0.0;\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _715.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1691;\n    if (!_1683)\n    {\n        _1691 = _715.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1691 = _1683;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = _715.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _715.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        return float4(0.0);\n    }\n    float4 _1715 = float4(world_pos, 1.0);\n    float _1721 = dot(_715.fa_cl_vpw, _1715);\n    if (!(_1721 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1743 = float2(dot(_715.fa_cl_vpx, _1715), dot(_715.fa_cl_vpy, _1715)) / float2(_1721);\n    int _1747 = int(_715.fa_cl_grid.x);\n    int _1751 = int(_715.fa_cl_grid.y);\n    int param = (int(_715.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_715.fa_cl_fwd.xyz, world_pos) + _715.fa_cl_fwd.w, _715.fa_cl_grid.w) / _715.fa_cl_grid.w) * _715.fa_cl_grid.z)), 0, int(_715.fa_cl_info.y) - 1) * _1751) + clamp(int(floor(((_1743.y * 0.5) + 0.5) * _715.fa_cl_grid.y)), 0, _1751 - 1)) * _1747)) + clamp(int(floor(((_1743.x * 0.5) + 0.5) * _715.fa_cl_grid.x)), 0, _1747 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1827 = fa_cluster_texel(param, _715, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1827.x), int(_1827.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6990 = dot(_715.fa_ct_fwd.xyz, world_pos) + _715.fa_ct_fwd.w;\n    float _6993 = fwidth(_6990);\n    bool _6996 = _715.fa_ct_b.y > 0.5;\n    bool _7003;\n    if (!_6996)\n    {\n        _7003 = _715.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7003 = _6996;\n    }\n    if (_7003)\n    {\n        fa_rt_slope = fast::min(1.5 * _6993, 0.100000001490116119384765625 * _6990);\n    }\n    fa_cl_ndir = int(_715.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7019 = fa_cluster_lookup(param, _715, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7019.x;\n    fa_cl_local = _7019.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8226 = fa_linear_to_srgb(param);\n        c = _8226;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8234 = fa_srgb_to_linear(param_1);\n            c = _8234;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _598;\n    if (bool(i.front_facing))\n    {\n        _598 = i.world_normal;\n    }\n    else\n    {\n        _598 = -i.world_normal;\n    }\n    float3 _622 = fast::normalize(i.world_tangent.xyz - (_598 * dot(_598, i.world_tangent.xyz)));\n    float3 _649 = fast::normalize(((_622 * m.x) + ((cross(_598, _622) * i.world_tangent.w) * m.y)) + (_598 * m.z));\n    float3 _652;\n    if (bool(i.front_facing))\n    {\n        _652 = _649;\n    }\n    else\n    {\n        _652 = -_649;\n    }\n    return _652;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _715, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w));\n    float param = _715.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8388 = fa_tex_fix(param_2, param_3);\n    float4 _11809 = base_t;\n    _11809.x = _8388.x;\n    _11809.y = _8388.y;\n    _11809.z = _8388.z;\n    base_t = _11809;\n    float4 _8402 = (_11809 * _715.fa_base_color) * i.vertex_color;\n    float3 _11534 = i.world_normal;\n    float2 _11557 = float2(0.0);\n    if (_715.fa_maps.z > 0.5)\n    {\n        float param_4 = _715.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8437 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8437 * 2.0) - float3(1.0);\n        bool _8444 = _715.fa_layers_f.w > 0.5;\n        bool _8451;\n        if (_8444)\n        {\n            _8451 = _715.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8451 = _8444;\n        }\n        if (_8451)\n        {\n            _11557 = m.xy;\n        }\n        else\n        {\n            float3 _8460 = m;\n            float2 _8462 = _8460.xy * _715.fa_maps.x;\n            float3 _11817 = _8460;\n            _11817.x = _8462.x;\n            _11817.y = _8462.y;\n            m = _11817;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11817;\n            _11534 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w));\n    float param_10 = _715.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8492 = fa_tex_fix(param_12, param_13);\n    float4 _11820 = mrt;\n    _11820.x = _8492.x;\n    _11820.y = _8492.y;\n    _11820.z = _8492.z;\n    mrt = _11820;\n    float4 _8522 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w));\n    float param_14 = _715.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8522.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8533 = fa_tex_fix(param_16, param_17);\n    float param_18 = _715.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_715.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8565 = fa_tex_fix(param_20, param_21);\n    float _11539 = _715.fa_layers_a.x;\n    float _11540 = _715.fa_layers_a.y;\n    float _11543 = _715.fa_layers_a.z;\n    float _11542 = _715.fa_layers_b.w;\n    float _11545 = _715.fa_layers_c.x;\n    if (_715.fa_layers_c.z > 0.5)\n    {\n        if (mod(_715.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11539 *= _8533.y;\n            _11540 *= _8533.z;\n            _11542 *= _8522.w;\n        }\n        if (_715.fa_layers_c.z > 1.5)\n        {\n            _11543 *= mrt.x;\n            _11545 *= mrt.w;\n        }\n    }\n    return Surface{ _8402.xyz, _8402.w, _11534, fast::clamp(_715.fa_pbr.x * _8492.z, 0.0, 1.0), fast::clamp(_715.fa_pbr.y * _8492.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_715.fa_maps.y * (_8533.x - 1.0)), _715.fa_emissive.xyz + (_715.fa_model_emissive.xyz * _8565), _11539, _11540, _715.fa_layers_b.xyz, _11542, _11543, _715.fa_layers_a.w, _11545, _715.fa_layers_c.y, _715.fa_layers_d.xyz, _715.fa_tr_a.x, _715.fa_tr_a.y, _715.fa_tr_b.xyz, _715.fa_tr_a.z, _715.fa_layers_e.x, _715.fa_layers_e.y, _715.fa_layers_e.z, _715.fa_layers_f.xyz, _715.fa_layers_e.w, _11557 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1907 = rect.zw - rect.xy;\n    float2 _1911 = _1907 * atlas;\n    float2 _1915 = ddx * _1911;\n    float2 _1919 = ddy * _1911;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1907)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1915, _1915), dot(_1919, _1919)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1952 = _715.fa_counts.y < 0.5;\n    bool _1959;\n    if (!_1952)\n    {\n        _1959 = _715.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1959 = _1952;\n    }\n    if (_1959)\n    {\n        return;\n    }\n    float3 _1965 = dfdx(world_pos);\n    float3 _1968 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1972 = fa_cluster_texel(param, _715, fa_light_tex, fa_shadow_smp);\n    int _1976 = int(_1972.w);\n    if (_1976 < 1)\n    {\n        return;\n    }\n    int _1986 = int(_715.fa_counts.y + 0.5);\n    int param_1 = _1986;\n    float4 _1990 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1993 = _1990.yz;\n    int _1997 = int(_1990.w);\n    int param_2 = _1986 + 1;\n    float4 _2002 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2003 = _2002.x;\n    int _2009 = int(_715.fa_counts.w + 0.5) - 1;\n    int _2013 = int(_1972.z);\n    float3 _2278;\n    for (int k = 0; k < _1976; k++)\n    {\n        int _2026 = _2013 + k;\n        int param_3 = _1997 + (_2026 >> 2);\n        int _2043 = (_1986 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2026 & 3]) * 7);\n        int param_4 = _2043 + 6;\n        float4 _2048 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2048.w + 0.5) >> _2009) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2043;\n        float4 _2063 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2043 + 1;\n        float4 _2068 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2043 + 2;\n        float4 _2073 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2076 = _2063.xyz;\n        float _2081 = dot(_2076, world_pos) + _2063.w;\n        float3 _2083 = _2068.xyz;\n        float _2088 = dot(_2083, world_pos) + _2068.w;\n        float3 _2090 = _2073.xyz;\n        float _2095 = dot(_2090, world_pos) + _2073.w;\n        bool _2100 = abs(_2081) > 0.5;\n        bool _2108;\n        if (!_2100)\n        {\n            _2108 = abs(_2088) > 0.5;\n        }\n        else\n        {\n            _2108 = _2100;\n        }\n        bool _2116;\n        if (!_2108)\n        {\n            _2116 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2116 = _2108;\n        }\n        if (_2116)\n        {\n            continue;\n        }\n        float _2131 = fast::clamp(dot(geo_normal, fast::normalize(_2090)) * _2048.z, 0.0, 1.0);\n        if (_2131 <= 0.0)\n        {\n            continue;\n        }\n        float _2151 = (fast::clamp((0.5 - abs(_2095)) * 10.0, 0.0, 1.0) * _2131) * _2048.x;\n        float2 _2159 = float2(_2081 + 0.5, 0.5 - _2088);\n        float2 _2169 = float2(dot(_2076, _1965), dot(_2083, _1965));\n        float2 _2179 = float2(dot(_2076, _1968), dot(_2083, _1968));\n        int param_8 = _2043 + 5;\n        float4 _2184 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2043 + 3;\n        float4 _2189 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2043 + 4;\n        float4 _2194 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2184.xyz;\n        bool _2204 = _2189.z > _2189.x;\n        if (_2204)\n        {\n            float4 param_11 = _2189;\n            float2 param_12 = _2159;\n            float2 param_13 = _1993;\n            float2 param_14 = _2169;\n            float2 param_15 = _2179;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2003 > 0.5) && (_2003 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2230 = fa_dc_to_linear(param_16);\n                float4 _11635 = tx;\n                _11635.x = _2230.x;\n                _11635.y = _2230.y;\n                _11635.z = _2230.z;\n                tx = _11635;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2151 * tex_a) * _2184.w, 0.0, 1.0)));\n        if (_2194.z > _2194.x)\n        {\n            float4 param_17 = _2194;\n            float2 param_18 = _2159;\n            float2 param_19 = _1993;\n            float2 param_20 = _2169;\n            float2 param_21 = _2179;\n            float4 _2274 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2003 > 1.5)\n            {\n                float3 param_22 = _2274.xyz;\n                float3 _2284 = fa_dc_to_srgb(param_22);\n                _2278 = _2284;\n            }\n            else\n            {\n                _2278 = _2274.xyz;\n            }\n            float3 _2293 = (_2278 * 2.0) - float3(1.0);\n            float2 _2298 = _2293.xy * _2048.y;\n            float3 _2320 = (fast::normalize(_2076) * _2298.x) + (fast::normalize(_2083) * _2298.y);\n            float3 _2323 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2323, fast::normalize((_2323 * fast::max(_2293.z, 0.0500000007450580596923828125)) + (_2320 - (_2323 * dot(_2323, _2320)))), float3(fast::clamp(_2151 * (_2204 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8894 = ix < org.x;\n    bool _8903;\n    if (!_8894)\n    {\n        _8903 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8903 = _8894;\n    }\n    bool _8911;\n    if (!_8903)\n    {\n        _8911 = iz < org.y;\n    }\n    else\n    {\n        _8911 = _8903;\n    }\n    bool _8920;\n    if (!_8911)\n    {\n        _8920 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8920 = _8911;\n    }\n    if (_8920)\n    {\n        return 0.0;\n    }\n    int _8930 = ((ix & 31) * 32) + (iz & 31);\n    int _8935 = base + (_8930 >> 2);\n    float4 _8946 = fa_light_tex.read(uint2(int2(_8935 & 1023, _8935 >> 10)), 0);\n    int _8949 = _8930 & 3;\n    float _8953;\n    if (_8949 == 0)\n    {\n        _8953 = _8946.x;\n    }\n    else\n    {\n        float _8961;\n        if (_8949 == 1)\n        {\n            _8961 = _8946.y;\n        }\n        else\n        {\n            float _8969;\n            if (_8949 == 2)\n            {\n                _8969 = _8946.z;\n            }\n            else\n            {\n                _8969 = _8946.w;\n            }\n            _8961 = _8969;\n        }\n        _8953 = _8961;\n    }\n    return float(y < (_8953 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_715.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8999 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9004 = _8999.xz - float2(0.5);\n    float2 _9007 = floor(_9004);\n    float2 _9011 = _9004 - _9007;\n    int _9015 = int(_9007.x);\n    int _9019 = int(_9007.y);\n    int _9023 = int(_715.fa_weather3.x);\n    int2 _9031 = int2(int(_715.fa_weather3.y), int(_715.fa_weather3.z));\n    int param = _9015;\n    int param_1 = _9019;\n    float _9039 = _8999.y;\n    float param_2 = _9039;\n    int param_3 = _9023;\n    int2 param_4 = _9031;\n    int _9047 = _9015 + 1;\n    int param_5 = _9047;\n    int param_6 = _9019;\n    float param_7 = _9039;\n    int param_8 = _9023;\n    int2 param_9 = _9031;\n    int _9061 = _9019 + 1;\n    int param_10 = _9015;\n    int param_11 = _9061;\n    float param_12 = _9039;\n    int param_13 = _9023;\n    int2 param_14 = _9031;\n    int param_15 = _9047;\n    int param_16 = _9061;\n    float param_17 = _9039;\n    int param_18 = _9023;\n    int2 param_19 = _9031;\n    float _9091 = _9011.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9091), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9091), _9011.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _715)\n{\n    return _715.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8681 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8691 = _8681 + float3(dot(_8681, _8681.yzx + float3(33.3300018310546875)));\n    return fract((_8691.x + _8691.y) * _8691.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8705 = floor(p);\n    float2 _8708 = fract(p);\n    float2 _8716 = (_8708 * _8708) * (float2(3.0) - (_8708 * 2.0));\n    float2 _8721 = mod(_8705, float2(period));\n    float2 _8728 = mod(_8705 + float2(1.0), float2(period));\n    float2 param = _8721;\n    float2 param_1 = float2(_8728.x, _8721.y);\n    float _8740 = _8716.x;\n    float2 param_2 = float2(_8721.x, _8728.y);\n    float2 param_3 = _8728;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8740), mix(fa_hash21(param_2), fa_hash21(param_3), _8740), _8716.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _715)\n{\n    float _8783 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8783 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8791 = xz * 3.0;\n    float2 _8797 = mod(floor(_8791), float2(3840.0));\n    float2 param = _8797 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8815 = fract(_8791) - float2(0.5);\n    float2 param_1 = _8797 + float2(3.0);\n    float2 param_2 = _8797 + float2(29.0);\n    float2 _8833 = _8815 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8797 + float2(17.0);\n    float _8845 = fract((_715.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8848 = length(_8833);\n    float _8853 = _8848 - (_8845 * 0.3499999940395355224609375);\n    return (_8833 / float2(fast::max(_8848, 9.9999997473787516355514526367188e-05))) * ((sin(_8853 * 70.0) * (((1.0 - _8845) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8853)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8815.x), abs(_8815.y))))) * _8783);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9107 = fast::clamp(_715.fa_weather.x, 0.0, 1.0);\n    float wet = _9107;\n    float _9111 = fast::clamp(_715.fa_weather.y, 0.0, 1.0);\n    float snow = _9111;\n    float _9115 = fast::clamp(_715.fa_weather.w, 0.0, 1.0);\n    float pud = _9115;\n    if (((_9107 <= 0.0) && (_9111 <= 0.0)) && (_9115 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9133 = 1.0 - fa_shelter(param, _715, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9135 = wet;\n    float _9136 = _9135 * _9133;\n    wet = _9136;\n    float _9138 = snow;\n    float _9139 = _9138 * _9133;\n    snow = _9139;\n    float _9141 = pud;\n    float _9142 = _9141 * _9133;\n    pud = _9142;\n    if (((_9136 <= 0.0) && (_9139 <= 0.0)) && (_9142 <= 0.0))\n    {\n        return;\n    }\n    float3 _9157 = s.normal;\n    float _9161 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9157).y);\n    float _9164 = s.metallic;\n    float _9166 = 1.0 - fast::clamp(_9164, 0.0, 1.0);\n    float _9170 = 1.0 - _9161;\n    float _9171 = wet * _9170;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9171) * _9166));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9171);\n    float _9194 = (0.300000011920928955078125 * _9171) * _9166;\n    if (_9194 > s.clearcoat)\n    {\n        s.clearcoat = _9194;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9207;\n    if (pud > 0.0)\n    {\n        _9207 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9207 = 0.0;\n    }\n    if (_9207 > 0.0)\n    {\n        float2 _9225 = fa_world_pos.xz + fa_weather_origin(_715);\n        float2 param_1 = _9225 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9225 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9258 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9207) * _9170;\n        if (_9258 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9258));\n            float _9273 = fast::clamp(_715.fa_weather2.x, 0.0, 1.0);\n            if (_9273 > 0.0)\n            {\n                float2 param_5 = _9225;\n                float param_6 = _9273;\n                float param_7 = fa_footprint;\n                float2 _9285 = fa_ripples(param_5, param_6, param_7, _715);\n                n += (float3(_9285.x, 0.0, _9285.y) * _9258);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9258));\n            s.metallic *= (1.0 - _9258);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9258);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9258);\n            s.clearcoat = fast::max(s.clearcoat, _9258);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_715.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9161 * 0.949999988079071044921875));\n    s.metallic *= _9170;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9161);\n    s.clearcoat *= _9170;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4947 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4955 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4958 = int(_4947);\n    int _4961 = int(_4955);\n    float _4971 = _4955 - float(_4961);\n    int _5026 = (_4958 * 9) + _4961;\n    int _5046 = ((_4958 + 1) * 9) + _4961;\n    return mix(mix(_5022[_5026], _5022[_5026 + 1], _4971), mix(_5022[_5046], _5022[_5046 + 1], _4971), _4947 - float(_4958));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11443 = false;\n    float _11444 = 1.0;\n    float _11445 = 1.0;\n    float _11446 = 1.0;\n    float _11447 = 0.0;\n    float _11448 = 0.0;\n    float _11449 = 0.0;\n    float _11450 = 0.0;\n    float _11452 = 1.0;\n    bool _11453 = false;\n    float3 _11454 = float3(0.0);\n    float _11455 = 1.0;\n    float _11456 = 1.0;\n    float _11457 = 1.0;\n    float _11458 = 0.0;\n    float _11459 = 0.0;\n    float3 _11460 = float3(1.0, 0.0, 0.0);\n    float3 _11461 = float3(0.0, 0.0, 1.0);\n    float _11462 = 1.0;\n    float _11463 = 1.0;\n    bool _11464 = false;\n    float _11465 = 0.0;\n    float3 _11466 = float3(1.0, 0.0, 0.0);\n    float _11467 = 0.0;\n    float _11468 = 0.0;\n    float3 _11469 = float3(1.0);\n    float _11470 = 0.0;\n    float _5106 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5110 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5115 = (_5106 != 1.0) || (_5110 != 1.5);\n    bool _5124;\n    if (!_5115)\n    {\n        _5124 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5124 = _5115;\n    }\n    if (_5124)\n    {\n        float _5132 = (_5110 - 1.0) / (_5110 + 1.0);\n        f0 = mix(fast::min(float3(_5132 * _5132) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5106, s.albedo, float3(metallic));\n        _11444 = mix(_5106, 1.0, metallic);\n        _11443 = true;\n    }\n    float _5159 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5159 > 0.0)\n    {\n        float _5167 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11447 = _5159;\n        _11448 = _5167;\n        float _5174 = _5167 * _5167;\n        _11449 = _5174;\n        _11450 = _5174 * _5174;\n        float _5186 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11452 = _5186;\n        _11445 = 1.0 - (_5159 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5186, 0.0, 1.0), 5.0))));\n        _11443 = true;\n    }\n    float3 _5205 = fast::max(s.sheen_color, float3(0.0));\n    float _5214 = fast::max(_5205.x, fast::max(_5205.y, _5205.z));\n    if (_5214 > 0.0)\n    {\n        float _5222 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11453 = true;\n        _11454 = _5205;\n        _11455 = _5222;\n        _11456 = _5222 * _5222;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5222;\n        float _5239 = fa_sheen_albedo(param, param_1);\n        _11458 = _5239;\n        _11457 = 1.0 - fast::min(_5214 * _5239, 1.0);\n        _11443 = true;\n    }\n    _11446 = _11445 * _11457;\n    float _5258 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5258 != 0.0)\n    {\n        float3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5289 = t;\n        float3 _5290 = fast::normalize(_5289);\n        t = _5290;\n        float3 _5315 = fast::normalize((_5290 * cos(s.anisotropy_rotation)) + ((cross(n, _5290) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11460 = _5315;\n        _11461 = cross(n, _5315);\n        float _5325 = roughness * roughness;\n        float _5331 = mix(_5325, 1.0, _5258 * _5258);\n        bool _5333 = _5258 > 0.0;\n        _11462 = _5333 ? _5331 : _5325;\n        _11463 = _5333 ? _5325 : _5331;\n        _11459 = _5258;\n        _11443 = true;\n    }\n    float _5350 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5350 > 0.0)\n    {\n        float3 _5365 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5365;\n        if (dot(_5365, _5365) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5380 = t_1;\n        float3 _5381 = fast::normalize(_5380);\n        t_1 = _5381;\n        float3 _5390 = cross(n, _5381) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11466 = fast::normalize((t_1 * s.hair_flow.x) + (_5390 * s.hair_flow.y));\n        }\n        else\n        {\n            _11466 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5390 * sin(s.anisotropy_rotation)));\n        }\n        _11464 = true;\n        _11465 = _5350;\n        _11467 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11468 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11469 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11470 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5350;\n        _11443 = true;\n    }\n    return FaLayers{ short(_11443), _11444, _11445, _11446, _11447, _11448, _11449, _11450, i.world_normal, _11452, short(_11453), _11454, _11455, _11456, _11457, _11458, _11459, _11460, _11461, _11462, _11463, short(_11464), _11465, _11466, _11467, _11468, _11469, _11470 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _715, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_715.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4102 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4102;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _715)\n{\n    return 1.0 + (3.0 * fast::clamp(_715.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _715, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4758 = (1.0 - _715.fa_rpa_tile.w) - _715.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4763 = _715.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4758 > 0.0005000000237487256526947021484375)\n    {\n        if (_4763)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _715.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _715, fa_env_smp, fa_probe_atlas) * _4758;\n            }\n        }\n        else\n        {\n            amb = _715.fa_ambient.xyz * _4758;\n        }\n    }\n    bool _4814 = _715.fa_rpa_tile.w > 0.0;\n    if (_4814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _715.fa_rpa_tile.xy;\n            float param_4 = _715.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _715, fa_env_smp, fa_probe_atlas) * _715.fa_rpa_tile.w);\n        }\n    }\n    bool _4845 = _715.fa_rpb_tile.w > 0.0;\n    if (_4845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _715.fa_rpb_tile.xy;\n            float param_7 = _715.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _715, fa_env_smp, fa_probe_atlas) * _715.fa_rpb_tile.w);\n        }\n    }\n    if ((_4763 || _4814) || _4845)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_715);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4122 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4125 = _4122.x;\n    float _4127 = _4122.z;\n    float2 e = float2(_4125, _4127);\n    if (_4122.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4127)) * ((_4125 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4125)) * ((_4127 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9374 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9379 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9384 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9389 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9392 = _9389.z < 0.5;\n    bool _9400;\n    if (!_9392)\n    {\n        _9400 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9400 = _9392;\n    }\n    if (_9400)\n    {\n        return float3(0.0);\n    }\n    float _9407 = fast::max(_9374.w, 9.9999997473787516355514526367188e-05);\n    float3 _9410 = _9379.xyz;\n    float3 _9414 = _9374.xyz;\n    float3 _9418 = (fa_world_pos - _9414) / float3(_9407);\n    float3 _9427 = fast::min(_9418 + float3(0.5), (_9410 - float3(0.5)) - _9418);\n    float _9436 = fast::min(_9427.x, fast::min(_9427.y, _9427.z));\n    if (!(_9436 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9451 = _9410 - float3(1.0);\n    float3 _9452 = fast::clamp(_9418, float3(0.0), _9451);\n    float3 _9460 = fast::min(floor(_9452), fast::max(_9410 - float3(2.0), float3(0.0)));\n    float3 _9464 = _9452 - _9460;\n    float3 _9475 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9407));\n    int _9480 = int(_9384.y + 0.5);\n    float _9485 = 0.3257350027561187744140625 * n.y;\n    float _9489 = 0.3257350027561187744140625 * n.z;\n    float _9493 = 0.3257350027561187744140625 * n.x;\n    float _9500 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9507 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9516 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9523 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9536 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9543 = 8 + int(_9389.w);\n    float _9570;\n    float _9583;\n    float _9597;\n    for (int k = 0; k < _9543; k++)\n    {\n        float _9556 = float(k & 1);\n        float _9560 = float((k >> 1) & 1);\n        float _9564 = float((k >> 2) & 1);\n        if (_9556 > 0.5)\n        {\n            _9570 = _9464.x;\n        }\n        else\n        {\n            _9570 = 1.0 - _9464.x;\n        }\n        if (_9560 > 0.5)\n        {\n            _9583 = _9464.y;\n        }\n        else\n        {\n            _9583 = 1.0 - _9464.y;\n        }\n        if (_9564 > 0.5)\n        {\n            _9597 = _9464.z;\n        }\n        else\n        {\n            _9597 = 1.0 - _9464.z;\n        }\n        float _9607 = (_9570 * _9583) * _9597;\n        if (!(_9607 > 0.0))\n        {\n            continue;\n        }\n        float3 _9620 = fast::min(_9460 + float3(_9556, _9560, _9564), _9451);\n        int _9640 = int(((_9384.x + _9620.x) + (_9379.x * (_9620.y + (_9379.y * _9620.z)))) + 0.5);\n        float2 _9655 = float2(float(_9640 % _9480) * 10.0, 1024.0 + (float(_9640 / _9480) * 11.0));\n        float2 param_4 = _9655 + float2(9.5, 10.5);\n        float4 _9663 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9666 = _9663.y < 0.5;\n        bool _9675;\n        if (!_9666)\n        {\n            _9675 = _9663.x > _9389.y;\n        }\n        else\n        {\n            _9675 = _9666;\n        }\n        if (_9675)\n        {\n            continue;\n        }\n        float3 _9687 = _9475 - (_9414 + (_9620 * _9407));\n        float _9690 = length(_9687);\n        float3 _9696 = _9687 / float3(fast::max(_9690, 9.9999997473787516355514526367188e-05));\n        float _9706 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9696, n) + 1.0) * 0.5);\n        float w = _9607 * (_9706 * _9706);\n        float3 param_5 = _9696;\n        float2 param_6 = (_9655 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9725 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9732 = _9690 / fast::max(_9384.z, 9.9999997473787516355514526367188e-05);\n        float _9735 = _9725.x;\n        if (_9732 > _9735)\n        {\n            float _9748 = fast::max(_9725.y - (_9735 * _9735), 0.0);\n            float _9753 = _9732 - _9735;\n            float _9762 = _9748 / fast::max(_9748 + (_9753 * _9753), 9.9999999600419720025001879548654e-13);\n            w *= ((_9762 * _9762) * _9762);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9655 + float2(0.5, 10.5);\n        float2 param_8 = _9655 + float2(1.5, 10.5);\n        float2 param_9 = _9655 + float2(2.5, 10.5);\n        float2 param_10 = _9655 + float2(3.5, 10.5);\n        float2 param_11 = _9655 + float2(4.5, 10.5);\n        float2 param_12 = _9655 + float2(5.5, 10.5);\n        float2 param_13 = _9655 + float2(6.5, 10.5);\n        float2 param_14 = _9655 + float2(7.5, 10.5);\n        float2 param_15 = _9655 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9485)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9489)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9493)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9500)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9507)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9516)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9523)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9536)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9436 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9886;\n    if (_715.fa_gi.z > 0.5)\n    {\n        _9886 = _9389.x;\n    }\n    else\n    {\n        _9886 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9384.w * _9886);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _9907 = _715.fa_stereo_px.x > 0.0;\n    bool _9915;\n    if (_9907)\n    {\n        _9915 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _9915 = _9907;\n    }\n    float4 _9916;\n    if (_9915)\n    {\n        _9916 = _715.fa_camera_pos_r;\n    }\n    else\n    {\n        _9916 = _715.fa_camera_pos;\n    }\n    float3 _9928 = fast::normalize(_9916.xyz - fa_world_pos);\n    int _9933 = int(_715.fa_gi.x + 0.5);\n    int _9938 = int(_715.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9938) && (k < 8); k++)\n    {\n        int param = _9933 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9928;\n        float3 _9963 = fa_gi_grid(param, param_1, param_2, param_3, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9968 = param_3 * left;\n        acc += (_9963 * _9968);\n        left -= _9968;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_715.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9997 = fa_gi_light(param, param_1, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9997;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _715, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_715.fa_gi_px.x > 0.5)\n    {\n        float4 _10039 = float4(fa_world_pos, 1.0);\n        float2 _10058 = float2(dot(_715.fa_ct_vpx, _10039), dot(_715.fa_ct_vpy, _10039)) / float2(fast::max(dot(_715.fa_ct_vpw, _10039), 9.9999997473787516355514526367188e-05));\n        float _10067;\n        if (_715.fa_ct_a.y > 0.5)\n        {\n            _10067 = (_10058.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10067 = 0.5 - (_10058.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10058.x * 0.5) + 0.5, _10067) * _715.fa_ct_a.zw), int2(0), int2(_715.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_715.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _715.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _715, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_715.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_715.fa_cl_info.x) + int(_715.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _715, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _715)\n{\n    return li * ((_715.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6960;\n    if (fa_lm.z > 0.5)\n    {\n        _6960 = 0.0;\n    }\n    else\n    {\n        _6960 = 1.0 - fast::clamp(_715.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6971 = _6960 < 1.0;\n    bool _6977;\n    if (_6971)\n    {\n        int param = li;\n        _6977 = fa_light_baked(param, _715, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6977 = _6971;\n    }\n    return _6977 ? _6960 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715);\n    float3 _7192 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7198;\n    if (fa_light_type(param_2, _715, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7198 = fast::normalize(_7192);\n    }\n    else\n    {\n        _7198 = fast::normalize(_7192 - world_pos);\n    }\n    float3 _7213;\n    if (dot(gn, _7198) < 0.0)\n    {\n        _7213 = -gn;\n    }\n    else\n    {\n        _7213 = gn;\n    }\n    return _7213;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _902 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _915 = (c - (ru * hx)) - p;\n        float3 _921 = ru * (2.0 * hx);\n        float _927 = fast::max(dot(_921, _921), 9.9999999392252902907785028219223e-09);\n        float _931 = dot(_915, _921);\n        float t = fast::clamp((-_931) / _927, 0.0, 1.0);\n        if (_902)\n        {\n            float _946 = dot(r, _921);\n            float _952 = _927 - (_946 * _946);\n            if (abs(_952) > (9.9999997473787516355514526367188e-06 * _927))\n            {\n                t = fast::clamp(((dot(r, _915) * _946) - _931) / _952, 0.0, 1.0);\n            }\n        }\n        return (p + _915) + (_921 * t);\n    }\n    float3 q = p;\n    float _984 = dot(r, axis);\n    bool _992;\n    if (_902)\n    {\n        _992 = abs(_984) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _992 = _902;\n    }\n    if (_992)\n    {\n        float _1002 = dot(c - p, axis) / _984;\n        if (_1002 > 0.0)\n        {\n            q = p + (r * _1002);\n        }\n    }\n    float3 _1015 = q - c;\n    float2 xy = float2(dot(_1015, ru), dot(_1015, uu));\n    if (shape > 0.5)\n    {\n        float _1030 = length(xy);\n        if (_1030 > hx)\n        {\n            xy *= (hx / _1030);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _664 = abs(d);\n    float _666 = _664.x;\n    float _668 = _664.y;\n    bool _669 = _666 >= _668;\n    bool _677;\n    if (_669)\n    {\n        _677 = _666 >= _664.z;\n    }\n    else\n    {\n        _677 = _669;\n    }\n    int _678;\n    if (_677)\n    {\n        _678 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _692;\n        if (_668 >= _664.z)\n        {\n            _692 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _692 = (d.z > 0.0) ? 4 : 5;\n        }\n        _678 = _692;\n    }\n    return _678;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _822 = dot(d, right);\n    float _826 = dot(d, up);\n    float _837;\n    if (((_822 * _822) + (_826 * _826)) > 1.0000000133514319600180897396058e-10)\n    {\n        _837 = precise::atan2(_826, _822) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _837 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_837 - floor(_837)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1068 = fa_light_base(param, _715);\n    bool _1072 = _715.fa_ambient.w > 4.5;\n    int param_1 = _1068;\n    float4 _1076 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1068 + 1;\n    float4 _1081 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1084 = _1081.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1096 = _1072 && (_1084 > 2.5);\n    fa_light_is_area = _1096;\n    bool _1098 = _1084 < 0.5;\n    float3 l;\n    if (_1098)\n    {\n        l = fast::normalize(_1076.xyz);\n        if (_1072)\n        {\n            int param_3 = _1068 + 6;\n            float4 _1112 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1112.z > 0.5)\n            {\n                int param_4 = _1068 + 4;\n                float4 _1122 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1068 + 5;\n                float4 _1127 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1112.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1122.xyz) * _1122.w, (-dot(world_pos, _1127.xyz)) * _1127.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1157 = _1076.xyz;\n        float3 _1159 = _1157 - world_pos;\n        float3 to_light = _1159;\n        float _1162 = length(_1159);\n        float reach = _1162;\n        bool front = true;\n        if (_1096)\n        {\n            int param_8 = _1068 + 7;\n            reach = fast::max(_1162 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1068 + 4;\n            float4 _1186 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1068 + 5;\n            float4 _1191 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1068 + 6;\n            float4 _1196 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1197 = _1196.w;\n            int param_12 = _1068 + 2;\n            float3 _1204 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1206 = _1197 > 1.5;\n            bool _1214;\n            if (!_1206)\n            {\n                _1214 = dot(_1204, to_light) < 0.0;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            front = _1214;\n            float3 r = float3(0.0);\n            bool _1221 = _715.fa_stereo_px.x > 0.0;\n            bool _1232;\n            if (_1221)\n            {\n                _1232 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n            }\n            else\n            {\n                _1232 = _1221;\n            }\n            float4 _1233;\n            if (_1232)\n            {\n                _1233 = _715.fa_camera_pos_r;\n            }\n            else\n            {\n                _1233 = _715.fa_camera_pos;\n            }\n            float3 _1246 = _1233.xyz - world_pos;\n            bool _1250 = dot(n, n) > 0.5;\n            bool _1258;\n            if (_1250)\n            {\n                _1258 = dot(_1246, _1246) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1258 = _1250;\n            }\n            if (_1258)\n            {\n                r = reflect(-fast::normalize(_1246), fast::normalize(n));\n            }\n            float3 param_13 = _1157;\n            float3 param_14 = _1204;\n            float3 param_15 = _1186.xyz;\n            float3 param_16 = _1191.xyz;\n            float param_17 = _1186.w;\n            float param_18 = _1191.w;\n            float param_19 = _1197;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1294 = length(to_light);\n        dist = _1294;\n        l = to_light / float3(fast::max(_1294, 9.9999997473787516355514526367188e-05));\n        float _1308 = reach / fast::max(_1076.w, 0.001000000047497451305389404296875);\n        float _1314 = fast::clamp(1.0 - (_1308 * _1308), 0.0, 1.0);\n        float _1316;\n        if (front)\n        {\n            _1316 = _1314 * _1314;\n        }\n        else\n        {\n            _1316 = 0.0;\n        }\n        atten = _1316;\n        bool _1327 = _1084 < 2.5;\n        if ((_1084 > 1.5) && _1327)\n        {\n            int param_22 = _1068 + 2;\n            float4 _1335 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1345 = _1335.w;\n            int param_23 = _1068 + 3;\n            float4 _1350 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1351 = _1350.x;\n            float cos_inner = _1351;\n            if (_1351 > 1.5)\n            {\n                cos_inner = mix(_1345, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1345, cos_inner, dot(-l, fast::normalize(_1335.xyz)));\n        }\n        if (_1072 && (_1084 < 1.5))\n        {\n            int param_24 = _1068 + 6;\n            float4 _1375 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1375.z > 0.5)\n            {\n                float3 _1383 = -to_light;\n                int param_25 = _1068 + 4;\n                int param_26 = _1068 + 5;\n                float3 _1397 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1401 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1410 = float3(dot(_1383, _1397), dot(_1383, _1401), dot(_1383, cross(_1397, _1401)));\n                float3 param_27 = _1410;\n                int _1414 = fa_cube_face(param_27);\n                int param_28 = _1414;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1441 = float2(dot(_1410, cross(param_29, param_30)), dot(_1410, param_30)) / float2(fast::max(dot(_1410, param_29), 9.9999997473787516355514526367188e-05));\n                int _1445 = _1414 / 3;\n                float2 param_31 = _1375.xy + (float2(float(_1414 - (_1445 * 3)), float(_1445)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1441.x), 0.5 - (0.5 * _1441.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1068 + 7;\n            float4 _1475 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1475.z > 0.5)\n            {\n                int param_34 = _1068 + 2;\n                int param_35 = _1068 + 4;\n                int param_36 = _1068 + 5;\n                float2 param_37 = _1475.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1072 && _1327)\n            {\n                int param_42 = _1068 + 6;\n                float4 _1522 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1068 + 7;\n                float4 _1527 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1530 = _1522.z > 0.5;\n                bool _1537;\n                if (!_1530)\n                {\n                    _1537 = _1527.z > 0.5;\n                }\n                else\n                {\n                    _1537 = _1530;\n                }\n                if (_1537)\n                {\n                    int param_44 = _1068 + 2;\n                    float4 _1544 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1548 = fast::normalize(_1544.xyz);\n                    int param_45 = _1068 + 4;\n                    float4 _1553 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1068 + 5;\n                    float4 _1558 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1530)\n                    {\n                        float3 _1566 = -to_light;\n                        float _1573 = _1544.w;\n                        float _1589 = 0.5 / fast::max(dot(_1566, _1548) * (sqrt(fast::max(1.0 - (_1573 * _1573), 0.0)) / fast::max(_1573, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1522.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1566, _1553.xyz) * _1589), 0.5 - (dot(_1566, _1558.xyz) * _1589));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1527.z > 0.5)\n                    {\n                        float2 param_49 = _1527.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1548;\n                        float3 param_52 = _1553.xyz;\n                        float3 param_53 = _1558.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11431 = _1081.xyz * atten;\n    if (_1072)\n    {\n        _11431 *= fa_light_tint;\n    }\n    int _1658;\n    if (_1098)\n    {\n        _1658 = 0;\n    }\n    else\n    {\n        _1658 = ((_1084 > 1.5) && (_1084 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11431, atten, 1.0, dist, _1658 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2412)\n{\n    float _2402;\n    if (i == 0)\n    {\n        _2402 = _2412.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2418;\n        if (i == 1)\n        {\n            _2418 = _2412.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2426;\n            if (i == 2)\n            {\n                _2426 = _2412.fa_shadow_split.z;\n            }\n            else\n            {\n                _2426 = _2412.fa_shadow_split.w;\n            }\n            _2418 = _2426;\n        }\n        _2402 = _2418;\n    }\n    return _2402;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2459 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2463;\n    if (conv.x < 0.5)\n    {\n        _2463 = _2459;\n    }\n    else\n    {\n        _2463 = (conv.y * conv.z) / (conv.z - (_2459 * (conv.z - conv.y)));\n    }\n    return _2463;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _715, thread float4& gl_FragCoord)\n{\n    float _2363;\n    if (gl_FragCoord.x >= _715.fa_stereo_px.x)\n    {\n        _2363 = _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _2363 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2363, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2509 = fa_shadow_noise(_715, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2515 = float2(cos(_2509), sin(_2509));\n    float2 dir = _2515;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2524;\n        if (k < 0.0)\n        {\n            _2524 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2524 = k;\n        }\n        float _2543 = fast::clamp((_2524 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2562 = sqrt((float(i) + 0.5) * 0.0625) * _2543;\n            float2 param_3 = uv + (dir * (_2412.fa_shadow_bias.zw * _2562));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2576 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2576 < (zr - (_2562 * plane)))\n            {\n                sum += _2576;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2604 = sum / cnt;\n        float _2614;\n        if (k < 0.0)\n        {\n            _2614 = (-k) / fast::max(_2604, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2614 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2604, 0.0) * unit) * _2614) / texel_m, 1.5, 16.0);\n        dir = _2515;\n    }\n    float lit = 0.0;\n    int _2640 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2640; i_1++)\n    {\n        float _2659 = sqrt((float(i_1) + 0.5) / float(_2640)) * radius;\n        float2 param_7 = uv + (dir * (_2412.fa_shadow_bias.zw * _2659));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2659 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2640);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    float _2705 = fast::max(_2412.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2710 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2716 = sqrt(1.0 - (_2710 * _2710));\n    float _2724 = fast::min(_2716 / fast::max(_2710, 0.20000000298023223876953125), 4.0);\n    float _2729;\n    if (_2412.fa_shadow_bias.y > 0.0)\n    {\n        _2729 = _2412.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2729 = 1.5 * _2412.fa_shadow_info[ci].x;\n    }\n    float4 _2754 = _2412.fa_shadow_mat[ci] * float4(world + (n * (_2729 * _2716)), 1.0);\n    float _2761 = _2754.x;\n    bool _2764 = _2761 < _2412.fa_shadow_rect[ci].x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > _2412.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2754.y < _2412.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2754.y > _2412.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2754.z > 1.0;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return -1.0;\n    }\n    float _2806;\n    if (_2412.fa_shadow_bias.x > 0.0)\n    {\n        _2806 = _2412.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2806 = 1.5 * _2412.fa_shadow_info[ci].x;\n    }\n    float2 param = _2754.xy;\n    float4 param_1 = _2412.fa_shadow_rect[ci];\n    float param_2 = _2754.z - ((_2806 * (1.0 + (0.5 * _2724))) / _2705);\n    float param_3 = _2412.fa_shadow_info[ci].x;\n    float param_4 = _2705;\n    float param_5 = _2705 * 0.25;\n    float param_6 = ((_2412.fa_shadow_info[ci].x * fast::min(_2724, 3.0)) * 0.5) / _2705;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2412.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2412.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    if (_715.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3184 = int(_2412.fa_shadow_cfg.x + 0.5);\n    if (_3184 < 1)\n    {\n        return 1.0;\n    }\n    float _3199 = dot(world - _2412.fa_shadow_eye.xyz, _2412.fa_shadow_fwd.xyz);\n    int param = _3184 - 1;\n    if (_3199 > fa_shadow_split_at(param, _2412))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3211 = _3184 > 1;\n    bool _3218;\n    if (_3211)\n    {\n        _3218 = _3199 > _2412.fa_shadow_split.x;\n    }\n    else\n    {\n        _3218 = _3211;\n    }\n    if (_3218)\n    {\n        ci = 1;\n    }\n    bool _3222 = _3184 > 2;\n    bool _3229;\n    if (_3222)\n    {\n        _3229 = _3199 > _2412.fa_shadow_split.y;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        ci = 2;\n    }\n    bool _3233 = _3184 > 3;\n    bool _3240;\n    if (_3233)\n    {\n        _3240 = _3199 > _2412.fa_shadow_split.z;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3251 = min(_3184, 4);\n    float _3292;\n    for (int c = ci; c < _3251; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3271 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3271;\n            break;\n        }\n        if (_3271 < 0.0)\n        {\n            continue;\n        }\n        s = _3271;\n        ci = c;\n        if (_2412.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3292 = fa_shadow_split_at(param_5, _2412);\n            }\n            else\n            {\n                _3292 = _2412.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3311 = _2412.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2412) - _3292, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3199 - (fa_shadow_split_at(param_7, _2412) - _3311)) / _3311, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3343;\n        if ((ci + 1) < _3184)\n        {\n            _3343 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3343 = 1.0;\n        }\n        s = mix(s, _3343, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3451 = _715.fa_ct_b.y > 0.5;\n    bool _3457;\n    if (_3451)\n    {\n        _3457 = _715.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3457 = _3451;\n    }\n    if (_3457)\n    {\n        float _3471 = dot(_715.fa_ct_fwd.xyz, fa_world_pos) + _715.fa_ct_fwd.w;\n        float4 _3479 = float4(fa_world_pos, 1.0);\n        float _3485 = dot(_715.fa_ct_vpw, _3479);\n        if (_3485 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3504 = float2(dot(_715.fa_ct_vpx, _3479), dot(_715.fa_ct_vpy, _3479)) / float2(_3485);\n            float _3509 = (_3504.x * 0.5) + 0.5;\n            float _3513;\n            if (_715.fa_ct_a.y > 0.5)\n            {\n                _3513 = (_3504.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3513 = 0.5 - (_3504.y * 0.5);\n            }\n            bool _3529 = _3509 >= 0.0;\n            bool _3535;\n            if (_3529)\n            {\n                _3535 = _3509 < 1.0;\n            }\n            else\n            {\n                _3535 = _3529;\n            }\n            bool _3541;\n            if (_3535)\n            {\n                _3541 = _3513 >= 0.0;\n            }\n            else\n            {\n                _3541 = _3535;\n            }\n            bool _3547;\n            if (_3541)\n            {\n                _3547 = _3513 < 1.0;\n            }\n            else\n            {\n                _3547 = _3541;\n            }\n            if (_3547)\n            {\n                float4 _3572 = fa_screen_tex.read(uint2(clamp(int2(float2(_3509, _3513) * _715.fa_ct_a.zw), int2(0), int2(_715.fa_ct_a.zw) - int2(1))), 0);\n                bool _3575 = _3572.w > 0.5;\n                bool _3591;\n                if (_3575)\n                {\n                    _3591 = abs(_3471 - _3572.x) <= (((0.00200000009499490261077880859375 * _3471) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3591 = _3575;\n                }\n                if (_3591)\n                {\n                    rt_hit = true;\n                    rt_vis = _3572.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3598 = !rt_hit;\n    bool _3605;\n    if (!_3598)\n    {\n        _3605 = _715.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3605 = _3598;\n    }\n    if (_3605)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3621;\n        if (_715.fa_ct_b.z > 0.5)\n        {\n            _3621 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3621 = rt_vis;\n        }\n        return _3621;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3644 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3647 = _3644.w > 0.5;\n    bool _3657;\n    if (_3647)\n    {\n        _3657 = abs(d - _3644.x) <= tol;\n    }\n    else\n    {\n        _3657 = _3647;\n    }\n    if (_3657)\n    {\n        best = fast::min(best, mod(floor(_3644.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex)\n{\n    bool _2864 = _715.fa_pbr.z < 0.5;\n    bool _2871;\n    if (!_2864)\n    {\n        _2871 = _2412.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2871 = _2864;\n    }\n    if (_2871)\n    {\n        return 1.0;\n    }\n    int param = (int(_2412.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2884 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2885 = _2884.x;\n    if (_2885 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2894 = int(_2885 + 0.5);\n    int param_1 = _2894;\n    float4 _2898 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2894 + 1;\n    float4 _2903 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2906 = _2898.y;\n    if (_2906 > 0.0)\n    {\n        float _2923 = 1.0 - smoothstep(0.75 * _2906, _2906, length(world - _2412.fa_shadow_eye.xyz));\n        fade = _2923;\n        if (_2923 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2898.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2947 = (_2894 + 2) + (face * 6);\n    int param_4 = _2947;\n    int param_5 = _2947 + 1;\n    int param_6 = _2947 + 3;\n    float4 _2961 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2947 + 4;\n    float4 _2966 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2947 + 5;\n    float4 _2971 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2983 = _2971.x * fast::max(dot(_2961, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2988 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3011 = fast::clamp(dot(n, _2961.xyz), -1.0, 1.0);\n    float _3030 = fast::min(sqrt(1.0 - (_3011 * _3011)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2961, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3033 = _2903.y;\n    float _3035;\n    if (_3033 > 0.0)\n    {\n        _3035 = _3033;\n    }\n    else\n    {\n        _3035 = 1.5 * _2983;\n    }\n    float4 _3055 = float4(world + (n * (_3035 * sqrt(1.0 - (_2988 * _2988)))), 1.0);\n    float _3059 = dot(_2961, _3055);\n    float _3062 = _2971.y;\n    if (_3059 < _3062)\n    {\n        return 1.0;\n    }\n    float2 _3077 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3055), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3055)) / float2(_3059);\n    float _3079 = _3077.x;\n    bool _3082 = _3079 < _2966.x;\n    bool _3091;\n    if (!_3082)\n    {\n        _3091 = _3079 > _2966.z;\n    }\n    else\n    {\n        _3091 = _3082;\n    }\n    bool _3100;\n    if (!_3091)\n    {\n        _3100 = _3077.y < _2966.y;\n    }\n    else\n    {\n        _3100 = _3091;\n    }\n    bool _3109;\n    if (!_3100)\n    {\n        _3109 = _3077.y > _2966.w;\n    }\n    else\n    {\n        _3109 = _3100;\n    }\n    if (_3109)\n    {\n        return 1.0;\n    }\n    float _3115 = _2903.x;\n    float _3117;\n    if (_3115 > 0.0)\n    {\n        _3117 = _3115;\n    }\n    else\n    {\n        _3117 = 1.5 * _2983;\n    }\n    float2 param_9 = _3077;\n    float4 param_10 = _2966;\n    float param_11 = _3059 - (_3117 * (1.0 + (0.5 * _3030)));\n    float param_12 = _2983;\n    float param_13 = 1.0;\n    float param_14 = _2971.z * 0.25;\n    float param_15 = (_2983 * fast::min(_3030, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3062, _2971.z);\n    int param_17 = int(_2898.z + 0.5);\n    float param_18 = _2898.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3677 = _715.fa_ct_b.w > 0.5;\n    bool _3683;\n    if (_3677)\n    {\n        _3683 = _715.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3683 = _3677;\n    }\n    bool _3689;\n    if (_3683)\n    {\n        _3689 = _2412.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3689 = _3683;\n    }\n    if (_3689)\n    {\n        int param = (int(_2412.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3701 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3702 = _3701.z;\n        if (_3702 > 0.5)\n        {\n            traced = true;\n            float _3715 = dot(_715.fa_ct_fwd.xyz, world) + _715.fa_ct_fwd.w;\n            float _3721 = ((0.00200000009499490261077880859375 * _3715) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3727 = float4(world, 1.0);\n            float _3732 = dot(_715.fa_ct_vpw, _3727);\n            if (_3732 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3749 = float2(dot(_715.fa_ct_vpx, _3727), dot(_715.fa_ct_vpy, _3727)) / float2(_3732);\n                float _3754 = (_3749.x * 0.5) + 0.5;\n                float _3758;\n                if (_715.fa_ct_a.y > 0.5)\n                {\n                    _3758 = (_3749.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3758 = 0.5 - (_3749.y * 0.5);\n                }\n                bool _3774 = _3754 >= 0.0;\n                bool _3780;\n                if (_3774)\n                {\n                    _3780 = _3754 < 1.0;\n                }\n                else\n                {\n                    _3780 = _3774;\n                }\n                bool _3786;\n                if (_3780)\n                {\n                    _3786 = _3758 >= 0.0;\n                }\n                else\n                {\n                    _3786 = _3780;\n                }\n                bool _3792;\n                if (_3786)\n                {\n                    _3792 = _3758 < 1.0;\n                }\n                else\n                {\n                    _3792 = _3786;\n                }\n                if (_3792)\n                {\n                    int2 _3799 = int2(_715.fa_ct_a.zw);\n                    int2 _3810 = clamp(int2(float2(_3754, _3758) * _715.fa_ct_a.zw), int2(0), _3799 - int2(1));\n                    float _3814;\n                    if (_3702 < 1.5)\n                    {\n                        _3814 = 1.0;\n                    }\n                    else\n                    {\n                        _3814 = (_3702 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3829 = fa_screen_tex.read(uint2(_3810), 0);\n                    bool _3832 = _3829.w > 0.5;\n                    bool _3842;\n                    if (_3832)\n                    {\n                        _3842 = abs(_3715 - _3829.x) <= _3721;\n                    }\n                    else\n                    {\n                        _3842 = _3832;\n                    }\n                    if (_3842)\n                    {\n                        best = mod(floor(_3829.z / _3814), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3810 + int2(-1);\n                        int2 param_2 = _3799;\n                        float param_3 = _3715;\n                        float param_4 = _3721;\n                        float param_5 = _3814;\n                        float param_6 = best;\n                        float _3868 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3868;\n                        int2 param_7 = _3810 + int2(0, -1);\n                        int2 param_8 = _3799;\n                        float param_9 = _3715;\n                        float param_10 = _3721;\n                        float param_11 = _3814;\n                        float param_12 = _3868;\n                        float _3883 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3883;\n                        int2 param_13 = _3810 + int2(1, -1);\n                        int2 param_14 = _3799;\n                        float param_15 = _3715;\n                        float param_16 = _3721;\n                        float param_17 = _3814;\n                        float param_18 = _3883;\n                        float _3898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3898;\n                        int2 param_19 = _3810 + int2(-1, 0);\n                        int2 param_20 = _3799;\n                        float param_21 = _3715;\n                        float param_22 = _3721;\n                        float param_23 = _3814;\n                        float param_24 = _3898;\n                        float _3913 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3913;\n                        int2 param_25 = _3810 + int2(1, 0);\n                        int2 param_26 = _3799;\n                        float param_27 = _3715;\n                        float param_28 = _3721;\n                        float param_29 = _3814;\n                        float param_30 = _3913;\n                        float _3928 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3928;\n                        int2 param_31 = _3810 + int2(-1, 1);\n                        int2 param_32 = _3799;\n                        float param_33 = _3715;\n                        float param_34 = _3721;\n                        float param_35 = _3814;\n                        float param_36 = _3928;\n                        float _3943 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3943;\n                        int2 param_37 = _3810 + int2(0, 1);\n                        int2 param_38 = _3799;\n                        float param_39 = _3715;\n                        float param_40 = _3721;\n                        float param_41 = _3814;\n                        float param_42 = _3943;\n                        float _3958 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3958;\n                        int2 param_43 = _3810 + int2(1);\n                        int2 param_44 = _3799;\n                        float param_45 = _3715;\n                        float param_46 = _3721;\n                        float param_47 = _3814;\n                        float param_48 = _3958;\n                        float _3973 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3973;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3976 = !traced;\n    bool _3983;\n    if (!_3976)\n    {\n        _3983 = _715.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3983 = _3976;\n    }\n    if (_3983)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _715, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_screen_tex)\n{\n    bool _6135 = _715.fa_ct_a.x < 0.5;\n    bool _6142;\n    if (!_6135)\n    {\n        _6142 = _2412.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6142 = _6135;\n    }\n    if (_6142)\n    {\n        return 1.0;\n    }\n    int param = (int(_2412.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6155 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6156 = _6155.y;\n    float len = _6156;\n    if (_6156 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6166 = _715.fa_stereo_px.x > 0.0;\n    bool _6174;\n    if (_6166)\n    {\n        _6174 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _6174 = _6166;\n    }\n    float4 _6175;\n    if (_6174)\n    {\n        _6175 = _715.fa_camera_pos_r;\n    }\n    else\n    {\n        _6175 = _715.fa_camera_pos;\n    }\n    float _6186 = length(world - _6175.xyz);\n    float _6195 = 1.0 - smoothstep(0.5 * _715.fa_ct_b.x, _715.fa_ct_b.x, _6186);\n    if (_6195 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6201 = len;\n    float _6204 = fast::min(_6201, 0.89999997615814208984375 * dist);\n    len = _6204;\n    float _6209 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6186);\n    float _6214 = _6209 + (0.5 * _6204);\n    float3 _6220 = world + (gn * _6209);\n    float _6222 = fa_shadow_noise(_715, gl_FragCoord);\n    float occ = 0.0;\n    float _6283;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6237 = (float(k) + _6222) * 0.083333335816860198974609375;\n        float3 _6245 = _6220 + (l * (_6237 * len));\n        float4 _6251 = float4(_6245, 1.0);\n        float _6256 = dot(_715.fa_ct_vpw, _6251);\n        if (_6256 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6274 = float2(dot(_715.fa_ct_vpx, _6251), dot(_715.fa_ct_vpy, _6251)) / float2(_6256);\n        float _6278 = _6274.x * 0.5;\n        float _6279 = _6278 + 0.5;\n        if (_715.fa_ct_a.y > 0.5)\n        {\n            _6283 = (_6274.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6283 = 0.5 - (_6274.y * 0.5);\n        }\n        bool _6299 = _6279 < 0.0;\n        bool _6306;\n        if (!_6299)\n        {\n            _6306 = _6279 >= 1.0;\n        }\n        else\n        {\n            _6306 = _6299;\n        }\n        bool _6313;\n        if (!_6306)\n        {\n            _6313 = _6283 < 0.0;\n        }\n        else\n        {\n            _6313 = _6306;\n        }\n        bool _6320;\n        if (!_6313)\n        {\n            _6320 = _6283 >= 1.0;\n        }\n        else\n        {\n            _6320 = _6313;\n        }\n        if (_6320)\n        {\n            break;\n        }\n        float4 _6344 = fa_screen_tex.read(uint2(clamp(int2(float2(_6279, _6283) * _715.fa_ct_a.zw), int2(0), int2(_715.fa_ct_a.zw) - int2(1))), 0);\n        if (_6344.w < 0.5)\n        {\n            continue;\n        }\n        float _6362 = (dot(_715.fa_ct_fwd.xyz, _6245) + _715.fa_ct_fwd.w) - _6344.x;\n        if ((_6362 > _6209) && (_6362 < _6214))\n        {\n            occ = fast::max(occ, (1.0 - (_6237 * _6237)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6279, 0.5 - _6278), fast::min(_6283, 1.0 - _6283))));\n        }\n    }\n    return 1.0 - (occ * _6195);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2412, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7045 = fa_baked_keep(param, _715, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7045 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _715, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7071 = fa_light_sample_n(param_2, param_3, param_4, _715, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11514 = _7071.color;\n    float _11515 = _7071.attenuation;\n    float _11516 = _7071.shadow;\n    bool _7074 = _7071.type == 0;\n    if (_7074 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7071.direction;\n        float _7085 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _715, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11516 = _7085;\n        _11514 *= _7085;\n    }\n    else\n    {\n        bool _7096 = _7071.type != 0;\n        bool _7102;\n        if (_7096)\n        {\n            _7102 = _11515 > 0.0;\n        }\n        else\n        {\n            _7102 = _7096;\n        }\n        if (_7102)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _715);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7071.direction;\n            float _7121 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _715, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2412, fa_shadow_tex, fa_screen_tex);\n            _11516 = _7121;\n            _11514 *= _7121;\n        }\n    }\n    bool _7131 = _715.fa_ct_a.x > 0.5;\n    bool _7137;\n    if (_7131)\n    {\n        _7137 = _11515 > 0.0;\n    }\n    else\n    {\n        _7137 = _7131;\n    }\n    if (_7137)\n    {\n        float _7144;\n        if (_7074)\n        {\n            _7144 = 1000000000.0;\n        }\n        else\n        {\n            _7144 = _7071._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7071.direction;\n        float param_18 = _7144;\n        float _7162 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _715, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2412, fa_screen_tex);\n        _11516 *= _7162;\n        _11514 *= _7162;\n    }\n    float _7175 = _11515;\n    float _7176 = _7175 * _7045;\n    _11515 = _7176;\n    float3 _7180 = _11514;\n    float3 _7181 = _7180 * _7045;\n    _11514 = _7181;\n    return LightSample{ _7071.direction, _7181, _7176, _11516, _7071._distance, _7071.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7252 = v - (n * dot(v, n));\n    float3 t = _7252;\n    float _7256 = dot(_7252, _7252);\n    float l2 = _7256;\n    if (_7256 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7266;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7266 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7266 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7266;\n        l2 = dot(_7266, _7266);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7653;\n    if ((j == 0) || (j == 7))\n    {\n        _7653 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7663;\n        if ((j == 3) || (j == 4))\n        {\n            _7663 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7663 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7653 = _7663;\n    }\n    float _7684;\n    if ((j == 1) || (j == 2))\n    {\n        _7684 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7693;\n        if ((j == 5) || (j == 6))\n        {\n            _7693 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7693 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7684 = _7693;\n    }\n    return (pc + (ex * _7653)) + (ey * _7684);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7301 = dot(a, a);\n    float _7305 = dot(b, b);\n    if ((_7301 < 1.0000000195414813782625560981111e-24) || (_7305 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7319 = a * rsqrt(_7301);\n    float3 _7324 = b * rsqrt(_7305);\n    float _7328 = dot(_7319, _7324);\n    float _7331 = abs(_7328);\n    float g = (((((((((((0.0416471660137176513671875 * _7331) - 0.1924748718738555908203125) * _7331) + 0.4179156124591827392578125) * _7331) - 0.616057217121124267578125) * _7331) + 0.777722418308258056640625) * _7331) - 0.999542415142059326171875) * _7331) + 1.570791721343994140625;\n    if (_7328 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7328 * _7328), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7319, _7324) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7388 = a.z > 0.0;\n    bool _7392 = b.z > 0.0;\n    if (_7388 && _7392)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7388 != _7392)\n        {\n            float3 _7427 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7427.z = 0.0;\n            if (_7388)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7427;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7427;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7427;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7427;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7476 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7502 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7528 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7554 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7476;\n    float3 param_1 = _7502;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7502;\n    float3 param_7 = _7528;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7528;\n    float3 param_13 = _7554;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7554;\n    float3 param_19 = _7476;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7722 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7740;\n    for (int k = 0; k < (2 * _7722); k++)\n    {\n        bool _7737 = k >= _7722;\n        if (_7737)\n        {\n            _7740 = k - _7722;\n        }\n        else\n        {\n            _7740 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7722 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7786 = 2 * _7740;\n            int param_4 = _7786 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7786 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7786 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7737));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7834 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7737)\n        {\n            float2 _11786 = sum;\n            _11786.y = _11786.y + _7834;\n            sum = _11786;\n        }\n        else\n        {\n            float2 _11789 = sum;\n            _11789.x = _11789.x + _7834;\n            sum = _11789;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7858 = fa_light_base(param, _715);\n    int param_1 = _7858;\n    int param_2 = _7858 + 1;\n    int param_3 = _7858 + 2;\n    int param_4 = _7858 + 4;\n    float4 _7880 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7858 + 5;\n    float4 _7885 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7858 + 6;\n    float4 _7890 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7891 = _7890.w;\n    float3 _7896 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7898 = _7891 < 1.5;\n    bool _7905;\n    if (_7898)\n    {\n        _7905 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7896) >= 0.0;\n    }\n    else\n    {\n        _7905 = _7898;\n    }\n    if (_7905)\n    {\n        return float3(0.0);\n    }\n    bool _7914 = (_7891 > 0.5) && _7898;\n    float _7918 = _7914 ? 1.0539000034332275390625 : 1.0;\n    float3 _7921 = _7880.xyz;\n    float _7923 = _7880.w;\n    float3 _7929 = _7885.xyz;\n    float _7931 = _7885.w;\n    float3 up = _7929 * (_7931 * _7918);\n    float _7937;\n    if (_7914)\n    {\n        _7937 = (3.1415927410125732421875 * _7923) * _7923;\n    }\n    else\n    {\n        _7937 = (4.0 * _7923) * _7931;\n    }\n    if (_7891 > 1.5)\n    {\n        float3 _7963 = cross(_7921, -_7896);\n        float3 perp = _7963;\n        float _7967 = dot(_7963, _7963);\n        float3 _7970;\n        if (_7967 > 1.0000000133514319600180897396058e-10)\n        {\n            _7970 = perp * rsqrt(_7967);\n        }\n        else\n        {\n            _7970 = _7929;\n        }\n        perp = _7970;\n        up = _7970 * _7931;\n    }\n    float _7991 = fast::max(_7937, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8001 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8001;\n    float3 param_10 = n;\n    float3 param_11 = _7896;\n    float3 param_12 = _8001;\n    float3 param_13 = n;\n    float3 param_14 = _7921 * (_7923 * _7918);\n    float3 param_15 = _8001;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8032 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8032;\n    float2 param_21 = _8032 + float2(64.0, 0.0);\n    float4 _8042 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7891;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8054 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8054.x) + (((f0 * _8042.x) + ((float3(f90) - f0) * _8042.y)) * _8054.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7896, _7896)) + _7991) / _7991) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _715) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5746 = 1.0 / alpha;\n    return ((2.0 + _5746) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5746)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5781 = fast::max(dot(L.nc, l), 0.0);\n    float _5787 = fast::max(dot(L.nc, h), 0.0);\n    float _5796 = ((_5787 * _5787) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5796) * _5796)) * (0.5 / fast::max(mix((2.0 * _5781) * L.coat_ndv, _5781 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5781)) * _5781;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _715, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8091;\n    if (bool(L.sheen_on))\n    {\n        _8091 = L.sheen_scale;\n    }\n    else\n    {\n        _8091 = 1.0;\n    }\n    float3 result = base * (L.keep * _8091);\n    float3 _8104 = fast::normalize(l + v);\n    int param = li;\n    float3 _8115 = fa_light_rgb(param, _715, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8124 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8104), 0.0);\n        float param_3 = _8124;\n        float param_4 = ndv;\n        result += ((L.sheen * _8115) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8124)) * _8124) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8104;\n        float param_8 = fast::max(dot(v, _8104), 0.0);\n        result += (_8115 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5649 = tdh / at;\n    float _5653 = bdh / ab;\n    float _5665 = ((_5649 * _5649) + (_5653 * _5653)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5665) * _5665);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5849 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5853 = fast::max(_5849 * 0.25, 1.0);\n    float _5875 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5879 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5875) * powr(sqrt(fast::max(1.0 - (_5875 * _5875), 0.0)), _5849)) * (_5849 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5879) * powr(sqrt(fast::max(1.0 - (_5879 * _5879), 0.0)), _5853)) * (_5853 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5926 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5939 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6005 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6005) * _6005);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5939 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5926);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5939;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5939 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5926, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5926));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4911 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4914 = _4911.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4914 * _4914, exp2((-9.27999973297119140625) * ndv)) * _4914) + _4911.y)) + _4911.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4362 = dot(bx.xyz, d);\n    float _4366 = dot(by.xyz, d);\n    float _4370 = dot(bz.xyz, d);\n    float _4376;\n    if (_4362 > 9.9999999747524270787835121154785e-07)\n    {\n        _4376 = (1.0 - _4342) / _4362;\n    }\n    else\n    {\n        float _4390;\n        if (_4362 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4390 = ((-1.0) - _4342) / _4362;\n        }\n        else\n        {\n            _4390 = 1000000015047466219876688855040.0;\n        }\n        _4376 = _4390;\n    }\n    float tx = _4376;\n    float _4407;\n    if (_4366 > 9.9999999747524270787835121154785e-07)\n    {\n        _4407 = (1.0 - _4349) / _4366;\n    }\n    else\n    {\n        float _4420;\n        if (_4366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4420 = ((-1.0) - _4349) / _4366;\n        }\n        else\n        {\n            _4420 = 1000000015047466219876688855040.0;\n        }\n        _4407 = _4420;\n    }\n    float ty = _4407;\n    float _4436;\n    if (_4370 > 9.9999999747524270787835121154785e-07)\n    {\n        _4436 = (1.0 - _4356) / _4370;\n    }\n    else\n    {\n        float _4449;\n        if (_4370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4449 = ((-1.0) - _4356) / _4370;\n        }\n        else\n        {\n            _4449 = 1000000015047466219876688855040.0;\n        }\n        _4436 = _4449;\n    }\n    float _4461 = tx;\n    float _4464 = (_4461 > 0.0) ? _4461 : 1000000015047466219876688855040.0;\n    tx = _4464;\n    float _4465 = ty;\n    float _4468 = (_4465 > 0.0) ? _4465 : 1000000015047466219876688855040.0;\n    ty = _4468;\n    float _4478 = fast::min(_4464, fast::min(_4468, (_4436 > 0.0) ? _4436 : 1000000015047466219876688855040.0));\n    if (_4478 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4494 = (fa_world_pos + (d * _4478)) - posw.xyz;\n    float3 _4499;\n    if (dot(_4494, _4494) > 1.0000000133514319600180897396058e-10)\n    {\n        _4499 = fast::normalize(_4494);\n    }\n    else\n    {\n        _4499 = d;\n    }\n    return _4499;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4174;\n    if (lv == 0)\n    {\n        _4174 = 0.0;\n    }\n    else\n    {\n        _4174 = res + 2.0;\n    }\n    float _4184;\n    if (lv == 0)\n    {\n        _4184 = 0.0;\n    }\n    else\n    {\n        _4184 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4174, _4184)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4230;\n    if (res > 64.5)\n    {\n        _4230 = 5.0;\n    }\n    else\n    {\n        _4230 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4245 = fast::clamp(rough, 0.0, 1.0) * (_4230 - 1.0);\n    int _4252 = int(fast::min(floor(_4245), _4230 - 2.0));\n    float _4257 = _4245 - float(_4252);\n    float3 param = d;\n    float2 _4261 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4252;\n    float2 param_4 = _4261;\n    float3 _4271 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4257 < 0.00200000009499490261077880859375)\n    {\n        return _4271;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4252 + 1;\n    float2 param_8 = _4261;\n    return mix(_4271, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4257));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _715, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4525 = (1.0 - _715.fa_rpa_tile.w) - _715.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4529 = _4525 > 0.0005000000237487256526947021484375;\n    bool _4536;\n    if (_4529)\n    {\n        _4536 = _715.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4536 = _4529;\n    }\n    if (_4536)\n    {\n        float _4542 = rough * rough;\n        float _4573 = 0.60000002384185791015625 * _4542;\n        outc = mix(mix(_715.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_715.fa_env_horizon.xyz, _715.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4542)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4573, 0.0500000007450580596923828125 + _4573, d.y))), ((_715.fa_env_sky.xyz + _715.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4542 * 0.60000002384185791015625)) * _4525;\n    }\n    float4 _4637;\n    float4 _4658;\n    float4 _4672;\n    float4 _4686;\n    float4 _4700;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _715.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4525;\n        bool _4627;\n        if (_4529)\n        {\n            _4627 = _715.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4627 = _4529;\n        }\n        bool run = _4627;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4637 = _715.fa_rpa_tile;\n            }\n            else\n            {\n                _4637 = _715.fa_rpb_tile;\n            }\n            origin = _4637.xy;\n            res = _4637.z;\n            wgt = _4637.w;\n            run = _4637.w > 0.0;\n            if (t == 1)\n            {\n                _4658 = _715.fa_rpa_pos;\n            }\n            else\n            {\n                _4658 = _715.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4672 = _715.fa_rpa_bx;\n            }\n            else\n            {\n                _4672 = _715.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4686 = _715.fa_rpa_by;\n            }\n            else\n            {\n                _4686 = _715.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4700 = _715.fa_rpa_bz;\n            }\n            else\n            {\n                _4700 = _715.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4658;\n                float4 param_2 = _4672;\n                float4 param_3 = _4686;\n                float4 param_4 = _4700;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_715);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _715, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5469 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5469, _5469) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5469), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5497;\n            if (L.aniso >= 0.0)\n            {\n                _5497 = L.b;\n            }\n            else\n            {\n                _5497 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5497, v), _5497), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5528 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5528.x) + (float3(L.f90) * _5528.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5598 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5598.x) + _5598.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _715, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _715)\n{\n    return fast::max(floor(_715.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _715)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _715).y;\n    }\n    return float2(_715.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6465 = fa_xm_size(param, _715);\n    int param_1 = k;\n    float2 _6469 = fa_xm_origin(param_1, _715);\n    float2 _6475 = (uv * _6465) - float2(0.5);\n    float2 _6478 = fract(_6475);\n    float2 _6481 = floor(_6475);\n    float2 param_2 = _6465;\n    float2 param_3 = _6469;\n    float2 param_4 = _6481;\n    float2 param_5 = _6465;\n    float2 param_6 = _6469;\n    float2 param_7 = _6481 + float2(1.0, 0.0);\n    float2 param_8 = _6465;\n    float2 param_9 = _6469;\n    float2 param_10 = _6481 + float2(0.0, 1.0);\n    float2 param_11 = _6465;\n    float2 param_12 = _6469;\n    float2 param_13 = _6481 + float2(1.0);\n    float4 _6523 = float4(_6478.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6523), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6523), float4(_6478.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6542 = fast::max(_715.fa_tr_b.w - 1.0, 0.0);\n    float _6546 = fast::clamp(lod, 0.0, _6542);\n    int _6550 = int(floor(_6546));\n    int param = _6550;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1, _715, fa_shadow_smp, fa_screen_tex);\n    float _6560 = float(_6550);\n    float _6561 = _6546 - _6560;\n    bool _6563 = _6561 > 0.001000000047497451305389404296875;\n    bool _6570;\n    if (_6563)\n    {\n        _6570 = _6560 < _6542;\n    }\n    else\n    {\n        _6570 = _6563;\n    }\n    if (_6570)\n    {\n        int param_2 = _6550 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _715, fa_shadow_smp, fa_screen_tex), float4(_6561));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _715, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6596 = fa_env_brdf(param, param_1);\n    float3 _6620 = ((float3(1.0) - fast::clamp((f0 * _6596.x) + (float3(f90) * _6596.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6620;\n    float _6626 = fast::max(s.thickness, 0.0);\n    bool _6631 = _6626 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6631)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6626);\n    }\n    bool _6656 = _715.fa_tr_a.w > 1.5;\n    bool _6662;\n    if (_6656)\n    {\n        _6662 = _715.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6662 = _6656;\n    }\n    bool _6669;\n    if (!_6662)\n    {\n        _6669 = _715.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6669 = _6662;\n    }\n    if (_6669)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6684 = float4(fa_world_pos, 1.0);\n    float _6689 = dot(_715.fa_ct_vpw, _6684);\n    float2 uv0 = float2(0.5);\n    if (_6689 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6707 = float2(dot(_715.fa_ct_vpx, _6684), dot(_715.fa_ct_vpy, _6684)) / float2(_6689);\n        float _6715;\n        if (_715.fa_ct_a.y > 0.5)\n        {\n            _6715 = (_6707.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6715 = 0.5 - (_6707.y * 0.5);\n        }\n        uv0 = float2((_6707.x * 0.5) + 0.5, _6715);\n    }\n    if (_715.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6736 = fa_xm_size(param_2, _715);\n        float2 _6744 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6736);\n        if (fa_screen_tex.read(uint2(int2(_6744)), 0).w > 0.5)\n        {\n            int _6764 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6787 = abs(dx) > _6764;\n                    bool _6795;\n                    if (!_6787)\n                    {\n                        _6795 = abs(dy) > _6764;\n                    }\n                    else\n                    {\n                        _6795 = _6787;\n                    }\n                    if (_6795)\n                    {\n                        continue;\n                    }\n                    float4 _6816 = fa_screen_tex.read(uint2(int2(fast::clamp(_6744 + float2(float(dx), float(dy)), float2(0.0), _6736 - float2(1.0)))), 0);\n                    if (_6816.w > 0.5)\n                    {\n                        acc += _6816.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6620 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6631)\n    {\n        float4 _6864 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6626), 1.0);\n        float _6869 = dot(_715.fa_ct_vpw, _6864);\n        uv = float2(0.5);\n        if (_6869 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6886 = float2(dot(_715.fa_ct_vpx, _6864), dot(_715.fa_ct_vpy, _6864)) / float2(_6869);\n            float _6894;\n            if (_715.fa_ct_a.y > 0.5)\n            {\n                _6894 = (_6886.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6894 = 0.5 - (_6886.y * 0.5);\n            }\n            uv = float2((_6886.x * 0.5) + 0.5, _6894);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_715.fa_tr_b.w - 1.0, 0.0);\n    float4 _6928 = fa_xm_sample(param_3, param_4, _715, fa_shadow_smp, fa_screen_tex);\n    bool _6932 = _715.fa_tr_a.w > 1.10000002384185791015625;\n    bool _6938;\n    if (_6932)\n    {\n        _6938 = _715.fa_tr_a.w < 1.5;\n    }\n    else\n    {\n        _6938 = _6932;\n    }\n    if (_6938)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)) * (1.0 - fast::clamp(_6928.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _6928.xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2412)\n{\n    if (_2412.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3371 = int(_2412.fa_shadow_cfg.x + 0.5);\n    float _3381 = dot(world - _2412.fa_shadow_eye.xyz, _2412.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3386 = _3371 > 0;\n    bool _3395;\n    if (_3386)\n    {\n        int param = _3371 - 1;\n        _3395 = _3381 <= fa_shadow_split_at(param, _2412);\n    }\n    else\n    {\n        _3395 = _3386;\n    }\n    if (_3395)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3401 = _3371 > 1;\n        bool _3408;\n        if (_3401)\n        {\n            _3408 = _3381 > _2412.fa_shadow_split.x;\n        }\n        else\n        {\n            _3408 = _3401;\n        }\n        if (_3408)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3414 = _3371 > 2;\n        bool _3421;\n        if (_3414)\n        {\n            _3421 = _3381 > _2412.fa_shadow_split.y;\n        }\n        else\n        {\n            _3421 = _3414;\n        }\n        if (_3421)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3427 = _3371 > 3;\n        bool _3434;\n        if (_3427)\n        {\n            _3434 = _3381 > _2412.fa_shadow_split.z;\n        }\n        else\n        {\n            _3434 = _3427;\n        }\n        if (_3434)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8258 = int2(frag) & int2(3);\n    int _8261 = _8258.x;\n    int _8264 = _8258.y;\n    int _8265 = _8264 & 1;\n    int _8278 = _8264 >> 1;\n    return (float((4 * ((2 * ((_8261 & 1) ^ _8265)) + _8265)) + ((2 * ((_8261 >> 1) ^ _8278)) + _8278)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _715, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8301 = _715.fa_retro.z > 0.5;\n    if (_8301)\n    {\n        float3 param = c;\n        float3 _8306 = fa_linear_to_srgb(param);\n        c = _8306;\n    }\n    float _8311 = exp2(_715.fa_retro.x) - 1.0;\n    float _8316;\n    if (_715.fa_retro.y > 0.5)\n    {\n        float _8326;\n        if (gl_FragCoord.x >= _715.fa_stereo_px.x)\n        {\n            _8326 = _715.fa_stereo_px.x;\n        }\n        else\n        {\n            _8326 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8326, 0.0);\n        _8316 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8316 = 0.5;\n    }\n    c = floor((c * _8311) + float3(_8316)) / float3(_8311);\n    if (_8301)\n    {\n        float3 param_2 = c;\n        float3 _8356 = fa_srgb_to_linear(param_2);\n        c = _8356;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _715 [[buffer(1)]], constant fa_shadows& _2412 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11035 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11035 = -_11035;\n    }\n    float2 param = in.fa_uv;\n    float2 _10173 = fa_retro_uv(param, _715, gl_FragCoord);\n    bool _10180 = _715.fa_stereo_px.x > 0.0;\n    bool _10188;\n    if (_10180)\n    {\n        _10188 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n    }\n    else\n    {\n        _10188 = _10180;\n    }\n    float4 _10189;\n    if (_10188)\n    {\n        _10189 = _715.fa_camera_pos_r;\n    }\n    else\n    {\n        _10189 = _715.fa_camera_pos;\n    }\n    float3 _10201 = fast::normalize(_10189.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _715, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11035, in.fa_world_tangent, _10173, in.fa_vertex_color, _10201, short(gl_FrontFacing) };\n    Surface _10209 = fa_standard_surface(param_2, _715, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11066 = _10209.albedo;\n    float _11067 = _10209.alpha;\n    float3 _11068 = _10209.normal;\n    float _11069 = _10209.metallic;\n    float _11070 = _10209.roughness;\n    float _11071 = _10209.occlusion;\n    float3 _11072 = _10209.emission;\n    float _11073 = _10209.clearcoat;\n    float _11074 = _10209.clearcoat_roughness;\n    float3 _11075 = _10209.sheen_color;\n    float _11076 = _10209.sheen_roughness;\n    float _11077 = _10209.anisotropy;\n    float _11078 = _10209.anisotropy_rotation;\n    float _11079 = _10209.specular;\n    float _11080 = _10209.ior;\n    float3 _11081 = _10209.specular_color;\n    float _11082 = _10209.transmission;\n    float _11083 = _10209.thickness;\n    float3 _11084 = _10209.attenuation_color;\n    float _11085 = _10209.attenuation_distance;\n    float _11086 = _10209.hair;\n    float _11087 = _10209.hair_shift;\n    float _11088 = _10209.hair_secondary_shift;\n    float3 _11089 = _10209.hair_secondary_color;\n    float _11090 = _10209.hair_wrap;\n    float2 _11091 = _10209.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11035, in.fa_world_tangent, _10173, in.fa_vertex_color, _10201, short(gl_FrontFacing) };\n    Surface param_4 = _10209;\n    surface(param_3, param_4);\n    _11066 = param_4.albedo;\n    _11067 = param_4.alpha;\n    _11068 = param_4.normal;\n    _11069 = param_4.metallic;\n    _11070 = param_4.roughness;\n    _11071 = param_4.occlusion;\n    _11072 = param_4.emission;\n    _11073 = param_4.clearcoat;\n    _11074 = param_4.clearcoat_roughness;\n    _11075 = param_4.sheen_color;\n    _11076 = param_4.sheen_roughness;\n    _11077 = param_4.anisotropy;\n    _11078 = param_4.anisotropy_rotation;\n    _11079 = param_4.specular;\n    _11080 = param_4.ior;\n    _11081 = param_4.specular_color;\n    _11082 = param_4.transmission;\n    _11083 = param_4.thickness;\n    _11084 = param_4.attenuation_color;\n    _11085 = param_4.attenuation_distance;\n    _11086 = param_4.hair;\n    _11087 = param_4.hair_shift;\n    _11088 = param_4.hair_secondary_shift;\n    _11089 = param_4.hair_secondary_color;\n    _11090 = param_4.hair_wrap;\n    _11091 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11035;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11066 = param_7;\n    _11068 = param_8;\n    if (_715.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11066, _11067, _11068, _11069, _11070, _11071, _11072, _11073, _11074, _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091 };\n        float3 param_10 = _11035;\n        fa_apply_weather(param_9, param_10, fa_footprint, _715, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11066 = param_9.albedo;\n        _11067 = param_9.alpha;\n        _11068 = param_9.normal;\n        _11069 = param_9.metallic;\n        _11070 = param_9.roughness;\n        _11071 = param_9.occlusion;\n        _11072 = param_9.emission;\n        _11073 = param_9.clearcoat;\n        _11074 = param_9.clearcoat_roughness;\n        _11075 = param_9.sheen_color;\n        _11076 = param_9.sheen_roughness;\n        _11077 = param_9.anisotropy;\n        _11078 = param_9.anisotropy_rotation;\n        _11079 = param_9.specular;\n        _11080 = param_9.ior;\n        _11081 = param_9.specular_color;\n        _11082 = param_9.transmission;\n        _11083 = param_9.thickness;\n        _11084 = param_9.attenuation_color;\n        _11085 = param_9.attenuation_distance;\n        _11086 = param_9.hair;\n        _11087 = param_9.hair_shift;\n        _11088 = param_9.hair_secondary_shift;\n        _11089 = param_9.hair_secondary_color;\n        _11090 = param_9.hair_wrap;\n        _11091 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_715.fa_emissive.w > 0.5)\n    {\n        result = _11066;\n    }\n    else\n    {\n        float3 _10261 = fast::normalize(_11068);\n        float _10268 = fast::clamp(_11069, 0.0, 1.0);\n        float _10272 = fast::clamp(_11070, 0.0500000007450580596923828125, 1.0);\n        float _10276 = _10272 * _10272;\n        float _10280 = _10276 * _10276;\n        float _10285 = fast::max(dot(_10261, _10201), 9.9999997473787516355514526367188e-05);\n        float _10291 = 1.0 - _10268;\n        float _10292 = fast::clamp(_11082, 0.0, 1.0) * _10291;\n        float3 _10301 = (_11066 * _10291) * (1.0 - _10292);\n        float3 _10308 = mix(float3(0.039999999105930328369140625), _11066, float3(_10268));\n        float3 f0 = _10308;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11035, in.fa_world_tangent, _10173, in.fa_vertex_color, _10201, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11066, _11067, _11068, _11069, _11070, _11071, _11072, _11073, _11074, _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091 };\n        float3 param_13 = _10261;\n        float3 param_14 = _10201;\n        float param_15 = _10268;\n        float param_16 = _10272;\n        float3 param_17 = _10308;\n        FaLayers _10324 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10261;\n        float3 lit = (fa_indirect_diffuse(param_18, _715, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10301) * _11071;\n        if (_10324.on)\n        {\n            lit *= _10324.base_scale;\n        }\n        int _10346 = fa_cl_ndir + fa_cl_local;\n        float _10434;\n        for (int ln = 0; ln < _10346; ln++)\n        {\n            int param_19 = ln;\n            int _10359 = fa_cl_light(param_19, _715, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10359;\n            if (fa_baked_keep(param_20, _715, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _11035;\n            bool _10372 = _715.fa_leaf_a.x > 0.0;\n            bool _10379;\n            if (_10372)\n            {\n                int param_21 = _10359;\n                _10379 = fa_light_type(param_21, _715, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10379 = _10372;\n            }\n            if (_10379)\n            {\n                int param_22 = _10359;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _11035;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _715, fa_light_tex, fa_shadow_smp);\n            }\n            int param_25 = _10359;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10398 = fa_light_shadowed(param_25, param_26, param_27, fa_rt_slope, _715, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2412, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10405 = dot(_10261, _10398.direction);\n            float _10406 = fast::max(_10405, 0.0);\n            float _10412 = _10398.attenuation * _10398.shadow;\n            float3 _10417 = fast::normalize(_10398.direction + _10201);\n            float _10422 = fast::max(dot(_10261, _10417), 0.0);\n            float _10427 = fast::max(dot(_10201, _10417), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10324.on)\n                {\n                    _10434 = _10324.f90;\n                }\n                else\n                {\n                    _10434 = 1.0;\n                }\n                int param_28 = _10359;\n                float3 param_29 = in.fa_world_pos;\n                float3 param_30 = _10261;\n                float3 param_31 = _10201;\n                float3 param_32 = _10301;\n                float3 param_33 = f0;\n                float param_34 = _10434;\n                float param_35 = _10272;\n                float param_36 = _10285;\n                float param_37 = _10412;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, _715, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10324.on)\n                {\n                    FaLayers param_38 = _10324;\n                    float3 param_39 = area;\n                    int param_40 = _10359;\n                    float3 param_41 = _10261;\n                    float3 param_42 = _10201;\n                    float3 param_43 = _10398.direction;\n                    float param_44 = _10285;\n                    float param_45 = _10412;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _715, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10324.on)\n                {\n                    FaLayers param_46 = _10324;\n                    float3 param_47 = _10301;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10261;\n                    float3 param_50 = _10201;\n                    float3 param_51 = _10398.direction;\n                    float3 param_52 = _10417;\n                    float param_53 = _10406;\n                    float param_54 = _10285;\n                    float param_55 = _10422;\n                    float param_56 = _10427;\n                    float param_57 = _10276;\n                    float param_58 = _10280;\n                    int param_59 = _10359;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59, _715, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10412));\n                }\n                else\n                {\n                    float _10536 = ((_10422 * _10422) * (_10280 - 1.0)) + 1.0;\n                    int param_60 = _10359;\n                    lit += (((_10301 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10427, 5.0))) * (((_10280 / ((3.1415927410125732421875 * _10536) * _10536)) * (0.5 / fast::max(mix((2.0 * _10406) * _10285, _10406 + _10285, _10276), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10406))) * (fa_light_rgb(param_60, _715, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10406 * _10412));\n                }\n            }\n            if (_10372 && (!fa_light_is_area))\n            {\n                float _10604 = fast::clamp(-_10405, 0.0, 1.0);\n                if (_10604 > 0.0)\n                {\n                    int param_61 = _10359;\n                    lit += (((_10301 * _715.fa_leaf_b.xyz) * (fa_light_rgb(param_61, _715, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10412 * _10604) * powr(fast::clamp(dot(_10201, -_10398.direction), 9.9999997473787516355514526367188e-05, 1.0), _715.fa_leaf_a.y)) * _715.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10324;\n        float3 param_63 = _10261;\n        float3 param_64 = _10201;\n        float3 param_65 = f0;\n        float param_66 = _10272;\n        float param_67 = _11071;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67, _715, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10292 > 0.0)\n        {\n            float _10665;\n            if (_10324.on)\n            {\n                _10665 = _10324.f90;\n            }\n            else\n            {\n                _10665 = 1.0;\n            }\n            float _10673;\n            if (_10324.on)\n            {\n                _10673 = _10324.base_scale;\n            }\n            else\n            {\n                _10673 = 1.0;\n            }\n            Surface param_68 = Surface{ _11066, _11067, _11068, _11069, _11070, _11071, _11072, _11073, _11074, _11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091 };\n            float3 param_69 = _10261;\n            float3 param_70 = _10201;\n            float param_71 = _10272;\n            float3 param_72 = f0;\n            float param_73 = _10665;\n            float param_74 = _10673;\n            float param_75 = _10292;\n            float param_76 = fa_tr_blend;\n            float3 _10697 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, _715, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_76;\n            lit += _10697;\n        }\n        result = lit;\n    }\n    float3 _10704 = result;\n    float3 _10705 = _10704 + _11072;\n    result = _10705;\n    float3 param_77 = _10705;\n    float3 param_78 = in.fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78, _2412);\n    bool _10714 = _715.fa_fog.w > 0.0;\n    bool _10721;\n    if (!_10714)\n    {\n        _10721 = _715.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10721 = _10714;\n    }\n    if (_10721)\n    {\n        bool _10737;\n        if (_10180)\n        {\n            _10737 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n        }\n        else\n        {\n            _10737 = _10180;\n        }\n        float4 _10738;\n        if (_10737)\n        {\n            _10738 = _715.fa_camera_pos_r;\n        }\n        else\n        {\n            _10738 = _715.fa_camera_pos;\n        }\n        float3 _10748 = in.fa_world_pos - _10738.xyz;\n        float _10754 = dot(_10748, _715.fa_fog_c.xyz);\n        bool _10758 = _715.fa_fog_c.w > 0.5;\n        float _10759;\n        if (_10758)\n        {\n            _10759 = _10754;\n        }\n        else\n        {\n            _10759 = length(_10748);\n        }\n        float _10771 = _10759 - _715.fa_fog_b.x;\n        if (_10771 > 0.0)\n        {\n            float _10780 = _715.fa_fog.w * _10771;\n            float tau = _10780 * _10780;\n            if (_715.fa_fog_b.y > 0.0)\n            {\n                float _10796;\n                if (_10758)\n                {\n                    _10796 = in.fa_world_pos.y - (_715.fa_fog_c.y * _10754);\n                }\n                else\n                {\n                    bool _10816;\n                    if (_10180)\n                    {\n                        _10816 = gl_FragCoord.x >= _715.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10816 = _10180;\n                    }\n                    float4 _10817;\n                    if (_10816)\n                    {\n                        _10817 = _715.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10817 = _715.fa_camera_pos;\n                    }\n                    _10796 = _10817.y;\n                }\n                float _10836 = mix(_10796, in.fa_world_pos.y, fast::clamp(_715.fa_fog_b.x / _10759, 0.0, 1.0));\n                float _10840 = in.fa_world_pos.y - _10836;\n                float _10845 = _10836 - _715.fa_fog_b.z;\n                float _10850 = in.fa_world_pos.y - _715.fa_fog_b.z;\n                bool _10853 = _10845 <= 0.0;\n                bool _10854 = !_10853;\n                bool _10860;\n                if (_10854)\n                {\n                    _10860 = _715.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10860 = _10853;\n                }\n                float _10861;\n                if (_10860)\n                {\n                    _10861 = _715.fa_fog_b.y;\n                }\n                else\n                {\n                    _10861 = _715.fa_fog_b.y * exp(-fast::min(_715.fa_fog_b.w * _10845, 80.0));\n                }\n                bool _10888;\n                if (_10854)\n                {\n                    _10888 = _715.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10888 = _10853;\n                }\n                float _10889;\n                if (_10888)\n                {\n                    _10889 = _715.fa_fog_b.y * _10845;\n                }\n                else\n                {\n                    _10889 = (_715.fa_fog_b.y * (1.0 - exp(-fast::min(_715.fa_fog_b.w * _10845, 80.0)))) / _715.fa_fog_b.w;\n                }\n                bool _10914 = _10850 <= 0.0;\n                bool _10921;\n                if (!_10914)\n                {\n                    _10921 = _715.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10921 = _10914;\n                }\n                float _10922;\n                if (_10921)\n                {\n                    _10922 = _715.fa_fog_b.y * _10850;\n                }\n                else\n                {\n                    _10922 = (_715.fa_fog_b.y * (1.0 - exp(-fast::min(_715.fa_fog_b.w * _10850, 80.0)))) / _715.fa_fog_b.w;\n                }\n                float _10949;\n                if (abs(_10840) < 0.001000000047497451305389404296875)\n                {\n                    _10949 = _10861;\n                }\n                else\n                {\n                    _10949 = (_10922 - _10889) / _10840;\n                }\n                tau += (_10771 * fast::max(_10949, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_715.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10759 - _715.fa_retro_b.x) / fast::max(_715.fa_retro_b.y - _715.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _715.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _10997 = fa_tr_blend;\n    float _11000 = fast::max(_10997, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11000;\n    if (_11000 > 0.0)\n    {\n        float _11006 = 1.0 - fa_tr_blend;\n        result /= float3(_11006);\n        _11067 *= _11006;\n    }\n    if (_715.fa_retro.x > 0.0)\n    {\n        float3 param_79 = result;\n        float3 _11023 = fa_retro_depth(param_79, _715, gl_FragCoord);\n        result = _11023;\n    }\n    out.fa_frag_color = float4(result, _11067);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_715",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _83)\n{\n    return _83.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _83)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _83.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex)\n{\n    bool _92 = _83.fa_stereo.x > 0.5;\n    bool _102;\n    if (_92)\n    {\n        _102 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83.fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83.fa_view_proj;\n    }\n    return _104;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _83)\n{\n    bool _120 = _83.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83.fa_retro.x * _83.fa_retro.y, _83.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _83)\n{\n    float2 _168;\n    if (_83.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex, thread float4& vertex_color1, thread float2& vertex_uv1, constant fa_vel_params& _383, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _387;\n    if (has_prev)\n    {\n        _387 = _383.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _387 = has_prev;\n    }\n    fa_vtime = fa_time_now(_83);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _402 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _83);\n    float3 _658 = _402.world_pos;\n    float2 _661 = _402.uv;\n    VertexData param_6 = _402;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _658 = param_6.world_pos;\n    _661 = param_6.uv;\n    float4 _416 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _434 = fa_view_proj_eye(_83, gl_InstanceIndex) * _416;\n    float4 clip = _434;\n    float4 param_7 = _434;\n    float4 _440 = fa_retro_snap(param_7, _83);\n    clip = _440;\n    float2 param_8 = _661;\n    float4 param_9 = _440;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _83);\n    fa_pre_depth = -(_83.fa_light_vp * float4(_658, 1.0)).z;\n    fa_pre_r0 = float3(_83.fa_light_vp[0].x, _83.fa_light_vp[1].x, _83.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83.fa_light_vp[0].y, _83.fa_light_vp[1].y, _83.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83.fa_light_vp[0].z, _83.fa_light_vp[1].z, _83.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_387)\n    {\n        fa_vtime.x = _383.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _83);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_383.fa_vel_vp * _416).xyw);\n        fa_vel_prev = float3((_383.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _83 [[buffer(0)]], constant fa_vel_params& _383 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _83, gl_InstanceIndex, vertex_color1, vertex_uv1, _383, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _214, thread float4& gl_FragCoord)\n{\n    float2 _220;\n    if (_214.fa_retro_b.z > 0.5)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _197 = fa_linear_to_srgb(param);\n        c = _197;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _206 = fa_srgb_to_linear(param_1);\n            c = _206;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _68;\n    if (bool(i.front_facing))\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _93 = fast::normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _121 = fast::normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _124;\n    if (bool(i.front_facing))\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _214, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_214.fa_env_horizon.w));\n    float param = _214.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _272 = fa_tex_fix(param_2, param_3);\n    float4 _982 = base_t;\n    _982.x = _272.x;\n    _982.y = _272.y;\n    _982.z = _272.z;\n    base_t = _982;\n    float4 _287 = (_982 * _214.fa_base_color) * i.vertex_color;\n    float3 _925 = i.world_normal;\n    float2 _948 = float2(0.0);\n    if (_214.fa_maps.z > 0.5)\n    {\n        float param_4 = _214.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_214.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _326 = fa_tex_fix(param_6, param_7);\n        float3 m = (_326 * 2.0) - float3(1.0);\n        bool _333 = _214.fa_layers_f.w > 0.5;\n        bool _340;\n        if (_333)\n        {\n            _340 = _214.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _340 = _333;\n        }\n        if (_340)\n        {\n            _948 = m.xy;\n        }\n        else\n        {\n            float3 _349 = m;\n            float2 _351 = _349.xy * _214.fa_maps.x;\n            float3 _990 = _349;\n            _990.x = _351.x;\n            _990.y = _351.y;\n            m = _990;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _990;\n            _925 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_214.fa_env_horizon.w));\n    float param_10 = _214.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _382 = fa_tex_fix(param_12, param_13);\n    float4 _993 = mrt;\n    _993.x = _382.x;\n    _993.y = _382.y;\n    _993.z = _382.z;\n    mrt = _993;\n    float4 _414 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_214.fa_env_horizon.w));\n    float param_14 = _214.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _414.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _426 = fa_tex_fix(param_16, param_17);\n    float param_18 = _214.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_214.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _458 = fa_tex_fix(param_20, param_21);\n    float _930 = _214.fa_layers_a.x;\n    float _931 = _214.fa_layers_a.y;\n    float _934 = _214.fa_layers_a.z;\n    float _933 = _214.fa_layers_b.w;\n    float _936 = _214.fa_layers_c.x;\n    if (_214.fa_layers_c.z > 0.5)\n    {\n        if (mod(_214.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _930 *= _426.y;\n            _931 *= _426.z;\n            _933 *= _414.w;\n        }\n        if (_214.fa_layers_c.z > 1.5)\n        {\n            _934 *= mrt.x;\n            _936 *= mrt.w;\n        }\n    }\n    return Surface{ _287.xyz, _287.w, _925, fast::clamp(_214.fa_pbr.x * _382.z, 0.0, 1.0), fast::clamp(_214.fa_pbr.y * _382.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_214.fa_maps.y * (_426.x - 1.0)), _214.fa_emissive.xyz + (_214.fa_model_emissive.xyz * _458), _930, _931, _214.fa_layers_b.xyz, _933, _934, _214.fa_layers_a.w, _936, _214.fa_layers_c.y, _214.fa_layers_d.xyz, _214.fa_tr_a.x, _214.fa_tr_a.y, _214.fa_tr_b.xyz, _214.fa_tr_a.z, _214.fa_layers_e.x, _214.fa_layers_e.y, _214.fa_layers_e.z, _214.fa_layers_f.xyz, _214.fa_layers_e.w, _948 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _214 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _796 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _796 = -_796;\n    }\n    float2 param = in.fa_uv;\n    float2 _628 = fa_retro_uv(param, _214, gl_FragCoord);\n    bool _636 = _214.fa_stereo_px.x > 0.0;\n    bool _644;\n    if (_636)\n    {\n        _644 = gl_FragCoord.x >= _214.fa_stereo_px.x;\n    }\n    else\n    {\n        _644 = _636;\n    }\n    float4 _645;\n    if (_644)\n    {\n        _645 = _214.fa_camera_pos_r;\n    }\n    else\n    {\n        _645 = _214.fa_camera_pos;\n    }\n    float3 _658 = fast::normalize(_645.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _796, in.fa_world_tangent, _628, in.fa_vertex_color, _658, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _796, in.fa_world_tangent, _628, in.fa_vertex_color, _658, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _214, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _673 = fast::normalize(param_3.normal);\n    float3 _688 = fast::normalize(float3(dot(in.fa_pre_r0, _673), dot(in.fa_pre_r1, _673), dot(in.fa_pre_r2, _673)));\n    float _700 = _688.z;\n    float2 e = _688.xy / float2((abs(_688.x) + abs(_688.y)) + abs(_700));\n    if (_700 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _743 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _750;\n    if (_743)\n    {\n        _750 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _750 = _743;\n    }\n    if (_750)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_214",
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
