{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "metal_macos",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _214)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _214.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex)\n{\n    bool _76 = _67.fa_stereo.x > 0.5;\n    bool _86;\n    if (_76)\n    {\n        _86 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67.fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67.fa_view_proj;\n    }\n    return _88;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _67)\n{\n    bool _105 = _67.fa_retro.x > 0.0;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67.fa_retro.x * _67.fa_retro.y, _67.fa_retro.x) * 0.5;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / float2(_129)) * _125) + float2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _67)\n{\n    float2 _153;\n    if (_67.fa_retro.z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _214, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _337 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67);\n    float2 _508 = _337.uv;\n    VertexData param_6 = _337;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _214);\n    _508 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _366 = fa_view_proj_eye(_67, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _366;\n    float4 param_7 = _366;\n    float4 _369 = fa_retro_snap(param_7, _67);\n    clip = _369;\n    float2 param_8 = _508;\n    float4 param_9 = _369;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _67);\n    float inside = 1.0;\n    if (_67.fa_stereo.x > 0.5)\n    {\n        float _388 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _530 = clip;\n        inside = _530.w + (_388 * _530.x);\n        _530.x = (0.5 * _530.x) + ((0.5 * _388) * _530.w);\n        clip = _530;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], constant fa_material_vs& _214 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _214, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6558 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _884, thread float4& gl_FragCoord)\n{\n    float2 _9798;\n    if (_884.fa_retro_b.z > 0.5)\n    {\n        _9798 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9798 = uv;\n    }\n    return _9798;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1843 = _884.fa_cl_info.x < 0.0;\n    bool _1850;\n    if (!_1843)\n    {\n        _1850 = _884.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1850 = _1843;\n    }\n    bool _1858;\n    if (!_1850)\n    {\n        _1858 = _884.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1858 = _1850;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _884.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    bool _1872;\n    if (!_1865)\n    {\n        _1872 = _884.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1872 = _1865;\n    }\n    if (_1872)\n    {\n        return float4(0.0);\n    }\n    float4 _1882 = float4(world_pos, 1.0);\n    float _1888 = dot(_884.fa_cl_vpw, _1882);\n    if (!(_1888 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1910 = float2(dot(_884.fa_cl_vpx, _1882), dot(_884.fa_cl_vpy, _1882)) / float2(_1888);\n    int _1914 = int(_884.fa_cl_grid.x);\n    int _1918 = int(_884.fa_cl_grid.y);\n    int param = (int(_884.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_884.fa_cl_fwd.xyz, world_pos) + _884.fa_cl_fwd.w, _884.fa_cl_grid.w) / _884.fa_cl_grid.w) * _884.fa_cl_grid.z)), 0, int(_884.fa_cl_info.y) - 1) * _1918) + clamp(int(floor(((_1910.y * 0.5) + 0.5) * _884.fa_cl_grid.y)), 0, _1918 - 1)) * _1914)) + clamp(int(floor(((_1910.x * 0.5) + 0.5) * _884.fa_cl_grid.x)), 0, _1914 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1994 = fa_cluster_texel(param, _884, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1994.x), int(_1994.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8503 = dot(_884.fa_ct_fwd.xyz, world_pos) + _884.fa_ct_fwd.w;\n    float _8506 = fwidth(_8503);\n    bool _8509 = _884.fa_ct_b.y > 0.5;\n    bool _8516;\n    if (!_8509)\n    {\n        _8516 = _884.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8516 = _8509;\n    }\n    if (_8516)\n    {\n        fa_rt_slope = fast::min(1.5 * _8506, 0.100000001490116119384765625 * _8503);\n    }\n    fa_cl_ndir = int(_884.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8531 = fa_cluster_lookup(param, _884, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8531.x;\n    fa_cl_local = _8531.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9782 = fa_linear_to_srgb(param);\n        c = _9782;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9790 = fa_srgb_to_linear(param_1);\n            c = _9790;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _692;\n    if (bool(i.front_facing))\n    {\n        _692 = i.world_normal;\n    }\n    else\n    {\n        _692 = -i.world_normal;\n    }\n    float3 _716 = fast::normalize(i.world_tangent.xyz - (_692 * dot(_692, i.world_tangent.xyz)));\n    float3 _743 = fast::normalize(((_716 * m.x) + ((cross(_692, _716) * i.world_tangent.w) * m.y)) + (_692 * m.z));\n    float3 _746;\n    if (bool(i.front_facing))\n    {\n        _746 = _743;\n    }\n    else\n    {\n        _746 = -_743;\n    }\n    return _746;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _884, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_884.fa_env_horizon.w));\n    float param = _884.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9944 = fa_tex_fix(param_2, param_3);\n    float4 _14543 = base_t;\n    _14543.x = _9944.x;\n    _14543.y = _9944.y;\n    _14543.z = _9944.z;\n    base_t = _14543;\n    float4 _9958 = (_14543 * _884.fa_base_color) * i.vertex_color;\n    float3 _14216 = i.world_normal;\n    float2 _14239 = float2(0.0);\n    if (_884.fa_maps.z > 0.5)\n    {\n        float param_4 = _884.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_884.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9993 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9993 * 2.0) - float3(1.0);\n        bool _10000 = _884.fa_layers_f.w > 0.5;\n        bool _10007;\n        if (_10000)\n        {\n            _10007 = _884.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10007 = _10000;\n        }\n        if (_10007)\n        {\n            _14239 = m.xy;\n        }\n        else\n        {\n            float3 _10016 = m;\n            float2 _10018 = _10016.xy * _884.fa_maps.x;\n            float3 _14551 = _10016;\n            _14551.x = _10018.x;\n            _14551.y = _10018.y;\n            m = _14551;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14551;\n            _14216 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_884.fa_env_horizon.w));\n    float param_10 = _884.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10048 = fa_tex_fix(param_12, param_13);\n    float4 _14554 = mrt;\n    _14554.x = _10048.x;\n    _14554.y = _10048.y;\n    _14554.z = _10048.z;\n    mrt = _14554;\n    float4 _10078 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_884.fa_env_horizon.w));\n    float param_14 = _884.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10078.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10089 = fa_tex_fix(param_16, param_17);\n    float param_18 = _884.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_884.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10121 = fa_tex_fix(param_20, param_21);\n    float _14221 = _884.fa_layers_a.x;\n    float _14222 = _884.fa_layers_a.y;\n    float _14225 = _884.fa_layers_a.z;\n    float _14224 = _884.fa_layers_b.w;\n    float _14227 = _884.fa_layers_c.x;\n    if (_884.fa_layers_c.z > 0.5)\n    {\n        if (mod(_884.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14221 *= _10089.y;\n            _14222 *= _10089.z;\n            _14224 *= _10078.w;\n        }\n        if (_884.fa_layers_c.z > 1.5)\n        {\n            _14225 *= mrt.x;\n            _14227 *= mrt.w;\n        }\n    }\n    return Surface{ _9958.xyz, _9958.w, _14216, fast::clamp(_884.fa_pbr.x * _10048.z, 0.0, 1.0), fast::clamp(_884.fa_pbr.y * _10048.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_884.fa_maps.y * (_10089.x - 1.0)), _884.fa_emissive.xyz + (_884.fa_model_emissive.xyz * _10121), _14221, _14222, _884.fa_layers_b.xyz, _14224, _14225, _884.fa_layers_a.w, _14227, _884.fa_layers_c.y, _884.fa_layers_d.xyz, _884.fa_tr_a.x, _884.fa_tr_a.y, _884.fa_tr_b.xyz, _884.fa_tr_a.z, _884.fa_layers_e.x, _884.fa_layers_e.y, _884.fa_layers_e.z, _884.fa_layers_f.xyz, _884.fa_layers_e.w, _14239 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2074 = rect.zw - rect.xy;\n    float2 _2078 = _2074 * atlas;\n    float2 _2082 = ddx * _2078;\n    float2 _2086 = ddy * _2078;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2074)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2082, _2082), dot(_2086, _2086)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2119 = _884.fa_counts.y < 0.5;\n    bool _2126;\n    if (!_2119)\n    {\n        _2126 = _884.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2126 = _2119;\n    }\n    if (_2126)\n    {\n        return;\n    }\n    float3 _2132 = dfdx(world_pos);\n    float3 _2135 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2139 = fa_cluster_texel(param, _884, fa_light_tex, fa_shadow_smp);\n    int _2143 = int(_2139.w);\n    if (_2143 < 1)\n    {\n        return;\n    }\n    int _2153 = int(_884.fa_counts.y + 0.5);\n    int param_1 = _2153;\n    float4 _2157 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2160 = _2157.yz;\n    int _2164 = int(_2157.w);\n    int param_2 = _2153 + 1;\n    float4 _2169 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2170 = _2169.x;\n    int _2176 = int(_884.fa_counts.w + 0.5) - 1;\n    int _2180 = int(_2139.z);\n    float3 _2445;\n    for (int k = 0; k < _2143; k++)\n    {\n        int _2193 = _2180 + k;\n        int param_3 = _2164 + (_2193 >> 2);\n        int _2210 = (_2153 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2193 & 3]) * 7);\n        int param_4 = _2210 + 6;\n        float4 _2215 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2215.w + 0.5) >> _2176) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2210;\n        float4 _2230 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2210 + 1;\n        float4 _2235 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2210 + 2;\n        float4 _2240 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2243 = _2230.xyz;\n        float _2248 = dot(_2243, world_pos) + _2230.w;\n        float3 _2250 = _2235.xyz;\n        float _2255 = dot(_2250, world_pos) + _2235.w;\n        float3 _2257 = _2240.xyz;\n        float _2262 = dot(_2257, world_pos) + _2240.w;\n        bool _2267 = abs(_2248) > 0.5;\n        bool _2275;\n        if (!_2267)\n        {\n            _2275 = abs(_2255) > 0.5;\n        }\n        else\n        {\n            _2275 = _2267;\n        }\n        bool _2283;\n        if (!_2275)\n        {\n            _2283 = abs(_2262) > 0.5;\n        }\n        else\n        {\n            _2283 = _2275;\n        }\n        if (_2283)\n        {\n            continue;\n        }\n        float _2298 = fast::clamp(dot(geo_normal, fast::normalize(_2257)) * _2215.z, 0.0, 1.0);\n        if (_2298 <= 0.0)\n        {\n            continue;\n        }\n        float _2318 = (fast::clamp((0.5 - abs(_2262)) * 10.0, 0.0, 1.0) * _2298) * _2215.x;\n        float2 _2326 = float2(_2248 + 0.5, 0.5 - _2255);\n        float2 _2336 = float2(dot(_2243, _2132), dot(_2250, _2132));\n        float2 _2346 = float2(dot(_2243, _2135), dot(_2250, _2135));\n        int param_8 = _2210 + 5;\n        float4 _2351 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2210 + 3;\n        float4 _2356 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2210 + 4;\n        float4 _2361 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2351.xyz;\n        bool _2371 = _2356.z > _2356.x;\n        if (_2371)\n        {\n            float4 param_11 = _2356;\n            float2 param_12 = _2326;\n            float2 param_13 = _2160;\n            float2 param_14 = _2336;\n            float2 param_15 = _2346;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2170 > 0.5) && (_2170 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2397 = fa_dc_to_linear(param_16);\n                float4 _14317 = tx;\n                _14317.x = _2397.x;\n                _14317.y = _2397.y;\n                _14317.z = _2397.z;\n                tx = _14317;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2318 * tex_a) * _2351.w, 0.0, 1.0)));\n        if (_2361.z > _2361.x)\n        {\n            float4 param_17 = _2361;\n            float2 param_18 = _2326;\n            float2 param_19 = _2160;\n            float2 param_20 = _2336;\n            float2 param_21 = _2346;\n            float4 _2441 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2170 > 1.5)\n            {\n                float3 param_22 = _2441.xyz;\n                float3 _2451 = fa_dc_to_srgb(param_22);\n                _2445 = _2451;\n            }\n            else\n            {\n                _2445 = _2441.xyz;\n            }\n            float3 _2460 = (_2445 * 2.0) - float3(1.0);\n            float2 _2465 = _2460.xy * _2215.y;\n            float3 _2487 = (fast::normalize(_2243) * _2465.x) + (fast::normalize(_2250) * _2465.y);\n            float3 _2490 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2490, fast::normalize((_2490 * fast::max(_2460.z, 0.0500000007450580596923828125)) + (_2487 - (_2490 * dot(_2490, _2487)))), float3(fast::clamp(_2318 * (_2371 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10450 = ix < org.x;\n    bool _10459;\n    if (!_10450)\n    {\n        _10459 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10459 = _10450;\n    }\n    bool _10467;\n    if (!_10459)\n    {\n        _10467 = iz < org.y;\n    }\n    else\n    {\n        _10467 = _10459;\n    }\n    bool _10476;\n    if (!_10467)\n    {\n        _10476 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10476 = _10467;\n    }\n    if (_10476)\n    {\n        return 0.0;\n    }\n    int _10486 = ((ix & 31) * 32) + (iz & 31);\n    int _10491 = base + (_10486 >> 2);\n    float4 _10502 = fa_light_tex.read(uint2(int2(_10491 & 1023, _10491 >> 10)), 0);\n    int _10505 = _10486 & 3;\n    float _10509;\n    if (_10505 == 0)\n    {\n        _10509 = _10502.x;\n    }\n    else\n    {\n        float _10517;\n        if (_10505 == 1)\n        {\n            _10517 = _10502.y;\n        }\n        else\n        {\n            float _10525;\n            if (_10505 == 2)\n            {\n                _10525 = _10502.z;\n            }\n            else\n            {\n                _10525 = _10502.w;\n            }\n            _10517 = _10525;\n        }\n        _10509 = _10517;\n    }\n    return float(y < (_10509 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_884.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10555 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10560 = _10555.xz - float2(0.5);\n    float2 _10563 = floor(_10560);\n    float2 _10567 = _10560 - _10563;\n    int _10571 = int(_10563.x);\n    int _10575 = int(_10563.y);\n    int _10579 = int(_884.fa_weather3.x);\n    int2 _10587 = int2(int(_884.fa_weather3.y), int(_884.fa_weather3.z));\n    int param = _10571;\n    int param_1 = _10575;\n    float _10595 = _10555.y;\n    float param_2 = _10595;\n    int param_3 = _10579;\n    int2 param_4 = _10587;\n    int _10603 = _10571 + 1;\n    int param_5 = _10603;\n    int param_6 = _10575;\n    float param_7 = _10595;\n    int param_8 = _10579;\n    int2 param_9 = _10587;\n    int _10617 = _10575 + 1;\n    int param_10 = _10571;\n    int param_11 = _10617;\n    float param_12 = _10595;\n    int param_13 = _10579;\n    int2 param_14 = _10587;\n    int param_15 = _10603;\n    int param_16 = _10617;\n    float param_17 = _10595;\n    int param_18 = _10579;\n    int2 param_19 = _10587;\n    float _10647 = _10567.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10647), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10647), _10567.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _884)\n{\n    return _884.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10237 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10247 = _10237 + float3(dot(_10237, _10237.yzx + float3(33.3300018310546875)));\n    return fract((_10247.x + _10247.y) * _10247.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10261 = floor(p);\n    float2 _10264 = fract(p);\n    float2 _10272 = (_10264 * _10264) * (float2(3.0) - (_10264 * 2.0));\n    float2 _10277 = mod(_10261, float2(period));\n    float2 _10284 = mod(_10261 + float2(1.0), float2(period));\n    float2 param = _10277;\n    float2 param_1 = float2(_10284.x, _10277.y);\n    float _10296 = _10272.x;\n    float2 param_2 = float2(_10277.x, _10284.y);\n    float2 param_3 = _10284;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10296), mix(fa_hash21(param_2), fa_hash21(param_3), _10296), _10272.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _884)\n{\n    float _10339 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10339 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10347 = xz * 3.0;\n    float2 _10353 = mod(floor(_10347), float2(3840.0));\n    float2 param = _10353 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10371 = fract(_10347) - float2(0.5);\n    float2 param_1 = _10353 + float2(3.0);\n    float2 param_2 = _10353 + float2(29.0);\n    float2 _10389 = _10371 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10353 + float2(17.0);\n    float _10401 = fract((_884.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10404 = length(_10389);\n    float _10409 = _10404 - (_10401 * 0.3499999940395355224609375);\n    return (_10389 / float2(fast::max(_10404, 9.9999997473787516355514526367188e-05))) * ((sin(_10409 * 70.0) * (((1.0 - _10401) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10409)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10371.x), abs(_10371.y))))) * _10339);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10663 = fast::clamp(_884.fa_weather.x, 0.0, 1.0);\n    float wet = _10663;\n    float _10667 = fast::clamp(_884.fa_weather.y, 0.0, 1.0);\n    float snow = _10667;\n    float _10671 = fast::clamp(_884.fa_weather.w, 0.0, 1.0);\n    float pud = _10671;\n    if (((_10663 <= 0.0) && (_10667 <= 0.0)) && (_10671 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10689 = 1.0 - fa_shelter(param, _884, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10691 = wet;\n    float _10692 = _10691 * _10689;\n    wet = _10692;\n    float _10694 = snow;\n    float _10695 = _10694 * _10689;\n    snow = _10695;\n    float _10697 = pud;\n    float _10698 = _10697 * _10689;\n    pud = _10698;\n    if (((_10692 <= 0.0) && (_10695 <= 0.0)) && (_10698 <= 0.0))\n    {\n        return;\n    }\n    float3 _10713 = s.normal;\n    float _10717 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10713).y);\n    float _10720 = s.metallic;\n    float _10722 = 1.0 - fast::clamp(_10720, 0.0, 1.0);\n    float _10726 = 1.0 - _10717;\n    float _10727 = wet * _10726;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10727) * _10722));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10727);\n    float _10750 = (0.300000011920928955078125 * _10727) * _10722;\n    if (_10750 > s.clearcoat)\n    {\n        s.clearcoat = _10750;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10763;\n    if (pud > 0.0)\n    {\n        _10763 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10763 = 0.0;\n    }\n    if (_10763 > 0.0)\n    {\n        float2 _10781 = fa_world_pos.xz + fa_weather_origin(_884);\n        float2 param_1 = _10781 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10781 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10814 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10763) * _10726;\n        if (_10814 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10814));\n            float _10829 = fast::clamp(_884.fa_weather2.x, 0.0, 1.0);\n            if (_10829 > 0.0)\n            {\n                float2 param_5 = _10781;\n                float param_6 = _10829;\n                float param_7 = fa_footprint;\n                float2 _10841 = fa_ripples(param_5, param_6, param_7, _884);\n                n += (float3(_10841.x, 0.0, _10841.y) * _10814);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10814));\n            s.metallic *= (1.0 - _10814);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10814);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10814);\n            s.clearcoat = fast::max(s.clearcoat, _10814);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_884.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10717 * 0.949999988079071044921875));\n    s.metallic *= _10726;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10717);\n    s.clearcoat *= _10726;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _11543 = float(3 << rootLevel);\n    float span = _11543;\n    float3 _11549 = floor(rel / float3(_11543));\n    bool _11552 = any(_11549 < float3(0.0));\n    bool _11560;\n    if (!_11552)\n    {\n        _11560 = any(_11549 >= dims);\n    }\n    else\n    {\n        _11560 = _11552;\n    }\n    if (_11560)\n    {\n        return 0;\n    }\n    int _11580 = int((_11549.x + (dims.x * (_11549.y + (dims.y * _11549.z)))) + 0.5);\n    int param = base + (_11580 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_11580 & 3]);\n    float3 org = _11549 * span;\n    int _11598 = rootLevel + 2;\n    for (int k = 0; (k < _11598) && (code > 0); k++)\n    {\n        float _11611 = span;\n        float _11612 = _11611 * 0.5;\n        span = _11612;\n        float3 _11614 = org;\n        float3 _11619 = step(_11614 + float3(_11612), rel);\n        org = _11614 + (_11619 * _11612);\n        int _11637 = int(((_11619.x + (2.0 * _11619.y)) + (4.0 * _11619.z)) + 0.5);\n        int param_1 = (base + code) + (_11637 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_11637 & 3]);\n    }\n    int _11654;\n    if (code < 0)\n    {\n        _11654 = -code;\n    }\n    else\n    {\n        _11654 = 0;\n    }\n    return _11654;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5663 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5666 = _5663.x;\n    float _5668 = _5663.z;\n    float2 e = float2(_5666, _5668);\n    if (_5663.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5668)) * ((_5666 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5666)) * ((_5668 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _11669 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11677 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11685 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _11689 = fast::max(_11669.w, 9.9999997473787516355514526367188e-05);\n    float3 _11697 = (fa_world_pos - _11669.xyz) / float3(_11689);\n    int _11704 = region + int(_11685.x + 0.5);\n    int param_3 = _11704;\n    float3 param_4 = _11697;\n    float3 param_5 = _11677.xyz;\n    int param_6 = int(_11677.w + 0.5);\n    int _11718 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_11718 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _11732 = _11697 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11736 = _11704 + _11718;\n    int param_7 = _11736;\n    float4 _11738 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _11742 = _11738.x < 0.0;\n    int _11745;\n    if (_11742)\n    {\n        _11745 = min(int(_11738.y + 0.5), 8);\n    }\n    else\n    {\n        _11745 = 1;\n    }\n    float _11759 = 0.3257350027561187744140625 * n.y;\n    float _11763 = 0.3257350027561187744140625 * n.z;\n    float _11767 = 0.3257350027561187744140625 * n.x;\n    float _11774 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11781 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11790 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11797 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11810 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11820 = 8 + int(_11685.w);\n    int _11832;\n    float _11966;\n    float _11979;\n    float _11993;\n    for (int i = 0; i < _11745; i++)\n    {\n        if (_11742)\n        {\n            int param_8 = (_11736 + 1) + (i / 4);\n            _11832 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _11832 = _11718;\n        }\n        int _11854 = _11704 + _11832;\n        int param_9 = _11854;\n        float4 _11856 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int _11861 = int(_11856.x + 0.5);\n        float _11865 = float(1 << _11861);\n        float3 spot = _11697;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11742)\n        {\n            float3 _11874 = spot;\n            float3 _11876 = _11856.yzw;\n            float3 _11883 = fast::clamp(_11874, _11876, _11876 + float3(3.0 * _11865));\n            float _11890 = 1.0 - (length(_11874 - _11883) / _11865);\n            within = _11890;\n            spot = _11883;\n            if (!(_11890 > 0.0))\n            {\n                continue;\n            }\n            float _11900 = 1.0 - within;\n            pull = within / fast::max(_11900 * _11900, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11689 * _11865;\n            info.x = float(_11861);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _11923 = _11856.yzw;\n        float3 _11927 = (spot - _11923) / float3(_11865);\n        float3 _11930 = floor(_11927);\n        float3 _11931 = fast::clamp(_11930, float3(0.0), float3(2.0));\n        float3 _11936 = fast::clamp(_11927 - _11931, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _11820; k++)\n        {\n            float _11952 = float(k & 1);\n            float _11956 = float((k >> 1) & 1);\n            float _11960 = float((k >> 2) & 1);\n            if (_11952 > 0.5)\n            {\n                _11966 = _11936.x;\n            }\n            else\n            {\n                _11966 = 1.0 - _11936.x;\n            }\n            if (_11956 > 0.5)\n            {\n                _11979 = _11936.y;\n            }\n            else\n            {\n                _11979 = 1.0 - _11936.y;\n            }\n            if (_11960 > 0.5)\n            {\n                _11993 = _11936.z;\n            }\n            else\n            {\n                _11993 = 1.0 - _11936.z;\n            }\n            float w = (_11966 * _11979) * _11993;\n            float3 _12007 = _11931 + float3(_11952, _11956, _11960);\n            int _12020 = int(((_12007.x + (4.0 * _12007.y)) + (16.0 * _12007.z)) + 0.5);\n            int param_10 = (_11854 + 1) + (_12020 / 4);\n            int _12034 = int(fa_light_texel(param_10, fa_light_tex, fa_shadow_smp)[_12020 & 3]);\n            if (_12034 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12034 < 0))\n            {\n                continue;\n            }\n            float2 _12061 = float2(float(_12034 % 102) * 10.0, 1024.0 + (float(_12034 / 102) * 11.0));\n            float2 param_11 = _12061 + float2(9.5, 10.5);\n            float3 _12080 = ((_11732 - (_11923 + (_12007 * _11865))) * _11689) - fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            float _12083 = length(_12080);\n            if (_12083 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _12092 = _12080 / float3(_12083);\n                float _12099 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12092, n)) * 0.5);\n                w *= (_12099 * _12099);\n                float3 param_12 = _12092;\n                float2 param_13 = (_12061 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                float4 _12116 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                float _12123 = fast::min(_12083 / _11685.y, 1.0);\n                float _12126 = _12116.x;\n                if (_12123 > _12126)\n                {\n                    float _12139 = fast::max(_12116.y - (_12126 * _12126), 0.0);\n                    float _12144 = _12123 - _12126;\n                    float _12153 = _12139 / fast::max(_12139 + (_12144 * _12144), 9.9999999600419720025001879548654e-13);\n                    w *= ((_12153 * _12153) * _12153);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _12061 + float2(0.5, 10.5);\n            float2 param_15 = _12061 + float2(1.5, 10.5);\n            float2 param_16 = _12061 + float2(2.5, 10.5);\n            float2 param_17 = _12061 + float2(3.5, 10.5);\n            float2 param_18 = _12061 + float2(4.5, 10.5);\n            float2 param_19 = _12061 + float2(5.5, 10.5);\n            float2 param_20 = _12061 + float2(6.5, 10.5);\n            float2 param_21 = _12061 + float2(7.5, 10.5);\n            float2 param_22 = _12061 + float2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11759)) + (fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas).xyz * _11763)) + (fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas).xyz * _11767)) + (fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas).xyz * _11774)) + (fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas).xyz * _11781)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _11790)) + (fa_gi_fetch(param_21, fa_env_smp, fa_probe_atlas).xyz * _11797)) + (fa_gi_fetch(param_22, fa_env_smp, fa_probe_atlas).xyz * _11810)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12261 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12261 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12261 / total));\n        weights += _12261;\n        if ((!_11742) || (_12261 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11930, float3(1.0)), 2.0);\n        }\n        if (_11742 && (_12261 > strongest))\n        {\n            strongest = _12261;\n            spacing = _11689 * _11865;\n            info.x = float(_11861);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _11685.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _12339 = int(_884.fa_gi_px.y + 0.5);\n    int _12344 = int(_884.fa_gi_px.z + 0.5);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    spvUnsafeArray<float, 8> spacings;\n    spvUnsafeArray<float4, 8> found;\n    for (int i = 0; (i < _12344) && (i < 8); i++)\n    {\n        int param = _12339;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12371 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        if (!(_12371.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12411 = j - 1;\n            found[j] = found[_12411];\n            spacings[j] = spacings[_12411];\n            at = _12411;\n        }\n        found[at] = _12371;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    float3 acc = float3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _12456 = left * found[k].w;\n        bool _12459 = !(left > 0.001000000047497451305389404296875);\n        bool _12466;\n        if (!_12459)\n        {\n            _12466 = !(_12456 > 0.0);\n        }\n        else\n        {\n            _12466 = _12459;\n        }\n        if (_12466)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12456);\n        left -= _12456;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6483 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6491 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6494 = int(_6483);\n    int _6497 = int(_6491);\n    float _6507 = _6491 - float(_6497);\n    int _6562 = (_6494 * 9) + _6497;\n    int _6582 = ((_6494 + 1) * 9) + _6497;\n    return mix(mix(_6558[_6562], _6558[_6562 + 1], _6507), mix(_6558[_6582], _6558[_6582 + 1], _6507), _6483 - float(_6494));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _14125 = false;\n    float _14126 = 1.0;\n    float _14127 = 1.0;\n    float _14128 = 1.0;\n    float _14129 = 0.0;\n    float _14130 = 0.0;\n    float _14131 = 0.0;\n    float _14132 = 0.0;\n    float _14134 = 1.0;\n    bool _14135 = false;\n    float3 _14136 = float3(0.0);\n    float _14137 = 1.0;\n    float _14138 = 1.0;\n    float _14139 = 1.0;\n    float _14140 = 0.0;\n    float _14141 = 0.0;\n    float3 _14142 = float3(1.0, 0.0, 0.0);\n    float3 _14143 = float3(0.0, 0.0, 1.0);\n    float _14144 = 1.0;\n    float _14145 = 1.0;\n    bool _14146 = false;\n    float _14147 = 0.0;\n    float3 _14148 = float3(1.0, 0.0, 0.0);\n    float _14149 = 0.0;\n    float _14150 = 0.0;\n    float3 _14151 = float3(1.0);\n    float _14152 = 0.0;\n    float _6641 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6645 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6650 = (_6641 != 1.0) || (_6645 != 1.5);\n    bool _6658;\n    if (!_6650)\n    {\n        _6658 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6658 = _6650;\n    }\n    if (_6658)\n    {\n        float _6666 = (_6645 - 1.0) / (_6645 + 1.0);\n        f0 = mix(fast::min(float3(_6666 * _6666) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6641, s.albedo, float3(metallic));\n        _14126 = mix(_6641, 1.0, metallic);\n        _14125 = true;\n    }\n    float _6693 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6693 > 0.0)\n    {\n        float _6701 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14129 = _6693;\n        _14130 = _6701;\n        float _6708 = _6701 * _6701;\n        _14131 = _6708;\n        _14132 = _6708 * _6708;\n        float _6720 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14134 = _6720;\n        _14127 = 1.0 - (_6693 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6720, 0.0, 1.0), 5.0))));\n        _14125 = true;\n    }\n    float3 _6739 = fast::max(s.sheen_color, float3(0.0));\n    float _6748 = fast::max(_6739.x, fast::max(_6739.y, _6739.z));\n    if (_6748 > 0.0)\n    {\n        float _6756 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14135 = true;\n        _14136 = _6739;\n        _14137 = _6756;\n        _14138 = _6756 * _6756;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6756;\n        float _6773 = fa_sheen_albedo(param, param_1);\n        _14140 = _6773;\n        _14139 = 1.0 - fast::min(_6748 * _6773, 1.0);\n        _14125 = true;\n    }\n    _14128 = _14127 * _14139;\n    float _6792 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6792 != 0.0)\n    {\n        float3 _6807 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6807;\n        if (dot(_6807, _6807) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6823 = t;\n        float3 _6824 = fast::normalize(_6823);\n        t = _6824;\n        float3 _6849 = fast::normalize((_6824 * cos(s.anisotropy_rotation)) + ((cross(n, _6824) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14142 = _6849;\n        _14143 = cross(n, _6849);\n        float _6859 = roughness * roughness;\n        float _6865 = mix(_6859, 1.0, _6792 * _6792);\n        bool _6867 = _6792 > 0.0;\n        _14144 = _6867 ? _6865 : _6859;\n        _14145 = _6867 ? _6859 : _6865;\n        _14141 = _6792;\n        _14125 = true;\n    }\n    float _6884 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6884 > 0.0)\n    {\n        float3 _6899 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6899;\n        if (dot(_6899, _6899) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6914 = t_1;\n        float3 _6915 = fast::normalize(_6914);\n        t_1 = _6915;\n        float3 _6924 = cross(n, _6915) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14148 = fast::normalize((t_1 * s.hair_flow.x) + (_6924 * s.hair_flow.y));\n        }\n        else\n        {\n            _14148 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6924 * sin(s.anisotropy_rotation)));\n        }\n        _14146 = true;\n        _14147 = _6884;\n        _14149 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _14150 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14151 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _14152 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6884;\n        _14125 = true;\n    }\n    return FaLayers{ short(_14125), _14126, _14127, _14128, _14129, _14130, _14131, _14132, i.world_normal, _14134, short(_14135), _14136, _14137, _14138, _14139, _14140, _14141, _14142, _14143, _14144, _14145, short(_14146), _14147, _14148, _14149, _14150, _14151, _14152 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _884, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_884.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5643 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5643;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _884)\n{\n    return 1.0 + (3.0 * fast::clamp(_884.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _884, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6295 = (1.0 - _884.fa_rpa_tile.w) - _884.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6300 = _884.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6295 > 0.0005000000237487256526947021484375)\n    {\n        if (_6300)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _884.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _884, fa_env_smp, fa_probe_atlas) * _6295;\n            }\n        }\n        else\n        {\n            amb = _884.fa_ambient.xyz * _6295;\n        }\n    }\n    bool _6350 = _884.fa_rpa_tile.w > 0.0;\n    if (_6350)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _884.fa_rpa_tile.xy;\n            float param_4 = _884.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _884, fa_env_smp, fa_probe_atlas) * _884.fa_rpa_tile.w);\n        }\n    }\n    bool _6381 = _884.fa_rpb_tile.w > 0.0;\n    if (_6381)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _884.fa_rpb_tile.xy;\n            float param_7 = _884.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _884, fa_env_smp, fa_probe_atlas) * _884.fa_rpb_tile.w);\n        }\n    }\n    if ((_6300 || _6350) || _6381)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_884);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10929 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10934 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10939 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10944 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10947 = _10944.z < 0.5;\n    bool _10955;\n    if (!_10947)\n    {\n        _10955 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10955 = _10947;\n    }\n    if (_10955)\n    {\n        return float3(0.0);\n    }\n    float _10962 = fast::max(_10929.w, 9.9999997473787516355514526367188e-05);\n    float3 _10965 = _10934.xyz;\n    float3 _10969 = _10929.xyz;\n    float3 _10973 = (fa_world_pos - _10969) / float3(_10962);\n    float3 _10982 = fast::min(_10973 + float3(0.5), (_10965 - float3(0.5)) - _10973);\n    float _10991 = fast::min(_10982.x, fast::min(_10982.y, _10982.z));\n    if (!(_10991 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11006 = _10965 - float3(1.0);\n    float3 _11007 = fast::clamp(_10973, float3(0.0), _11006);\n    float3 _11015 = fast::min(floor(_11007), fast::max(_10965 - float3(2.0), float3(0.0)));\n    float3 _11019 = _11007 - _11015;\n    float3 _11030 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10962));\n    int _11035 = int(_10939.y + 0.5);\n    float _11040 = 0.3257350027561187744140625 * n.y;\n    float _11044 = 0.3257350027561187744140625 * n.z;\n    float _11048 = 0.3257350027561187744140625 * n.x;\n    float _11055 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11062 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11071 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11078 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11091 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11098 = 8 + int(_10944.w);\n    float _11125;\n    float _11138;\n    float _11152;\n    for (int k = 0; k < _11098; k++)\n    {\n        float _11111 = float(k & 1);\n        float _11115 = float((k >> 1) & 1);\n        float _11119 = float((k >> 2) & 1);\n        if (_11111 > 0.5)\n        {\n            _11125 = _11019.x;\n        }\n        else\n        {\n            _11125 = 1.0 - _11019.x;\n        }\n        if (_11115 > 0.5)\n        {\n            _11138 = _11019.y;\n        }\n        else\n        {\n            _11138 = 1.0 - _11019.y;\n        }\n        if (_11119 > 0.5)\n        {\n            _11152 = _11019.z;\n        }\n        else\n        {\n            _11152 = 1.0 - _11019.z;\n        }\n        float _11162 = (_11125 * _11138) * _11152;\n        if (!(_11162 > 0.0))\n        {\n            continue;\n        }\n        float3 _11175 = fast::min(_11015 + float3(_11111, _11115, _11119), _11006);\n        int _11195 = int(((_10939.x + _11175.x) + (_10934.x * (_11175.y + (_10934.y * _11175.z)))) + 0.5);\n        float2 _11209 = float2(float(_11195 % _11035) * 10.0, 1024.0 + (float(_11195 / _11035) * 11.0));\n        float2 param_4 = _11209 + float2(9.5, 10.5);\n        float4 _11217 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11220 = _11217.y < 0.5;\n        bool _11229;\n        if (!_11220)\n        {\n            _11229 = _11217.x > _10944.y;\n        }\n        else\n        {\n            _11229 = _11220;\n        }\n        if (_11229)\n        {\n            continue;\n        }\n        float3 _11241 = _11030 - (_10969 + (_11175 * _10962));\n        float _11244 = length(_11241);\n        float3 _11250 = _11241 / float3(fast::max(_11244, 9.9999997473787516355514526367188e-05));\n        float _11260 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11250, n) + 1.0) * 0.5);\n        float w = _11162 * (_11260 * _11260);\n        float3 param_5 = _11250;\n        float2 param_6 = (_11209 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11279 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11286 = _11244 / fast::max(_10939.z, 9.9999997473787516355514526367188e-05);\n        float _11289 = _11279.x;\n        if (_11286 > _11289)\n        {\n            float _11302 = fast::max(_11279.y - (_11289 * _11289), 0.0);\n            float _11307 = _11286 - _11289;\n            float _11316 = _11302 / fast::max(_11302 + (_11307 * _11307), 9.9999999600419720025001879548654e-13);\n            w *= ((_11316 * _11316) * _11316);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11209 + float2(0.5, 10.5);\n        float2 param_8 = _11209 + float2(1.5, 10.5);\n        float2 param_9 = _11209 + float2(2.5, 10.5);\n        float2 param_10 = _11209 + float2(3.5, 10.5);\n        float2 param_11 = _11209 + float2(4.5, 10.5);\n        float2 param_12 = _11209 + float2(5.5, 10.5);\n        float2 param_13 = _11209 + float2(6.5, 10.5);\n        float2 param_14 = _11209 + float2(7.5, 10.5);\n        float2 param_15 = _11209 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11040)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11044)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11048)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11055)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11062)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11071)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11078)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11091)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_10991 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11440;\n    if (_884.fa_gi.z > 0.5)\n    {\n        _11440 = _10944.x;\n    }\n    else\n    {\n        _11440 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10939.w * _11440);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _11460 = _884.fa_stereo_px.x > 0.0;\n    bool _11468;\n    if (_11460)\n    {\n        _11468 = gl_FragCoord.x >= _884.fa_stereo_px.x;\n    }\n    else\n    {\n        _11468 = _11460;\n    }\n    float4 _11469;\n    if (_11468)\n    {\n        _11469 = _884.fa_camera_pos_r;\n    }\n    else\n    {\n        _11469 = _884.fa_camera_pos;\n    }\n    float3 _11481 = fast::normalize(_11469.xyz - fa_world_pos);\n    int _11486 = int(_884.fa_gi.x + 0.5);\n    int _11491 = int(_884.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11491) && (k < 8); k++)\n    {\n        int param = _11486 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11481;\n        float3 _11516 = fa_gi_grid(param, param_1, param_2, param_3, _884, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11521 = param_3 * left;\n        acc += (_11516 * _11521);\n        left -= _11521;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _12593 = 1.0 - fa_pv_cover;\n    float left = _12593;\n    if ((_884.fa_gi.y > 0.5) && (_12593 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12608 = fa_gi_light(param, param_1, param_2, _884, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _12608;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _884, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_884.fa_gi_px.x > 0.5)\n    {\n        float4 _12649 = float4(fa_world_pos, 1.0);\n        float2 _12668 = float2(dot(_884.fa_ct_vpx, _12649), dot(_884.fa_ct_vpy, _12649)) / float2(fast::max(dot(_884.fa_ct_vpw, _12649), 9.9999997473787516355514526367188e-05));\n        float _12677;\n        if (_884.fa_ct_a.y > 0.5)\n        {\n            _12677 = (_12668.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12677 = 0.5 - (_12668.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_12668.x * 0.5) + 0.5, _12677) * _884.fa_ct_a.zw), int2(0), int2(_884.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_884.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _884.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _884, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_884.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _884, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_884.fa_cl_info.x) + int(_884.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _884, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _884)\n{\n    return li * ((_884.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _884) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8471;\n    if (fa_lm.z > 0.5)\n    {\n        _8471 = 0.0;\n    }\n    else\n    {\n        _8471 = (1.0 - fast::clamp(_884.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8484 = _8471 < 1.0;\n    bool _8490;\n    if (_8484)\n    {\n        int param = li;\n        _8490 = fa_light_baked(param, _884, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _8490 = _8484;\n    }\n    return _8490 ? _8471 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _884) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _884);\n    float3 _8745 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8751;\n    if (fa_light_type(param_2, _884, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8751 = fast::normalize(_8745);\n    }\n    else\n    {\n        _8751 = fast::normalize(_8745 - world_pos);\n    }\n    float3 _8766;\n    if (dot(gn, _8751) < 0.0)\n    {\n        _8766 = -gn;\n    }\n    else\n    {\n        _8766 = gn;\n    }\n    return _8766;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1071 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1084 = (c - (ru * hx)) - p;\n        float3 _1090 = ru * (2.0 * hx);\n        float _1096 = fast::max(dot(_1090, _1090), 9.9999999392252902907785028219223e-09);\n        float _1100 = dot(_1084, _1090);\n        float t = fast::clamp((-_1100) / _1096, 0.0, 1.0);\n        if (_1071)\n        {\n            float _1115 = dot(r, _1090);\n            float _1121 = _1096 - (_1115 * _1115);\n            if (abs(_1121) > (9.9999997473787516355514526367188e-06 * _1096))\n            {\n                t = fast::clamp(((dot(r, _1084) * _1115) - _1100) / _1121, 0.0, 1.0);\n            }\n        }\n        return (p + _1084) + (_1090 * t);\n    }\n    float3 q = p;\n    float _1153 = dot(r, axis);\n    bool _1161;\n    if (_1071)\n    {\n        _1161 = abs(_1153) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1161 = _1071;\n    }\n    if (_1161)\n    {\n        float _1171 = dot(c - p, axis) / _1153;\n        if (_1171 > 0.0)\n        {\n            q = p + (r * _1171);\n        }\n    }\n    float3 _1184 = q - c;\n    float2 xy = float2(dot(_1184, ru), dot(_1184, uu));\n    if (shape > 0.5)\n    {\n        float _1199 = length(xy);\n        if (_1199 > hx)\n        {\n            xy *= (hx / _1199);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _758 = abs(d);\n    float _760 = _758.x;\n    float _762 = _758.y;\n    bool _763 = _760 >= _762;\n    bool _771;\n    if (_763)\n    {\n        _771 = _760 >= _758.z;\n    }\n    else\n    {\n        _771 = _763;\n    }\n    int _772;\n    if (_771)\n    {\n        _772 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _786;\n        if (_762 >= _758.z)\n        {\n            _786 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _786 = (d.z > 0.0) ? 4 : 5;\n        }\n        _772 = _786;\n    }\n    return _772;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _991 = dot(d, right);\n    float _995 = dot(d, up);\n    float _1006;\n    if (((_991 * _991) + (_995 * _995)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1006 = precise::atan2(_995, _991) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1006 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1006 - floor(_1006)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1237 = fa_light_base(param, _884);\n    bool _1241 = _884.fa_ambient.w > 4.5;\n    int param_1 = _1237;\n    float4 _1245 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1237 + 1;\n    float4 _1250 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1253 = _1250.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1264 = _1241 && (_1253 > 2.5);\n    fa_light_is_area = _1264;\n    bool _1266 = _1253 < 0.5;\n    float3 l;\n    if (_1266)\n    {\n        l = fast::normalize(_1245.xyz);\n        if (_1241)\n        {\n            int param_3 = _1237 + 6;\n            float4 _1280 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1280.z > 0.5)\n            {\n                int param_4 = _1237 + 4;\n                float4 _1290 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1237 + 5;\n                float4 _1295 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1280.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1290.xyz) * _1290.w, (-dot(world_pos, _1295.xyz)) * _1295.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1325 = _1245.xyz;\n        float3 _1327 = _1325 - world_pos;\n        float3 to_light = _1327;\n        float _1330 = length(_1327);\n        float reach = _1330;\n        bool front = true;\n        if (_1264)\n        {\n            int param_8 = _1237 + 7;\n            reach = fast::max(_1330 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1237 + 4;\n            float4 _1354 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1237 + 5;\n            float4 _1359 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1237 + 6;\n            float4 _1364 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1365 = _1364.w;\n            int param_12 = _1237 + 2;\n            float3 _1372 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1374 = _1365 > 1.5;\n            bool _1382;\n            if (!_1374)\n            {\n                _1382 = dot(_1372, to_light) < 0.0;\n            }\n            else\n            {\n                _1382 = _1374;\n            }\n            front = _1382;\n            float3 r = float3(0.0);\n            bool _1388 = _884.fa_stereo_px.x > 0.0;\n            bool _1399;\n            if (_1388)\n            {\n                _1399 = gl_FragCoord.x >= _884.fa_stereo_px.x;\n            }\n            else\n            {\n                _1399 = _1388;\n            }\n            float4 _1400;\n            if (_1399)\n            {\n                _1400 = _884.fa_camera_pos_r;\n            }\n            else\n            {\n                _1400 = _884.fa_camera_pos;\n            }\n            float3 _1413 = _1400.xyz - world_pos;\n            bool _1417 = dot(n, n) > 0.5;\n            bool _1425;\n            if (_1417)\n            {\n                _1425 = dot(_1413, _1413) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1425 = _1417;\n            }\n            if (_1425)\n            {\n                r = reflect(-fast::normalize(_1413), fast::normalize(n));\n            }\n            float3 param_13 = _1325;\n            float3 param_14 = _1372;\n            float3 param_15 = _1354.xyz;\n            float3 param_16 = _1359.xyz;\n            float param_17 = _1354.w;\n            float param_18 = _1359.w;\n            float param_19 = _1365;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1461 = length(to_light);\n        dist = _1461;\n        l = to_light / float3(fast::max(_1461, 9.9999997473787516355514526367188e-05));\n        float _1475 = reach / fast::max(_1245.w, 0.001000000047497451305389404296875);\n        float _1481 = fast::clamp(1.0 - (_1475 * _1475), 0.0, 1.0);\n        float _1483;\n        if (front)\n        {\n            _1483 = _1481 * _1481;\n        }\n        else\n        {\n            _1483 = 0.0;\n        }\n        atten = _1483;\n        bool _1494 = _1253 < 2.5;\n        if ((_1253 > 1.5) && _1494)\n        {\n            int param_22 = _1237 + 2;\n            float4 _1502 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1512 = _1502.w;\n            int param_23 = _1237 + 3;\n            float4 _1517 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1518 = _1517.x;\n            float cos_inner = _1518;\n            if (_1518 > 1.5)\n            {\n                cos_inner = mix(_1512, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1512, cos_inner, dot(-l, fast::normalize(_1502.xyz)));\n        }\n        if (_1241 && (_1253 < 1.5))\n        {\n            int param_24 = _1237 + 6;\n            float4 _1542 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1542.z > 0.5)\n            {\n                float3 _1550 = -to_light;\n                int param_25 = _1237 + 4;\n                int param_26 = _1237 + 5;\n                float3 _1564 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1568 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1577 = float3(dot(_1550, _1564), dot(_1550, _1568), dot(_1550, cross(_1564, _1568)));\n                float3 param_27 = _1577;\n                int _1581 = fa_cube_face(param_27);\n                int param_28 = _1581;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1608 = float2(dot(_1577, cross(param_29, param_30)), dot(_1577, param_30)) / float2(fast::max(dot(_1577, param_29), 9.9999997473787516355514526367188e-05));\n                int _1612 = _1581 / 3;\n                float2 param_31 = _1542.xy + (float2(float(_1581 - (_1612 * 3)), float(_1612)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1608.x), 0.5 - (0.5 * _1608.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1237 + 7;\n            float4 _1642 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1642.z > 0.5)\n            {\n                int param_34 = _1237 + 2;\n                int param_35 = _1237 + 4;\n                int param_36 = _1237 + 5;\n                float2 param_37 = _1642.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1241 && _1494)\n            {\n                int param_42 = _1237 + 6;\n                float4 _1689 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1237 + 7;\n                float4 _1694 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1697 = _1689.z > 0.5;\n                bool _1704;\n                if (!_1697)\n                {\n                    _1704 = _1694.z > 0.5;\n                }\n                else\n                {\n                    _1704 = _1697;\n                }\n                if (_1704)\n                {\n                    int param_44 = _1237 + 2;\n                    float4 _1711 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1715 = fast::normalize(_1711.xyz);\n                    int param_45 = _1237 + 4;\n                    float4 _1720 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1237 + 5;\n                    float4 _1725 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1697)\n                    {\n                        float3 _1733 = -to_light;\n                        float _1740 = _1711.w;\n                        float _1756 = 0.5 / fast::max(dot(_1733, _1715) * (sqrt(fast::max(1.0 - (_1740 * _1740), 0.0)) / fast::max(_1740, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1689.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1733, _1720.xyz) * _1756), 0.5 - (dot(_1733, _1725.xyz) * _1756));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1694.z > 0.5)\n                    {\n                        float2 param_49 = _1694.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1715;\n                        float3 param_52 = _1720.xyz;\n                        float3 param_53 = _1725.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14113 = _1250.xyz * atten;\n    if (_1241)\n    {\n        _14113 *= fa_light_tint;\n    }\n    int _1825;\n    if (_1266)\n    {\n        _1825 = 0;\n    }\n    else\n    {\n        _1825 = ((_1253 > 1.5) && (_1253 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _14113, atten, 1.0, dist, _1825 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2581)\n{\n    float _2569;\n    if (i == 0)\n    {\n        _2569 = _2581.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2587;\n        if (i == 1)\n        {\n            _2587 = _2581.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2595;\n            if (i == 2)\n            {\n                _2595 = _2581.fa_shadow_split.z;\n            }\n            else\n            {\n                _2595 = _2581.fa_shadow_split.w;\n            }\n            _2587 = _2595;\n        }\n        _2569 = _2587;\n    }\n    return _2569;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2581)\n{\n    int param = (int(_2581.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2581)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3038 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2581);\n    int _3041 = entry & 3;\n    float _3044;\n    if (_3041 == 0)\n    {\n        _3044 = _3038.x;\n    }\n    else\n    {\n        float _3052;\n        if (_3041 == 1)\n        {\n            _3052 = _3038.y;\n        }\n        else\n        {\n            float _3060;\n            if (_3041 == 2)\n            {\n                _3060 = _3038.z;\n            }\n            else\n            {\n                _3060 = _3038.w;\n            }\n            _3052 = _3060;\n        }\n        _3044 = _3052;\n    }\n    return _3044;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2581)\n{\n    float _3087 = 0.125 * exp2(float(level0));\n    float _3093 = exp2(float(got - level0));\n    float _3116 = _3087 * _3093;\n    return float4(_2581.fa_vsm_win[got].xy + (floor((page + floor(((_2581.fa_vsm_win[level0].xy - _2581.fa_vsm_win[got].xy) / float2(_3087)) + float2(0.5))) / float2(_3093)) * _3116), _3116, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2581)\n{\n    float _3135 = 0.125 * exp2(float(level0));\n    float2 _3144 = floor((at - _2581.fa_vsm_win[level0].xy) / float2(_3135));\n    float _3146 = _3144.x;\n    bool _3147 = _3146 < 0.0;\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3144.y < 0.0;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3146 >= 64.0;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3144.y >= 64.0;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3184 = (int2(_2581.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3144)) & int2(63);\n    int param = level0;\n    int param_1 = (_3184.y * 64) + _3184.x;\n    float _3196 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2581);\n    if (_3196 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3208 = (int(_3196 + 0.5) >> 14) & 15;\n    if (_3208 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3208;\n        float2 param_4 = _3144;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2581).xyz, _3196);\n    }\n    return float4(_2581.fa_vsm_win[level0].xy + (_3144 * _3135), _3135, _3196);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2581)\n{\n    int _3245 = int(found.w + 0.5);\n    int _3253 = (_3245 & 16383) - 1;\n    int _3259 = int(_2581.fa_vsm_az.w + 0.5);\n    float _3263 = found.z * 0.0078125;\n    float _3268;\n    if (_2581.fa_shadow_bias.y > 0.0)\n    {\n        _3268 = _2581.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3268 = found.z * 0.01171875;\n    }\n    float _3281 = _3268 * b.z;\n    int _3307 = _3253 / _3259;\n    float2 _3318 = float2(float(_3253 - (_3307 * _3259)), float(_3307)) * 136.0;\n    uv = ((_3318 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3281)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2581.fa_vsm_atlas.xy;\n    rect = float4((_3318 + float2(0.5)) / _2581.fa_vsm_atlas.xy, (_3318 + float2(135.5)) / _2581.fa_vsm_atlas.xy);\n    float _3352 = fast::max(_2581.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3357;\n    if (_2581.fa_shadow_bias.x > 0.0)\n    {\n        _3357 = _2581.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3357 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3281)) - _2581.fa_vsm_ax.w) * _2581.fa_vsm_ay.w, 0.0, 1.0) - ((_3357 * (1.0 + (0.5 * b.w))) / _3352), _3263, _3352, ((_3263 * fast::min(b.w, 3.0)) * 0.5) / _3352);\n    fa_vsm_fresh = float(_3245 >> 18);\n    return (_3245 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2581)\n{\n    float _2885 = fast::max(_2581.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2890 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2896 = sqrt(1.0 - (_2890 * _2890));\n    float _2904 = fast::min(_2896 / fast::max(_2890, 0.20000000298023223876953125), 4.0);\n    float _2909;\n    if (_2581.fa_shadow_bias.y > 0.0)\n    {\n        _2909 = _2581.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2909 = 1.5 * _2581.fa_shadow_info[ci].x;\n    }\n    float4 _2934 = _2581.fa_shadow_mat[ci] * float4(world + (n * (_2909 * _2896)), 1.0);\n    rect = _2581.fa_shadow_rect[ci];\n    uv = _2934.xy;\n    z = float4(0.0);\n    float _2942 = _2934.x;\n    bool _2945 = _2942 < rect.x;\n    bool _2954;\n    if (!_2945)\n    {\n        _2954 = _2942 > rect.z;\n    }\n    else\n    {\n        _2954 = _2945;\n    }\n    bool _2963;\n    if (!_2954)\n    {\n        _2963 = _2934.y < rect.y;\n    }\n    else\n    {\n        _2963 = _2954;\n    }\n    bool _2972;\n    if (!_2963)\n    {\n        _2972 = _2934.y > rect.w;\n    }\n    else\n    {\n        _2972 = _2963;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2934.z > 1.0;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return false;\n    }\n    float _2988;\n    if (_2581.fa_shadow_bias.x > 0.0)\n    {\n        _2988 = _2581.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2988 = 1.5 * _2581.fa_shadow_info[ci].x;\n    }\n    z = float4(_2934.z - ((_2988 * (1.0 + (0.5 * _2904))) / _2885), _2581.fa_shadow_info[ci].x, _2885, ((_2581.fa_shadow_info[ci].x * fast::min(_2904, 3.0)) * 0.5) / _2885);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2628 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2632;\n    if (conv.x < 0.5)\n    {\n        _2632 = _2628;\n    }\n    else\n    {\n        _2632 = (conv.y * conv.z) / (conv.z - (_2628 * (conv.z - conv.y)));\n    }\n    return _2632;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _884, thread float4& gl_FragCoord)\n{\n    float _2530;\n    if (gl_FragCoord.x >= _884.fa_stereo_px.x)\n    {\n        _2530 = _884.fa_stereo_px.x;\n    }\n    else\n    {\n        _2530 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2530, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _884, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2678 = fa_shadow_noise(_884, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2684 = float2(cos(_2678), sin(_2678));\n    float2 dir = _2684;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2693;\n        if (k < 0.0)\n        {\n            _2693 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2693 = k;\n        }\n        float _2716 = fast::clamp((_2693 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2734 = sqrt((float(i) + 0.5) * 0.0625) * _2716;\n            float2 param_3 = uv + (dir * (_2581.fa_shadow_bias.zw * _2734));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2748 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2748 < (zr - (_2734 * plane)))\n            {\n                sum += _2748;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2776 = sum / cnt;\n        float _2786;\n        if (k < 0.0)\n        {\n            _2786 = (-k) / fast::max(_2776, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2786 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2776, 0.0) * unit) * _2786) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2684;\n    }\n    float lit = 0.0;\n    int _2820 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2820; i_1++)\n    {\n        float _2839 = sqrt((float(i_1) + 0.5) / float(_2820)) * radius;\n        float2 param_7 = uv + (dir * (_2581.fa_shadow_bias.zw * _2839));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2839 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2820);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_shadow_tex)\n{\n    if (_884.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4341 = int(_2581.fa_shadow_cfg.x + 0.5);\n    if (_4341 < 1)\n    {\n        return 1.0;\n    }\n    bool _4350 = _2581.fa_shadow_lcfg.y > 0.5;\n    float _4360 = dot(world - _2581.fa_shadow_eye.xyz, _2581.fa_shadow_fwd.xyz);\n    float _4363;\n    if (_4350)\n    {\n        _4363 = _2581.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4341 - 1;\n        _4363 = fa_shadow_split_at(param, _2581);\n    }\n    if (_4360 > _4363)\n    {\n        return 1.0;\n    }\n    int _4385 = int(_2581.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4350)\n    {\n        int _4402 = int(_2581.fa_vsm_sel.w + 0.5);\n        float _4417 = log2(fast::max(((_2581.fa_vsm_sel.x * _4360) + _2581.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2581.fa_vsm_sel.z;\n        int _4422 = clamp(int(floor(_4417)), 0, _4402);\n        own = _4422;\n        if (((_2581.fa_shadow_cfg.y > 0.0) && (_4417 > 0.0)) && (_4422 < _4402))\n        {\n            t = fast::clamp((fract(_4417) - (1.0 - _2581.fa_shadow_cfg.y)) / _2581.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4447 = (_4385 == 2) && (own < _4402);\n        wide = _4447;\n        int _4449;\n        if (_4447)\n        {\n            _4449 = min((own + 2), _4402);\n        }\n        else\n        {\n            _4449 = own;\n        }\n        m = _4449;\n        end = _4402 + 1;\n        tries = _4402 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4465 = _4341 > 1;\n        bool _4472;\n        if (_4465)\n        {\n            _4472 = _4360 > _2581.fa_shadow_split.x;\n        }\n        else\n        {\n            _4472 = _4465;\n        }\n        if (_4472)\n        {\n            m = 1;\n        }\n        bool _4476 = _4341 > 2;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4360 > _2581.fa_shadow_split.y;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 2;\n        }\n        bool _4487 = _4341 > 3;\n        bool _4494;\n        if (_4487)\n        {\n            _4494 = _4360 > _2581.fa_shadow_split.z;\n        }\n        else\n        {\n            _4494 = _4487;\n        }\n        if (_4494)\n        {\n            m = 3;\n        }\n        int _4498 = min(_4341, 4);\n        end = _4498;\n        tries = _4498;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4350)\n    {\n        pa = float4(dot(world, _2581.fa_vsm_ax.xyz), dot(world, _2581.fa_vsm_ay.xyz), dot(n, _2581.fa_vsm_ax.xyz), dot(n, _2581.fa_vsm_ay.xyz));\n        float _4534 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4540 = sqrt(1.0 - (_4534 * _4534));\n        pb = float4(dot(world, _2581.fa_vsm_az.xyz), dot(n, _2581.fa_vsm_az.xyz), _4540, fast::min(_4540 / fast::max(_4534, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4633;\n    int _4704;\n    float _4732;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4350)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4587 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2581);\n            float _4589 = _4587.w;\n            bool _4590 = _4589 >= 0.0;\n            has = _4590;\n            none = (_4589 > (-1.5)) && (!_4590);\n            if (_4590)\n            {\n                float4 param_3 = _4587;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4610 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2581);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4610;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4626 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2581);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4626;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4633 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4633 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4385;\n            float param_25 = _2581.fa_shadow_cfg.w;\n            float param_26 = _4633;\n            float _4675 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _884, fa_shadow_smp, gl_FragCoord, _2581, fa_shadow_tex);\n            v = _4675;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4704 = end;\n            }\n            else\n            {\n                _4704 = m + 1;\n            }\n            m = _4704;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4350)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2581.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4732 = fa_shadow_split_at(param_27, _2581);\n                }\n                else\n                {\n                    _4732 = _2581.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4751 = _2581.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2581) - _4732, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4360 - (fa_shadow_split_at(param_29, _2581) - _4751)) / _4751, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4350)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4350)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4800 = fast::max(_2581.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2581.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4360 - (_2581.fa_shadow_split.x - _4800)) / _4800, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4821;\n        if ((found + 1) < _4341)\n        {\n            _4821 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4821 = 1.0;\n        }\n        s = mix(s, _4821, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4993 = _884.fa_ct_b.y > 0.5;\n    bool _4999;\n    if (_4993)\n    {\n        _4999 = _884.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4999 = _4993;\n    }\n    if (_4999)\n    {\n        float _5013 = dot(_884.fa_ct_fwd.xyz, fa_world_pos) + _884.fa_ct_fwd.w;\n        float4 _5021 = float4(fa_world_pos, 1.0);\n        float _5027 = dot(_884.fa_ct_vpw, _5021);\n        if (_5027 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5046 = float2(dot(_884.fa_ct_vpx, _5021), dot(_884.fa_ct_vpy, _5021)) / float2(_5027);\n            float _5051 = (_5046.x * 0.5) + 0.5;\n            float _5055;\n            if (_884.fa_ct_a.y > 0.5)\n            {\n                _5055 = (_5046.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5055 = 0.5 - (_5046.y * 0.5);\n            }\n            bool _5071 = _5051 >= 0.0;\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5051 < 1.0;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5055 >= 0.0;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            bool _5089;\n            if (_5083)\n            {\n                _5089 = _5055 < 1.0;\n            }\n            else\n            {\n                _5089 = _5083;\n            }\n            if (_5089)\n            {\n                float4 _5114 = fa_screen_tex.read(uint2(clamp(int2(float2(_5051, _5055) * _884.fa_ct_a.zw), int2(0), int2(_884.fa_ct_a.zw) - int2(1))), 0);\n                bool _5117 = _5114.w > 0.5;\n                bool _5133;\n                if (_5117)\n                {\n                    _5133 = abs(_5013 - _5114.x) <= (((0.00200000009499490261077880859375 * _5013) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5133 = _5117;\n                }\n                if (_5133)\n                {\n                    rt_hit = true;\n                    rt_vis = _5114.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5140 = !rt_hit;\n    bool _5147;\n    if (!_5140)\n    {\n        _5147 = _884.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5147 = _5140;\n    }\n    if (_5147)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5156 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _884, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2581, fa_shadow_tex);\n        sun = _5156;\n    }\n    if (rt_hit)\n    {\n        float _5163;\n        if (_884.fa_ct_b.z > 0.5)\n        {\n            _5163 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5163 = rt_vis;\n        }\n        return _5163;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5186 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5189 = _5186.w > 0.5;\n    bool _5199;\n    if (_5189)\n    {\n        _5199 = abs(d - _5186.x) <= tol;\n    }\n    else\n    {\n        _5199 = _5189;\n    }\n    if (_5199)\n    {\n        best = fast::min(best, mod(floor(_5186.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2581)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3416 = int(face.y + 0.5);\n    int _3427 = 32 >> _3416;\n    int _3430 = 32 >> ((want < _3416) ? _3416 : want);\n    int n = _3430;\n    float2 _3442 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3454 = int2(fast::clamp(floor(_3442 * float(_3430)), float2(0.0), float2(float(_3430 - 1))));\n    int2 page = _3454;\n    int _3472 = (((((_3427 * _3427) - (_3430 * _3430)) * 4) / 3) + (_3454.y * _3430)) + _3454.x;\n    int param = int(face.x + 0.5) + (_3472 >> 2);\n    float4 _3482 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3485 = _3472 & 3;\n    float _3489;\n    if (_3485 == 0)\n    {\n        _3489 = _3482.x;\n    }\n    else\n    {\n        float _3497;\n        if (_3485 == 1)\n        {\n            _3497 = _3482.y;\n        }\n        else\n        {\n            float _3505;\n            if (_3485 == 2)\n            {\n                _3505 = _3482.z;\n            }\n            else\n            {\n                _3505 = _3482.w;\n            }\n            _3497 = _3505;\n        }\n        _3489 = _3497;\n    }\n    if (_3489 < 0.5)\n    {\n        return -1;\n    }\n    int _3524 = int(_3489 + 0.5);\n    int _3528 = (_3524 >> 14) & 15;\n    int _3530 = 32 >> _3528;\n    n = _3530;\n    float _3533 = float(_3530);\n    page = int2(fast::clamp(floor(_3442 * _3533), float2(0.0), float2(float(_3530 - 1))));\n    int _3545 = (_3524 & 16383) - 1;\n    int _3550 = int(_2581.fa_vsm_az.w + 0.5);\n    float _3561 = ((2.0 * face.z) * q.z) / (_3533 * 128.0);\n    float _3566;\n    if (biases.y > 0.0)\n    {\n        _3566 = biases.y;\n    }\n    else\n    {\n        _3566 = 1.5 * _3561;\n    }\n    float3 _3580 = q + (dq * _3566);\n    float _3588 = _3580.z;\n    int _3608 = _3545 / _3550;\n    float2 _3618 = float2(float(_3545 - (_3608 * _3550)), float(_3608)) * 136.0;\n    uv = ((_3618 + float2(4.0)) + fast::clamp(((((_3580.xy / float2((2.0 * face.z) * fast::max(_3588, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2581.fa_vsm_atlas.xy;\n    rect = float4((_3618 + float2(0.5)) / _2581.fa_vsm_atlas.xy, (_3618 + float2(135.5)) / _2581.fa_vsm_atlas.xy);\n    float _3648;\n    if (biases.x > 0.0)\n    {\n        _3648 = biases.x;\n    }\n    else\n    {\n        _3648 = 1.5 * _3561;\n    }\n    z = float4(_3588 - (_3648 * (1.0 + (0.5 * biases.z))), _3561, (_3561 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3524 >> 18);\n    return _3528;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_shadow_tex)\n{\n    bool _3682 = _884.fa_pbr.z < 0.5;\n    bool _3689;\n    if (!_3682)\n    {\n        _3689 = _2581.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3689 = _3682;\n    }\n    if (_3689)\n    {\n        return 1.0;\n    }\n    int param = (int(_2581.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3702 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3703 = _3702.x;\n    if (_3703 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3712 = int(_3703 + 0.5);\n    int param_1 = _3712;\n    float4 _3716 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3712 + 1;\n    float4 _3721 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3724 = _3716.y;\n    if (_3724 > 0.0)\n    {\n        float _3741 = 1.0 - smoothstep(0.75 * _3724, _3724, length(world - _2581.fa_shadow_eye.xyz));\n        fade = _3741;\n        if (_3741 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3749 = _3716.x;\n    bool _3750 = _3749 > 2.5;\n    int face = 0;\n    bool _3754 = _3749 > 3.5;\n    bool _3766;\n    if (!_3754)\n    {\n        bool _3759 = !_3750;\n        bool _3765;\n        if (_3759)\n        {\n            _3765 = _3749 > 1.5;\n        }\n        else\n        {\n            _3765 = _3759;\n        }\n        _3766 = _3765;\n    }\n    else\n    {\n        _3766 = _3754;\n    }\n    if (_3766)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3780 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3786 = sqrt(1.0 - (_3780 * _3780));\n    int _3791 = int(_3716.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3750)\n    {\n        int param_4 = _3712 + 2;\n        float4 _3810 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3712 + 3) + face;\n        float4 _3817 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3817.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3828 = world - lpos;\n        float3 axis;\n        if (_3754)\n        {\n            int param_6 = face;\n            float3 param_7 = _3828;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3786;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3712 + 4;\n            float3 _3858 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3712 + 5;\n            float3 _3864 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3712 + 6;\n            float3 _3870 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3828, _3858), dot(_3828, _3864), dot(_3828, _3870));\n            float3 _3890 = float3(dot(n, _3858), dot(n, _3864), dot(n, _3870));\n            axis = _3890;\n            dq = _3890 * _3786;\n        }\n        planes = _3810.xy;\n        bool _3900 = q.z < _3810.x;\n        bool _3909;\n        if (!_3900)\n        {\n            _3909 = q.z > planes.y;\n        }\n        else\n        {\n            _3909 = _3900;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.x) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        bool _3935;\n        if (!_3922)\n        {\n            _3935 = abs(q.y) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3935 = _3922;\n        }\n        if (_3935)\n        {\n            return 1.0;\n        }\n        float _3942 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3721.xy, fast::min(sqrt(1.0 - (_3942 * _3942)) / fast::max(abs(dot(n, _3828)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3817.xy, _3810.w, 0.0);\n        int _4015 = clamp(int(floor(log2(fast::max(fast::max((_2581.fa_vsm_sel.x * dot(world - _2581.fa_shadow_eye.xyz, _2581.fa_shadow_fwd.xyz)) + _2581.fa_vsm_sel.y, 0.0) / fast::max(_3810.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3721.z)), int(_3817.z + 0.5), 5);\n        own = _4015;\n        bool _4020 = (_3791 == 2) && (_4015 < 5);\n        wide = _4020;\n        tries = _4020 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4029 = (_3712 + 2) + (face * 6);\n        int param_15 = _4029;\n        int param_16 = _4029 + 1;\n        int param_17 = _4029 + 3;\n        float4 _4043 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4029 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4029 + 5;\n        float4 _4052 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4064 = _4052.x * fast::max(dot(_4043, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4081 = fast::clamp(dot(n, _4043.xyz), -1.0, 1.0);\n        float _4100 = fast::min(sqrt(1.0 - (_4081 * _4081)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4043, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4103 = _3721.y;\n        float _4105;\n        if (_4103 > 0.0)\n        {\n            _4105 = _4103;\n        }\n        else\n        {\n            _4105 = 1.5 * _4064;\n        }\n        float4 _4125 = float4(world + (n * (_4105 * _3786)), 1.0);\n        float _4129 = dot(_4043, _4125);\n        if (_4129 < _4052.y)\n        {\n            return 1.0;\n        }\n        float2 _4146 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4125), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4125)) / float2(_4129);\n        uv = _4146;\n        bool _4151 = _4146.x < rect.x;\n        bool _4160;\n        if (!_4151)\n        {\n            _4160 = uv.x > rect.z;\n        }\n        else\n        {\n            _4160 = _4151;\n        }\n        bool _4169;\n        if (!_4160)\n        {\n            _4169 = uv.y < rect.y;\n        }\n        else\n        {\n            _4169 = _4160;\n        }\n        bool _4178;\n        if (!_4169)\n        {\n            _4178 = uv.y > rect.w;\n        }\n        else\n        {\n            _4178 = _4169;\n        }\n        if (_4178)\n        {\n            return 1.0;\n        }\n        float _4184 = _3721.x;\n        float _4186;\n        if (_4184 > 0.0)\n        {\n            _4186 = _4184;\n        }\n        else\n        {\n            _4186 = 1.5 * _4064;\n        }\n        z = float4(_4129 - (_4186 * (1.0 + (0.5 * _4100))), _4064, (_4064 * fast::min(_4100, 3.0)) * 0.5, 0.0);\n        planes = _4052.yz;\n    }\n    float s = -1.0;\n    int _4226;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4258;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3750)\n        {\n            if (wide)\n            {\n                _4226 = min((own + 2), 5);\n            }\n            else\n            {\n                _4226 = own;\n            }\n            int param_20 = _4226;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4247 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2581);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4247;\n            if (_4247 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4258 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4258 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3791;\n        float param_37 = _3716.w;\n        float param_38 = _4258;\n        float _4301 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _884, fa_shadow_smp, gl_FragCoord, _2581, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4301 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4301;\n        if (_3750)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4321;\n    if (s < 0.0)\n    {\n        _4321 = 1.0;\n    }\n    else\n    {\n        _4321 = mix(1.0, s, fade);\n    }\n    return _4321;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5219 = _884.fa_ct_b.w > 0.5;\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = _884.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    bool _5231;\n    if (_5225)\n    {\n        _5231 = _2581.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5231 = _5225;\n    }\n    if (_5231)\n    {\n        int param = (int(_2581.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5243 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5244 = _5243.z;\n        if (_5244 > 0.5)\n        {\n            traced = true;\n            float _5257 = dot(_884.fa_ct_fwd.xyz, world) + _884.fa_ct_fwd.w;\n            float _5263 = ((0.00200000009499490261077880859375 * _5257) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5269 = float4(world, 1.0);\n            float _5274 = dot(_884.fa_ct_vpw, _5269);\n            if (_5274 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5291 = float2(dot(_884.fa_ct_vpx, _5269), dot(_884.fa_ct_vpy, _5269)) / float2(_5274);\n                float _5296 = (_5291.x * 0.5) + 0.5;\n                float _5300;\n                if (_884.fa_ct_a.y > 0.5)\n                {\n                    _5300 = (_5291.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5300 = 0.5 - (_5291.y * 0.5);\n                }\n                bool _5316 = _5296 >= 0.0;\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5296 < 1.0;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5300 >= 0.0;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                bool _5334;\n                if (_5328)\n                {\n                    _5334 = _5300 < 1.0;\n                }\n                else\n                {\n                    _5334 = _5328;\n                }\n                if (_5334)\n                {\n                    int2 _5341 = int2(_884.fa_ct_a.zw);\n                    int2 _5352 = clamp(int2(float2(_5296, _5300) * _884.fa_ct_a.zw), int2(0), _5341 - int2(1));\n                    float _5356;\n                    if (_5244 < 1.5)\n                    {\n                        _5356 = 1.0;\n                    }\n                    else\n                    {\n                        _5356 = (_5244 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5371 = fa_screen_tex.read(uint2(_5352), 0);\n                    bool _5374 = _5371.w > 0.5;\n                    bool _5384;\n                    if (_5374)\n                    {\n                        _5384 = abs(_5257 - _5371.x) <= _5263;\n                    }\n                    else\n                    {\n                        _5384 = _5374;\n                    }\n                    if (_5384)\n                    {\n                        best = mod(floor(_5371.z / _5356), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5352 + int2(-1);\n                        int2 param_2 = _5341;\n                        float param_3 = _5257;\n                        float param_4 = _5263;\n                        float param_5 = _5356;\n                        float param_6 = best;\n                        float _5409 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5409;\n                        int2 param_7 = _5352 + int2(0, -1);\n                        int2 param_8 = _5341;\n                        float param_9 = _5257;\n                        float param_10 = _5263;\n                        float param_11 = _5356;\n                        float param_12 = _5409;\n                        float _5424 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5424;\n                        int2 param_13 = _5352 + int2(1, -1);\n                        int2 param_14 = _5341;\n                        float param_15 = _5257;\n                        float param_16 = _5263;\n                        float param_17 = _5356;\n                        float param_18 = _5424;\n                        float _5439 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5439;\n                        int2 param_19 = _5352 + int2(-1, 0);\n                        int2 param_20 = _5341;\n                        float param_21 = _5257;\n                        float param_22 = _5263;\n                        float param_23 = _5356;\n                        float param_24 = _5439;\n                        float _5454 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5454;\n                        int2 param_25 = _5352 + int2(1, 0);\n                        int2 param_26 = _5341;\n                        float param_27 = _5257;\n                        float param_28 = _5263;\n                        float param_29 = _5356;\n                        float param_30 = _5454;\n                        float _5469 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5469;\n                        int2 param_31 = _5352 + int2(-1, 1);\n                        int2 param_32 = _5341;\n                        float param_33 = _5257;\n                        float param_34 = _5263;\n                        float param_35 = _5356;\n                        float param_36 = _5469;\n                        float _5484 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5484;\n                        int2 param_37 = _5352 + int2(0, 1);\n                        int2 param_38 = _5341;\n                        float param_39 = _5257;\n                        float param_40 = _5263;\n                        float param_41 = _5356;\n                        float param_42 = _5484;\n                        float _5499 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5499;\n                        int2 param_43 = _5352 + int2(1);\n                        int2 param_44 = _5341;\n                        float param_45 = _5257;\n                        float param_46 = _5263;\n                        float param_47 = _5356;\n                        float param_48 = _5499;\n                        float _5514 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5514;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5517 = !traced;\n    bool _5524;\n    if (!_5517)\n    {\n        _5524 = _884.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5524 = _5517;\n    }\n    if (_5524)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5537 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _884, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2581, fa_shadow_tex);\n        m = _5537;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_screen_tex)\n{\n    bool _7669 = _884.fa_ct_a.x < 0.5;\n    bool _7676;\n    if (!_7669)\n    {\n        _7676 = _2581.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7676 = _7669;\n    }\n    if (_7676)\n    {\n        return 1.0;\n    }\n    int param = (int(_2581.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7689 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7690 = _7689.y;\n    float len = _7690;\n    if (_7690 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7700 = _884.fa_stereo_px.x > 0.0;\n    bool _7708;\n    if (_7700)\n    {\n        _7708 = gl_FragCoord.x >= _884.fa_stereo_px.x;\n    }\n    else\n    {\n        _7708 = _7700;\n    }\n    float4 _7709;\n    if (_7708)\n    {\n        _7709 = _884.fa_camera_pos_r;\n    }\n    else\n    {\n        _7709 = _884.fa_camera_pos;\n    }\n    float _7720 = length(world - _7709.xyz);\n    float _7729 = 1.0 - smoothstep(0.5 * _884.fa_ct_b.x, _884.fa_ct_b.x, _7720);\n    if (_7729 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7735 = len;\n    float _7738 = fast::min(_7735, 0.89999997615814208984375 * dist);\n    len = _7738;\n    float _7743 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7720);\n    float _7748 = _7743 + (0.5 * _7738);\n    float3 _7754 = world + (gn * _7743);\n    float _7756 = fa_shadow_noise(_884, gl_FragCoord);\n    float occ = 0.0;\n    float _7817;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7771 = (float(k) + _7756) * 0.083333335816860198974609375;\n        float3 _7779 = _7754 + (l * (_7771 * len));\n        float4 _7785 = float4(_7779, 1.0);\n        float _7790 = dot(_884.fa_ct_vpw, _7785);\n        if (_7790 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7808 = float2(dot(_884.fa_ct_vpx, _7785), dot(_884.fa_ct_vpy, _7785)) / float2(_7790);\n        float _7812 = _7808.x * 0.5;\n        float _7813 = _7812 + 0.5;\n        if (_884.fa_ct_a.y > 0.5)\n        {\n            _7817 = (_7808.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7817 = 0.5 - (_7808.y * 0.5);\n        }\n        bool _7833 = _7813 < 0.0;\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7813 >= 1.0;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7817 < 0.0;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7817 >= 1.0;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        if (_7854)\n        {\n            break;\n        }\n        float4 _7878 = fa_screen_tex.read(uint2(clamp(int2(float2(_7813, _7817) * _884.fa_ct_a.zw), int2(0), int2(_884.fa_ct_a.zw) - int2(1))), 0);\n        if (_7878.w < 0.5)\n        {\n            continue;\n        }\n        float _7896 = (dot(_884.fa_ct_fwd.xyz, _7779) + _884.fa_ct_fwd.w) - _7878.x;\n        if ((_7896 > _7743) && (_7896 < _7748))\n        {\n            occ = fast::max(occ, (1.0 - (_7771 * _7771)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7813, 0.5 - _7812), fast::min(_7817, 1.0 - _7817))));\n        }\n    }\n    return 1.0 - (occ * _7729);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2581, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8557 = fa_baked_keep(param, fa_pv_cover, _884, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8557 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _884, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8583 = fa_light_sample_n(param_2, param_3, param_4, _884, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14196 = _8583.color;\n    float _14197 = _8583.attenuation;\n    float _14198 = _8583.shadow;\n    bool _8587 = shadow_always || fa_light_is_area;\n    bool _8594;\n    if (!_8587)\n    {\n        _8594 = _2581.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8594 = _8587;\n    }\n    bool _8603;\n    if (!_8594)\n    {\n        _8603 = dot(seen, _8583.direction) > 0.0;\n    }\n    else\n    {\n        _8603 = _8594;\n    }\n    bool _8612;\n    if (!_8603)\n    {\n        _8612 = dot(coat, _8583.direction) > 0.0;\n    }\n    else\n    {\n        _8612 = _8603;\n    }\n    bool _8619;\n    if (_8612)\n    {\n        _8619 = _8583.type == 0;\n    }\n    else\n    {\n        _8619 = _8612;\n    }\n    if (_8619 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8583.direction;\n        float _8630 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _884, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2581, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14198 = _8630;\n        _14196 *= _8630;\n    }\n    else\n    {\n        bool _8645;\n        if (_8612)\n        {\n            _8645 = _8583.type != 0;\n        }\n        else\n        {\n            _8645 = _8612;\n        }\n        bool _8651;\n        if (_8645)\n        {\n            _8651 = _14197 > 0.0;\n        }\n        else\n        {\n            _8651 = _8645;\n        }\n        if (_8651)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _884);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8583.direction;\n            float _8670 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _884, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2581, fa_shadow_tex, fa_screen_tex);\n            _14198 = _8670;\n            _14196 *= _8670;\n        }\n    }\n    bool _8684;\n    if (_8612)\n    {\n        _8684 = _884.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8684 = _8612;\n    }\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = _14197 > 0.0;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    if (_8690)\n    {\n        float _8697;\n        if (_8583.type == 0)\n        {\n            _8697 = 1000000000.0;\n        }\n        else\n        {\n            _8697 = _8583._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8583.direction;\n        float param_18 = _8697;\n        float _8715 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _884, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2581, fa_screen_tex);\n        _14198 *= _8715;\n        _14196 *= _8715;\n    }\n    float _8728 = _14197;\n    float _8729 = _8728 * _8557;\n    _14197 = _8729;\n    float3 _8733 = _14196;\n    float3 _8734 = _8733 * _8557;\n    _14196 = _8734;\n    return LightSample{ _8583.direction, _8734, _8729, _14198, _8583._distance, _8583.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8805 = v - (n * dot(v, n));\n    float3 t = _8805;\n    float _8809 = dot(_8805, _8805);\n    float l2 = _8809;\n    if (_8809 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8819;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8819 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8819 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8819;\n        l2 = dot(_8819, _8819);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9206;\n    if ((j == 0) || (j == 7))\n    {\n        _9206 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9216;\n        if ((j == 3) || (j == 4))\n        {\n            _9216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9216 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9206 = _9216;\n    }\n    float _9237;\n    if ((j == 1) || (j == 2))\n    {\n        _9237 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9246;\n        if ((j == 5) || (j == 6))\n        {\n            _9246 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9246 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9237 = _9246;\n    }\n    return (pc + (ex * _9206)) + (ey * _9237);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8854 = dot(a, a);\n    float _8858 = dot(b, b);\n    if ((_8854 < 1.0000000195414813782625560981111e-24) || (_8858 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8872 = a * rsqrt(_8854);\n    float3 _8877 = b * rsqrt(_8858);\n    float _8881 = dot(_8872, _8877);\n    float _8884 = abs(_8881);\n    float g = (((((((((((0.0416471660137176513671875 * _8884) - 0.1924748718738555908203125) * _8884) + 0.4179156124591827392578125) * _8884) - 0.616057217121124267578125) * _8884) + 0.777722418308258056640625) * _8884) - 0.999542415142059326171875) * _8884) + 1.570791721343994140625;\n    if (_8881 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8881 * _8881), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8872, _8877) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8941 = a.z > 0.0;\n    bool _8945 = b.z > 0.0;\n    if (_8941 && _8945)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8941 != _8945)\n        {\n            float3 _8980 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8980.z = 0.0;\n            if (_8941)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8980;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8980;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8980;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8980;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9029 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9055 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9081 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9107 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9029;\n    float3 param_1 = _9055;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9055;\n    float3 param_7 = _9081;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9081;\n    float3 param_13 = _9107;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9107;\n    float3 param_19 = _9029;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9275 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9293;\n    for (int k = 0; k < (2 * _9275); k++)\n    {\n        bool _9290 = k >= _9275;\n        if (_9290)\n        {\n            _9293 = k - _9275;\n        }\n        else\n        {\n            _9293 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9275 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9339 = 2 * _9293;\n            int param_4 = _9339 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9339 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9339 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9290));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9387 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9290)\n        {\n            float2 _14520 = sum;\n            _14520.y = _14520.y + _9387;\n            sum = _14520;\n        }\n        else\n        {\n            float2 _14523 = sum;\n            _14523.x = _14523.x + _9387;\n            sum = _14523;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9411 = fa_light_base(param, _884);\n    int param_1 = _9411;\n    int param_2 = _9411 + 1;\n    int param_3 = _9411 + 2;\n    int param_4 = _9411 + 4;\n    float4 _9433 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9411 + 5;\n    float4 _9438 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9411 + 6;\n    float4 _9443 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9444 = _9443.w;\n    float3 _9449 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9451 = _9444 < 1.5;\n    bool _9458;\n    if (_9451)\n    {\n        _9458 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9449) >= 0.0;\n    }\n    else\n    {\n        _9458 = _9451;\n    }\n    if (_9458)\n    {\n        return float3(0.0);\n    }\n    bool _9467 = (_9444 > 0.5) && _9451;\n    float _9471 = _9467 ? 1.0539000034332275390625 : 1.0;\n    float3 _9474 = _9433.xyz;\n    float _9476 = _9433.w;\n    float3 _9482 = _9438.xyz;\n    float _9484 = _9438.w;\n    float3 up = _9482 * (_9484 * _9471);\n    float _9490;\n    if (_9467)\n    {\n        _9490 = (3.1415927410125732421875 * _9476) * _9476;\n    }\n    else\n    {\n        _9490 = (4.0 * _9476) * _9484;\n    }\n    if (_9444 > 1.5)\n    {\n        float3 _9516 = cross(_9474, -_9449);\n        float3 perp = _9516;\n        float _9520 = dot(_9516, _9516);\n        float3 _9523;\n        if (_9520 > 1.0000000133514319600180897396058e-10)\n        {\n            _9523 = perp * rsqrt(_9520);\n        }\n        else\n        {\n            _9523 = _9482;\n        }\n        perp = _9523;\n        up = _9523 * _9484;\n    }\n    float _9544 = fast::max(_9490, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9554 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9554;\n    float3 param_10 = n;\n    float3 param_11 = _9449;\n    float3 param_12 = _9554;\n    float3 param_13 = n;\n    float3 param_14 = _9474 * (_9476 * _9471);\n    float3 param_15 = _9554;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9585 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9585;\n    float2 param_21 = _9585 + float2(64.0, 0.0);\n    float4 _9595 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9444;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9607 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9607.x) + (((f0 * _9595.x) + ((float3(f90) - f0) * _9595.y)) * _9607.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9449, _9449)) + _9544) / _9544) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _884) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7280 = 1.0 / alpha;\n    return ((2.0 + _7280) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7280)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7315 = fast::max(dot(L.nc, l), 0.0);\n    float _7321 = fast::max(dot(L.nc, h), 0.0);\n    float _7330 = ((_7321 * _7321) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7330) * _7330)) * (0.5 / fast::max(mix((2.0 * _7315) * L.coat_ndv, _7315 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7315)) * _7315;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _884, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9644;\n    if (bool(L.sheen_on))\n    {\n        _9644 = L.sheen_scale;\n    }\n    else\n    {\n        _9644 = 1.0;\n    }\n    float3 result = base * (L.keep * _9644);\n    float3 _9657 = fast::normalize(l + v);\n    int param = li;\n    float3 _9668 = fa_light_rgb(param, _884, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9677 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9657), 0.0);\n        float param_3 = _9677;\n        float param_4 = ndv;\n        result += ((L.sheen * _9668) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9677)) * _9677) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9657;\n        float param_8 = fast::max(dot(v, _9657), 0.0);\n        result += (_9668 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7183 = tdh / at;\n    float _7187 = bdh / ab;\n    float _7199 = ((_7183 * _7183) + (_7187 * _7187)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7199) * _7199);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7383 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7387 = fast::max(_7383 * 0.25, 1.0);\n    float _7409 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7413 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7409) * powr(sqrt(fast::max(1.0 - (_7409 * _7409), 0.0)), _7383)) * (_7383 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7413) * powr(sqrt(fast::max(1.0 - (_7413 * _7413), 0.0)), _7387)) * (_7387 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7460 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7473 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7539 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7539) * _7539);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7473 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7460);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7473;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7473 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7460, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7460));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6447 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6450 = _6447.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6450 * _6450, exp2((-9.27999973297119140625) * ndv)) * _6450) + _6447.y)) + _6447.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5882 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5889 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5896 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5902 = dot(bx.xyz, d);\n    float _5906 = dot(by.xyz, d);\n    float _5910 = dot(bz.xyz, d);\n    float _5916;\n    if (_5902 > 9.9999999747524270787835121154785e-07)\n    {\n        _5916 = (1.0 - _5882) / _5902;\n    }\n    else\n    {\n        float _5930;\n        if (_5902 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5930 = ((-1.0) - _5882) / _5902;\n        }\n        else\n        {\n            _5930 = 1000000015047466219876688855040.0;\n        }\n        _5916 = _5930;\n    }\n    float tx = _5916;\n    float _5947;\n    if (_5906 > 9.9999999747524270787835121154785e-07)\n    {\n        _5947 = (1.0 - _5889) / _5906;\n    }\n    else\n    {\n        float _5960;\n        if (_5906 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5960 = ((-1.0) - _5889) / _5906;\n        }\n        else\n        {\n            _5960 = 1000000015047466219876688855040.0;\n        }\n        _5947 = _5960;\n    }\n    float ty = _5947;\n    float _5976;\n    if (_5910 > 9.9999999747524270787835121154785e-07)\n    {\n        _5976 = (1.0 - _5896) / _5910;\n    }\n    else\n    {\n        float _5989;\n        if (_5910 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5989 = ((-1.0) - _5896) / _5910;\n        }\n        else\n        {\n            _5989 = 1000000015047466219876688855040.0;\n        }\n        _5976 = _5989;\n    }\n    float _6001 = tx;\n    float _6004 = (_6001 > 0.0) ? _6001 : 1000000015047466219876688855040.0;\n    tx = _6004;\n    float _6005 = ty;\n    float _6008 = (_6005 > 0.0) ? _6005 : 1000000015047466219876688855040.0;\n    ty = _6008;\n    float _6018 = fast::min(_6004, fast::min(_6008, (_5976 > 0.0) ? _5976 : 1000000015047466219876688855040.0));\n    if (_6018 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6034 = (fa_world_pos + (d * _6018)) - posw.xyz;\n    float3 _6039;\n    if (dot(_6034, _6034) > 1.0000000133514319600180897396058e-10)\n    {\n        _6039 = fast::normalize(_6034);\n    }\n    else\n    {\n        _6039 = d;\n    }\n    return _6039;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5715;\n    if (lv == 0)\n    {\n        _5715 = 0.0;\n    }\n    else\n    {\n        _5715 = res + 2.0;\n    }\n    float _5725;\n    if (lv == 0)\n    {\n        _5725 = 0.0;\n    }\n    else\n    {\n        _5725 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5715, _5725)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5771;\n    if (res > 64.5)\n    {\n        _5771 = 5.0;\n    }\n    else\n    {\n        _5771 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5786 = fast::clamp(rough, 0.0, 1.0) * (_5771 - 1.0);\n    int _5793 = int(fast::min(floor(_5786), _5771 - 2.0));\n    float _5798 = _5786 - float(_5793);\n    float3 param = d;\n    float2 _5802 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5793;\n    float2 param_4 = _5802;\n    float3 _5812 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5798 < 0.00200000009499490261077880859375)\n    {\n        return _5812;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5793 + 1;\n    float2 param_8 = _5802;\n    return mix(_5812, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5798));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _884, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6065 = (1.0 - _884.fa_rpa_tile.w) - _884.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6069 = _6065 > 0.0005000000237487256526947021484375;\n    bool _6075;\n    if (_6069)\n    {\n        _6075 = _884.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6075 = _6069;\n    }\n    if (_6075)\n    {\n        float _6081 = rough * rough;\n        float _6110 = 0.60000002384185791015625 * _6081;\n        outc = mix(mix(_884.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_884.fa_env_horizon.xyz, _884.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6081)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6110, 0.0500000007450580596923828125 + _6110, d.y))), ((_884.fa_env_sky.xyz + _884.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6081 * 0.60000002384185791015625)) * _6065;\n    }\n    float4 _6174;\n    float4 _6195;\n    float4 _6209;\n    float4 _6223;\n    float4 _6237;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _884.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6065;\n        bool _6164;\n        if (_6069)\n        {\n            _6164 = _884.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6164 = _6069;\n        }\n        bool run = _6164;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6174 = _884.fa_rpa_tile;\n            }\n            else\n            {\n                _6174 = _884.fa_rpb_tile;\n            }\n            origin = _6174.xy;\n            res = _6174.z;\n            wgt = _6174.w;\n            run = _6174.w > 0.0;\n            if (t == 1)\n            {\n                _6195 = _884.fa_rpa_pos;\n            }\n            else\n            {\n                _6195 = _884.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6209 = _884.fa_rpa_bx;\n            }\n            else\n            {\n                _6209 = _884.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6223 = _884.fa_rpa_by;\n            }\n            else\n            {\n                _6223 = _884.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6237 = _884.fa_rpa_bz;\n            }\n            else\n            {\n                _6237 = _884.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6195;\n                float4 param_2 = _6209;\n                float4 param_3 = _6223;\n                float4 param_4 = _6237;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_884);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _884, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7003 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7003, _7003) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7003), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7031;\n            if (L.aniso >= 0.0)\n            {\n                _7031 = L.b;\n            }\n            else\n            {\n                _7031 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7031, v), _7031), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7062 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7062.x) + (float3(L.f90) * _7062.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7132 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7132.x) + _7132.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _884, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _884, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _12490 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12490 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _884, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12490);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _884)\n{\n    return fast::max(floor(_884.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _884)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _884).y;\n    }\n    return float2(_884.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _884, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7999 = fa_xm_size(param, _884);\n    int param_1 = k;\n    float2 _8003 = fa_xm_origin(param_1, _884);\n    float2 _8009 = (uv * _7999) - float2(0.5);\n    float2 _8012 = fract(_8009);\n    float2 _8015 = floor(_8009);\n    float2 param_2 = _7999;\n    float2 param_3 = _8003;\n    float2 param_4 = _8015;\n    float2 param_5 = _7999;\n    float2 param_6 = _8003;\n    float2 param_7 = _8015 + float2(1.0, 0.0);\n    float2 param_8 = _7999;\n    float2 param_9 = _8003;\n    float2 param_10 = _8015 + float2(0.0, 1.0);\n    float2 param_11 = _7999;\n    float2 param_12 = _8003;\n    float2 param_13 = _8015 + float2(1.0);\n    float3 _8057 = float3(_8012.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8057), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8057), float3(_8012.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _884, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8076 = fast::max(_884.fa_tr_b.w - 1.0, 0.0);\n    float _8080 = fast::clamp(lod, 0.0, _8076);\n    int _8084 = int(floor(_8080));\n    int param = _8084;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _884, fa_shadow_smp, fa_screen_tex);\n    float _8094 = float(_8084);\n    float _8095 = _8080 - _8094;\n    bool _8097 = _8095 > 0.001000000047497451305389404296875;\n    bool _8104;\n    if (_8097)\n    {\n        _8104 = _8094 < _8076;\n    }\n    else\n    {\n        _8104 = _8097;\n    }\n    if (_8104)\n    {\n        int param_2 = _8084 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _884, fa_shadow_smp, fa_screen_tex), float3(_8095));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _884, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8130 = fa_env_brdf(param, param_1);\n    float3 _8154 = ((float3(1.0) - fast::clamp((f0 * _8130.x) + (float3(f90) * _8130.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8154;\n    float _8160 = fast::max(s.thickness, 0.0);\n    bool _8165 = _8160 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8165)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8160);\n    }\n    bool _8190 = _884.fa_tr_a.w > 1.5;\n    bool _8196;\n    if (_8190)\n    {\n        _8196 = _884.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8196 = _8190;\n    }\n    bool _8203;\n    if (!_8196)\n    {\n        _8203 = _884.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8203 = _8196;\n    }\n    if (_8203)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8218 = float4(fa_world_pos, 1.0);\n    float _8223 = dot(_884.fa_ct_vpw, _8218);\n    float2 uv0 = float2(0.5);\n    if (_8223 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8241 = float2(dot(_884.fa_ct_vpx, _8218), dot(_884.fa_ct_vpy, _8218)) / float2(_8223);\n        float _8249;\n        if (_884.fa_ct_a.y > 0.5)\n        {\n            _8249 = (_8241.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8249 = 0.5 - (_8241.y * 0.5);\n        }\n        uv0 = float2((_8241.x * 0.5) + 0.5, _8249);\n    }\n    if (_884.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8270 = fa_xm_size(param_2, _884);\n        float2 _8278 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8270);\n        if (fa_screen_tex.read(uint2(int2(_8278)), 0).w > 0.5)\n        {\n            int _8298 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8321 = abs(dx) > _8298;\n                    bool _8329;\n                    if (!_8321)\n                    {\n                        _8329 = abs(dy) > _8298;\n                    }\n                    else\n                    {\n                        _8329 = _8321;\n                    }\n                    if (_8329)\n                    {\n                        continue;\n                    }\n                    float4 _8350 = fa_screen_tex.read(uint2(int2(fast::clamp(_8278 + float2(float(dx), float(dy)), float2(0.0), _8270 - float2(1.0)))), 0);\n                    if (_8350.w > 0.5)\n                    {\n                        acc += _8350.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8154 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8165)\n    {\n        float4 _8398 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8160), 1.0);\n        float _8403 = dot(_884.fa_ct_vpw, _8398);\n        uv = float2(0.5);\n        if (_8403 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8420 = float2(dot(_884.fa_ct_vpx, _8398), dot(_884.fa_ct_vpy, _8398)) / float2(_8403);\n            float _8428;\n            if (_884.fa_ct_a.y > 0.5)\n            {\n                _8428 = (_8420.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8428 = 0.5 - (_8420.y * 0.5);\n            }\n            uv = float2((_8420.x * 0.5) + 0.5, _8428);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_884.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _884, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2581)\n{\n    if (_2581.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2581.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4865 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4868;\n            if (_4865 == 0)\n            {\n                _4868 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4876;\n                if (_4865 == 1)\n                {\n                    _4876 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4884;\n                    if (_4865 == 2)\n                    {\n                        _4884 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4892;\n                        if (_4865 == 3)\n                        {\n                            _4892 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4892 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4865 == 4));\n                        }\n                        _4884 = _4892;\n                    }\n                    _4876 = _4884;\n                }\n                _4868 = _4876;\n            }\n            paint = mix(_4868, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4924 = int(_2581.fa_shadow_cfg.x + 0.5);\n    float _4934 = dot(world - _2581.fa_shadow_eye.xyz, _2581.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4937 = _4924 > 0;\n    bool _4946;\n    if (_4937)\n    {\n        int param = _4924 - 1;\n        _4946 = _4934 <= fa_shadow_split_at(param, _2581);\n    }\n    else\n    {\n        _4946 = _4937;\n    }\n    if (_4946)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4950 = _4924 > 1;\n        bool _4957;\n        if (_4950)\n        {\n            _4957 = _4934 > _2581.fa_shadow_split.x;\n        }\n        else\n        {\n            _4957 = _4950;\n        }\n        if (_4957)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4961 = _4924 > 2;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4934 > _2581.fa_shadow_split.y;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4972 = _4924 > 3;\n        bool _4979;\n        if (_4972)\n        {\n            _4979 = _4934 > _2581.fa_shadow_split.z;\n        }\n        else\n        {\n            _4979 = _4972;\n        }\n        if (_4979)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _884)\n{\n    if (_884.fa_gi_px.w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12542 = int(fa_pv_info.x + 0.5);\n    float3 _12546;\n    if (_12542 == 0)\n    {\n        _12546 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _12553;\n        if (_12542 == 1)\n        {\n            _12553 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _12553 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_12542 == 2));\n        }\n        _12546 = _12553;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12546 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9814 = int2(frag) & int2(3);\n    int _9817 = _9814.x;\n    int _9820 = _9814.y;\n    int _9821 = _9820 & 1;\n    int _9834 = _9820 >> 1;\n    return (float((4 * ((2 * ((_9817 & 1) ^ _9821)) + _9821)) + ((2 * ((_9817 >> 1) ^ _9834)) + _9834)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _884, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9857 = _884.fa_retro.z > 0.5;\n    if (_9857)\n    {\n        float3 param = c;\n        float3 _9862 = fa_linear_to_srgb(param);\n        c = _9862;\n    }\n    float _9867 = exp2(_884.fa_retro.x) - 1.0;\n    float _9872;\n    if (_884.fa_retro.y > 0.5)\n    {\n        float _9882;\n        if (gl_FragCoord.x >= _884.fa_stereo_px.x)\n        {\n            _9882 = _884.fa_stereo_px.x;\n        }\n        else\n        {\n            _9882 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9882, 0.0);\n        _9872 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9872 = 0.5;\n    }\n    c = floor((c * _9867) + float3(_9872)) / float3(_9867);\n    if (_9857)\n    {\n        float3 param_2 = c;\n        float3 _9912 = fa_srgb_to_linear(param_2);\n        c = _9912;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _884 [[buffer(1)]], constant fa_shadows& _2581 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> height [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13717 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13717 = -_13717;\n    }\n    float2 param = in.fa_uv;\n    float2 _12795 = fa_retro_uv(param, _884, gl_FragCoord);\n    bool _12802 = _884.fa_stereo_px.x > 0.0;\n    bool _12810;\n    if (_12802)\n    {\n        _12810 = gl_FragCoord.x >= _884.fa_stereo_px.x;\n    }\n    else\n    {\n        _12810 = _12802;\n    }\n    float4 _12811;\n    if (_12810)\n    {\n        _12811 = _884.fa_camera_pos_r;\n    }\n    else\n    {\n        _12811 = _884.fa_camera_pos;\n    }\n    float3 _12823 = fast::normalize(_12811.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _884, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13717, in.fa_world_tangent, _12795, in.fa_vertex_color, _12823, short(gl_FrontFacing) };\n    Surface _12831 = fa_standard_surface(param_2, _884, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13748 = _12831.albedo;\n    float _13749 = _12831.alpha;\n    float3 _13750 = _12831.normal;\n    float _13751 = _12831.metallic;\n    float _13752 = _12831.roughness;\n    float _13753 = _12831.occlusion;\n    float3 _13754 = _12831.emission;\n    float _13755 = _12831.clearcoat;\n    float _13756 = _12831.clearcoat_roughness;\n    float3 _13757 = _12831.sheen_color;\n    float _13758 = _12831.sheen_roughness;\n    float _13759 = _12831.anisotropy;\n    float _13760 = _12831.anisotropy_rotation;\n    float _13761 = _12831.specular;\n    float _13762 = _12831.ior;\n    float3 _13763 = _12831.specular_color;\n    float _13764 = _12831.transmission;\n    float _13765 = _12831.thickness;\n    float3 _13766 = _12831.attenuation_color;\n    float _13767 = _12831.attenuation_distance;\n    float _13768 = _12831.hair;\n    float _13769 = _12831.hair_shift;\n    float _13770 = _12831.hair_secondary_shift;\n    float3 _13771 = _12831.hair_secondary_color;\n    float _13772 = _12831.hair_wrap;\n    float2 _13773 = _12831.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13717, in.fa_world_tangent, _12795, in.fa_vertex_color, _12823, short(gl_FrontFacing) };\n    Surface param_4 = _12831;\n    surface(param_3, param_4, height, height_smp);\n    _13748 = param_4.albedo;\n    _13749 = param_4.alpha;\n    _13750 = param_4.normal;\n    _13751 = param_4.metallic;\n    _13752 = param_4.roughness;\n    _13753 = param_4.occlusion;\n    _13754 = param_4.emission;\n    _13755 = param_4.clearcoat;\n    _13756 = param_4.clearcoat_roughness;\n    _13757 = param_4.sheen_color;\n    _13758 = param_4.sheen_roughness;\n    _13759 = param_4.anisotropy;\n    _13760 = param_4.anisotropy_rotation;\n    _13761 = param_4.specular;\n    _13762 = param_4.ior;\n    _13763 = param_4.specular_color;\n    _13764 = param_4.transmission;\n    _13765 = param_4.thickness;\n    _13766 = param_4.attenuation_color;\n    _13767 = param_4.attenuation_distance;\n    _13768 = param_4.hair;\n    _13769 = param_4.hair_shift;\n    _13770 = param_4.hair_secondary_shift;\n    _13771 = param_4.hair_secondary_color;\n    _13772 = param_4.hair_wrap;\n    _13773 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13717;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _884, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13748 = param_7;\n    _13750 = param_8;\n    if (_884.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763, _13764, _13765, _13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773 };\n        float3 param_10 = _13717;\n        fa_apply_weather(param_9, param_10, fa_footprint, _884, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13748 = param_9.albedo;\n        _13749 = param_9.alpha;\n        _13750 = param_9.normal;\n        _13751 = param_9.metallic;\n        _13752 = param_9.roughness;\n        _13753 = param_9.occlusion;\n        _13754 = param_9.emission;\n        _13755 = param_9.clearcoat;\n        _13756 = param_9.clearcoat_roughness;\n        _13757 = param_9.sheen_color;\n        _13758 = param_9.sheen_roughness;\n        _13759 = param_9.anisotropy;\n        _13760 = param_9.anisotropy_rotation;\n        _13761 = param_9.specular;\n        _13762 = param_9.ior;\n        _13763 = param_9.specular_color;\n        _13764 = param_9.transmission;\n        _13765 = param_9.thickness;\n        _13766 = param_9.attenuation_color;\n        _13767 = param_9.attenuation_distance;\n        _13768 = param_9.hair;\n        _13769 = param_9.hair_shift;\n        _13770 = param_9.hair_secondary_shift;\n        _13771 = param_9.hair_secondary_color;\n        _13772 = param_9.hair_wrap;\n        _13773 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_884.fa_emissive.w > 0.5)\n    {\n        result = _13748;\n    }\n    else\n    {\n        float3 _12883 = fast::normalize(_13750);\n        bool _12889 = _884.fa_gi_px.z > 0.5;\n        bool _12895;\n        if (_12889)\n        {\n            _12895 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12895 = _12889;\n        }\n        if (_12895)\n        {\n            float3 param_11 = _12883;\n            float3 param_12 = _12823;\n            fa_pv_apply(param_11, param_12, fa_pv_light, fa_pv_cover, fa_pv_info, _884, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _12906 = fast::clamp(_13751, 0.0, 1.0);\n        float _12910 = fast::clamp(_13752, 0.0500000007450580596923828125, 1.0);\n        float _12914 = _12910 * _12910;\n        float _12918 = _12914 * _12914;\n        float _12923 = fast::max(dot(_12883, _12823), 9.9999997473787516355514526367188e-05);\n        float _12929 = 1.0 - _12906;\n        float _12930 = fast::clamp(_13764, 0.0, 1.0) * _12929;\n        float3 _12939 = (_13748 * _12929) * (1.0 - _12930);\n        float3 _12946 = mix(float3(0.039999999105930328369140625), _13748, float3(_12906));\n        float3 f0 = _12946;\n        SurfaceInput param_13 = SurfaceInput{ in.fa_world_pos, _13717, in.fa_world_tangent, _12795, in.fa_vertex_color, _12823, short(gl_FrontFacing) };\n        Surface param_14 = Surface{ _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763, _13764, _13765, _13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773 };\n        float3 param_15 = _12883;\n        float3 param_16 = _12823;\n        float param_17 = _12906;\n        float param_18 = _12910;\n        float3 param_19 = _12946;\n        FaLayers _12962 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _12883;\n        float3 lit = (fa_indirect_diffuse(param_20, fa_pv_light, fa_pv_cover, _884, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12939) * _13753;\n        if (_12962.on)\n        {\n            lit *= _12962.base_scale;\n        }\n        int _12984 = fa_cl_ndir + fa_cl_local;\n        float3 _13037;\n        float _13108;\n        for (int ln = 0; ln < _12984; ln++)\n        {\n            int param_21 = ln;\n            int _12997 = fa_cl_light(param_21, _884, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_22 = _12997;\n            if (fa_baked_keep(param_22, fa_pv_cover, _884, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _13717;\n            bool _13010 = _884.fa_leaf_a.x > 0.0;\n            bool _13017;\n            if (_13010)\n            {\n                int param_23 = _12997;\n                _13017 = fa_light_type(param_23, _884, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _13017 = _13010;\n            }\n            if (_13017)\n            {\n                int param_24 = _12997;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _13717;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26, _884, fa_light_tex, fa_shadow_smp);\n            }\n            bool _13036;\n            if (_12962.on)\n            {\n                _13036 = _12962.coat > 0.0;\n            }\n            else\n            {\n                _13036 = _12962.on;\n            }\n            if (_13036)\n            {\n                _13037 = _12962.nc;\n            }\n            else\n            {\n                _13037 = _12883;\n            }\n            bool _13057;\n            if (!_13010)\n            {\n                _13057 = _12962.on && _12962.hair_on;\n            }\n            else\n            {\n                _13057 = _13010;\n            }\n            int param_27 = _12997;\n            float3 param_28 = in.fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12883;\n            float3 param_31 = _13037;\n            bool param_32 = _13057;\n            LightSample _13072 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _884, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2581, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _13079 = dot(_12883, _13072.direction);\n            float _13080 = fast::max(_13079, 0.0);\n            float _13086 = _13072.attenuation * _13072.shadow;\n            float3 _13091 = fast::normalize(_13072.direction + _12823);\n            float _13096 = fast::max(dot(_12883, _13091), 0.0);\n            float _13101 = fast::max(dot(_12823, _13091), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12962.on)\n                {\n                    _13108 = _12962.f90;\n                }\n                else\n                {\n                    _13108 = 1.0;\n                }\n                int param_33 = _12997;\n                float3 param_34 = in.fa_world_pos;\n                float3 param_35 = _12883;\n                float3 param_36 = _12823;\n                float3 param_37 = _12939;\n                float3 param_38 = f0;\n                float param_39 = _13108;\n                float param_40 = _12910;\n                float param_41 = _12923;\n                float param_42 = _13086;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, _884, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_12962.on)\n                {\n                    FaLayers param_43 = _12962;\n                    float3 param_44 = area;\n                    int param_45 = _12997;\n                    float3 param_46 = _12883;\n                    float3 param_47 = _12823;\n                    float3 param_48 = _13072.direction;\n                    float param_49 = _12923;\n                    float param_50 = _13086;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, _884, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12962.on)\n                {\n                    FaLayers param_51 = _12962;\n                    float3 param_52 = _12939;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12883;\n                    float3 param_55 = _12823;\n                    float3 param_56 = _13072.direction;\n                    float3 param_57 = _13091;\n                    float param_58 = _13080;\n                    float param_59 = _12923;\n                    float param_60 = _13096;\n                    float param_61 = _13101;\n                    float param_62 = _12914;\n                    float param_63 = _12918;\n                    int param_64 = _12997;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64, _884, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _13086));\n                }\n                else\n                {\n                    float _13210 = ((_13096 * _13096) * (_12918 - 1.0)) + 1.0;\n                    int param_65 = _12997;\n                    lit += (((_12939 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _13101, 5.0))) * (((_12918 / ((3.1415927410125732421875 * _13210) * _13210)) * (0.5 / fast::max(mix((2.0 * _13080) * _12923, _13080 + _12923, _12914), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13080))) * (fa_light_rgb(param_65, _884, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_13080 * _13086));\n                }\n            }\n            if (_13010 && (!fa_light_is_area))\n            {\n                float _13278 = fast::clamp(-_13079, 0.0, 1.0);\n                if (_13278 > 0.0)\n                {\n                    int param_66 = _12997;\n                    lit += (((_12939 * _884.fa_leaf_b.xyz) * (fa_light_rgb(param_66, _884, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_13086 * _13278) * powr(fast::clamp(dot(_12823, -_13072.direction), 9.9999997473787516355514526367188e-05, 1.0), _884.fa_leaf_a.y)) * _884.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _12962;\n        float3 param_68 = _12883;\n        float3 param_69 = _12823;\n        float3 param_70 = f0;\n        float param_71 = _12910;\n        float param_72 = _13753;\n        float3 param_73 = _12883;\n        float param_74 = _12910;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72, _884, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_73, param_74, fa_pv_light, fa_pv_cover, _884, fa_env_smp, fa_probe_atlas));\n        if (_12930 > 0.0)\n        {\n            float _13345;\n            if (_12962.on)\n            {\n                _13345 = _12962.f90;\n            }\n            else\n            {\n                _13345 = 1.0;\n            }\n            float _13353;\n            if (_12962.on)\n            {\n                _13353 = _12962.base_scale;\n            }\n            else\n            {\n                _13353 = 1.0;\n            }\n            Surface param_75 = Surface{ _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763, _13764, _13765, _13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773 };\n            float3 param_76 = _12883;\n            float3 param_77 = _12823;\n            float param_78 = _12910;\n            float3 param_79 = f0;\n            float param_80 = _13345;\n            float param_81 = _13353;\n            float param_82 = _12930;\n            float param_83 = fa_tr_blend;\n            float3 _13377 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, _884, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_83;\n            lit += _13377;\n        }\n        result = lit;\n    }\n    float3 _13384 = result;\n    float3 _13385 = _13384 + _13754;\n    result = _13385;\n    float3 param_84 = _13385;\n    float3 param_85 = in.fa_world_pos;\n    float3 _13391 = fa_shadow_debug(param_84, param_85, fa_vsm_level, fa_vsm_fresh, _2581);\n    result = _13391;\n    float3 param_86 = _13391;\n    result = fa_pv_debug(param_86, fa_pv_cover, fa_pv_info, _884);\n    bool _13397 = _884.fa_fog.w > 0.0;\n    bool _13404;\n    if (!_13397)\n    {\n        _13404 = _884.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13404 = _13397;\n    }\n    if (_13404)\n    {\n        bool _13420;\n        if (_12802)\n        {\n            _13420 = gl_FragCoord.x >= _884.fa_stereo_px.x;\n        }\n        else\n        {\n            _13420 = _12802;\n        }\n        float4 _13421;\n        if (_13420)\n        {\n            _13421 = _884.fa_camera_pos_r;\n        }\n        else\n        {\n            _13421 = _884.fa_camera_pos;\n        }\n        float3 _13431 = in.fa_world_pos - _13421.xyz;\n        float _13437 = dot(_13431, _884.fa_fog_c.xyz);\n        bool _13441 = _884.fa_fog_c.w > 0.5;\n        float _13442;\n        if (_13441)\n        {\n            _13442 = _13437;\n        }\n        else\n        {\n            _13442 = length(_13431);\n        }\n        float _13454 = _13442 - _884.fa_fog_b.x;\n        if (_13454 > 0.0)\n        {\n            float _13463 = _884.fa_fog.w * _13454;\n            float tau = _13463 * _13463;\n            if (_884.fa_fog_b.y > 0.0)\n            {\n                float _13479;\n                if (_13441)\n                {\n                    _13479 = in.fa_world_pos.y - (_884.fa_fog_c.y * _13437);\n                }\n                else\n                {\n                    bool _13499;\n                    if (_12802)\n                    {\n                        _13499 = gl_FragCoord.x >= _884.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13499 = _12802;\n                    }\n                    float4 _13500;\n                    if (_13499)\n                    {\n                        _13500 = _884.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13500 = _884.fa_camera_pos;\n                    }\n                    _13479 = _13500.y;\n                }\n                float _13519 = mix(_13479, in.fa_world_pos.y, fast::clamp(_884.fa_fog_b.x / _13442, 0.0, 1.0));\n                float _13523 = in.fa_world_pos.y - _13519;\n                float _13528 = _13519 - _884.fa_fog_b.z;\n                float _13533 = in.fa_world_pos.y - _884.fa_fog_b.z;\n                bool _13536 = _13528 <= 0.0;\n                bool _13537 = !_13536;\n                bool _13543;\n                if (_13537)\n                {\n                    _13543 = _884.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13543 = _13536;\n                }\n                float _13544;\n                if (_13543)\n                {\n                    _13544 = _884.fa_fog_b.y;\n                }\n                else\n                {\n                    _13544 = _884.fa_fog_b.y * exp(-fast::min(_884.fa_fog_b.w * _13528, 80.0));\n                }\n                bool _13571;\n                if (_13537)\n                {\n                    _13571 = _884.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13571 = _13536;\n                }\n                float _13572;\n                if (_13571)\n                {\n                    _13572 = _884.fa_fog_b.y * _13528;\n                }\n                else\n                {\n                    _13572 = (_884.fa_fog_b.y * (1.0 - exp(-fast::min(_884.fa_fog_b.w * _13528, 80.0)))) / _884.fa_fog_b.w;\n                }\n                bool _13597 = _13533 <= 0.0;\n                bool _13604;\n                if (!_13597)\n                {\n                    _13604 = _884.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13604 = _13597;\n                }\n                float _13605;\n                if (_13604)\n                {\n                    _13605 = _884.fa_fog_b.y * _13533;\n                }\n                else\n                {\n                    _13605 = (_884.fa_fog_b.y * (1.0 - exp(-fast::min(_884.fa_fog_b.w * _13533, 80.0)))) / _884.fa_fog_b.w;\n                }\n                float _13632;\n                if (abs(_13523) < 0.001000000047497451305389404296875)\n                {\n                    _13632 = _13544;\n                }\n                else\n                {\n                    _13632 = (_13605 - _13572) / _13523;\n                }\n                tau += (_13454 * fast::max(_13632, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_884.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13442 - _884.fa_retro_b.x) / fast::max(_884.fa_retro_b.y - _884.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _884.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13685 = 1.0 - fa_tr_blend;\n        result /= float3(_13685);\n        _13749 *= _13685;\n    }\n    if (_884.fa_retro.x > 0.0)\n    {\n        float3 param_87 = result;\n        float3 _13702 = fa_retro_depth(param_87, _884, gl_FragCoord);\n        result = _13702;\n    }\n    out.fa_frag_color = float4(result, _13749);\n    return out;\n}\n\n",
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
            "inst_name": "_62",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_182",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _387)\n{\n    int _390 = int(_387.fa_skin_info.y);\n    return (_390 == (-2)) ? fa_anim_header : _390;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _387, thread uint& gl_VertexIndex)\n{\n    int _400 = fa_morph_header(fa_anim_header, _387);\n    if (_400 < 0)\n    {\n        return;\n    }\n    int param = _400;\n    float4 _409 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _415 = min(int(_409.x), 64);\n    int _419 = int(_409.y);\n    int _424 = max(int(_409.z), 1);\n    int _428 = int(_409.w);\n    int _431 = _428 & 1;\n    int _432 = 1 + _431;\n    int _436 = _432 + ((_428 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _419)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _475;\n    for (int i = 0; i < _415; i++)\n    {\n        int param_1 = (_400 + 1) + (i >> 1);\n        float4 _470 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _475 = _470.xy;\n        }\n        else\n        {\n            _475 = _470.zw;\n        }\n        int _493 = ((int(_475.x) * _419) + int(gl_VertexIndex)) * _436;\n        int param_2 = _493;\n        int param_3 = _424;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _475.y);\n        if (shading)\n        {\n            if (_431 != 0)\n            {\n                int param_4 = _493 + 1;\n                int param_5 = _424;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _475.y);\n            }\n            if ((_428 & 2) != 0)\n            {\n                int param_6 = _493 + _432;\n                int param_7 = _424;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _475.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _552 = tangent;\n    float3 _554 = _552.xyz + dt;\n    tangent.x = _554.x;\n    tangent.y = _554.y;\n    tangent.z = _554.z;\n    bool _568;\n    if (shading)\n    {\n        _568 = int(_387.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _568 = shading;\n    }\n    if (_568)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_428 & 2) != 0)\n        {\n            float4 _584 = tangent;\n            float4 _586 = tangent;\n            float4 _591 = tangent;\n            float3 _593 = _591.xyz * rsqrt(fast::max(dot(_584.xyz, _586.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _593.x;\n            tangent.y = _593.y;\n            tangent.z = _593.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _387, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _387, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98)\n{\n    float3 _278 = cross(model[1].xyz, model[2].xyz);\n    float _282 = (dot(model[0].xyz, _278) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_278 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _282, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _282), texcoord0 * _98.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _243)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _243.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex)\n{\n    bool _106 = _98.fa_stereo.x > 0.5;\n    bool _116;\n    if (_106)\n    {\n        _116 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98.fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98.fa_view_proj;\n    }\n    return _118;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _98)\n{\n    bool _135 = _98.fa_retro.x > 0.0;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98.fa_retro.x * _98.fa_retro.y, _98.fa_retro.x) * 0.5;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / float2(_159)) * _155) + float2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _98)\n{\n    float2 _183;\n    if (_98.fa_retro.z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _243, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _625 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _98);\n    float2 _814 = _625.uv;\n    VertexData param_6 = _625;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _243);\n    _814 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _654 = fa_view_proj_eye(_98, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _654;\n    float4 param_7 = _654;\n    float4 _657 = fa_retro_snap(param_7, _98);\n    clip = _657;\n    float2 param_8 = _814;\n    float4 param_9 = _657;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _98);\n    float inside = 1.0;\n    if (_98.fa_stereo.x > 0.5)\n    {\n        float _676 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _844 = clip;\n        inside = _844.w + (_676 * _844.x);\n        _844.x = (0.5 * _844.x) + ((0.5 * _676) * _844.w);\n        clip = _844;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _98 [[buffer(0)]], constant fa_skin& _387 [[buffer(3)]], constant fa_material_vs& _243 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _387, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _98, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _243, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_94",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_212",
            "msl_buffer_n": 4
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
            "inst_name": "_884",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _365 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _365) & 65535u);\n    return float((weights[i >> 1] >> _365) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _399)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_399.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _412 = int(_399.fa_skin_layout.x);\n    if (_412 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _429 = as_type<float>(weights[i]);\n            int _442 = base + ((int(joints[i]) + ((_429 < 0.0) ? 256 : 0)) * 3);\n            float _445 = abs(_429);\n            int param = _442;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _445);\n            int param_1 = _442 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _445);\n            int param_2 = _442 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _445);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _412)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _496 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_496 == 0.0)\n            {\n                break;\n            }\n            int _507 = base + (param_6 * 3);\n            total += _496;\n            int param_7 = _507;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _496);\n            int param_8 = _507 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _496);\n            int param_9 = _507 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _496);\n        }\n        if ((_412 < 8) && (total > 0.0))\n        {\n            float4 _545 = float4(total);\n            r0 /= _545;\n            r1 /= _545;\n            r2 /= _545;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _233)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _233.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _96 = _89.fa_stereo.x > 0.5;\n    bool _106;\n    if (_96)\n    {\n        _106 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89.fa_view_proj;\n    }\n    return _108;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _125 = _89.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _173;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _233, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _619 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float2 _803 = _619.uv;\n    VertexData param_6 = _619;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _233);\n    _803 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _648 = fa_view_proj_eye(_89, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _648;\n    float4 param_7 = _648;\n    float4 _651 = fa_retro_snap(param_7, _89);\n    clip = _651;\n    float2 param_8 = _803;\n    float4 param_9 = _651;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    float inside = 1.0;\n    if (_89.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _837 = clip;\n        inside = _837.w + (_670 * _837.x);\n        _837.x = (0.5 * _837.x) + ((0.5 * _670) * _837.w);\n        clip = _837;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _399 [[buffer(3)]], constant fa_material_vs& _233 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _764 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _399);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _764;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _233, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_84",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_201",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _424)\n{\n    int _649 = int(_424.fa_skin_info.y);\n    return (_649 == (-2)) ? fa_anim_header : _649;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _659 = fa_morph_header(fa_anim_header, _424);\n    if (_659 < 0)\n    {\n        return;\n    }\n    int param = _659;\n    float4 _668 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _674 = min(int(_668.x), 64);\n    int _678 = int(_668.y);\n    int _683 = max(int(_668.z), 1);\n    int _687 = int(_668.w);\n    int _690 = _687 & 1;\n    int _691 = 1 + _690;\n    int _695 = _691 + ((_687 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _678)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _734;\n    for (int i = 0; i < _674; i++)\n    {\n        int param_1 = (_659 + 1) + (i >> 1);\n        float4 _729 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _734 = _729.xy;\n        }\n        else\n        {\n            _734 = _729.zw;\n        }\n        int _752 = ((int(_734.x) * _678) + int(gl_VertexIndex)) * _695;\n        int param_2 = _752;\n        int param_3 = _683;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _734.y);\n        if (shading)\n        {\n            if (_690 != 0)\n            {\n                int param_4 = _752 + 1;\n                int param_5 = _683;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _734.y);\n            }\n            if ((_687 & 2) != 0)\n            {\n                int param_6 = _752 + _691;\n                int param_7 = _683;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _734.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _811 = tangent;\n    float3 _813 = _811.xyz + dt;\n    tangent.x = _813.x;\n    tangent.y = _813.y;\n    tangent.z = _813.z;\n    bool _827;\n    if (shading)\n    {\n        _827 = int(_424.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _827 = shading;\n    }\n    if (_827)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_687 & 2) != 0)\n        {\n            float4 _843 = tangent;\n            float4 _845 = tangent;\n            float4 _850 = tangent;\n            float3 _852 = _850.xyz * rsqrt(fast::max(dot(_843.xyz, _845.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _852.x;\n            tangent.y = _852.y;\n            tangent.z = _852.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _424, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _390 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _390) & 65535u);\n    return float((weights[i >> 1] >> _390) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_424.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _437 = int(_424.fa_skin_layout.x);\n    if (_437 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _454 = as_type<float>(weights[i]);\n            int _467 = base + ((int(joints[i]) + ((_454 < 0.0) ? 256 : 0)) * 3);\n            float _470 = abs(_454);\n            int param = _467;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _470);\n            int param_1 = _467 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _470);\n            int param_2 = _467 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _470);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _437)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _521 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_521 == 0.0)\n            {\n                break;\n            }\n            int _532 = base + (param_6 * 3);\n            total += _521;\n            int param_7 = _532;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _521);\n            int param_8 = _532 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _521);\n            int param_9 = _532 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _521);\n        }\n        if ((_437 < 8) && (total > 0.0))\n        {\n            float4 _570 = float4(total);\n            r0 /= _570;\n            r1 /= _570;\n            r2 /= _570;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114)\n{\n    float3 _293 = cross(model[1].xyz, model[2].xyz);\n    float _297 = (dot(model[0].xyz, _293) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_293 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _297, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _297), texcoord0 * _114.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _258)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _258.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex)\n{\n    bool _121 = _114.fa_stereo.x > 0.5;\n    bool _131;\n    if (_121)\n    {\n        _131 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114.fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114.fa_view_proj;\n    }\n    return _133;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _114)\n{\n    bool _150 = _114.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114.fa_retro.x * _114.fa_retro.y, _114.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _114)\n{\n    float2 _198;\n    if (_114.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _258, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _884 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _114);\n    float2 _1083 = _884.uv;\n    VertexData param_6 = _884;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _258);\n    _1083 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _913 = fa_view_proj_eye(_114, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _913;\n    float4 param_7 = _913;\n    float4 _916 = fa_retro_snap(param_7, _114);\n    clip = _916;\n    float2 param_8 = _1083;\n    float4 param_9 = _916;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _114);\n    float inside = 1.0;\n    if (_114.fa_stereo.x > 0.5)\n    {\n        float _935 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1125 = clip;\n        inside = _1125.w + (_935 * _1125.x);\n        _1125.x = (0.5 * _1125.x) + ((0.5 * _935) * _1125.w);\n        clip = _1125;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _114 [[buffer(0)]], constant fa_skin& _424 [[buffer(3)]], constant fa_material_vs& _258 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _424, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1049 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _424);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1049;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _114, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _258, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_227",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_395",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _83)\n{\n    return _83.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _83)\n{\n    float3 _269 = cross(model[1].xyz, model[2].xyz);\n    float _273 = (dot(model[0].xyz, _269) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_269 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _273, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _273), texcoord0 * _83.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _234)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _234.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex)\n{\n    bool _92 = _83.fa_stereo.x > 0.5;\n    bool _102;\n    if (_92)\n    {\n        _102 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83.fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83.fa_view_proj;\n    }\n    return _104;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _83)\n{\n    bool _120 = _83.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83.fa_retro.x * _83.fa_retro.y, _83.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _83)\n{\n    float2 _168;\n    if (_83.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _234, constant fa_vel_params& _400, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _404;\n    if (has_prev)\n    {\n        _404 = _400.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _404 = has_prev;\n    }\n    fa_vtime = fa_time_now(_83);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _419 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _83);\n    float3 _671 = _419.world_pos;\n    float2 _674 = _419.uv;\n    VertexData param_6 = _419;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _234);\n    _671 = param_6.world_pos;\n    _674 = param_6.uv;\n    float4 _433 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _451 = fa_view_proj_eye(_83, gl_InstanceIndex) * _433;\n    float4 clip = _451;\n    float4 param_7 = _451;\n    float4 _457 = fa_retro_snap(param_7, _83);\n    clip = _457;\n    float2 param_8 = _674;\n    float4 param_9 = _457;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _83);\n    fa_pre_depth = -(_83.fa_light_vp * float4(_671, 1.0)).z;\n    fa_pre_r0 = float3(_83.fa_light_vp[0].x, _83.fa_light_vp[1].x, _83.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83.fa_light_vp[0].y, _83.fa_light_vp[1].y, _83.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83.fa_light_vp[0].z, _83.fa_light_vp[1].z, _83.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_404)\n    {\n        fa_vtime.x = _400.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _83);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _234);\n        fa_vel_cur = float3((_400.fa_vel_vp * _433).xyw);\n        fa_vel_prev = float3((_400.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _83 [[buffer(0)]], constant fa_vel_params& _400 [[buffer(2)]], constant fa_material_vs& _234 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _83, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _234, _400, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _225, thread float4& gl_FragCoord)\n{\n    float2 _231;\n    if (_225.fa_retro_b.z > 0.5)\n    {\n        _231 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _231 = uv;\n    }\n    return _231;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _209 = fa_linear_to_srgb(param);\n        c = _209;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _217 = fa_srgb_to_linear(param_1);\n            c = _217;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _72;\n    if (bool(i.front_facing))\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = fast::normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = fast::normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (bool(i.front_facing))\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _225, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_225.fa_env_horizon.w));\n    float param = _225.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _277 = fa_tex_fix(param_2, param_3);\n    float4 _991 = base_t;\n    _991.x = _277.x;\n    _991.y = _277.y;\n    _991.z = _277.z;\n    base_t = _991;\n    float4 _293 = (_991 * _225.fa_base_color) * i.vertex_color;\n    float3 _934 = i.world_normal;\n    float2 _957 = float2(0.0);\n    if (_225.fa_maps.z > 0.5)\n    {\n        float param_4 = _225.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_225.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _331 = fa_tex_fix(param_6, param_7);\n        float3 m = (_331 * 2.0) - float3(1.0);\n        bool _339 = _225.fa_layers_f.w > 0.5;\n        bool _346;\n        if (_339)\n        {\n            _346 = _225.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _346 = _339;\n        }\n        if (_346)\n        {\n            _957 = m.xy;\n        }\n        else\n        {\n            float3 _355 = m;\n            float2 _357 = _355.xy * _225.fa_maps.x;\n            float3 _999 = _355;\n            _999.x = _357.x;\n            _999.y = _357.y;\n            m = _999;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _999;\n            _934 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_225.fa_env_horizon.w));\n    float param_10 = _225.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _388 = fa_tex_fix(param_12, param_13);\n    float4 _1002 = mrt;\n    _1002.x = _388.x;\n    _1002.y = _388.y;\n    _1002.z = _388.z;\n    mrt = _1002;\n    float4 _420 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_225.fa_env_horizon.w));\n    float param_14 = _225.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _420.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _432 = fa_tex_fix(param_16, param_17);\n    float param_18 = _225.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_225.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _464 = fa_tex_fix(param_20, param_21);\n    float _939 = _225.fa_layers_a.x;\n    float _940 = _225.fa_layers_a.y;\n    float _943 = _225.fa_layers_a.z;\n    float _942 = _225.fa_layers_b.w;\n    float _945 = _225.fa_layers_c.x;\n    if (_225.fa_layers_c.z > 0.5)\n    {\n        if (mod(_225.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _939 *= _432.y;\n            _940 *= _432.z;\n            _942 *= _420.w;\n        }\n        if (_225.fa_layers_c.z > 1.5)\n        {\n            _943 *= mrt.x;\n            _945 *= mrt.w;\n        }\n    }\n    return Surface{ _293.xyz, _293.w, _934, fast::clamp(_225.fa_pbr.x * _388.z, 0.0, 1.0), fast::clamp(_225.fa_pbr.y * _388.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_225.fa_maps.y * (_432.x - 1.0)), _225.fa_emissive.xyz + (_225.fa_model_emissive.xyz * _464), _939, _940, _225.fa_layers_b.xyz, _942, _943, _225.fa_layers_a.w, _945, _225.fa_layers_c.y, _225.fa_layers_d.xyz, _225.fa_tr_a.x, _225.fa_tr_a.y, _225.fa_tr_b.xyz, _225.fa_tr_a.z, _225.fa_layers_e.x, _225.fa_layers_e.y, _225.fa_layers_e.z, _225.fa_layers_f.xyz, _225.fa_layers_e.w, _957 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _225 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> height [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler height_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _805 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _805 = -_805;\n    }\n    float2 param = in.fa_uv;\n    float2 _634 = fa_retro_uv(param, _225, gl_FragCoord);\n    bool _642 = _225.fa_stereo_px.x > 0.0;\n    bool _650;\n    if (_642)\n    {\n        _650 = gl_FragCoord.x >= _225.fa_stereo_px.x;\n    }\n    else\n    {\n        _650 = _642;\n    }\n    float4 _651;\n    if (_650)\n    {\n        _651 = _225.fa_camera_pos_r;\n    }\n    else\n    {\n        _651 = _225.fa_camera_pos;\n    }\n    float3 _664 = fast::normalize(_651.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _805, in.fa_world_tangent, _634, in.fa_vertex_color, _664, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _805, in.fa_world_tangent, _634, in.fa_vertex_color, _664, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _225, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, height, height_smp);\n    float3 _679 = fast::normalize(param_3.normal);\n    float3 _694 = fast::normalize(float3(dot(in.fa_pre_r0, _679), dot(in.fa_pre_r1, _679), dot(in.fa_pre_r2, _679)));\n    float _706 = _694.z;\n    float2 e = _694.xy / float2((abs(_694.x) + abs(_694.y)) + abs(_706));\n    if (_706 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _749 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _756;\n    if (_749)\n    {\n        _756 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _756 = _749;\n    }\n    if (_756)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_80",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_204",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_371",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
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
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _412)\n{\n    int _415 = int(_412.fa_skin_info.y);\n    return (_415 == (-2)) ? fa_anim_header : _415;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    int _425 = fa_morph_header(fa_anim_header, _412);\n    if (_425 < 0)\n    {\n        return;\n    }\n    int param = _425;\n    float4 _434 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _440 = min(int(_434.x), 64);\n    int _444 = int(_434.y);\n    int _449 = max(int(_434.z), 1);\n    int _453 = int(_434.w);\n    int _456 = _453 & 1;\n    int _457 = 1 + _456;\n    int _461 = _457 + ((_453 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _444)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _500;\n    for (int i = 0; i < _440; i++)\n    {\n        int param_1 = (_425 + 1) + (i >> 1);\n        float4 _495 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _500 = _495.xy;\n        }\n        else\n        {\n            _500 = _495.zw;\n        }\n        int _518 = ((int(_500.x) * _444) + int(gl_VertexIndex)) * _461;\n        int param_2 = _518;\n        int param_3 = _449;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _500.y);\n        if (shading)\n        {\n            if (_456 != 0)\n            {\n                int param_4 = _518 + 1;\n                int param_5 = _449;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _500.y);\n            }\n            if ((_453 & 2) != 0)\n            {\n                int param_6 = _518 + _457;\n                int param_7 = _449;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _500.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _577 = tangent;\n    float3 _579 = _577.xyz + dt;\n    tangent.x = _579.x;\n    tangent.y = _579.y;\n    tangent.z = _579.z;\n    bool _593;\n    if (shading)\n    {\n        _593 = int(_412.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _593 = shading;\n    }\n    if (_593)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_453 & 2) != 0)\n        {\n            float4 _609 = tangent;\n            float4 _611 = tangent;\n            float4 _616 = tangent;\n            float3 _618 = _616.xyz * rsqrt(fast::max(dot(_609.xyz, _611.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _618.x;\n            tangent.y = _618.y;\n            tangent.z = _618.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _120)\n{\n    return _120.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _304 = cross(model[1].xyz, model[2].xyz);\n    float _308 = (dot(model[0].xyz, _304) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_304 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _308, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _308), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _269)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _269.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _128 = _120.fa_stereo.x > 0.5;\n    bool _138;\n    if (_128)\n    {\n        _138 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120.fa_view_proj;\n    }\n    return _140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _650 = min(int(_645.x), 64);\n    int _654 = int(_645.y);\n    int _659 = max(int(_645.z), 1);\n    int _663 = int(_645.w);\n    int _671 = (1 + (_663 & 1)) + ((_663 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _654)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _702;\n    for (int i = 0; i < _650; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _697 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _702 = _697.xy;\n        }\n        else\n        {\n            _702 = _697.zw;\n        }\n        int param_2 = ((int(_702.x) * _654) + int(gl_VertexIndex)) * _671;\n        int param_3 = _659;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _702.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    int _738 = int(_412.fa_skin_info.z);\n    int hp = _738;\n    if (_738 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _412);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _269, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex, constant fa_vel_params& _847, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _851;\n    if (has_prev)\n    {\n        _851 = _847.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _851 = has_prev;\n    }\n    fa_vtime = fa_time_now(_120);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _866 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float3 _1140 = _866.world_pos;\n    float2 _1143 = _866.uv;\n    VertexData param_6 = _866;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _269);\n    _1140 = param_6.world_pos;\n    _1143 = param_6.uv;\n    float4 _880 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _898 = fa_view_proj_eye(_120, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_7 = _898;\n    float4 _904 = fa_retro_snap(param_7, _120);\n    clip = _904;\n    float2 param_8 = _1143;\n    float4 param_9 = _904;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    fa_pre_depth = -(_120.fa_light_vp * float4(_1140, 1.0)).z;\n    fa_pre_r0 = float3(_120.fa_light_vp[0].x, _120.fa_light_vp[1].x, _120.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120.fa_light_vp[0].y, _120.fa_light_vp[1].y, _120.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120.fa_light_vp[0].z, _120.fa_light_vp[1].z, _120.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_851)\n    {\n        fa_vtime.x = _847.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _120);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _269);\n        fa_vel_cur = float3((_847.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_847.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_vel_params& _847 [[buffer(2)]], constant fa_skin& _412 [[buffer(3)]], constant fa_material_vs& _269 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _120, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _269, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex, _847, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_117",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_239",
            "msl_buffer_n": 4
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_820",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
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
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _426)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_426.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _438 = int(_426.fa_skin_layout.x);\n    if (_438 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _455 = as_type<float>(weights[i]);\n            int _468 = base + ((int(joints[i]) + ((_455 < 0.0) ? 256 : 0)) * 3);\n            float _471 = abs(_455);\n            int param = _468;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _471);\n            int param_1 = _468 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _471);\n            int param_2 = _468 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _471);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _438)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _522 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_522 == 0.0)\n            {\n                break;\n            }\n            int _533 = base + (param_6 * 3);\n            total += _522;\n            int param_7 = _533;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _522);\n            int param_8 = _533 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _522);\n            int param_9 = _533 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _522);\n        }\n        if ((_438 < 8) && (total > 0.0))\n        {\n            float4 _571 = float4(total);\n            r0 /= _571;\n            r1 /= _571;\n            r2 /= _571;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _113)\n{\n    return _113.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _300 = (dot(model[0].xyz, _296) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _300, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _300), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _261)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _261.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _148 = _113.fa_retro.x > 0.0;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / float2(_172)) * _168) + float2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _196;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _426, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_426.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _656 = int(_426.fa_skin_layout.x);\n    if (_656 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _673 = as_type<float>(weights[i]);\n            int _685 = base + ((int(joints[i]) + ((_673 < 0.0) ? 256 : 0)) * 3);\n            float _688 = abs(_673);\n            int param = _685;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_1 = _685 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_2 = _685 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _688);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _656)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _739 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_739 == 0.0)\n            {\n                break;\n            }\n            int _750 = base + (param_6 * 3);\n            total += _739;\n            int param_7 = _750;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _739);\n            int param_8 = _750 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _739);\n            int param_9 = _750 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _739);\n        }\n        if ((_656 < 8) && (total > 0.0))\n        {\n            float4 _788 = float4(total);\n            r0 /= _788;\n            r1 /= _788;\n            r2 /= _788;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _426, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1104 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _426, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1104;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _261, sampler fa_pal_smp, constant fa_skin& _426, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _906, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _910;\n    if (has_prev)\n    {\n        _910 = _906.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _910 = has_prev;\n    }\n    fa_vtime = fa_time_now(_113);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _925 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1203 = _925.world_pos;\n    float2 _1206 = _925.uv;\n    VertexData param_6 = _925;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _261);\n    _1203 = param_6.world_pos;\n    _1206 = param_6.uv;\n    float4 _939 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _957 = fa_view_proj_eye(_113, gl_InstanceIndex) * _939;\n    float4 clip = _957;\n    float4 param_7 = _957;\n    float4 _963 = fa_retro_snap(param_7, _113);\n    clip = _963;\n    float2 param_8 = _1206;\n    float4 param_9 = _963;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _113);\n    fa_pre_depth = -(_113.fa_light_vp * float4(_1203, 1.0)).z;\n    fa_pre_r0 = float3(_113.fa_light_vp[0].x, _113.fa_light_vp[1].x, _113.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113.fa_light_vp[0].y, _113.fa_light_vp[1].y, _113.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113.fa_light_vp[0].z, _113.fa_light_vp[1].z, _113.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_910)\n    {\n        fa_vtime.x = _906.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _426, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _113);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _261);\n        fa_vel_cur = float3((_906.fa_vel_vp * _939).xyw);\n        fa_vel_prev = float3((_906.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_vel_params& _906 [[buffer(2)]], constant fa_skin& _426 [[buffer(3)]], constant fa_material_vs& _261 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1164 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _426);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1164;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _113, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _261, fa_pal_smp, _426, fa_prev_pal_tex, _906, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_231",
            "msl_buffer_n": 4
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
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
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _457)\n{\n    int _898 = int(_457.fa_skin_info.y);\n    return (_898 == (-2)) ? fa_anim_header : _898;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _908 = fa_morph_header(fa_anim_header, _457);\n    if (_908 < 0)\n    {\n        return;\n    }\n    int param = _908;\n    float4 _917 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _923 = min(int(_917.x), 64);\n    int _927 = int(_917.y);\n    int _932 = max(int(_917.z), 1);\n    int _936 = int(_917.w);\n    int _939 = _936 & 1;\n    int _940 = 1 + _939;\n    int _944 = _940 + ((_936 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _927)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _983;\n    for (int i = 0; i < _923; i++)\n    {\n        int param_1 = (_908 + 1) + (i >> 1);\n        float4 _978 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _983 = _978.xy;\n        }\n        else\n        {\n            _983 = _978.zw;\n        }\n        int _1001 = ((int(_983.x) * _927) + int(gl_VertexIndex)) * _944;\n        int param_2 = _1001;\n        int param_3 = _932;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _983.y);\n        if (shading)\n        {\n            if (_939 != 0)\n            {\n                int param_4 = _1001 + 1;\n                int param_5 = _932;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _983.y);\n            }\n            if ((_936 & 2) != 0)\n            {\n                int param_6 = _1001 + _940;\n                int param_7 = _932;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _983.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1060 = tangent;\n    float3 _1062 = _1060.xyz + dt;\n    tangent.x = _1062.x;\n    tangent.y = _1062.y;\n    tangent.z = _1062.z;\n    bool _1076;\n    if (shading)\n    {\n        _1076 = int(_457.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1076 = shading;\n    }\n    if (_1076)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_936 & 2) != 0)\n        {\n            float4 _1092 = tangent;\n            float4 _1094 = tangent;\n            float4 _1099 = tangent;\n            float3 _1101 = _1099.xyz * rsqrt(fast::max(dot(_1092.xyz, _1094.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1101.x;\n            tangent.y = _1101.y;\n            tangent.z = _1101.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _423 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _423) & 65535u);\n    return float((weights[i >> 1] >> _423) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_457.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _469 = int(_457.fa_skin_layout.x);\n    if (_469 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _486 = as_type<float>(weights[i]);\n            int _499 = base + ((int(joints[i]) + ((_486 < 0.0) ? 256 : 0)) * 3);\n            float _502 = abs(_486);\n            int param = _499;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _502);\n            int param_1 = _499 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _502);\n            int param_2 = _499 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _502);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _469)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _553 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_553 == 0.0)\n            {\n                break;\n            }\n            int _564 = base + (param_6 * 3);\n            total += _553;\n            int param_7 = _564;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _553);\n            int param_8 = _564 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _553);\n            int param_9 = _564 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _553);\n        }\n        if ((_469 < 8) && (total > 0.0))\n        {\n            float4 _602 = float4(total);\n            r0 /= _602;\n            r1 /= _602;\n            r2 /= _602;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _144)\n{\n    return _144.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _144)\n{\n    float3 _327 = cross(model[1].xyz, model[2].xyz);\n    float _331 = (dot(model[0].xyz, _327) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_327 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _331, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _331), texcoord0 * _144.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _292)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _292.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex)\n{\n    bool _151 = _144.fa_stereo.x > 0.5;\n    bool _161;\n    if (_151)\n    {\n        _161 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144.fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144.fa_view_proj;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _144)\n{\n    bool _179 = _144.fa_retro.x > 0.0;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144.fa_retro.x * _144.fa_retro.y, _144.fa_retro.x) * 0.5;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / float2(_203)) * _199) + float2(0.5)) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _144)\n{\n    float2 _227;\n    if (_144.fa_retro.z > 0.5)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_457.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _687 = int(_457.fa_skin_layout.x);\n    if (_687 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _704 = as_type<float>(weights[i]);\n            int _716 = base + ((int(joints[i]) + ((_704 < 0.0) ? 256 : 0)) * 3);\n            float _719 = abs(_704);\n            int param = _716;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_1 = _716 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_2 = _716 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _719);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _687)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _770 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_770 == 0.0)\n            {\n                break;\n            }\n            int _781 = base + (param_6 * 3);\n            total += _770;\n            int param_7 = _781;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _770);\n            int param_8 = _781 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _770);\n            int param_9 = _781 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _770);\n        }\n        if ((_687 < 8) && (total > 0.0))\n        {\n            float4 _819 = float4(total);\n            r0 /= _819;\n            r1 /= _819;\n            r2 /= _819;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1128 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1133 = min(int(_1128.x), 64);\n    int _1137 = int(_1128.y);\n    int _1142 = max(int(_1128.z), 1);\n    int _1146 = int(_1128.w);\n    int _1154 = (1 + (_1146 & 1)) + ((_1146 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1137)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1185;\n    for (int i = 0; i < _1133; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1180 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1185 = _1180.xy;\n        }\n        else\n        {\n            _1185 = _1180.zw;\n        }\n        int param_2 = ((int(_1185.x) * _1137) + int(gl_VertexIndex)) * _1154;\n        int param_3 = _1142;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1185.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1221 = int(_457.fa_skin_info.z);\n    int hp = _1221;\n    if (_1221 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _457);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1522 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _457, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1522) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _292, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1325, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1329;\n    if (has_prev)\n    {\n        _1329 = _1325.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1329 = has_prev;\n    }\n    fa_vtime = fa_time_now(_144);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1344 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _144);\n    float3 _1639 = _1344.world_pos;\n    float2 _1642 = _1344.uv;\n    VertexData param_6 = _1344;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _292);\n    _1639 = param_6.world_pos;\n    _1642 = param_6.uv;\n    float4 _1358 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1376 = fa_view_proj_eye(_144, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_7 = _1376;\n    float4 _1382 = fa_retro_snap(param_7, _144);\n    clip = _1382;\n    float2 param_8 = _1642;\n    float4 param_9 = _1382;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _144);\n    fa_pre_depth = -(_144.fa_light_vp * float4(_1639, 1.0)).z;\n    fa_pre_r0 = float3(_144.fa_light_vp[0].x, _144.fa_light_vp[1].x, _144.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144.fa_light_vp[0].y, _144.fa_light_vp[1].y, _144.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144.fa_light_vp[0].z, _144.fa_light_vp[1].z, _144.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1329)\n    {\n        fa_vtime.x = _1325.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _457, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _144);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _292);\n        fa_vel_cur = float3((_1325.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1325.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _144 [[buffer(0)]], constant fa_vel_params& _1325 [[buffer(2)]], constant fa_skin& _457 [[buffer(3)]], constant fa_material_vs& _292 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1604 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _457);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1604;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _144, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _292, fa_pal_tex, fa_pal_smp, _457, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1325, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_141",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_262",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1298",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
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
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _191)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _191.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _97)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _97.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _191 [[buffer(0)]], constant fa_material_vs& _97 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _191);\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _97);\n    out.gl_Position = _191.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_97",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "msl_buffer_n": 0
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _281)\n{\n    int _284 = int(_281.fa_skin_info.y);\n    return (_284 == (-2)) ? fa_anim_header : _284;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _281, thread uint& gl_VertexIndex)\n{\n    int _294 = fa_morph_header(fa_anim_header, _281);\n    if (_294 < 0)\n    {\n        return;\n    }\n    int param = _294;\n    float4 _303 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _309 = min(int(_303.x), 64);\n    int _313 = int(_303.y);\n    int _318 = max(int(_303.z), 1);\n    int _322 = int(_303.w);\n    int _325 = _322 & 1;\n    int _326 = 1 + _325;\n    int _330 = _326 + ((_322 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _313)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _370;\n    for (int i = 0; i < _309; i++)\n    {\n        int param_1 = (_294 + 1) + (i >> 1);\n        float4 _365 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _370 = _365.xy;\n        }\n        else\n        {\n            _370 = _365.zw;\n        }\n        int _388 = ((int(_370.x) * _313) + int(gl_VertexIndex)) * _330;\n        int param_2 = _388;\n        int param_3 = _318;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _370.y);\n        if (shading)\n        {\n            if (_325 != 0)\n            {\n                int param_4 = _388 + 1;\n                int param_5 = _318;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _370.y);\n            }\n            if ((_322 & 2) != 0)\n            {\n                int param_6 = _388 + _326;\n                int param_7 = _318;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _370.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _447 = tangent;\n    float3 _449 = _447.xyz + dt;\n    tangent.x = _449.x;\n    tangent.y = _449.y;\n    tangent.z = _449.z;\n    bool _463;\n    if (shading)\n    {\n        _463 = int(_281.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _463 = shading;\n    }\n    if (_463)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_322 & 2) != 0)\n        {\n            float4 _479 = tangent;\n            float4 _481 = tangent;\n            float4 _486 = tangent;\n            float3 _488 = _486.xyz * rsqrt(fast::max(dot(_479.xyz, _481.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _488.x;\n            tangent.y = _488.y;\n            tangent.z = _488.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _281, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _281, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _221)\n{\n    float3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _169 = (dot(model[0].xyz, _165) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _169, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _169), texcoord0 * _221.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _127)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _127.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _221 [[buffer(0)]], constant fa_skin& _281 [[buffer(3)]], constant fa_material_vs& _127 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _281, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _221);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _127);\n    out.gl_Position = _221.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_127",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_281",
            "msl_buffer_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _258 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _258) & 65535u);\n    return float((weights[i >> 1] >> _258) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _292)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_292.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _305 = int(_292.fa_skin_layout.x);\n    if (_305 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _322 = as_type<float>(weights[i]);\n            int _335 = base + ((int(joints[i]) + ((_322 < 0.0) ? 256 : 0)) * 3);\n            float _338 = abs(_322);\n            int param = _335;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _338);\n            int param_1 = _335 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _338);\n            int param_2 = _335 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _338);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _305)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _389 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_389 == 0.0)\n            {\n                break;\n            }\n            int _400 = base + (param_6 * 3);\n            total += _389;\n            int param_7 = _400;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _389);\n            int param_8 = _400 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _389);\n            int param_9 = _400 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _389);\n        }\n        if ((_305 < 8) && (total > 0.0))\n        {\n            float4 _438 = float4(total);\n            r0 /= _438;\n            r1 /= _438;\n            r2 /= _438;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _210)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _210.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _116)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _116.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _210 [[buffer(0)]], constant fa_skin& _292 [[buffer(3)]], constant fa_material_vs& _116 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _566 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _292);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _566;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _210);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _116);\n    out.gl_Position = _210.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_116",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_210",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_292",
            "msl_buffer_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _284 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _284) & 65535u);\n    return float((weights[i >> 1] >> _284) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _318)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_318.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _331 = int(_318.fa_skin_layout.x);\n    if (_331 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _348 = as_type<float>(weights[i]);\n            int _361 = base + ((int(joints[i]) + ((_348 < 0.0) ? 256 : 0)) * 3);\n            float _364 = abs(_348);\n            int param = _361;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _364);\n            int param_1 = _361 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _364);\n            int param_2 = _361 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _364);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _331)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _415 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_415 == 0.0)\n            {\n                break;\n            }\n            int _426 = base + (param_6 * 3);\n            total += _415;\n            int param_7 = _426;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _415);\n            int param_8 = _426 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _415);\n            int param_9 = _426 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _415);\n        }\n        if ((_331 < 8) && (total > 0.0))\n        {\n            float4 _464 = float4(total);\n            r0 /= _464;\n            r1 /= _464;\n            r2 /= _464;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _318)\n{\n    int _543 = int(_318.fa_skin_info.y);\n    return (_543 == (-2)) ? fa_anim_header : _543;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _318, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _553 = fa_morph_header(fa_anim_header, _318);\n    if (_553 < 0)\n    {\n        return;\n    }\n    int param = _553;\n    float4 _562 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _568 = min(int(_562.x), 64);\n    int _572 = int(_562.y);\n    int _577 = max(int(_562.z), 1);\n    int _581 = int(_562.w);\n    int _584 = _581 & 1;\n    int _585 = 1 + _584;\n    int _589 = _585 + ((_581 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _572)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _629;\n    for (int i = 0; i < _568; i++)\n    {\n        int param_1 = (_553 + 1) + (i >> 1);\n        float4 _624 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _629 = _624.xy;\n        }\n        else\n        {\n            _629 = _624.zw;\n        }\n        int _647 = ((int(_629.x) * _572) + int(gl_VertexIndex)) * _589;\n        int param_2 = _647;\n        int param_3 = _577;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _629.y);\n        if (shading)\n        {\n            if (_584 != 0)\n            {\n                int param_4 = _647 + 1;\n                int param_5 = _577;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _629.y);\n            }\n            if ((_581 & 2) != 0)\n            {\n                int param_6 = _647 + _585;\n                int param_7 = _577;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _629.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _706 = tangent;\n    float3 _708 = _706.xyz + dt;\n    tangent.x = _708.x;\n    tangent.y = _708.y;\n    tangent.z = _708.z;\n    bool _722;\n    if (shading)\n    {\n        _722 = int(_318.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _722 = shading;\n    }\n    if (_722)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_581 & 2) != 0)\n        {\n            float4 _738 = tangent;\n            float4 _740 = tangent;\n            float4 _745 = tangent;\n            float3 _747 = _745.xyz * rsqrt(fast::max(dot(_738.xyz, _740.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _747.x;\n            tangent.y = _747.y;\n            tangent.z = _747.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _318, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _318, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _236)\n{\n    float3 _180 = cross(model[1].xyz, model[2].xyz);\n    float _184 = (dot(model[0].xyz, _180) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_180 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _184, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _184), texcoord0 * _236.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _142)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _142.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _236 [[buffer(0)]], constant fa_skin& _318 [[buffer(3)]], constant fa_material_vs& _142 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _833 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _318);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _318, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _833;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _236);\n    vertex0(param_12, fa_vs_height, fa_vs_height_smp, _142);\n    out.gl_Position = _236.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_142",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_236",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_318",
            "msl_buffer_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
