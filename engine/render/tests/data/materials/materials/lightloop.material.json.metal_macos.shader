{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "metal_macos",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float skyAmount;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n};\n\nconstant spvUnsafeArray<float, 63> _6641 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1062, thread float4& gl_FragCoord)\n{\n    float2 _8532;\n    if (_1062.fa_retro_b.z > 0.5)\n    {\n        _8532 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8532 = uv;\n    }\n    return _8532;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex)\n{\n    bool _2116 = _1062.fa_cl_info.x < 0.0;\n    bool _2123;\n    if (!_2116)\n    {\n        _2123 = _1062.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2123 = _2116;\n    }\n    bool _2131;\n    if (!_2123)\n    {\n        _2131 = _1062.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2131 = _2123;\n    }\n    bool _2138;\n    if (!_2131)\n    {\n        _2138 = _1062.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2138 = _2131;\n    }\n    bool _2145;\n    if (!_2138)\n    {\n        _2145 = _1062.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2145 = _2138;\n    }\n    if (_2145)\n    {\n        return float4(0.0);\n    }\n    float4 _2154 = float4(world_pos, 1.0);\n    float _2160 = dot(_1062.fa_cl_vpw, _2154);\n    if (!(_2160 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2182 = float2(dot(_1062.fa_cl_vpx, _2154), dot(_1062.fa_cl_vpy, _2154)) / float2(_2160);\n    int _2186 = int(_1062.fa_cl_grid.x);\n    int _2190 = int(_1062.fa_cl_grid.y);\n    int param = (int(_1062.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1062.fa_cl_fwd.xyz, world_pos) + _1062.fa_cl_fwd.w, _1062.fa_cl_grid.w) / _1062.fa_cl_grid.w) * _1062.fa_cl_grid.z)), 0, int(_1062.fa_cl_info.y) - 1) * _2190) + clamp(int(floor(((_2182.y * 0.5) + 0.5) * _1062.fa_cl_grid.y)), 0, _2190 - 1)) * _2186)) + clamp(int(floor(((_2182.x * 0.5) + 0.5) * _1062.fa_cl_grid.x)), 0, _2186 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2266 = fa_cluster_texel(param, fa_shadow_smp, _1062, fa_light_tex);\n    return int2(int(_2266.x), int(_2266.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7672 = dot(_1062.fa_ct_fwd.xyz, world_pos) + _1062.fa_ct_fwd.w;\n    float _7675 = fwidth(_7672);\n    bool _7678 = _1062.fa_ct_b.y > 0.5;\n    bool _7685;\n    if (!_7678)\n    {\n        _7685 = _1062.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7685 = _7678;\n    }\n    if (_7685)\n    {\n        fa_rt_slope = fast::min(1.5 * _7675, 0.100000001490116119384765625 * _7672);\n    }\n    fa_cl_ndir = int(_1062.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7700 = fa_cluster_lookup(param, fa_shadow_smp, _1062, fa_light_tex);\n    fa_cl_slot = _7700.x;\n    fa_cl_local = _7700.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _8111;\n    if (info.x < 0.0)\n    {\n        _8111 = (-1.0) - info.x;\n    }\n    else\n    {\n        _8111 = info.x;\n    }\n    int _8122 = int(_8111);\n    int param = _8122 + (level0 >> 1);\n    float4 _8129 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _8134;\n    if ((level0 & 1) == 0)\n    {\n        _8134 = _8129.xy;\n    }\n    else\n    {\n        _8134 = _8129.zw;\n    }\n    float2 _8152 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _8155 = fract(uv);\n    float2 _8169 = fast::min(floor((_8155 * _8152) * float2(0.0078125)), ceil(_8152 * float2(0.0078125)) - float2(1.0));\n    int _8185 = (int(_8134.x) + (int(_8169.y) * int(_8134.y))) + int(_8169.x);\n    int param_1 = (_8122 + 8) + (_8185 >> 2);\n    float4 _8193 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _8196 = _8185 & 3;\n    float _8200;\n    if (_8196 == 0)\n    {\n        _8200 = _8193.x;\n    }\n    else\n    {\n        float _8208;\n        if (_8196 == 1)\n        {\n            _8208 = _8193.y;\n        }\n        else\n        {\n            float _8216;\n            if (_8196 == 2)\n            {\n                _8216 = _8193.z;\n            }\n            else\n            {\n                _8216 = _8193.w;\n            }\n            _8208 = _8216;\n        }\n        _8200 = _8208;\n    }\n    float _8230 = fast::max(_8200 - 1.0, 0.0);\n    float _8234 = floor(_8230 * 0.000244140625);\n    float _8239 = _8230 - (_8234 * 4096.0);\n    float _8243 = floor(_8239 * 0.015625);\n    float2 _8259 = fast::max(floor(info.yz * exp2(-_8234)), float2(1.0));\n    return float4((((float2(_8239 - (_8243 * 64.0), _8243) * 136.0) + float2(4.0)) + fast::clamp((_8155 * _8259) - (fast::min(floor(_8169 * exp2(float(level0) - _8234)), ceil(_8259 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _8259 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _8312 = dx * info.yz;\n    float2 _8317 = dy * info.yz;\n    float _8321 = dot(_8312, _8312);\n    float _8325 = dot(_8317, _8317);\n    float _8346 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8355 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_8321, _8325), fast::max(_8321, _8325) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _8346);\n    float _8358 = floor(_8355);\n    weight = _8355 - _8358;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8358);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_8358 + 1.0, _8346));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _8385 = dx * tap.zw;\n    float2 _8390 = dy * tap.zw;\n    float _8398 = fast::max(length(_8385), length(_8390)) * side;\n    float _8402;\n    if (_8398 > 4.0)\n    {\n        _8402 = 4.0 / _8398;\n    }\n    else\n    {\n        _8402 = 1.0;\n    }\n    return float4(_8385 * _8402, _8390 * _8402);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _8444 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _8450 = fast::min(_8444, float2(128.0) - _8444);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_8450.x, _8450.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8516 = fa_linear_to_srgb(param);\n        c = _8516;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8524 = fa_srgb_to_linear(param_1);\n            c = _8524;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _873;\n    if (bool(i.front_facing))\n    {\n        _873 = i.world_normal;\n    }\n    else\n    {\n        _873 = -i.world_normal;\n    }\n    float3 _896 = fast::normalize(i.world_tangent.xyz - (_873 * dot(_873, i.world_tangent.xyz)));\n    float3 _919 = fast::normalize(((_896 * m.x) + ((cross(_873, _896) * i.world_tangent.w) * m.y)) + (_873 * m.z));\n    float3 _922;\n    if (bool(i.front_facing))\n    {\n        _922 = _919;\n    }\n    else\n    {\n        _922 = -_919;\n    }\n    return _922;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _8661 = dfdx(i.uv);\n    float2 _8665 = dfdy(i.uv);\n    float4 base_t;\n    if (_1062.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1062.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8661;\n        float2 param_3 = _8665;\n        float param_4 = _1062.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _8661;\n        float2 param_9 = _8665;\n        float4 param_10 = param_5;\n        float param_11 = _1062.fa_vt[0].w;\n        float4 _8705 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8661;\n        float2 param_13 = _8665;\n        float4 param_14 = param_6;\n        float param_15 = _1062.fa_vt[0].w;\n        float4 _8716 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_8705.xy, _8705.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_8716.xy, _8716.zw)), float4(param_7));\n        if (_1062.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1062.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1062.fa_env_horizon.w));\n    }\n    float param_19 = _1062.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8775 = fa_tex_fix(param_21, param_22);\n    float4 _13464 = base_t;\n    _13464.x = _8775.x;\n    _13464.y = _8775.y;\n    _13464.z = _8775.z;\n    base_t = _13464;\n    float4 _8789 = (_13464 * _1062.fa_base_color) * i.vertex_color;\n    float3 _13137 = i.world_normal;\n    float2 _13160 = float2(0.0);\n    if (_1062.fa_maps.z > 0.5)\n    {\n        float2 _8809 = dfdx(i.uv);\n        float2 _8813 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1062.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1062.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8809;\n            float2 param_26 = _8813;\n            float param_27 = _1062.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _8809;\n            float2 param_32 = _8813;\n            float4 param_33 = param_28;\n            float param_34 = _1062.fa_vt[1].w;\n            float4 _8852 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8809;\n            float2 param_36 = _8813;\n            float4 param_37 = param_29;\n            float param_38 = _1062.fa_vt[1].w;\n            float4 _8863 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_8852.xy, _8852.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_8863.xy, _8863.zw)), float4(param_30));\n            if (_1062.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1062.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1062.fa_env_horizon.w));\n        }\n        float param_42 = _1062.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8922 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8922 * 2.0) - float3(1.0);\n        bool _8929 = _1062.fa_layers_f.w > 0.5;\n        bool _8936;\n        if (_8929)\n        {\n            _8936 = _1062.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8936 = _8929;\n        }\n        if (_8936)\n        {\n            _13160 = m.xy;\n        }\n        else\n        {\n            float3 _8945 = m;\n            float2 _8947 = _8945.xy * _1062.fa_maps.x;\n            float3 _13473 = _8945;\n            _13473.x = _8947.x;\n            _13473.y = _8947.y;\n            m = _13473;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _13473;\n            _13137 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8961 = dfdx(i.uv);\n    float2 _8965 = dfdy(i.uv);\n    float4 mrt;\n    if (_1062.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1062.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8961;\n        float2 param_51 = _8965;\n        float param_52 = _1062.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _8961;\n        float2 param_57 = _8965;\n        float4 param_58 = param_53;\n        float param_59 = _1062.fa_vt[2].w;\n        float4 _9004 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8961;\n        float2 param_61 = _8965;\n        float4 param_62 = param_54;\n        float param_63 = _1062.fa_vt[2].w;\n        float4 _9015 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_9004.xy, _9004.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_9015.xy, _9015.zw)), float4(param_55));\n        if (_1062.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1062.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1062.fa_env_horizon.w));\n    }\n    float param_67 = _1062.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _9073 = fa_tex_fix(param_69, param_70);\n    float4 _13477 = mrt;\n    _13477.x = _9073.x;\n    _13477.y = _9073.y;\n    _13477.z = _9073.z;\n    mrt = _13477;\n    float2 _9097 = dfdx(i.uv);\n    float2 _9101 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1062.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1062.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _9097;\n        float2 param_74 = _9101;\n        float param_75 = _1062.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _9097;\n        float2 param_80 = _9101;\n        float4 param_81 = param_76;\n        float param_82 = _1062.fa_vt[3].w;\n        float4 _9140 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _9097;\n        float2 param_84 = _9101;\n        float4 param_85 = param_77;\n        float param_86 = _1062.fa_vt[3].w;\n        float4 _9151 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_9140.xy, _9140.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_9151.xy, _9151.zw)), float4(param_78));\n        if (_1062.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1062.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1062.fa_env_horizon.w));\n    }\n    float param_90 = _1062.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _9210 = fa_tex_fix(param_92, param_93);\n    float2 _9222 = dfdx(i.uv);\n    float2 _9226 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1062.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1062.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _9222;\n        float2 param_97 = _9226;\n        float param_98 = _1062.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _9222;\n        float2 param_103 = _9226;\n        float4 param_104 = param_99;\n        float param_105 = _1062.fa_vt[4].w;\n        float4 _9265 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _9222;\n        float2 param_107 = _9226;\n        float4 param_108 = param_100;\n        float param_109 = _1062.fa_vt[4].w;\n        float4 _9276 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_9265.xy, _9265.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_9276.xy, _9276.zw)), float4(param_101));\n        if (_1062.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1062.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1062.fa_env_horizon.w));\n    }\n    if (_1062.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1062.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9346 = fa_tex_fix(param_115, param_116);\n    float _13142 = _1062.fa_layers_a.x;\n    float _13143 = _1062.fa_layers_a.y;\n    float _13146 = _1062.fa_layers_a.z;\n    float _13145 = _1062.fa_layers_b.w;\n    float _13148 = _1062.fa_layers_c.x;\n    if (_1062.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1062.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13142 *= _9210.y;\n            _13143 *= _9210.z;\n            _13145 *= occ_t.w;\n        }\n        if (_1062.fa_layers_c.z > 1.5)\n        {\n            _13146 *= mrt.x;\n            _13148 *= mrt.w;\n        }\n    }\n    return Surface{ _8789.xyz, _8789.w, _13137, fast::clamp(_1062.fa_pbr.x * _9073.z, 0.0, 1.0), fast::clamp(_1062.fa_pbr.y * _9073.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1062.fa_maps.y * (_9210.x - 1.0)), _1062.fa_emissive.xyz + (_1062.fa_model_emissive.xyz * _9346), _13142, _13143, _1062.fa_layers_b.xyz, _13145, _13146, _1062.fa_layers_a.w, _13148, _1062.fa_layers_c.y, _1062.fa_layers_d.xyz, _1062.fa_tr_a.x, _1062.fa_tr_a.y, _1062.fa_tr_b.xyz, _1062.fa_tr_a.z, _1062.fa_layers_e.x, _1062.fa_layers_e.y, _1062.fa_layers_e.z, _1062.fa_layers_f.xyz, _1062.fa_layers_e.w, _13160 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _11432 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _11437;\n    if ((level0 & 1) == 0)\n    {\n        _11437 = _11432.xy;\n    }\n    else\n    {\n        _11437 = _11432.zw;\n    }\n    float2 _11455 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _11469 = fast::min(floor((uv * _11455) * float2(0.0078125)), ceil(_11455 * float2(0.0078125)) - float2(1.0));\n    int _11485 = (int(_11437.x) + (int(_11469.y) * int(_11437.y))) + int(_11469.x);\n    int param_1 = (base_levels + 8) + (_11485 >> 2);\n    float4 _11493 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _11496 = _11485 & 3;\n    float _11500;\n    if (_11496 == 0)\n    {\n        _11500 = _11493.x;\n    }\n    else\n    {\n        float _11508;\n        if (_11496 == 1)\n        {\n            _11508 = _11493.y;\n        }\n        else\n        {\n            float _11516;\n            if (_11496 == 2)\n            {\n                _11516 = _11493.z;\n            }\n            else\n            {\n                _11516 = _11493.w;\n            }\n            _11508 = _11516;\n        }\n        _11500 = _11508;\n    }\n    float _11530 = fast::max(_11500 - 1.0, 0.0);\n    float _11534 = floor(_11530 * 0.000244140625);\n    float _11539 = _11530 - (_11534 * 4096.0);\n    float _11543 = floor(_11539 * 0.015625);\n    float2 _11559 = fast::max(floor(g0.yz * exp2(-_11534)), float2(1.0));\n    return float4(((float2(_11539 - (_11543 * 64.0), _11543) * 136.0) + float2(4.0)) + fast::clamp((uv * _11559) - (fast::min(floor(_11469 * exp2(float(level0) - _11534)), ceil(_11559 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _11559);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _11606 = int(_1062.fa_retro_b.w + 0.5);\n    int param = _11606 - 1;\n    float4 _11611 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _11606;\n    float4 _11616 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _11606 + 1;\n    float4 _11621 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _11606 + 2;\n    float4 _11626 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _11606 + 3;\n    float4 _11631 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _11606 + 4;\n    float4 _11636 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _11642 = float4(world, 1.0);\n    float _11649 = dot(_11616, _11642);\n    float3 _11656 = dfdx(world);\n    float3 _11659 = dfdy(world);\n    float2 _11664 = _11631.xy;\n    float2 _11667 = (float3(dot(_11611, _11642), _11649, dot(_11621, _11642)).xz * _11664) + float2(0.5);\n    bool _11671 = any(_11667 < float2(0.0));\n    bool _11678;\n    if (!_11671)\n    {\n        _11678 = any(_11667 > float2(1.0));\n    }\n    else\n    {\n        _11678 = _11671;\n    }\n    if (_11678)\n    {\n        return;\n    }\n    float3 _11684 = _11611.xyz;\n    float3 _11688 = _11621.xyz;\n    float2 _11696 = _11626.yz;\n    float2 _11697 = (float2(dot(_11684, _11656), dot(_11688, _11656)) * _11664) * _11696;\n    float2 _11713 = (float2(dot(_11684, _11659), dot(_11688, _11659)) * _11664) * _11696;\n    float _11717 = dot(_11697, _11697);\n    float _11721 = dot(_11713, _11713);\n    float4 param_6 = _11626;\n    int param_7 = int(_11626.x + 0.5);\n    float2 param_8 = _11667;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_11717, _11721), fast::max(_11717, _11721) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11631.z - 1.0));\n    float4 _11754 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _11759 = _11754.xy - float2(0.5);\n    float2 _11762 = floor(_11759);\n    int2 _11763 = int2(_11762);\n    float2 _11774 = _11759 - _11762;\n    float4 _11781 = fa_emissive_tex.read(uint2(_11763), 0);\n    float4 _11789 = fa_emissive_tex.read(uint2((_11763 + int2(1, 0))), 0);\n    float4 _11797 = fa_emissive_tex.read(uint2((_11763 + int2(0, 1))), 0);\n    float4 _11805 = fa_emissive_tex.read(uint2((_11763 + int2(1))), 0);\n    int2 _11812 = _11763 + int2(int(_11626.w + 0.5), 0);\n    float4 _11814 = fa_emissive_tex.read(uint2(_11812), 0);\n    float4 _11824 = fa_emissive_tex.read(uint2((_11812 + int2(1, 0))), 0);\n    float4 _11834 = fa_emissive_tex.read(uint2((_11812 + int2(0, 1))), 0);\n    float4 _11844 = fa_emissive_tex.read(uint2((_11812 + int2(1))), 0);\n    float _11855 = ((_11781.w * 65280.0) + (_11814.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11864 = ((_11789.w * 65280.0) + (_11824.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11873 = ((_11797.w * 65280.0) + (_11834.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11882 = ((_11805.w * 65280.0) + (_11844.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11889 = _11774.x;\n    float _11897 = _11774.y;\n    float _11900 = _11636.y;\n    float _11915 = 1.0 - smoothstep(0.0, _1062.fa_leaf_b.w, (_11649 - (_11636.x + (mix(mix(_11855, _11864, _11889), mix(_11873, _11882, _11889), _11897) * _11900))) * _11636.z);\n    if (_11915 <= 0.0)\n    {\n        return;\n    }\n    float4 _11926 = float4(_11889);\n    float4 _11936 = float4(_11897);\n    float4 _11937 = mix(mix(_11781, _11789, _11926), mix(_11797, _11805, _11926), _11936);\n    float4 _11954 = mix(mix(_11814, _11824, _11926), mix(_11834, _11844, _11926), _11936);\n    float2 _11964 = float2(1.0) / fast::max(_11664 * _11754.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _12002 = (_11954.xy * 2.0) - float2(1.0);\n    float3 _12022 = (fast::normalize(float3(-((mix(_11864 - _11855, _11882 - _11873, _11897) * _11900) / _11964.x), 1.0, -((mix(_11873 - _11855, _11882 - _11864, _11889) * _11900) / _11964.y))) * sqrt(fast::max(1.0 - dot(_12002, _12002), 0.0))) + float3(_12002.x, 0.0, _12002.y);\n    float3 _12047;\n    if (_11631.w > 0.5)\n    {\n        float3 param_10 = _11937.xyz;\n        float param_11 = 1.0;\n        float3 _12054 = fa_tex_fix(param_10, param_11);\n        _12047 = _12054;\n    }\n    else\n    {\n        _12047 = _11937.xyz;\n    }\n    float3 _12060 = float3(_11915);\n    s.albedo = mix(s.albedo, _12047, _12060);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_11684 * _12022.x) + (_11616.xyz * _12022.y)) + (_11688 * _12022.z)), _12060));\n    s.roughness = mix(s.roughness, _11954.z, _11915);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2346 = rect.zw - rect.xy;\n    float2 _2350 = _2346 * atlas;\n    float2 _2354 = ddx * _2350;\n    float2 _2358 = ddy * _2350;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2346)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2354, _2354), dot(_2358, _2358)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2391 = _1062.fa_counts.y < 0.5;\n    bool _2398;\n    if (!_2391)\n    {\n        _2398 = _1062.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2398 = _2391;\n    }\n    if (_2398)\n    {\n        return;\n    }\n    float3 _2404 = dfdx(world_pos);\n    float3 _2407 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2411 = fa_cluster_texel(param, fa_shadow_smp, _1062, fa_light_tex);\n    int _2415 = int(_2411.w);\n    if (_2415 < 1)\n    {\n        return;\n    }\n    int _2425 = int(_1062.fa_counts.y + 0.5);\n    int param_1 = _2425;\n    float4 _2429 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2432 = _2429.yz;\n    int _2436 = int(_2429.w);\n    int param_2 = _2425 + 1;\n    float4 _2441 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2442 = _2441.x;\n    int _2448 = int(_1062.fa_counts.w + 0.5) - 1;\n    int _2452 = int(_2411.z);\n    float3 _2717;\n    for (int k = 0; k < _2415; k++)\n    {\n        int _2465 = _2452 + k;\n        int param_3 = _2436 + (_2465 >> 2);\n        int _2482 = (_2425 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2465 & 3]) * 7);\n        int param_4 = _2482 + 6;\n        float4 _2487 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2487.w + 0.5) >> _2448) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2482;\n        float4 _2502 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2482 + 1;\n        float4 _2507 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2482 + 2;\n        float4 _2512 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2515 = _2502.xyz;\n        float _2520 = dot(_2515, world_pos) + _2502.w;\n        float3 _2522 = _2507.xyz;\n        float _2527 = dot(_2522, world_pos) + _2507.w;\n        float3 _2529 = _2512.xyz;\n        float _2534 = dot(_2529, world_pos) + _2512.w;\n        bool _2539 = abs(_2520) > 0.5;\n        bool _2547;\n        if (!_2539)\n        {\n            _2547 = abs(_2527) > 0.5;\n        }\n        else\n        {\n            _2547 = _2539;\n        }\n        bool _2555;\n        if (!_2547)\n        {\n            _2555 = abs(_2534) > 0.5;\n        }\n        else\n        {\n            _2555 = _2547;\n        }\n        if (_2555)\n        {\n            continue;\n        }\n        float _2570 = fast::clamp(dot(geo_normal, fast::normalize(_2529)) * _2487.z, 0.0, 1.0);\n        if (_2570 <= 0.0)\n        {\n            continue;\n        }\n        float _2590 = (fast::clamp((0.5 - abs(_2534)) * 10.0, 0.0, 1.0) * _2570) * _2487.x;\n        float2 _2598 = float2(_2520 + 0.5, 0.5 - _2527);\n        float2 _2608 = float2(dot(_2515, _2404), dot(_2522, _2404));\n        float2 _2618 = float2(dot(_2515, _2407), dot(_2522, _2407));\n        int param_8 = _2482 + 5;\n        float4 _2623 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2482 + 3;\n        float4 _2628 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2482 + 4;\n        float4 _2633 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2623.xyz;\n        bool _2643 = _2628.z > _2628.x;\n        if (_2643)\n        {\n            float4 param_11 = _2628;\n            float2 param_12 = _2598;\n            float2 param_13 = _2432;\n            float2 param_14 = _2608;\n            float2 param_15 = _2618;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2442 > 0.5) && (_2442 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2669 = fa_dc_to_linear(param_16);\n                float4 _13256 = tx;\n                _13256.x = _2669.x;\n                _13256.y = _2669.y;\n                _13256.z = _2669.z;\n                tx = _13256;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2590 * tex_a) * _2623.w, 0.0, 1.0)));\n        if (_2633.z > _2633.x)\n        {\n            float4 param_17 = _2633;\n            float2 param_18 = _2598;\n            float2 param_19 = _2432;\n            float2 param_20 = _2608;\n            float2 param_21 = _2618;\n            float4 _2713 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2442 > 1.5)\n            {\n                float3 param_22 = _2713.xyz;\n                float3 _2723 = fa_dc_to_srgb(param_22);\n                _2717 = _2723;\n            }\n            else\n            {\n                _2717 = _2713.xyz;\n            }\n            float3 _2732 = (_2717 * 2.0) - float3(1.0);\n            float2 _2737 = _2732.xy * _2487.y;\n            float3 _2759 = (fast::normalize(_2515) * _2737.x) + (fast::normalize(_2522) * _2737.y);\n            float3 _2762 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2762, fast::normalize((_2762 * fast::max(_2732.z, 0.0500000007450580596923828125)) + (_2759 - (_2762 * dot(_2762, _2759)))), float3(fast::clamp(_2590 * (_2643 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _9677 = ix < org.x;\n    bool _9686;\n    if (!_9677)\n    {\n        _9686 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9686 = _9677;\n    }\n    bool _9694;\n    if (!_9686)\n    {\n        _9694 = iz < org.y;\n    }\n    else\n    {\n        _9694 = _9686;\n    }\n    bool _9703;\n    if (!_9694)\n    {\n        _9703 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9703 = _9694;\n    }\n    if (_9703)\n    {\n        return 0.0;\n    }\n    int _9713 = ((ix & 31) * 32) + (iz & 31);\n    int _9718 = base + (_9713 >> 2);\n    float4 _9729 = fa_light_tex.read(uint2(int2(_9718 & 1023, _9718 >> 10)), 0);\n    int _9732 = _9713 & 3;\n    float _9736;\n    if (_9732 == 0)\n    {\n        _9736 = _9729.x;\n    }\n    else\n    {\n        float _9744;\n        if (_9732 == 1)\n        {\n            _9744 = _9729.y;\n        }\n        else\n        {\n            float _9752;\n            if (_9732 == 2)\n            {\n                _9752 = _9729.z;\n            }\n            else\n            {\n                _9752 = _9729.w;\n            }\n            _9744 = _9752;\n        }\n        _9736 = _9744;\n    }\n    return float(y < (_9736 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1062.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9782 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9787 = _9782.xz - float2(0.5);\n    float2 _9790 = floor(_9787);\n    float2 _9794 = _9787 - _9790;\n    int _9798 = int(_9790.x);\n    int _9802 = int(_9790.y);\n    int _9806 = int(_1062.fa_weather3.x);\n    int2 _9814 = int2(int(_1062.fa_weather3.y), int(_1062.fa_weather3.z));\n    int param = _9798;\n    int param_1 = _9802;\n    float _9822 = _9782.y;\n    float param_2 = _9822;\n    int param_3 = _9806;\n    int2 param_4 = _9814;\n    int _9830 = _9798 + 1;\n    int param_5 = _9830;\n    int param_6 = _9802;\n    float param_7 = _9822;\n    int param_8 = _9806;\n    int2 param_9 = _9814;\n    int _9844 = _9802 + 1;\n    int param_10 = _9798;\n    int param_11 = _9844;\n    float param_12 = _9822;\n    int param_13 = _9806;\n    int2 param_14 = _9814;\n    int param_15 = _9830;\n    int param_16 = _9844;\n    float param_17 = _9822;\n    int param_18 = _9806;\n    int2 param_19 = _9814;\n    float _9874 = _9794.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _9874), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _9874), _9794.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1062)\n{\n    return _1062.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _9464 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _9474 = _9464 + float3(dot(_9464, _9464.yzx + float3(33.3300018310546875)));\n    return fract((_9474.x + _9474.y) * _9474.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _9488 = floor(p);\n    float2 _9491 = fract(p);\n    float2 _9499 = (_9491 * _9491) * (float2(3.0) - (_9491 * 2.0));\n    float2 _9504 = mod(_9488, float2(period));\n    float2 _9511 = mod(_9488 + float2(1.0), float2(period));\n    float2 param = _9504;\n    float2 param_1 = float2(_9511.x, _9504.y);\n    float _9523 = _9499.x;\n    float2 param_2 = float2(_9504.x, _9511.y);\n    float2 param_3 = _9511;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9523), mix(fa_hash21(param_2), fa_hash21(param_3), _9523), _9499.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1062)\n{\n    float _9566 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9566 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _9574 = xz * 3.0;\n    float2 _9580 = mod(floor(_9574), float2(3840.0));\n    float2 param = _9580 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9598 = fract(_9574) - float2(0.5);\n    float2 param_1 = _9580 + float2(3.0);\n    float2 param_2 = _9580 + float2(29.0);\n    float2 _9616 = _9598 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _9580 + float2(17.0);\n    float _9628 = fract((_1062.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9631 = length(_9616);\n    float _9636 = _9631 - (_9628 * 0.3499999940395355224609375);\n    return (_9616 / float2(fast::max(_9631, 9.9999997473787516355514526367188e-05))) * ((sin(_9636 * 70.0) * (((1.0 - _9628) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9636)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9598.x), abs(_9598.y))))) * _9566);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _9890 = fast::clamp(_1062.fa_weather.x, 0.0, 1.0);\n    float wet = _9890;\n    float _9894 = fast::clamp(_1062.fa_weather.y, 0.0, 1.0);\n    float snow = _9894;\n    float _9898 = fast::clamp(_1062.fa_weather.w, 0.0, 1.0);\n    float pud = _9898;\n    if (((_9890 <= 0.0) && (_9894 <= 0.0)) && (_9898 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9916 = 1.0 - fa_shelter(param, fa_shadow_smp, _1062, fa_light_tex, fa_world_pos);\n    float _9918 = wet;\n    float _9919 = _9918 * _9916;\n    wet = _9919;\n    float _9921 = snow;\n    float _9922 = _9921 * _9916;\n    snow = _9922;\n    float _9924 = pud;\n    float _9925 = _9924 * _9916;\n    pud = _9925;\n    if (((_9919 <= 0.0) && (_9922 <= 0.0)) && (_9925 <= 0.0))\n    {\n        return;\n    }\n    float3 _9940 = s.normal;\n    float _9944 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9940).y);\n    float _9947 = s.metallic;\n    float _9949 = 1.0 - fast::clamp(_9947, 0.0, 1.0);\n    float _9953 = 1.0 - _9944;\n    float _9954 = wet * _9953;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9954) * _9949));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9954);\n    float _9977 = (0.300000011920928955078125 * _9954) * _9949;\n    if (_9977 > s.clearcoat)\n    {\n        s.clearcoat = _9977;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9990;\n    if (pud > 0.0)\n    {\n        _9990 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9990 = 0.0;\n    }\n    if (_9990 > 0.0)\n    {\n        float2 _10008 = fa_world_pos.xz + fa_weather_origin(_1062);\n        float2 param_1 = _10008 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10008 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10041 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9990) * _9953;\n        if (_10041 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10041));\n            float _10056 = fast::clamp(_1062.fa_weather2.x, 0.0, 1.0);\n            if (_10056 > 0.0)\n            {\n                float2 param_5 = _10008;\n                float param_6 = _10056;\n                float param_7 = fa_footprint;\n                float2 _10068 = fa_ripples(param_5, param_6, param_7, _1062);\n                n += (float3(_10068.x, 0.0, _10068.y) * _10041);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10041));\n            s.metallic *= (1.0 - _10041);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10041);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10041);\n            s.clearcoat = fast::max(s.clearcoat, _10041);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1062.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9944 * 0.949999988079071044921875));\n    s.metallic *= _9953;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9944);\n    s.clearcoat *= _9953;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10157 = float(3 << rootLevel);\n    float span = _10157;\n    float3 _10163 = floor(rel / float3(_10157));\n    bool _10166 = any(_10163 < float3(0.0));\n    bool _10174;\n    if (!_10166)\n    {\n        _10174 = any(_10163 >= dims);\n    }\n    else\n    {\n        _10174 = _10166;\n    }\n    if (_10174)\n    {\n        return 0;\n    }\n    int _10194 = int((_10163.x + (dims.x * (_10163.y + (dims.y * _10163.z)))) + 0.5);\n    int param = base + (_10194 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_10194 & 3]);\n    float3 org = _10163 * span;\n    int _10212 = rootLevel + 2;\n    for (int k = 0; (k < _10212) && (code > 0); k++)\n    {\n        float _10225 = span;\n        float _10226 = _10225 * 0.5;\n        span = _10226;\n        float3 _10228 = org;\n        float3 _10233 = step(_10228 + float3(_10226), rel);\n        org = _10228 + (_10233 * _10226);\n        int _10251 = int(((_10233.x + (2.0 * _10233.y)) + (4.0 * _10233.z)) + 0.5);\n        int param_1 = (base + code) + (_10251 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_10251 & 3]);\n    }\n    int _10268;\n    if (code < 0)\n    {\n        _10268 = -code;\n    }\n    else\n    {\n        _10268 = 0;\n    }\n    return _10268;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5925 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5928 = _5925.x;\n    float _5930 = _5925.z;\n    float2 e = float2(_5928, _5930);\n    if (_5925.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5930)) * ((_5928 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5928)) * ((_5930 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _10283 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _10291 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _10299 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _10303 = fast::max(_10283.w, 9.9999997473787516355514526367188e-05);\n    float3 _10311 = (fa_world_pos - _10283.xyz) / float3(_10303);\n    int _10318 = region + int(_10299.x + 0.5);\n    int param_3 = _10318;\n    float3 param_4 = _10311;\n    float3 param_5 = _10291.xyz;\n    int param_6 = int(_10291.w + 0.5);\n    int _10332 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_10332 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _10346 = _10311 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _10350 = _10318 + _10332;\n    int param_7 = _10350;\n    float4 _10352 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _10356 = _10352.x < 0.0;\n    int _10359;\n    if (_10356)\n    {\n        _10359 = min(int(_10352.y + 0.5), 8);\n    }\n    else\n    {\n        _10359 = 1;\n    }\n    float _10375 = 0.3257350027561187744140625 * n.y;\n    float _10379 = 0.3257350027561187744140625 * n.z;\n    float _10383 = 0.3257350027561187744140625 * n.x;\n    float _10391 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10398 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10408 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10415 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10429 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10439 = 8 + int(_10299.w);\n    int _10451;\n    float _10608;\n    float _10621;\n    float _10635;\n    for (int i = 0; i < _10359; i++)\n    {\n        if (_10356)\n        {\n            int param_8 = (_10350 + 1) + (i / 4);\n            _10451 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _10451 = _10332;\n        }\n        float4 brick = _10352;\n        if (_10356)\n        {\n            int param_9 = _10318 + _10451;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _10484 = int(brick.x + 0.5);\n        int _10487 = _10484 & 15;\n        float _10491 = float(1 << _10487);\n        bool _10494 = !_10356;\n        bool _10500;\n        if (_10494)\n        {\n            _10500 = (_10484 & 16) != 0;\n        }\n        else\n        {\n            _10500 = _10494;\n        }\n        bool _10504 = (_10484 & 32) != 0;\n        float3 spot = _10311;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_10356)\n        {\n            float3 _10513 = spot;\n            float3 _10522 = fast::clamp(_10513, brick.yzw, brick.yzw + float3(3.0 * _10491));\n            float _10529 = 1.0 - (length(_10513 - _10522) / _10491);\n            within = _10529;\n            spot = _10522;\n            if (!(_10529 > 0.0))\n            {\n                continue;\n            }\n            float _10539 = 1.0 - within;\n            pull = within / fast::max(_10539 * _10539, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _10303 * _10491;\n            info.x = float(_10487);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _10566 = (spot - brick.yzw) / float3(_10491);\n        float3 _10569 = floor(_10566);\n        float3 _10571 = fast::clamp(_10569, float3(0.0), float3(2.0));\n        float3 _10576 = fast::clamp(_10566 - _10571, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _10439; k++)\n        {\n            float _10594 = float(k & 1);\n            float _10598 = float((k >> 1) & 1);\n            float _10602 = float((k >> 2) & 1);\n            if (_10594 > 0.5)\n            {\n                _10608 = _10576.x;\n            }\n            else\n            {\n                _10608 = 1.0 - _10576.x;\n            }\n            if (_10598 > 0.5)\n            {\n                _10621 = _10576.y;\n            }\n            else\n            {\n                _10621 = 1.0 - _10576.y;\n            }\n            if (_10602 > 0.5)\n            {\n                _10635 = _10576.z;\n            }\n            else\n            {\n                _10635 = 1.0 - _10576.z;\n            }\n            float w = (_10608 * _10621) * _10635;\n            float3 _10649 = _10571 + float3(_10594, _10598, _10602);\n            int _10662 = int(((_10649.x + (4.0 * _10649.y)) + (16.0 * _10649.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10318 + _10451) + 1) + (_10662 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _10682 = int(blocks[_10662 & 3]);\n            if (_10682 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10682 < 0))\n            {\n                continue;\n            }\n            float2 _10710 = float2(float(_10682 % 102) * 10.0, 1024.0 + (float(_10682 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_10504)\n            {\n                float2 param_11 = _10710 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _10736 = ((_10346 - (brick.yzw + (_10649 * _10491))) * _10303) - moved;\n            float _10739 = length(_10736);\n            if (_10739 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _10748 = _10736 / float3(_10739);\n                float _10755 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10748, n)) * 0.5);\n                w *= (_10755 * _10755);\n                if (!_10500)\n                {\n                    float3 param_12 = _10748;\n                    float2 param_13 = (_10710 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _10776 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _10783 = fast::min(_10739 / _10299.y, 1.0);\n                    float _10786 = _10776.x;\n                    if (_10783 > _10786)\n                    {\n                        float _10799 = fast::max(_10776.y - (_10786 * _10786), 0.0);\n                        float _10804 = _10783 - _10786;\n                        float _10813 = _10799 / fast::max(_10799 + (_10804 * _10804), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10813 * _10813) * _10813);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _10710 + float2(0.5, 10.5);\n            float4 _10834 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _10710 + float2(1.5, 10.5);\n            float4 _10840 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _10710 + float2(2.5, 10.5);\n            float4 _10846 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _10710 + float2(3.5, 10.5);\n            float4 _10852 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _10710 + float2(4.5, 10.5);\n            float4 _10858 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _10710 + float2(5.5, 10.5);\n            float4 _10864 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _10710 + float2(6.5, 10.5);\n            here += ((((((((((_10834.xyz * 0.2820948064327239990234375) + (float3(_10834.w, _10840.xy) * _10375)) + (float3(_10840.zw, _10846.x) * _10379)) + (_10846.yzw * _10383)) + (_10852.xyz * _10391)) + (float3(_10852.w, _10858.xy) * _10398)) + (float3(_10858.zw, _10864.x) * _10408)) + (_10864.yzw * _10415)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _10429)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10956 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10956 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10956 / total));\n        weights += _10956;\n        if (_10494 || (_10956 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10569, float3(1.0)), 2.0);\n        }\n        if (_10356 && (_10956 > strongest))\n        {\n            strongest = _10956;\n            spacing = _10303 * _10491;\n            info.x = float(_10487);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _10299.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _11030 = !moving;\n    bool _11037;\n    if (_11030)\n    {\n        _11037 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11037 = _11030;\n    }\n    if (_11037)\n    {\n        return;\n    }\n    float4 _11042 = slot;\n    float _11044 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11042;\n    spacing = _11044;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _11053 = left * layer.w;\n    bool _11056 = !(left > 0.001000000047497451305389404296875);\n    bool _11063;\n    if (!_11056)\n    {\n        _11063 = !(_11053 > 0.0);\n    }\n    else\n    {\n        _11063 = _11056;\n    }\n    if (_11063)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11053);\n    left -= _11053;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _11081 = int(_1062.fa_pv.x + 0.5);\n    int _11086 = int(_1062.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11086) && (i < 8); i++)\n    {\n        int param = _11081;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11128 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _11128;\n        if (!(_11128.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11086 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1062.fa_cl_info.x) + int(_1062.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1062, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1062)\n{\n    return li * ((_1062.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _7602;\n    if (fa_lm.z > 0.5)\n    {\n        _7602 = 0.0;\n    }\n    else\n    {\n        _7602 = (1.0 - fast::clamp(_1062.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7618 = _1062.fa_gi_px.y > 0.5;\n    if ((_7602 >= 1.0) && (!_7618))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1062) + 3;\n    float4 _7633 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _7648;\n    if (_7618)\n    {\n        _7648 = (int(_7633.y + 0.5) & (int(_1062.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7648 = _7618;\n    }\n    if (_7648)\n    {\n        return 0.0;\n    }\n    bool _7653 = _7602 < 1.0;\n    bool _7659;\n    if (_7653)\n    {\n        _7659 = _7633.w > 0.5;\n    }\n    else\n    {\n        _7659 = _7653;\n    }\n    return _7659 ? _7602 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1309 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1322 = (c - (ru * hx)) - p;\n        float3 _1328 = ru * (2.0 * hx);\n        float _1334 = fast::max(dot(_1328, _1328), 9.9999999392252902907785028219223e-09);\n        float _1338 = dot(_1322, _1328);\n        float t = fast::clamp((-_1338) / _1334, 0.0, 1.0);\n        if (_1309)\n        {\n            float _1353 = dot(r, _1328);\n            float _1359 = _1334 - (_1353 * _1353);\n            if (abs(_1359) > (9.9999997473787516355514526367188e-06 * _1334))\n            {\n                t = fast::clamp(((dot(r, _1322) * _1353) - _1338) / _1359, 0.0, 1.0);\n            }\n        }\n        return (p + _1322) + (_1328 * t);\n    }\n    float3 q = p;\n    float _1391 = dot(r, axis);\n    bool _1398;\n    if (_1309)\n    {\n        _1398 = abs(_1391) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1398 = _1309;\n    }\n    if (_1398)\n    {\n        float _1408 = dot(c - p, axis) / _1391;\n        if (_1408 > 0.0)\n        {\n            q = p + (r * _1408);\n        }\n    }\n    float3 _1421 = q - c;\n    float2 xy = float2(dot(_1421, ru), dot(_1421, uu));\n    if (shape > 0.5)\n    {\n        float _1436 = length(xy);\n        if (_1436 > hx)\n        {\n            xy *= (hx / _1436);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1229 = dot(d, right);\n    float _1233 = dot(d, up);\n    float _1244;\n    if (((_1229 * _1229) + (_1233 * _1233)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1244 = precise::atan2(_1233, _1229) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1244 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1244 - floor(_1244)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _934 = abs(d);\n    float _936 = _934.x;\n    float _938 = _934.y;\n    bool _939 = _936 >= _938;\n    bool _947;\n    if (_939)\n    {\n        _947 = _936 >= _934.z;\n    }\n    else\n    {\n        _947 = _939;\n    }\n    int _948;\n    if (_947)\n    {\n        _948 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _961;\n        if (_938 >= _934.z)\n        {\n            _961 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _961 = (d.z > 0.0) ? 4 : 5;\n        }\n        _948 = _961;\n    }\n    return _948;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1155 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1168 = abs(_1155 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1174 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1174 * 4096.0), _1174);\n    float2 param_1 = fract(_1155);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1168.x, _1168.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1474 = fa_light_base(param, _1062);\n    bool _1478 = _1062.fa_ambient.w > 4.5;\n    int param_1 = _1474;\n    float4 _1482 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1474 + 1;\n    float4 _1487 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1490 = _1487.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1500 = _1478 && (_1490 > 2.5);\n    fa_light_is_area = _1500;\n    bool _1502 = _1490 < 0.5;\n    float3 l;\n    if (_1502)\n    {\n        l = fast::normalize(_1482.xyz);\n        if (_1478)\n        {\n            int param_3 = _1474 + 6;\n            float4 _1516 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1518 = _1516.z;\n            if (_1518 > 0.5)\n            {\n                int param_4 = _1474 + 4;\n                float4 _1526 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1474 + 5;\n                float4 _1531 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1552 = _1518 < 1.5;\n                bool _1559;\n                if (!_1552)\n                {\n                    _1559 = _1518 > 2.5;\n                }\n                else\n                {\n                    _1559 = _1552;\n                }\n                if (_1559)\n                {\n                    float2 param_6 = _1516.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1526.xyz) * _1526.w, (-dot(world_pos, _1531.xyz)) * _1531.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1518 > 1.5)\n                {\n                    int param_8 = _1474 + 7;\n                    int param_9 = _1474 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1516.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1599 = _1482.xyz;\n        float3 _1601 = _1599 - world_pos;\n        float3 to_light = _1601;\n        float _1604 = length(_1601);\n        float reach = _1604;\n        bool front = true;\n        if (_1500)\n        {\n            int param_14 = _1474 + 7;\n            reach = fast::max(_1604 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1474 + 4;\n            float4 _1627 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1474 + 5;\n            float4 _1632 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1474 + 6;\n            float4 _1637 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1638 = _1637.w;\n            int param_18 = _1474 + 2;\n            float3 _1645 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1647 = _1638 > 1.5;\n            bool _1655;\n            if (!_1647)\n            {\n                _1655 = dot(_1645, to_light) < 0.0;\n            }\n            else\n            {\n                _1655 = _1647;\n            }\n            front = _1655;\n            float3 r = float3(0.0);\n            bool _1661 = _1062.fa_stereo_px.x > 0.0;\n            bool _1672;\n            if (_1661)\n            {\n                _1672 = gl_FragCoord.x >= _1062.fa_stereo_px.x;\n            }\n            else\n            {\n                _1672 = _1661;\n            }\n            float4 _1673;\n            if (_1672)\n            {\n                _1673 = _1062.fa_camera_pos_r;\n            }\n            else\n            {\n                _1673 = _1062.fa_camera_pos;\n            }\n            float3 _1686 = _1673.xyz - world_pos;\n            bool _1690 = dot(n, n) > 0.5;\n            bool _1698;\n            if (_1690)\n            {\n                _1698 = dot(_1686, _1686) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1698 = _1690;\n            }\n            if (_1698)\n            {\n                r = reflect(-fast::normalize(_1686), fast::normalize(n));\n            }\n            float3 param_19 = _1599;\n            float3 param_20 = _1645;\n            float3 param_21 = _1627.xyz;\n            float3 param_22 = _1632.xyz;\n            float param_23 = _1627.w;\n            float param_24 = _1632.w;\n            float param_25 = _1638;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1734 = length(to_light);\n        dist = _1734;\n        l = to_light / float3(fast::max(_1734, 9.9999997473787516355514526367188e-05));\n        float _1748 = reach / fast::max(_1482.w, 0.001000000047497451305389404296875);\n        float _1754 = fast::clamp(1.0 - (_1748 * _1748), 0.0, 1.0);\n        float _1756;\n        if (front)\n        {\n            _1756 = _1754 * _1754;\n        }\n        else\n        {\n            _1756 = 0.0;\n        }\n        atten = _1756;\n        bool _1767 = _1490 < 2.5;\n        if ((_1490 > 1.5) && _1767)\n        {\n            int param_28 = _1474 + 2;\n            float4 _1775 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _1785 = _1775.w;\n            int param_29 = _1474 + 3;\n            float4 _1790 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _1791 = _1790.x;\n            float cos_inner = _1791;\n            if (_1791 > 1.5)\n            {\n                cos_inner = mix(_1785, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1785, cos_inner, dot(-l, fast::normalize(_1775.xyz)));\n        }\n        if (_1478 && (_1490 < 1.5))\n        {\n            int param_30 = _1474 + 6;\n            float4 _1815 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_1815.z > 0.5)\n            {\n                float3 _1823 = -to_light;\n                int param_31 = _1474 + 4;\n                int param_32 = _1474 + 5;\n                float3 _1837 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1841 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1850 = float3(dot(_1823, _1837), dot(_1823, _1841), dot(_1823, cross(_1837, _1841)));\n                float3 param_33 = _1850;\n                int _1854 = fa_cube_face(param_33);\n                int param_34 = _1854;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1881 = float2(dot(_1850, cross(param_35, param_36)), dot(_1850, param_36)) / float2(fast::max(dot(_1850, param_35), 9.9999997473787516355514526367188e-05));\n                int _1885 = _1854 / 3;\n                float2 param_37 = _1815.xy + (float2(float(_1854 - (_1885 * 3)), float(_1885)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _1881.x), 0.5 - (0.5 * _1881.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1474 + 7;\n            float4 _1915 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_1915.z > 0.5)\n            {\n                int param_40 = _1474 + 2;\n                int param_41 = _1474 + 4;\n                int param_42 = _1474 + 5;\n                float2 param_43 = _1915.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1478 && _1767)\n            {\n                int param_48 = _1474 + 6;\n                float4 _1962 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1474 + 7;\n                float4 _1967 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _1970 = _1962.z > 0.5;\n                bool _1977;\n                if (!_1970)\n                {\n                    _1977 = _1967.z > 0.5;\n                }\n                else\n                {\n                    _1977 = _1970;\n                }\n                if (_1977)\n                {\n                    int param_50 = _1474 + 2;\n                    float4 _1984 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _1988 = fast::normalize(_1984.xyz);\n                    int param_51 = _1474 + 4;\n                    float4 _1993 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1474 + 5;\n                    float4 _1998 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_1970)\n                    {\n                        float3 _2006 = -to_light;\n                        float _2013 = _1984.w;\n                        float _2029 = 0.5 / fast::max(dot(_2006, _1988) * (sqrt(fast::max(1.0 - (_2013 * _2013), 0.0)) / fast::max(_2013, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _1962.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2006, _1993.xyz) * _2029), 0.5 - (dot(_2006, _1998.xyz) * _2029));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1967.z > 0.5)\n                    {\n                        float2 param_55 = _1967.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1988;\n                        float3 param_58 = _1993.xyz;\n                        float3 param_59 = _1998.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12908 = _1487.xyz * atten;\n    if (_1478)\n    {\n        _12908 *= fa_light_tint;\n    }\n    int _2098;\n    if (_1502)\n    {\n        _2098 = 0;\n    }\n    else\n    {\n        _2098 = ((_1490 > 1.5) && (_1490 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _12908, atten, 1.0, dist, _2098 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _7954 = n < 0;\n    bool _7961;\n    if (!_7954)\n    {\n        _7961 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _7961 = _7954;\n    }\n    if (_7961)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7969 = fa_cl_light(param, fa_shadow_smp, _1062, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _7969;\n    float _7973 = fa_baked_keep(param_1, fa_pv_cover, fa_shadow_smp, _1062, fa_light_tex, fa_lm);\n    if (_7973 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7969;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7989 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1062, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _7989.direction, _7989.color * _7973, _7989.attenuation * _7973, _7989.shadow, _7989._distance, _7989.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1062) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5490 = clamp(p, int2(0), size - int2(1));\n    float4 _5497 = fa_screen_tex.read(uint2(_5490), 0);\n    bool _5500 = _5497.w > 0.5;\n    bool _5510;\n    if (_5500)\n    {\n        _5510 = abs(d - _5497.x) <= tol;\n    }\n    else\n    {\n        _5510 = _5500;\n    }\n    if (_5510)\n    {\n        best = fast::min(best, mod(floor(_5497.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5490;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2853)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3687 = int(face.y + 0.5);\n    int _3698 = 32 >> _3687;\n    int _3701 = 32 >> ((want < _3687) ? _3687 : want);\n    int n = _3701;\n    float2 _3713 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3725 = int2(fast::clamp(floor(_3713 * float(_3701)), float2(0.0), float2(float(_3701 - 1))));\n    int2 page = _3725;\n    int _3743 = (((((_3698 * _3698) - (_3701 * _3701)) * 4) / 3) + (_3725.y * _3701)) + _3725.x;\n    int param = int(face.x + 0.5) + (_3743 >> 2);\n    float4 _3753 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3756 = _3743 & 3;\n    float _3760;\n    if (_3756 == 0)\n    {\n        _3760 = _3753.x;\n    }\n    else\n    {\n        float _3768;\n        if (_3756 == 1)\n        {\n            _3768 = _3753.y;\n        }\n        else\n        {\n            float _3776;\n            if (_3756 == 2)\n            {\n                _3776 = _3753.z;\n            }\n            else\n            {\n                _3776 = _3753.w;\n            }\n            _3768 = _3776;\n        }\n        _3760 = _3768;\n    }\n    if (_3760 < 0.5)\n    {\n        return -1;\n    }\n    int _3795 = int(_3760 + 0.5);\n    int _3799 = (_3795 >> 14) & 15;\n    int _3801 = 32 >> _3799;\n    n = _3801;\n    float _3804 = float(_3801);\n    page = int2(fast::clamp(floor(_3713 * _3804), float2(0.0), float2(float(_3801 - 1))));\n    int _3816 = (_3795 & 16383) - 1;\n    int _3821 = int(_2853.fa_vsm_az.w + 0.5);\n    float _3832 = ((2.0 * face.z) * q.z) / (_3804 * 128.0);\n    float _3837;\n    if (biases.y > 0.0)\n    {\n        _3837 = biases.y;\n    }\n    else\n    {\n        _3837 = 1.5 * _3832;\n    }\n    float3 _3851 = q + (dq * _3837);\n    float _3859 = _3851.z;\n    int _3879 = _3816 / _3821;\n    float2 _3889 = float2(float(_3816 - (_3879 * _3821)), float(_3879)) * 136.0;\n    uv = ((_3889 + float2(4.0)) + fast::clamp(((((_3851.xy / float2((2.0 * face.z) * fast::max(_3859, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2853.fa_vsm_atlas.xy;\n    rect = float4((_3889 + float2(0.5)) / _2853.fa_vsm_atlas.xy, (_3889 + float2(135.5)) / _2853.fa_vsm_atlas.xy);\n    float _3919;\n    if (biases.x > 0.0)\n    {\n        _3919 = biases.x;\n    }\n    else\n    {\n        _3919 = 1.5 * _3832;\n    }\n    z = float4(_3859 - (_3919 * (1.0 + (0.5 * biases.z))), _3832, (_3832 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3795 >> 18);\n    return _3799;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2900 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2904;\n    if (conv.x < 0.5)\n    {\n        _2904 = _2900;\n    }\n    else\n    {\n        _2904 = (conv.y * conv.z) / (conv.z - (_2900 * (conv.z - conv.y)));\n    }\n    return _2904;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1062, thread float4& gl_FragCoord)\n{\n    float _2802;\n    if (gl_FragCoord.x >= _1062.fa_stereo_px.x)\n    {\n        _2802 = _1062.fa_stereo_px.x;\n    }\n    else\n    {\n        _2802 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2802, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2950 = fa_shadow_noise(_1062, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2956 = float2(cos(_2950), sin(_2950));\n    float2 dir = _2956;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2965;\n        if (k < 0.0)\n        {\n            _2965 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2965 = k;\n        }\n        float _2988 = fast::clamp((_2965 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3006 = sqrt((float(i) + 0.5) * 0.0625) * _2988;\n            float2 param_3 = uv + (dir * (_2853.fa_shadow_bias.zw * _3006));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3020 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3020 < (zr - (_3006 * plane)))\n            {\n                sum += _3020;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3048 = sum / cnt;\n        float _3058;\n        if (k < 0.0)\n        {\n            _3058 = (-k) / fast::max(_3048, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3058 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3048, 0.0) * unit) * _3058) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2956;\n    }\n    float lit = 0.0;\n    int _3092 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3092; i_1++)\n    {\n        float _3111 = sqrt((float(i_1) + 0.5) / float(_3092)) * radius;\n        float2 param_7 = uv + (dir * (_2853.fa_shadow_bias.zw * _3111));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3111 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3092);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex)\n{\n    bool _3953 = _1062.fa_pbr.z < 0.5;\n    bool _3960;\n    if (!_3953)\n    {\n        _3960 = _2853.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3960 = _3953;\n    }\n    if (_3960)\n    {\n        return 1.0;\n    }\n    int param = (int(_2853.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3973 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _3974 = _3973.x;\n    if (_3974 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3983 = int(_3974 + 0.5);\n    int param_1 = _3983;\n    float4 _3987 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _3983 + 1;\n    float4 _3992 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _3995 = _3987.y;\n    if (_3995 > 0.0)\n    {\n        float _4012 = 1.0 - smoothstep(0.75 * _3995, _3995, length(world - _2853.fa_shadow_eye.xyz));\n        fade = _4012;\n        if (_4012 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4020 = _3987.x;\n    bool _4021 = _4020 > 2.5;\n    int face = 0;\n    bool _4025 = _4020 > 3.5;\n    bool _4037;\n    if (!_4025)\n    {\n        bool _4030 = !_4021;\n        bool _4036;\n        if (_4030)\n        {\n            _4036 = _4020 > 1.5;\n        }\n        else\n        {\n            _4036 = _4030;\n        }\n        _4037 = _4036;\n    }\n    else\n    {\n        _4037 = _4025;\n    }\n    if (_4037)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4051 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4057 = sqrt(1.0 - (_4051 * _4051));\n    int _4062 = int(_3987.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4021)\n    {\n        int param_4 = _3983 + 2;\n        float4 _4081 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_3983 + 3) + face;\n        float4 _4088 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4088.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4099 = world - lpos;\n        float3 axis;\n        if (_4025)\n        {\n            int param_6 = face;\n            float3 param_7 = _4099;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4057;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3983 + 4;\n            float3 _4129 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _3983 + 5;\n            float3 _4135 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _3983 + 6;\n            float3 _4141 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4099, _4129), dot(_4099, _4135), dot(_4099, _4141));\n            float3 _4161 = float3(dot(n, _4129), dot(n, _4135), dot(n, _4141));\n            axis = _4161;\n            dq = _4161 * _4057;\n        }\n        planes = _4081.xy;\n        bool _4171 = q.z < _4081.x;\n        bool _4180;\n        if (!_4171)\n        {\n            _4180 = q.z > planes.y;\n        }\n        else\n        {\n            _4180 = _4171;\n        }\n        bool _4193;\n        if (!_4180)\n        {\n            _4193 = abs(q.x) > (_4081.w * q.z);\n        }\n        else\n        {\n            _4193 = _4180;\n        }\n        bool _4206;\n        if (!_4193)\n        {\n            _4206 = abs(q.y) > (_4081.w * q.z);\n        }\n        else\n        {\n            _4206 = _4193;\n        }\n        if (_4206)\n        {\n            return 1.0;\n        }\n        float _4213 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3992.xy, fast::min(sqrt(1.0 - (_4213 * _4213)) / fast::max(abs(dot(n, _4099)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4088.xy, _4081.w, 0.0);\n        int _4286 = clamp(int(floor(log2(fast::max(fast::max((_2853.fa_vsm_sel.x * dot(world - _2853.fa_shadow_eye.xyz, _2853.fa_shadow_fwd.xyz)) + _2853.fa_vsm_sel.y, 0.0) / fast::max(_4081.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3992.z)), int(_4088.z + 0.5), 5);\n        own = _4286;\n        bool _4291 = (_4062 == 2) && (_4286 < 5);\n        wide = _4291;\n        tries = _4291 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4300 = (_3983 + 2) + (face * 6);\n        int param_15 = _4300;\n        int param_16 = _4300 + 1;\n        int param_17 = _4300 + 3;\n        float4 _4314 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4300 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4300 + 5;\n        float4 _4323 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4335 = _4323.x * fast::max(dot(_4314, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4352 = fast::clamp(dot(n, _4314.xyz), -1.0, 1.0);\n        float _4371 = fast::min(sqrt(1.0 - (_4352 * _4352)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4314, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4374 = _3992.y;\n        float _4376;\n        if (_4374 > 0.0)\n        {\n            _4376 = _4374;\n        }\n        else\n        {\n            _4376 = 1.5 * _4335;\n        }\n        float4 _4396 = float4(world + (n * (_4376 * _4057)), 1.0);\n        float _4400 = dot(_4314, _4396);\n        if (_4400 < _4323.y)\n        {\n            return 1.0;\n        }\n        float2 _4417 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4396), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4396)) / float2(_4400);\n        uv = _4417;\n        bool _4422 = _4417.x < rect.x;\n        bool _4431;\n        if (!_4422)\n        {\n            _4431 = uv.x > rect.z;\n        }\n        else\n        {\n            _4431 = _4422;\n        }\n        bool _4440;\n        if (!_4431)\n        {\n            _4440 = uv.y < rect.y;\n        }\n        else\n        {\n            _4440 = _4431;\n        }\n        bool _4449;\n        if (!_4440)\n        {\n            _4449 = uv.y > rect.w;\n        }\n        else\n        {\n            _4449 = _4440;\n        }\n        if (_4449)\n        {\n            return 1.0;\n        }\n        float _4455 = _3992.x;\n        float _4457;\n        if (_4455 > 0.0)\n        {\n            _4457 = _4455;\n        }\n        else\n        {\n            _4457 = 1.5 * _4335;\n        }\n        z = float4(_4400 - (_4457 * (1.0 + (0.5 * _4371))), _4335, (_4335 * fast::min(_4371, 3.0)) * 0.5, 0.0);\n        planes = _4323.yz;\n    }\n    float s = -1.0;\n    int _4497;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4529;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4021)\n        {\n            if (wide)\n            {\n                _4497 = min((own + 2), 5);\n            }\n            else\n            {\n                _4497 = own;\n            }\n            int param_20 = _4497;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4518 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _2853);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4518;\n            if (_4518 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4529 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4529 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4062;\n        float param_37 = _3987.w;\n        float param_38 = _4529;\n        float _4572 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1062, gl_FragCoord, _2853, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4572 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4572;\n        if (_4021)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4592;\n    if (s < 0.0)\n    {\n        _4592 = 1.0;\n    }\n    else\n    {\n        _4592 = mix(1.0, s, fade);\n    }\n    return _4592;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5530 = _1062.fa_ct_b.w > 0.5;\n    bool _5536;\n    if (_5530)\n    {\n        _5536 = _1062.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5536 = _5530;\n    }\n    bool _5542;\n    if (_5536)\n    {\n        _5542 = _2853.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5542 = _5536;\n    }\n    if (_5542)\n    {\n        int param = (int(_2853.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5554 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _5555 = _5554.z;\n        if (_5555 > 0.5)\n        {\n            traced = true;\n            float _5568 = dot(_1062.fa_ct_fwd.xyz, world) + _1062.fa_ct_fwd.w;\n            float _5574 = ((0.00200000009499490261077880859375 * _5568) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5580 = float4(world, 1.0);\n            float _5585 = dot(_1062.fa_ct_vpw, _5580);\n            if (_5585 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5602 = float2(dot(_1062.fa_ct_vpx, _5580), dot(_1062.fa_ct_vpy, _5580)) / float2(_5585);\n                float _5607 = (_5602.x * 0.5) + 0.5;\n                float _5611;\n                if (_1062.fa_ct_a.y > 0.5)\n                {\n                    _5611 = (_5602.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5611 = 0.5 - (_5602.y * 0.5);\n                }\n                bool _5627 = _5607 >= 0.0;\n                bool _5633;\n                if (_5627)\n                {\n                    _5633 = _5607 < 1.0;\n                }\n                else\n                {\n                    _5633 = _5627;\n                }\n                bool _5639;\n                if (_5633)\n                {\n                    _5639 = _5611 >= 0.0;\n                }\n                else\n                {\n                    _5639 = _5633;\n                }\n                bool _5645;\n                if (_5639)\n                {\n                    _5645 = _5611 < 1.0;\n                }\n                else\n                {\n                    _5645 = _5639;\n                }\n                if (_5645)\n                {\n                    int2 _5652 = int2(_1062.fa_ct_a.zw);\n                    int2 _5663 = clamp(int2(float2(_5607, _5611) * _1062.fa_ct_a.zw), int2(0), _5652 - int2(1));\n                    bool _5666 = _5555 < 1.5;\n                    float _5667;\n                    if (_5666)\n                    {\n                        _5667 = 1.0;\n                    }\n                    else\n                    {\n                        _5667 = (_5555 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5681 = fa_screen_tex.read(uint2(_5663), 0);\n                    bool _5684 = _5681.w > 0.5;\n                    bool _5694;\n                    if (_5684)\n                    {\n                        _5694 = abs(_5568 - _5681.x) <= _5574;\n                    }\n                    else\n                    {\n                        _5694 = _5684;\n                    }\n                    if (_5694)\n                    {\n                        best = mod(floor(_5681.z / _5667), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5663;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5663 + int2(-1);\n                        int2 param_2 = _5652;\n                        float param_3 = _5568;\n                        float param_4 = _5574;\n                        float param_5 = _5667;\n                        float param_6 = best;\n                        float _5719 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5719;\n                        int2 param_7 = _5663 + int2(0, -1);\n                        int2 param_8 = _5652;\n                        float param_9 = _5568;\n                        float param_10 = _5574;\n                        float param_11 = _5667;\n                        float param_12 = _5719;\n                        float _5734 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5734;\n                        int2 param_13 = _5663 + int2(1, -1);\n                        int2 param_14 = _5652;\n                        float param_15 = _5568;\n                        float param_16 = _5574;\n                        float param_17 = _5667;\n                        float param_18 = _5734;\n                        float _5749 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5749;\n                        int2 param_19 = _5663 + int2(-1, 0);\n                        int2 param_20 = _5652;\n                        float param_21 = _5568;\n                        float param_22 = _5574;\n                        float param_23 = _5667;\n                        float param_24 = _5749;\n                        float _5764 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5764;\n                        int2 param_25 = _5663 + int2(1, 0);\n                        int2 param_26 = _5652;\n                        float param_27 = _5568;\n                        float param_28 = _5574;\n                        float param_29 = _5667;\n                        float param_30 = _5764;\n                        float _5779 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5779;\n                        int2 param_31 = _5663 + int2(-1, 1);\n                        int2 param_32 = _5652;\n                        float param_33 = _5568;\n                        float param_34 = _5574;\n                        float param_35 = _5667;\n                        float param_36 = _5779;\n                        float _5794 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5794;\n                        int2 param_37 = _5663 + int2(0, 1);\n                        int2 param_38 = _5652;\n                        float param_39 = _5568;\n                        float param_40 = _5574;\n                        float param_41 = _5667;\n                        float param_42 = _5794;\n                        float _5809 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5809;\n                        int2 param_43 = _5663 + int2(1);\n                        int2 param_44 = _5652;\n                        float param_45 = _5568;\n                        float param_46 = _5574;\n                        float param_47 = _5667;\n                        float param_48 = _5809;\n                        float _5824 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5824;\n                    }\n                    if ((_1062.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5843 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5652.x, 0))), 0);\n                        float _5847;\n                        if (_5666)\n                        {\n                            _5847 = _5843.y;\n                        }\n                        else\n                        {\n                            float _5855;\n                            if (_5555 < 2.5)\n                            {\n                                _5855 = _5843.z;\n                            }\n                            else\n                            {\n                                _5855 = _5843.w;\n                            }\n                            _5847 = _5855;\n                        }\n                        if (_5847 < 16777214.0)\n                        {\n                            float param_49 = _5847;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5874 = !traced;\n    bool _5881;\n    if (!_5874)\n    {\n        _5881 = _1062.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5881 = _5874;\n    }\n    if (_5881)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5894 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1062, fa_light_tex, gl_FragCoord, _2853, fa_shadow_tex);\n        m = _5894;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2853)\n{\n    float _2841;\n    if (i == 0)\n    {\n        _2841 = _2853.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2859;\n        if (i == 1)\n        {\n            _2859 = _2853.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2867;\n            if (i == 2)\n            {\n                _2867 = _2853.fa_shadow_split.z;\n            }\n            else\n            {\n                _2867 = _2853.fa_shadow_split.w;\n            }\n            _2859 = _2867;\n        }\n        _2841 = _2859;\n    }\n    return _2841;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2853)\n{\n    float _3157 = fast::max(_2853.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3162 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3168 = sqrt(1.0 - (_3162 * _3162));\n    float _3176 = fast::min(_3168 / fast::max(_3162, 0.20000000298023223876953125), 4.0);\n    float _3181;\n    if (_2853.fa_shadow_bias.y > 0.0)\n    {\n        _3181 = _2853.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3181 = 1.5 * _2853.fa_shadow_info[ci].x;\n    }\n    float4 _3206 = _2853.fa_shadow_mat[ci] * float4(world + (n * (_3181 * _3168)), 1.0);\n    rect = _2853.fa_shadow_rect[ci];\n    uv = _3206.xy;\n    z = float4(0.0);\n    float _3214 = _3206.x;\n    bool _3217 = _3214 < rect.x;\n    bool _3226;\n    if (!_3217)\n    {\n        _3226 = _3214 > rect.z;\n    }\n    else\n    {\n        _3226 = _3217;\n    }\n    bool _3235;\n    if (!_3226)\n    {\n        _3235 = _3206.y < rect.y;\n    }\n    else\n    {\n        _3235 = _3226;\n    }\n    bool _3244;\n    if (!_3235)\n    {\n        _3244 = _3206.y > rect.w;\n    }\n    else\n    {\n        _3244 = _3235;\n    }\n    bool _3251;\n    if (!_3244)\n    {\n        _3251 = _3206.z > 1.0;\n    }\n    else\n    {\n        _3251 = _3244;\n    }\n    if (_3251)\n    {\n        return false;\n    }\n    float _3260;\n    if (_2853.fa_shadow_bias.x > 0.0)\n    {\n        _3260 = _2853.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3260 = 1.5 * _2853.fa_shadow_info[ci].x;\n    }\n    z = float4(_3206.z - ((_3260 * (1.0 + (0.5 * _3176))) / _3157), _2853.fa_shadow_info[ci].x, _3157, ((_2853.fa_shadow_info[ci].x * fast::min(_3176, 3.0)) * 0.5) / _3157);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2853)\n{\n    int param = (int(_2853.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2853)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3310 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _2853);\n    int _3313 = entry & 3;\n    float _3316;\n    if (_3313 == 0)\n    {\n        _3316 = _3310.x;\n    }\n    else\n    {\n        float _3324;\n        if (_3313 == 1)\n        {\n            _3324 = _3310.y;\n        }\n        else\n        {\n            float _3332;\n            if (_3313 == 2)\n            {\n                _3332 = _3310.z;\n            }\n            else\n            {\n                _3332 = _3310.w;\n            }\n            _3324 = _3332;\n        }\n        _3316 = _3324;\n    }\n    return _3316;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2853)\n{\n    float _3359 = 0.125 * exp2(float(level0));\n    float _3365 = exp2(float(got - level0));\n    float _3388 = _3359 * _3365;\n    return float4(_2853.fa_vsm_win[got].xy + (floor((page + floor(((_2853.fa_vsm_win[level0].xy - _2853.fa_vsm_win[got].xy) / float2(_3359)) + float2(0.5))) / float2(_3365)) * _3388), _3388, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2853)\n{\n    float _3407 = 0.125 * exp2(float(level0));\n    float2 _3416 = floor((at - _2853.fa_vsm_win[level0].xy) / float2(_3407));\n    float _3418 = _3416.x;\n    bool _3419 = _3418 < 0.0;\n    bool _3426;\n    if (!_3419)\n    {\n        _3426 = _3416.y < 0.0;\n    }\n    else\n    {\n        _3426 = _3419;\n    }\n    bool _3433;\n    if (!_3426)\n    {\n        _3433 = _3418 >= 64.0;\n    }\n    else\n    {\n        _3433 = _3426;\n    }\n    bool _3440;\n    if (!_3433)\n    {\n        _3440 = _3416.y >= 64.0;\n    }\n    else\n    {\n        _3440 = _3433;\n    }\n    if (_3440)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3456 = (int2(_2853.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3416)) & int2(63);\n    int param = level0;\n    int param_1 = (_3456.y * 64) + _3456.x;\n    float _3468 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _2853);\n    if (_3468 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3480 = (int(_3468 + 0.5) >> 14) & 15;\n    if (_3480 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3480;\n        float2 param_4 = _3416;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2853).xyz, _3468);\n    }\n    return float4(_2853.fa_vsm_win[level0].xy + (_3416 * _3407), _3407, _3468);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2853)\n{\n    int _3517 = int(found.w + 0.5);\n    int _3525 = (_3517 & 16383) - 1;\n    int _3531 = int(_2853.fa_vsm_az.w + 0.5);\n    float _3535 = found.z * 0.0078125;\n    float _3540;\n    if (_2853.fa_shadow_bias.y > 0.0)\n    {\n        _3540 = _2853.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3540 = found.z * 0.01171875;\n    }\n    float _3553 = _3540 * b.z;\n    int _3579 = _3525 / _3531;\n    float2 _3590 = float2(float(_3525 - (_3579 * _3531)), float(_3579)) * 136.0;\n    uv = ((_3590 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3553)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2853.fa_vsm_atlas.xy;\n    rect = float4((_3590 + float2(0.5)) / _2853.fa_vsm_atlas.xy, (_3590 + float2(135.5)) / _2853.fa_vsm_atlas.xy);\n    float _3624 = fast::max(_2853.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3629;\n    if (_2853.fa_shadow_bias.x > 0.0)\n    {\n        _3629 = _2853.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3629 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3553)) - _2853.fa_vsm_ax.w) * _2853.fa_vsm_ay.w, 0.0, 1.0) - ((_3629 * (1.0 + (0.5 * b.w))) / _3624), _3535, _3624, ((_3535 * fast::min(b.w, 3.0)) * 0.5) / _3624);\n    fa_vsm_fresh = float(_3517 >> 18);\n    return (_3517 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex)\n{\n    if (_1062.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4612 = int(_2853.fa_shadow_cfg.x + 0.5);\n    if (_4612 < 1)\n    {\n        return 1.0;\n    }\n    bool _4621 = _2853.fa_shadow_lcfg.y > 0.5;\n    float _4631 = dot(world - _2853.fa_shadow_eye.xyz, _2853.fa_shadow_fwd.xyz);\n    float _4634;\n    if (_4621)\n    {\n        _4634 = _2853.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4612 - 1;\n        _4634 = fa_shadow_split_at(param, _2853);\n    }\n    if (_4631 > _4634)\n    {\n        return 1.0;\n    }\n    int _4656 = int(_2853.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4621)\n    {\n        int _4673 = int(_2853.fa_vsm_sel.w + 0.5);\n        float _4688 = log2(fast::max(((_2853.fa_vsm_sel.x * _4631) + _2853.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2853.fa_vsm_sel.z;\n        int _4693 = clamp(int(floor(_4688)), 0, _4673);\n        own = _4693;\n        if (((_2853.fa_shadow_cfg.y > 0.0) && (_4688 > 0.0)) && (_4693 < _4673))\n        {\n            t = fast::clamp((fract(_4688) - (1.0 - _2853.fa_shadow_cfg.y)) / _2853.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4718 = (_4656 == 2) && (own < _4673);\n        wide = _4718;\n        int _4720;\n        if (_4718)\n        {\n            _4720 = min((own + 2), _4673);\n        }\n        else\n        {\n            _4720 = own;\n        }\n        m = _4720;\n        end = _4673 + 1;\n        tries = _4673 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4736 = _4612 > 1;\n        bool _4743;\n        if (_4736)\n        {\n            _4743 = _4631 > _2853.fa_shadow_split.x;\n        }\n        else\n        {\n            _4743 = _4736;\n        }\n        if (_4743)\n        {\n            m = 1;\n        }\n        bool _4747 = _4612 > 2;\n        bool _4754;\n        if (_4747)\n        {\n            _4754 = _4631 > _2853.fa_shadow_split.y;\n        }\n        else\n        {\n            _4754 = _4747;\n        }\n        if (_4754)\n        {\n            m = 2;\n        }\n        bool _4758 = _4612 > 3;\n        bool _4765;\n        if (_4758)\n        {\n            _4765 = _4631 > _2853.fa_shadow_split.z;\n        }\n        else\n        {\n            _4765 = _4758;\n        }\n        if (_4765)\n        {\n            m = 3;\n        }\n        int _4769 = min(_4612, 4);\n        end = _4769;\n        tries = _4769;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4621)\n    {\n        pa = float4(dot(world, _2853.fa_vsm_ax.xyz), dot(world, _2853.fa_vsm_ay.xyz), dot(n, _2853.fa_vsm_ax.xyz), dot(n, _2853.fa_vsm_ay.xyz));\n        float _4805 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4811 = sqrt(1.0 - (_4805 * _4805));\n        pb = float4(dot(world, _2853.fa_vsm_az.xyz), dot(n, _2853.fa_vsm_az.xyz), _4811, fast::min(_4811 / fast::max(_4805, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4904;\n    int _4975;\n    float _5003;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4621)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4858 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _2853);\n            float _4860 = _4858.w;\n            bool _4861 = _4860 >= 0.0;\n            has = _4861;\n            none = (_4860 > (-1.5)) && (!_4861);\n            if (_4861)\n            {\n                float4 param_3 = _4858;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4881 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2853);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4881;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4897 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2853);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4897;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4904 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4904 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4656;\n            float param_25 = _2853.fa_shadow_cfg.w;\n            float param_26 = _4904;\n            float _4946 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1062, gl_FragCoord, _2853, fa_shadow_tex);\n            v = _4946;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4975 = end;\n            }\n            else\n            {\n                _4975 = m + 1;\n            }\n            m = _4975;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4621)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2853.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5003 = fa_shadow_split_at(param_27, _2853);\n                }\n                else\n                {\n                    _5003 = _2853.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5022 = _2853.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2853) - _5003, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4631 - (fa_shadow_split_at(param_29, _2853) - _5022)) / _5022, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4621)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4621)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5071 = fast::max(_2853.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2853.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4631 - (_2853.fa_shadow_split.x - _5071)) / _5071, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5092;\n        if ((found + 1) < _4612)\n        {\n            _5092 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5092 = 1.0;\n        }\n        s = mix(s, _5092, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5282 = _1062.fa_ct_b.y > 0.5;\n    bool _5288;\n    if (_5282)\n    {\n        _5288 = _1062.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5288 = _5282;\n    }\n    if (_5288)\n    {\n        float _5302 = dot(_1062.fa_ct_fwd.xyz, fa_world_pos) + _1062.fa_ct_fwd.w;\n        float4 _5310 = float4(fa_world_pos, 1.0);\n        float _5316 = dot(_1062.fa_ct_vpw, _5310);\n        if (_5316 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5335 = float2(dot(_1062.fa_ct_vpx, _5310), dot(_1062.fa_ct_vpy, _5310)) / float2(_5316);\n            float _5340 = (_5335.x * 0.5) + 0.5;\n            float _5344;\n            if (_1062.fa_ct_a.y > 0.5)\n            {\n                _5344 = (_5335.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5344 = 0.5 - (_5335.y * 0.5);\n            }\n            bool _5360 = _5340 >= 0.0;\n            bool _5366;\n            if (_5360)\n            {\n                _5366 = _5340 < 1.0;\n            }\n            else\n            {\n                _5366 = _5360;\n            }\n            bool _5372;\n            if (_5366)\n            {\n                _5372 = _5344 >= 0.0;\n            }\n            else\n            {\n                _5372 = _5366;\n            }\n            bool _5378;\n            if (_5372)\n            {\n                _5378 = _5344 < 1.0;\n            }\n            else\n            {\n                _5378 = _5372;\n            }\n            if (_5378)\n            {\n                int2 _5394 = clamp(int2(float2(_5340, _5344) * _1062.fa_ct_a.zw), int2(0), int2(_1062.fa_ct_a.zw) - int2(1));\n                float4 _5401 = fa_screen_tex.read(uint2(_5394), 0);\n                bool _5404 = _5401.w > 0.5;\n                bool _5420;\n                if (_5404)\n                {\n                    _5420 = abs(_5302 - _5401.x) <= (((0.00200000009499490261077880859375 * _5302) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5420 = _5404;\n                }\n                if (_5420)\n                {\n                    rt_hit = true;\n                    rt_vis = _5401.y;\n                    if (_1062.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5440 = fa_screen_tex.read(uint2((_5394 + int2(int(_1062.fa_ct_a.z), 0))), 0);\n                        float _5441 = _5440.x;\n                        if (_5441 < 16777214.0)\n                        {\n                            float param = _5441;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5454 = _1062.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5454)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5467 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1062, fa_light_tex, gl_FragCoord, _2853, fa_shadow_tex);\n        sun = _5467;\n    }\n    if (rt_hit)\n    {\n        float _5472;\n        if (_5454)\n        {\n            _5472 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5472 = rt_vis;\n        }\n        return _5472;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2853)\n{\n    bool _7329 = _1062.fa_ct_a.x < 0.5;\n    bool _7336;\n    if (!_7329)\n    {\n        _7336 = _2853.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7336 = _7329;\n    }\n    if (_7336)\n    {\n        return 1.0;\n    }\n    int param = (int(_2853.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7349 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _7350 = _7349.y;\n    float len = _7350;\n    if (_7350 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7360 = _1062.fa_stereo_px.x > 0.0;\n    bool _7368;\n    if (_7360)\n    {\n        _7368 = gl_FragCoord.x >= _1062.fa_stereo_px.x;\n    }\n    else\n    {\n        _7368 = _7360;\n    }\n    float4 _7369;\n    if (_7368)\n    {\n        _7369 = _1062.fa_camera_pos_r;\n    }\n    else\n    {\n        _7369 = _1062.fa_camera_pos;\n    }\n    float _7380 = length(world - _7369.xyz);\n    float _7389 = 1.0 - smoothstep(0.5 * _1062.fa_ct_b.x, _1062.fa_ct_b.x, _7380);\n    if (_7389 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7395 = len;\n    float _7398 = fast::min(_7395, 0.89999997615814208984375 * dist);\n    len = _7398;\n    float _7403 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7380);\n    float _7408 = _7403 + (0.5 * _7398);\n    float3 _7414 = world + (gn * _7403);\n    float _7416 = fa_shadow_noise(_1062, gl_FragCoord);\n    float occ = 0.0;\n    float _7477;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7431 = (float(k) + _7416) * 0.083333335816860198974609375;\n        float3 _7439 = _7414 + (l * (_7431 * len));\n        float4 _7445 = float4(_7439, 1.0);\n        float _7450 = dot(_1062.fa_ct_vpw, _7445);\n        if (_7450 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7468 = float2(dot(_1062.fa_ct_vpx, _7445), dot(_1062.fa_ct_vpy, _7445)) / float2(_7450);\n        float _7472 = _7468.x * 0.5;\n        float _7473 = _7472 + 0.5;\n        if (_1062.fa_ct_a.y > 0.5)\n        {\n            _7477 = (_7468.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7477 = 0.5 - (_7468.y * 0.5);\n        }\n        bool _7493 = _7473 < 0.0;\n        bool _7500;\n        if (!_7493)\n        {\n            _7500 = _7473 >= 1.0;\n        }\n        else\n        {\n            _7500 = _7493;\n        }\n        bool _7507;\n        if (!_7500)\n        {\n            _7507 = _7477 < 0.0;\n        }\n        else\n        {\n            _7507 = _7500;\n        }\n        bool _7514;\n        if (!_7507)\n        {\n            _7514 = _7477 >= 1.0;\n        }\n        else\n        {\n            _7514 = _7507;\n        }\n        if (_7514)\n        {\n            break;\n        }\n        float4 _7538 = fa_screen_tex.read(uint2(clamp(int2(float2(_7473, _7477) * _1062.fa_ct_a.zw), int2(0), int2(_1062.fa_ct_a.zw) - int2(1))), 0);\n        if (_7538.w < 0.5)\n        {\n            continue;\n        }\n        float _7556 = (dot(_1062.fa_ct_fwd.xyz, _7439) + _1062.fa_ct_fwd.w) - _7538.x;\n        if ((_7556 > _7403) && (_7556 < _7408))\n        {\n            occ = fast::max(occ, (1.0 - (_7431 * _7431)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7473, 0.5 - _7472), fast::min(_7477, 1.0 - _7477))));\n        }\n    }\n    return 1.0 - (occ * _7389);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _7726 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1062, fa_light_tex, fa_lm);\n    if (_7726 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1062, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7752 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1062, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _13089 = _7752.color;\n    float _13090 = _7752.attenuation;\n    float _13091 = _7752.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _7756 = shadow_always || fa_light_is_area;\n    bool _7763;\n    if (!_7756)\n    {\n        _7763 = _2853.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _7763 = _7756;\n    }\n    bool _7772;\n    if (!_7763)\n    {\n        _7772 = dot(seen, _7752.direction) > 0.0;\n    }\n    else\n    {\n        _7772 = _7763;\n    }\n    bool _7781;\n    if (!_7772)\n    {\n        _7781 = dot(coat, _7752.direction) > 0.0;\n    }\n    else\n    {\n        _7781 = _7772;\n    }\n    bool _7788;\n    if (_7781)\n    {\n        _7788 = _7752.type == 0;\n    }\n    else\n    {\n        _7788 = _7781;\n    }\n    if (_7788 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7752.direction;\n        float _7799 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1062, fa_light_tex, gl_FragCoord, _2853, fa_shadow_tex, fa_world_pos);\n        _13091 = _7799;\n        _13089 = (_13089 * _7799) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7816;\n        if (_7781)\n        {\n            _7816 = _7752.type != 0;\n        }\n        else\n        {\n            _7816 = _7781;\n        }\n        bool _7822;\n        if (_7816)\n        {\n            _7822 = _13090 > 0.0;\n        }\n        else\n        {\n            _7822 = _7816;\n        }\n        if (_7822)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1062);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7752.direction;\n            float _7841 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1062, fa_light_tex, gl_FragCoord, _2853, fa_shadow_tex);\n            _13091 = _7841;\n            _13089 = (_13089 * _7841) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7860;\n    if (_7781)\n    {\n        _7860 = _1062.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _7860 = _7781;\n    }\n    bool _7866;\n    if (_7860)\n    {\n        _7866 = _13090 > 0.0;\n    }\n    else\n    {\n        _7866 = _7860;\n    }\n    if (_7866)\n    {\n        float _7873;\n        if (_7752.type == 0)\n        {\n            _7873 = 1000000000.0;\n        }\n        else\n        {\n            _7873 = _7752._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7752.direction;\n        float param_18 = _7873;\n        float _7891 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1062, fa_light_tex, gl_FragCoord, _2853);\n        _13091 *= _7891;\n        _13089 *= _7891;\n    }\n    float _7904 = _13090;\n    float _7905 = _7904 * _7726;\n    _13090 = _7905;\n    float3 _7909 = _13089;\n    float3 _7910 = _7909 * _7726;\n    _13089 = _7910;\n    return LightSample{ _7752.direction, _7910, _7905, _13091, _7752._distance, _7752.type };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& n, thread const SurfaceInput& i, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _7921 = n < 0;\n    bool _7928;\n    if (!_7921)\n    {\n        _7928 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _7928 = _7921;\n    }\n    if (_7928)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param, fa_shadow_smp, _1062, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7950 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1062, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2853, fa_shadow_tex, fa_world_pos, fa_lm);\n    return _7950;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6566 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6574 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6577 = int(_6566);\n    int _6580 = int(_6574);\n    float _6590 = _6574 - float(_6580);\n    int _6645 = (_6577 * 9) + _6580;\n    int _6665 = ((_6577 + 1) * 9) + _6580;\n    return mix(mix(_6641[_6645], _6641[_6645 + 1], _6590), mix(_6641[_6665], _6641[_6665 + 1], _6590), _6566 - float(_6577));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _12920 = false;\n    float _12921 = 1.0;\n    float _12922 = 1.0;\n    float _12923 = 1.0;\n    float _12924 = 0.0;\n    float _12925 = 0.0;\n    float _12926 = 0.0;\n    float _12927 = 0.0;\n    float _12929 = 1.0;\n    bool _12930 = false;\n    float3 _12931 = float3(0.0);\n    float _12932 = 1.0;\n    float _12933 = 1.0;\n    float _12934 = 1.0;\n    float _12935 = 0.0;\n    float _12936 = 0.0;\n    float3 _12937 = float3(1.0, 0.0, 0.0);\n    float3 _12938 = float3(0.0, 0.0, 1.0);\n    float _12939 = 1.0;\n    float _12940 = 1.0;\n    bool _12941 = false;\n    float _12942 = 0.0;\n    float3 _12943 = float3(1.0, 0.0, 0.0);\n    float _12944 = 0.0;\n    float _12945 = 0.0;\n    float3 _12946 = float3(1.0);\n    float _12947 = 0.0;\n    float _6724 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6728 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6733 = (_6724 != 1.0) || (_6728 != 1.5);\n    bool _6741;\n    if (!_6733)\n    {\n        _6741 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6741 = _6733;\n    }\n    if (_6741)\n    {\n        float _6749 = (_6728 - 1.0) / (_6728 + 1.0);\n        f0 = mix(fast::min(float3(_6749 * _6749) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6724, s.albedo, float3(metallic));\n        _12921 = mix(_6724, 1.0, metallic);\n        _12920 = true;\n    }\n    float _6776 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6776 > 0.0)\n    {\n        float _6784 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12924 = _6776;\n        _12925 = _6784;\n        float _6791 = _6784 * _6784;\n        _12926 = _6791;\n        _12927 = _6791 * _6791;\n        float _6803 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12929 = _6803;\n        _12922 = 1.0 - (_6776 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6803, 0.0, 1.0), 5.0))));\n        _12920 = true;\n    }\n    float3 _6822 = fast::max(s.sheen_color, float3(0.0));\n    float _6831 = fast::max(_6822.x, fast::max(_6822.y, _6822.z));\n    if (_6831 > 0.0)\n    {\n        float _6839 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12930 = true;\n        _12931 = _6822;\n        _12932 = _6839;\n        _12933 = _6839 * _6839;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6839;\n        float _6856 = fa_sheen_albedo(param, param_1);\n        _12935 = _6856;\n        _12934 = 1.0 - fast::min(_6831 * _6856, 1.0);\n        _12920 = true;\n    }\n    _12923 = _12922 * _12934;\n    float _6875 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6875 != 0.0)\n    {\n        float3 _6890 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6890;\n        if (dot(_6890, _6890) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6906 = t;\n        float3 _6907 = fast::normalize(_6906);\n        t = _6907;\n        float3 _6932 = fast::normalize((_6907 * cos(s.anisotropy_rotation)) + ((cross(n, _6907) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12937 = _6932;\n        _12938 = cross(n, _6932);\n        float _6942 = roughness * roughness;\n        float _6948 = mix(_6942, 1.0, _6875 * _6875);\n        bool _6950 = _6875 > 0.0;\n        _12939 = _6950 ? _6948 : _6942;\n        _12940 = _6950 ? _6942 : _6948;\n        _12936 = _6875;\n        _12920 = true;\n    }\n    float _6967 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6967 > 0.0)\n    {\n        float3 _6982 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6982;\n        if (dot(_6982, _6982) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6997 = t_1;\n        float3 _6998 = fast::normalize(_6997);\n        t_1 = _6998;\n        float3 _7007 = cross(n, _6998) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12943 = fast::normalize((t_1 * s.hair_flow.x) + (_7007 * s.hair_flow.y));\n        }\n        else\n        {\n            _12943 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7007 * sin(s.anisotropy_rotation)));\n        }\n        _12941 = true;\n        _12942 = _6967;\n        _12944 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _12945 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12946 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _12947 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6967;\n        _12920 = true;\n    }\n    return FaLayers{ short(_12920), _12921, _12922, _12923, _12924, _12925, _12926, _12927, i.world_normal, _12929, short(_12930), _12931, _12932, _12933, _12934, _12935, _12936, _12937, _12938, _12939, _12940, short(_12941), _12942, _12943, _12944, _12945, _12946, _12947 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6530 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6533 = _6530.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6533 * _6533, exp2((-9.27999973297119140625) * ndv)) * _6533) + _6530.y)) + _6530.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6111 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6118 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6125 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6131 = dot(bx.xyz, d);\n    float _6135 = dot(by.xyz, d);\n    float _6139 = dot(bz.xyz, d);\n    float _6145;\n    if (_6131 > 9.9999999747524270787835121154785e-07)\n    {\n        _6145 = (1.0 - _6111) / _6131;\n    }\n    else\n    {\n        float _6159;\n        if (_6131 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6159 = ((-1.0) - _6111) / _6131;\n        }\n        else\n        {\n            _6159 = 1000000015047466219876688855040.0;\n        }\n        _6145 = _6159;\n    }\n    float tx = _6145;\n    float _6176;\n    if (_6135 > 9.9999999747524270787835121154785e-07)\n    {\n        _6176 = (1.0 - _6118) / _6135;\n    }\n    else\n    {\n        float _6189;\n        if (_6135 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6189 = ((-1.0) - _6118) / _6135;\n        }\n        else\n        {\n            _6189 = 1000000015047466219876688855040.0;\n        }\n        _6176 = _6189;\n    }\n    float ty = _6176;\n    float _6205;\n    if (_6139 > 9.9999999747524270787835121154785e-07)\n    {\n        _6205 = (1.0 - _6125) / _6139;\n    }\n    else\n    {\n        float _6218;\n        if (_6139 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6218 = ((-1.0) - _6125) / _6139;\n        }\n        else\n        {\n            _6218 = 1000000015047466219876688855040.0;\n        }\n        _6205 = _6218;\n    }\n    float _6230 = tx;\n    float _6233 = (_6230 > 0.0) ? _6230 : 1000000015047466219876688855040.0;\n    tx = _6233;\n    float _6234 = ty;\n    float _6237 = (_6234 > 0.0) ? _6234 : 1000000015047466219876688855040.0;\n    ty = _6237;\n    float _6247 = fast::min(_6233, fast::min(_6237, (_6205 > 0.0) ? _6205 : 1000000015047466219876688855040.0));\n    if (_6247 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6263 = (fa_world_pos + (d * _6247)) - posw.xyz;\n    float3 _6268;\n    if (dot(_6263, _6263) > 1.0000000133514319600180897396058e-10)\n    {\n        _6268 = fast::normalize(_6263);\n    }\n    else\n    {\n        _6268 = d;\n    }\n    return _6268;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5977;\n    if (lv == 0)\n    {\n        _5977 = 0.0;\n    }\n    else\n    {\n        _5977 = res + 2.0;\n    }\n    float _5987;\n    if (lv == 0)\n    {\n        _5987 = 0.0;\n    }\n    else\n    {\n        _5987 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5977, _5987)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6033;\n    if (res > 64.5)\n    {\n        _6033 = 5.0;\n    }\n    else\n    {\n        _6033 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6048 = fast::clamp(rough, 0.0, 1.0) * (_6033 - 1.0);\n    int _6055 = int(fast::min(floor(_6048), _6033 - 2.0));\n    float _6060 = _6048 - float(_6055);\n    float3 param = d;\n    float2 _6064 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6055;\n    float2 param_4 = _6064;\n    float3 _6074 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6060 < 0.00200000009499490261077880859375)\n    {\n        return _6074;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6055 + 1;\n    float2 param_8 = _6064;\n    return mix(_6074, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6060));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1062)\n{\n    return 1.0 + (3.0 * fast::clamp(_1062.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1062, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6294 = (1.0 - _1062.fa_rpa_tile.w) - _1062.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6298 = _6294 > 0.0005000000237487256526947021484375;\n    bool _6304;\n    if (_6298)\n    {\n        _6304 = _1062.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6304 = _6298;\n    }\n    if (_6304)\n    {\n        float _6310 = rough * rough;\n        float _6339 = 0.60000002384185791015625 * _6310;\n        outc = mix(mix(_1062.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1062.fa_env_horizon.xyz, _1062.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6310)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6339, 0.0500000007450580596923828125 + _6339, d.y))), ((_1062.fa_env_sky.xyz + _1062.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6310 * 0.60000002384185791015625)) * _6294;\n    }\n    float4 _6404;\n    float4 _6425;\n    float4 _6439;\n    float4 _6453;\n    float4 _6467;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1062.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6294;\n        bool _6394;\n        if (_6298)\n        {\n            _6394 = _1062.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6394 = _6298;\n        }\n        bool run = _6394;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6404 = _1062.fa_rpa_tile;\n            }\n            else\n            {\n                _6404 = _1062.fa_rpb_tile;\n            }\n            origin = _6404.xy;\n            res = _6404.z;\n            wgt = _6404.w;\n            run = _6404.w > 0.0;\n            if (t == 1)\n            {\n                _6425 = _1062.fa_rpa_pos;\n            }\n            else\n            {\n                _6425 = _1062.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6439 = _1062.fa_rpa_bx;\n            }\n            else\n            {\n                _6439 = _1062.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6453 = _1062.fa_rpa_by;\n            }\n            else\n            {\n                _6453 = _1062.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6467 = _1062.fa_rpa_bz;\n            }\n            else\n            {\n                _6467 = _1062.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6425;\n                float4 param_2 = _6439;\n                float4 param_3 = _6453;\n                float4 param_4 = _6467;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1062);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1062, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7086 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7086, _7086) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7086), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7114;\n            if (L.aniso >= 0.0)\n            {\n                _7114 = L.b;\n            }\n            else\n            {\n                _7114 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7114, v), _7114), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7145 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7145.x) + (float3(L.f90) * _7145.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7215 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7215.x) + _7215.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1062, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _1062, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _7276 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _7280 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _7291 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7291;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7276;\n    float param_5 = _7280;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_7276));\n    FaLayers _7308 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7308;\n    float3 param_8 = _7291;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7280;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _1062, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1062, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2853, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _8070)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(fa_cl_ndir, fa_cl_local); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _8019 = fa_light_unshadowed(param, param_1, fa_pv_cover, fa_shadow_smp, _1062, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _8027 = dot(_8019.color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_8027 > bestPower)\n        {\n            bestPower = _8027;\n            best = n;\n        }\n    }\n    float3 lit = (_1062.fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _8056 = fa_light(param_2, param_3, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1062, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2853, fa_shadow_tex, fa_world_pos, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _8064;\n        if (dot(s.normal, _8056.direction) > 0.5)\n        {\n            _8064 = 1.0;\n        }\n        else\n        {\n            _8064 = _8070.dark;\n        }\n        lit += ((s.albedo * _8056.color) * _8064);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5, _1062, fa_env_smp, fa_world_pos, fa_probe_atlas) * _8070.skyAmount);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2853)\n{\n    if (_2853.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2853.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5136 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5139;\n            if (_5136 == 0)\n            {\n                _5139 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5147;\n                if (_5136 == 1)\n                {\n                    _5147 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5155;\n                    if (_5136 == 2)\n                    {\n                        _5155 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5163;\n                        if (_5136 == 3)\n                        {\n                            _5163 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5163 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5136 == 4));\n                        }\n                        _5155 = _5163;\n                    }\n                    _5147 = _5155;\n                }\n                _5139 = _5147;\n            }\n            paint = mix(_5139, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5195 = int(_2853.fa_shadow_cfg.x + 0.5);\n    float _5205 = dot(world - _2853.fa_shadow_eye.xyz, _2853.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5208 = _5195 > 0;\n    bool _5217;\n    if (_5208)\n    {\n        int param = _5195 - 1;\n        _5217 = _5205 <= fa_shadow_split_at(param, _2853);\n    }\n    else\n    {\n        _5217 = _5208;\n    }\n    if (_5217)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5221 = _5195 > 1;\n        bool _5228;\n        if (_5221)\n        {\n            _5228 = _5205 > _2853.fa_shadow_split.x;\n        }\n        else\n        {\n            _5228 = _5221;\n        }\n        if (_5228)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5232 = _5195 > 2;\n        bool _5239;\n        if (_5232)\n        {\n            _5239 = _5205 > _2853.fa_shadow_split.y;\n        }\n        else\n        {\n            _5239 = _5232;\n        }\n        if (_5239)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5243 = _5195 > 3;\n        bool _5250;\n        if (_5243)\n        {\n            _5250 = _5205 > _2853.fa_shadow_split.z;\n        }\n        else\n        {\n            _5250 = _5243;\n        }\n        if (_5250)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1062)\n{\n    if (_1062.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _11377 = int(fa_pv_info.x + 0.5);\n    float3 _11381;\n    if (_11377 == 0)\n    {\n        _11381 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _11388;\n        if (_11377 == 1)\n        {\n            _11388 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _11388 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_11377 == 2));\n        }\n        _11381 = _11388;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _11381 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _584 = int(g0.w);\n    float2 _598 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _601 = int2(_598);\n    int2 _612 = min((_601 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _617 = _598 - float2(_601);\n    int2 _643 = int2((k - ((k / _584) * _584)) * int(g0.x), ((k / _584) * int(g0.y)) + int(g1.w));\n    float4 _674 = float4(_617.x);\n    return mix(mix(fa_screen_tex.read(uint2((_643 + _601)), 0), fa_screen_tex.read(uint2((_643 + int2(_612.x, _601.y))), 0), _674), mix(fa_screen_tex.read(uint2((_643 + int2(_601.x, _612.y))), 0), fa_screen_tex.read(uint2((_643 + _612)), 0), _674), float4(_617.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _720 = fast::clamp(r, 0.0, g1.y);\n    float _725;\n    if (_720 < g1.x)\n    {\n        _725 = _720 / g1.x;\n    }\n    else\n    {\n        _725 = 1.0 + (((g0.z - 1.0) * log(_720 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _750 = g0.z - 1.0;\n    int _752 = int(fast::clamp(floor(_725), 0.0, _750));\n    float _756;\n    if (_752 == 0)\n    {\n        _756 = 0.0;\n    }\n    else\n    {\n        _756 = g1.x * exp((g1.z * float(_752 - 1)) / _750);\n    }\n    float _794 = fast::clamp((_720 - _756) / fast::max((g1.x * exp((g1.z * float(_752)) / _750)) - _756, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_752 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _752 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _752;\n    float2 param_7 = s;\n    float4 _820 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _823 = _820.w;\n    float _827 = fast::max(_823 - lo.w, 0.0);\n    float _831;\n    if (_827 > 9.9999997473787516355514526367188e-05)\n    {\n        float _835 = -_827;\n        _831 = (1.0 - exp(_835 * _794)) / (1.0 - exp(_835));\n    }\n    else\n    {\n        _831 = _794;\n    }\n    return float4(mix(lo.xyz, _820.xyz, float3(_831)), exp(-mix(lo.w, _823, _794)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8548 = int2(frag) & int2(3);\n    int _8551 = _8548.x;\n    int _8554 = _8548.y;\n    int _8555 = _8554 & 1;\n    int _8568 = _8554 >> 1;\n    return (float((4 * ((2 * ((_8551 & 1) ^ _8555)) + _8555)) + ((2 * ((_8551 >> 1) ^ _8568)) + _8568)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1062, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8591 = _1062.fa_retro.z > 0.5;\n    if (_8591)\n    {\n        float3 param = c;\n        float3 _8596 = fa_linear_to_srgb(param);\n        c = _8596;\n    }\n    float _8601 = exp2(_1062.fa_retro.x) - 1.0;\n    float _8606;\n    if (_1062.fa_retro.y > 0.5)\n    {\n        float _8616;\n        if (gl_FragCoord.x >= _1062.fa_stereo_px.x)\n        {\n            _8616 = _1062.fa_stereo_px.x;\n        }\n        else\n        {\n            _8616 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8616, 0.0);\n        _8606 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8606 = 0.5;\n    }\n    c = floor((c * _8601) + float3(_8606)) / float3(_8601);\n    if (_8591)\n    {\n        float3 param_2 = c;\n        float3 _8646 = fa_srgb_to_linear(param_2);\n        c = _8646;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1062 [[buffer(1)]], constant fa_material& _8070 [[buffer(5)]], constant fa_shadows& _2853 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_decal_tex [[texture(9)]], texture2d<float> fa_screen_tex [[texture(10)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12638 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12638 = -_12638;\n    }\n    float2 param = in.fa_uv;\n    float2 _12107 = fa_retro_uv(param, _1062, gl_FragCoord);\n    bool _12114 = _1062.fa_stereo_px.x > 0.0;\n    bool _12122;\n    if (_12114)\n    {\n        _12122 = gl_FragCoord.x >= _1062.fa_stereo_px.x;\n    }\n    else\n    {\n        _12122 = _12114;\n    }\n    float4 _12123;\n    if (_12122)\n    {\n        _12123 = _1062.fa_camera_pos_r;\n    }\n    else\n    {\n        _12123 = _1062.fa_camera_pos;\n    }\n    float3 _12135 = fast::normalize(_12123.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1062, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12638, in.fa_world_tangent, _12107, in.fa_vertex_color, _12135, short(gl_FrontFacing) };\n    Surface _12143 = fa_standard_surface(param_2, fa_shadow_smp, _1062, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12669 = _12143.albedo;\n    float _12670 = _12143.alpha;\n    float3 _12671 = _12143.normal;\n    float _12672 = _12143.metallic;\n    float _12673 = _12143.roughness;\n    float _12674 = _12143.occlusion;\n    float3 _12675 = _12143.emission;\n    float _12676 = _12143.clearcoat;\n    float _12677 = _12143.clearcoat_roughness;\n    float3 _12678 = _12143.sheen_color;\n    float _12679 = _12143.sheen_roughness;\n    float _12680 = _12143.anisotropy;\n    float _12681 = _12143.anisotropy_rotation;\n    float _12682 = _12143.specular;\n    float _12683 = _12143.ior;\n    float3 _12684 = _12143.specular_color;\n    float _12685 = _12143.transmission;\n    float _12686 = _12143.thickness;\n    float3 _12687 = _12143.attenuation_color;\n    float _12688 = _12143.attenuation_distance;\n    float _12689 = _12143.hair;\n    float _12690 = _12143.hair_shift;\n    float _12691 = _12143.hair_secondary_shift;\n    float3 _12692 = _12143.hair_secondary_color;\n    float _12693 = _12143.hair_wrap;\n    float2 _12694 = _12143.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12638, in.fa_world_tangent, _12107, in.fa_vertex_color, _12135, short(gl_FrontFacing) };\n    Surface param_4 = _12143;\n    surface(param_3, param_4);\n    _12669 = param_4.albedo;\n    _12670 = param_4.alpha;\n    _12671 = param_4.normal;\n    _12672 = param_4.metallic;\n    _12673 = param_4.roughness;\n    _12674 = param_4.occlusion;\n    _12675 = param_4.emission;\n    _12676 = param_4.clearcoat;\n    _12677 = param_4.clearcoat_roughness;\n    _12678 = param_4.sheen_color;\n    _12679 = param_4.sheen_roughness;\n    _12680 = param_4.anisotropy;\n    _12681 = param_4.anisotropy_rotation;\n    _12682 = param_4.specular;\n    _12683 = param_4.ior;\n    _12684 = param_4.specular_color;\n    _12685 = param_4.transmission;\n    _12686 = param_4.thickness;\n    _12687 = param_4.attenuation_color;\n    _12688 = param_4.attenuation_distance;\n    _12689 = param_4.hair;\n    _12690 = param_4.hair_shift;\n    _12691 = param_4.hair_secondary_shift;\n    _12692 = param_4.hair_secondary_color;\n    _12693 = param_4.hair_wrap;\n    _12694 = param_4.hair_flow;\n    if (_1062.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1062, fa_light_tex, fa_smp, fa_emissive_tex);\n        _12669 = param_6.albedo;\n        _12670 = param_6.alpha;\n        _12671 = param_6.normal;\n        _12672 = param_6.metallic;\n        _12673 = param_6.roughness;\n        _12674 = param_6.occlusion;\n        _12675 = param_6.emission;\n        _12676 = param_6.clearcoat;\n        _12677 = param_6.clearcoat_roughness;\n        _12678 = param_6.sheen_color;\n        _12679 = param_6.sheen_roughness;\n        _12680 = param_6.anisotropy;\n        _12681 = param_6.anisotropy_rotation;\n        _12682 = param_6.specular;\n        _12683 = param_6.ior;\n        _12684 = param_6.specular_color;\n        _12685 = param_6.transmission;\n        _12686 = param_6.thickness;\n        _12687 = param_6.attenuation_color;\n        _12688 = param_6.attenuation_distance;\n        _12689 = param_6.hair;\n        _12690 = param_6.hair_shift;\n        _12691 = param_6.hair_secondary_shift;\n        _12692 = param_6.hair_secondary_color;\n        _12693 = param_6.hair_wrap;\n        _12694 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _12638;\n    float3 param_9 = _12669;\n    float3 param_10 = _12671;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1062, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _12669 = param_9;\n    _12671 = param_10;\n    if (_1062.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694 };\n        float3 param_12 = _12638;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1062, fa_light_tex, in.fa_world_pos);\n        _12669 = param_11.albedo;\n        _12670 = param_11.alpha;\n        _12671 = param_11.normal;\n        _12672 = param_11.metallic;\n        _12673 = param_11.roughness;\n        _12674 = param_11.occlusion;\n        _12675 = param_11.emission;\n        _12676 = param_11.clearcoat;\n        _12677 = param_11.clearcoat_roughness;\n        _12678 = param_11.sheen_color;\n        _12679 = param_11.sheen_roughness;\n        _12680 = param_11.anisotropy;\n        _12681 = param_11.anisotropy_rotation;\n        _12682 = param_11.specular;\n        _12683 = param_11.ior;\n        _12684 = param_11.specular_color;\n        _12685 = param_11.transmission;\n        _12686 = param_11.thickness;\n        _12687 = param_11.attenuation_color;\n        _12688 = param_11.attenuation_distance;\n        _12689 = param_11.hair;\n        _12690 = param_11.hair_shift;\n        _12691 = param_11.hair_secondary_shift;\n        _12692 = param_11.hair_secondary_color;\n        _12693 = param_11.hair_wrap;\n        _12694 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1062.fa_emissive.w > 0.5)\n    {\n        result = _12669;\n    }\n    else\n    {\n        float3 _12206 = _12671;\n        float3 _12207 = fast::normalize(_12206);\n        bool _12213 = _1062.fa_pv.y > 0.5;\n        bool _12219;\n        if (_12213)\n        {\n            _12219 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12219 = _12213;\n        }\n        if (_12219)\n        {\n            float3 param_13 = _12207;\n            float3 param_14 = _12135;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1062, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        _12671 = _12207;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _12638, in.fa_world_tangent, _12107, in.fa_vertex_color, _12135, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _12669, _12670, _12207, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694 };\n        float3 _12234 = lighting(param_15, param_16, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1062, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2853, fa_shadow_tex, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _8070);\n        result = _12234;\n    }\n    float3 _12238 = result;\n    float3 _12239 = _12238 + _12675;\n    result = _12239;\n    float3 param_17 = _12239;\n    float3 param_18 = in.fa_world_pos;\n    float3 _12245 = fa_shadow_debug(param_17, param_18, fa_vsm_level, fa_vsm_fresh, _2853);\n    result = _12245;\n    float3 param_19 = _12245;\n    result = fa_pv_debug(param_19, fa_pv_cover, fa_pv_info, _1062);\n    bool _12251 = _1062.fa_fog.w > 0.0;\n    bool _12258;\n    if (!_12251)\n    {\n        _12258 = _1062.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12258 = _12251;\n    }\n    if (_12258)\n    {\n        bool _12274;\n        if (_12114)\n        {\n            _12274 = gl_FragCoord.x >= _1062.fa_stereo_px.x;\n        }\n        else\n        {\n            _12274 = _12114;\n        }\n        float4 _12275;\n        if (_12274)\n        {\n            _12275 = _1062.fa_camera_pos_r;\n        }\n        else\n        {\n            _12275 = _1062.fa_camera_pos;\n        }\n        float3 _12285 = in.fa_world_pos - _12275.xyz;\n        float _12291 = dot(_12285, _1062.fa_fog_c.xyz);\n        bool _12295 = _1062.fa_fog_c.w > 0.5;\n        float _12296;\n        if (_12295)\n        {\n            _12296 = _12291;\n        }\n        else\n        {\n            _12296 = length(_12285);\n        }\n        float _12308 = _12296 - _1062.fa_fog_b.x;\n        if (_12308 > 0.0)\n        {\n            float _12317 = _1062.fa_fog.w * _12308;\n            float tau = _12317 * _12317;\n            if (_1062.fa_fog_b.y > 0.0)\n            {\n                float _12333;\n                if (_12295)\n                {\n                    _12333 = in.fa_world_pos.y - (_1062.fa_fog_c.y * _12291);\n                }\n                else\n                {\n                    bool _12353;\n                    if (_12114)\n                    {\n                        _12353 = gl_FragCoord.x >= _1062.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12353 = _12114;\n                    }\n                    float4 _12354;\n                    if (_12353)\n                    {\n                        _12354 = _1062.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12354 = _1062.fa_camera_pos;\n                    }\n                    _12333 = _12354.y;\n                }\n                float _12373 = mix(_12333, in.fa_world_pos.y, fast::clamp(_1062.fa_fog_b.x / _12296, 0.0, 1.0));\n                float _12377 = in.fa_world_pos.y - _12373;\n                float _12382 = _12373 - _1062.fa_fog_b.z;\n                float _12387 = in.fa_world_pos.y - _1062.fa_fog_b.z;\n                bool _12390 = _12382 <= 0.0;\n                bool _12391 = !_12390;\n                bool _12397;\n                if (_12391)\n                {\n                    _12397 = _1062.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12397 = _12390;\n                }\n                float _12398;\n                if (_12397)\n                {\n                    _12398 = _1062.fa_fog_b.y;\n                }\n                else\n                {\n                    _12398 = _1062.fa_fog_b.y * exp(-fast::min(_1062.fa_fog_b.w * _12382, 80.0));\n                }\n                bool _12425;\n                if (_12391)\n                {\n                    _12425 = _1062.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12425 = _12390;\n                }\n                float _12426;\n                if (_12425)\n                {\n                    _12426 = _1062.fa_fog_b.y * _12382;\n                }\n                else\n                {\n                    _12426 = (_1062.fa_fog_b.y * (1.0 - exp(-fast::min(_1062.fa_fog_b.w * _12382, 80.0)))) / _1062.fa_fog_b.w;\n                }\n                bool _12451 = _12387 <= 0.0;\n                bool _12458;\n                if (!_12451)\n                {\n                    _12458 = _1062.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12458 = _12451;\n                }\n                float _12459;\n                if (_12458)\n                {\n                    _12459 = _1062.fa_fog_b.y * _12387;\n                }\n                else\n                {\n                    _12459 = (_1062.fa_fog_b.y * (1.0 - exp(-fast::min(_1062.fa_fog_b.w * _12387, 80.0)))) / _1062.fa_fog_b.w;\n                }\n                float _12486;\n                if (abs(_12377) < 0.001000000047497451305389404296875)\n                {\n                    _12486 = _12398;\n                }\n                else\n                {\n                    _12486 = (_12459 - _12426) / _12377;\n                }\n                tau += (_12308 * fast::max(_12486, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1062.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12296 - _1062.fa_retro_b.x) / fast::max(_1062.fa_retro_b.y - _1062.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1062.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_1062.fa_fg0.x > 0.0)\n    {\n        bool _12580;\n        if (_12114)\n        {\n            _12580 = gl_FragCoord.x >= _1062.fa_stereo_px.x;\n        }\n        else\n        {\n            _12580 = _12114;\n        }\n        float4 _12581;\n        if (_12580)\n        {\n            _12581 = _1062.fa_camera_pos_r;\n        }\n        else\n        {\n            _12581 = _1062.fa_camera_pos;\n        }\n        float4 param_20 = _1062.fa_fg0;\n        float4 param_21 = _1062.fa_fg1;\n        float2 param_22 = (gl_FragCoord.xy - _1062.fa_fg_rect.xy) * _1062.fa_fg_rect.zw;\n        float param_23 = length(in.fa_world_pos - _12581.xyz);\n        float4 _12601 = fa_fog_read(param_20, param_21, param_22, param_23, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _12601.w) + (_12601.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1062.fa_retro.x > 0.0)\n    {\n        float3 param_24 = result;\n        float3 _12624 = fa_retro_depth(param_24, _1062, gl_FragCoord);\n        result = _12624;\n    }\n    out.fa_frag_color = float4(result, _12670);\n    return out;\n}\n\n",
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
            "inst_name": "_57",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 10,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int param = int(_389.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _398 = fa_morph_header(fa_anim_header, _389);\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _417)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + int(gl_VertexIndex)) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(fast::max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex)\n{\n    bool _105 = _97.fa_stereo.x > 0.5;\n    bool _115;\n    if (_105)\n    {\n        _115 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97.fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97.fa_view_proj;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _97)\n{\n    bool _134 = _97.fa_retro.x > 0.0;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97.fa_retro.x * _97.fa_retro.y, _97.fa_retro.x) * 0.5;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / float2(_158)) * _154) + float2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _97)\n{\n    float2 _182;\n    if (_97.fa_retro.z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _97);\n    float3 _814 = _623.world_pos;\n    fa_world_pos = _814;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = fa_view_proj_eye(_97, gl_InstanceIndex) * float4(_814, 1.0);\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6, _97);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _97);\n    float inside = 1.0;\n    if (_97.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _827 = clip;\n        inside = _827.w + (_670 * _827.x);\n        _827.x = (0.5 * _827.x) + ((0.5 * _670) * _827.w);\n        clip = _827;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _97 [[buffer(0)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _97, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_93",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_360",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _782 = _596.world_pos;\n    fa_world_pos = _782;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_782, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _799 = clip;\n        inside = _799.w + (_643 * _799.x);\n        _799.x = (0.5 * _799.x) + ((0.5 * _643) * _799.w);\n        clip = _799;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_79",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_346",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _405)\n{\n    int param = int(_405.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _657 = fa_morph_header(fa_anim_header, _405);\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _676)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + int(gl_VertexIndex)) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(fast::max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_405.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_405.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _149 = _113.fa_retro.x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / float2(_173)) * _169) + float2(0.5)) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _197;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1086 = _882.world_pos;\n    fa_world_pos = _1086;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = fa_view_proj_eye(_113, gl_InstanceIndex) * float4(_1086, 1.0);\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6, _113);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _113);\n    float inside = 1.0;\n    if (_113.fa_stereo.x > 0.5)\n    {\n        float _929 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1111 = clip;\n        inside = _1111.w + (_929 * _1111.x);\n        _1111.x = (0.5 * _1111.x) + ((0.5 * _929) * _1111.w);\n        clip = _1111;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_skin& _405 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _966 = int(in.fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _405);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1046;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _113, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_109",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_376",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_642 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _655, thread float4& gl_FragCoord)\n{\n    float2 _661;\n    if (_655.fa_retro_b.z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level0 >> 1);\n    float4 _221 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _226;\n    if ((level0 & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    float2 _245 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _248 = fract(uv);\n    float2 _263 = fast::min(floor((_248 * _245) * float2(0.0078125)), ceil(_245 * float2(0.0078125)) - float2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    float4 _288 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = fast::max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    float2 _357 = fast::max(floor(info.yz * exp2(-_331)), float2(1.0));\n    return float4((((float2(_336 - (_341 * 64.0), _341) * 136.0) + float2(4.0)) + fast::clamp((_248 * _357) - (fast::min(floor(_263 * exp2(float(level0) - _331)), ceil(_357 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _357 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _414 = dx * info.yz;\n    float2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_423, _427), fast::max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _490 = dx * tap.zw;\n    float2 _495 = dy * tap.zw;\n    float _503 = fast::max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return float4(_490 * _507, _495 * _507);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _549 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _555 = fast::min(_549, float2(128.0) - _549);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_555.x, _555.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _655, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _688 = dfdx(i.uv);\n    float2 _692 = dfdy(i.uv);\n    float4 base_t;\n    if (_655.fa_vt[0].z > 0.5)\n    {\n        float4 param = _655.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _688;\n        float2 param_3 = _692;\n        float param_4 = _655.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _688;\n        float2 param_9 = _692;\n        float4 param_10 = param_5;\n        float param_11 = _655.fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _688;\n        float2 param_13 = _692;\n        float4 param_14 = param_6;\n        float param_15 = _655.fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_734.xy, _734.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_745.xy, _745.zw)), float4(param_7));\n        if (_655.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _655.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_19 = _655.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1964 = base_t;\n    _1964.x = _804.x;\n    _1964.y = _804.y;\n    _1964.z = _804.z;\n    base_t = _1964;\n    float4 _819 = (_1964 * _655.fa_base_color) * i.vertex_color;\n    float3 _1896 = i.world_normal;\n    float2 _1919 = float2(0.0);\n    if (_655.fa_maps.z > 0.5)\n    {\n        float2 _841 = dfdx(i.uv);\n        float2 _845 = dfdy(i.uv);\n        float4 normal_t;\n        if (_655.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _655.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _655.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _655.fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _655.fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_884.xy, _884.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_895.xy, _895.zw)), float4(param_30));\n            if (_655.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _655.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n        }\n        float param_42 = _655.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0) - float3(1.0);\n        bool _961 = _655.fa_layers_f.w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = _655.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1919 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _655.fa_maps.x;\n            float3 _1973 = _977;\n            _1973.x = _979.x;\n            _1973.y = _979.y;\n            m = _1973;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1973;\n            _1896 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = dfdx(i.uv);\n    float2 _997 = dfdy(i.uv);\n    float4 mrt;\n    if (_655.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _655.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _655.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _655.fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _655.fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1036.xy, _1036.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1047.xy, _1047.zw)), float4(param_55));\n        if (_655.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _655.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_67 = _655.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1977 = mrt;\n    _1977.x = _1105.x;\n    _1977.y = _1105.y;\n    _1977.z = _1105.z;\n    mrt = _1977;\n    float2 _1131 = dfdx(i.uv);\n    float2 _1135 = dfdy(i.uv);\n    float4 occ_t;\n    if (_655.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _655.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _655.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _655.fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _655.fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1174.xy, _1174.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1185.xy, _1185.zw)), float4(param_78));\n        if (_655.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _655.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_90 = _655.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = dfdx(i.uv);\n    float2 _1261 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_655.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _655.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _655.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _655.fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _655.fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1300.xy, _1300.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1311.xy, _1311.zw)), float4(param_101));\n        if (_655.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _655.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    if (_655.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _655.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1901 = _655.fa_layers_a.x;\n    float _1902 = _655.fa_layers_a.y;\n    float _1905 = _655.fa_layers_a.z;\n    float _1904 = _655.fa_layers_b.w;\n    float _1907 = _655.fa_layers_c.x;\n    if (_655.fa_layers_c.z > 0.5)\n    {\n        if (mod(_655.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1901 *= _1245.y;\n            _1902 *= _1245.z;\n            _1904 *= occ_t.w;\n        }\n        if (_655.fa_layers_c.z > 1.5)\n        {\n            _1905 *= mrt.x;\n            _1907 *= mrt.w;\n        }\n    }\n    return Surface{ _819.xyz, _819.w, _1896, fast::clamp(_655.fa_pbr.x * _1105.z, 0.0, 1.0), fast::clamp(_655.fa_pbr.y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_655.fa_maps.y * (_1245.x - 1.0)), _655.fa_emissive.xyz + (_655.fa_model_emissive.xyz * _1381), _1901, _1902, _655.fa_layers_b.xyz, _1904, _1905, _655.fa_layers_a.w, _1907, _655.fa_layers_c.y, _655.fa_layers_d.xyz, _655.fa_tr_a.x, _655.fa_tr_a.y, _655.fa_tr_b.xyz, _655.fa_tr_a.z, _655.fa_layers_e.x, _655.fa_layers_e.y, _655.fa_layers_e.z, _655.fa_layers_f.xyz, _655.fa_layers_e.w, _1919 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _655 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1767 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1767 = -_1767;\n    }\n    float2 param = in.fa_uv;\n    float2 _1549 = fa_retro_uv(param, _655, gl_FragCoord);\n    bool _1557 = _655.fa_stereo_px.x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= _655.fa_stereo_px.x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    float4 _1566;\n    if (_1565)\n    {\n        _1566 = _655.fa_camera_pos_r;\n    }\n    else\n    {\n        _1566 = _655.fa_camera_pos;\n    }\n    float3 _1579 = fast::normalize(_1566.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1767, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1767, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _655, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1594 = fast::normalize(param_3.normal);\n    float3 _1609 = fast::normalize(float3(dot(in.fa_pre_r0, _1594), dot(in.fa_pre_r1, _1594), dot(in.fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    float2 e = _1609.xy / float2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1664 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_75",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_343",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _414)\n{\n    int param = int(_414.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _414);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _119.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_414.fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _414);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, constant fa_vel_params& _851, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1143 = _870.world_pos;\n    float4 _880 = float4(_1143, 1.0);\n    fa_world_pos = _1143;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = fa_view_proj_eye(_119, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6, _119);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _880).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0);\n        fa_vel_cur = float3((_851.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_851.fa_vel_prev_vp * float4((_1143 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _967).xyz) - (model * _967).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _851 [[buffer(2)]], constant fa_skin& _414 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _119, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, _851, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_116",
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
            "inst_name": "_824",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1179 = _902.world_pos;\n    float4 _912 = float4(_1179, 1.0);\n    fa_world_pos = _1179;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1179 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_105",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_375",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_855",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _438)\n{\n    int param = int(_438.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _438);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _450 = int(_438.fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = as_type<float>(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0))\n        {\n            float4 _583 = float4(total);\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _143)\n{\n    return _143.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _143)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex)\n{\n    bool _150 = _143.fa_stereo.x > 0.5;\n    bool _160;\n    if (_150)\n    {\n        _160 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143.fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143.fa_view_proj;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _143)\n{\n    bool _178 = _143.fa_retro.x > 0.0;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143.fa_retro.x * _143.fa_retro.y, _143.fa_retro.x) * 0.5;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / float2(_202)) * _198) + float2(0.5)) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _143)\n{\n    float2 _226;\n    if (_143.fa_retro.z > 0.5)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _668 = int(_438.fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = as_type<float>(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0))\n        {\n            float4 _800 = float4(total);\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_438.fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _438);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _438, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1516) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1329, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now(_143);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _143);\n    float3 _1645 = _1348.world_pos;\n    float4 _1358 = float4(_1645, 1.0);\n    fa_world_pos = _1645;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = fa_view_proj_eye(_143, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6, _143);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _143);\n    fa_pre_depth = -(_143.fa_light_vp * _1358).z;\n    fa_pre_r0 = float3(_143.fa_light_vp[0].x, _143.fa_light_vp[1].x, _143.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143.fa_light_vp[0].y, _143.fa_light_vp[1].y, _143.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143.fa_light_vp[0].z, _143.fa_light_vp[1].z, _143.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0);\n        fa_vel_cur = float3((_1329.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1329.fa_vel_prev_vp * float4((_1645 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1445).xyz) - (model * _1445).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _143 [[buffer(0)]], constant fa_vel_params& _1329 [[buffer(2)]], constant fa_skin& _438 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1525 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _438);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1601;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _143, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1329, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_140",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_410",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1302",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
    }
  }
}
