{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_479, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5 * _484.x) + ((0.5 * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6943 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1091, thread float4& gl_FragCoord)\n{\n    float2 _8653;\n    if (_1091.fa_retro_b.z > 0.5)\n    {\n        _8653 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8653 = uv;\n    }\n    return _8653;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex)\n{\n    bool _2144 = _1091.fa_cl_info.x < 0.0;\n    bool _2151;\n    if (!_2144)\n    {\n        _2151 = _1091.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2151 = _2144;\n    }\n    bool _2159;\n    if (!_2151)\n    {\n        _2159 = _1091.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2159 = _2151;\n    }\n    bool _2166;\n    if (!_2159)\n    {\n        _2166 = _1091.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2166 = _2159;\n    }\n    bool _2173;\n    if (!_2166)\n    {\n        _2173 = _1091.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2173 = _2166;\n    }\n    if (_2173)\n    {\n        return float4(0.0);\n    }\n    float4 _2182 = float4(world_pos, 1.0);\n    float _2188 = dot(_1091.fa_cl_vpw, _2182);\n    if (!(_2188 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2210 = float2(dot(_1091.fa_cl_vpx, _2182), dot(_1091.fa_cl_vpy, _2182)) / float2(_2188);\n    int _2214 = int(_1091.fa_cl_grid.x);\n    int _2218 = int(_1091.fa_cl_grid.y);\n    int param = (int(_1091.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1091.fa_cl_fwd.xyz, world_pos) + _1091.fa_cl_fwd.w, _1091.fa_cl_grid.w) / _1091.fa_cl_grid.w) * _1091.fa_cl_grid.z)), 0, int(_1091.fa_cl_info.y) - 1) * _2218) + clamp(int(floor(((_2210.y * 0.5) + 0.5) * _1091.fa_cl_grid.y)), 0, _2218 - 1)) * _2214)) + clamp(int(floor(((_2210.x * 0.5) + 0.5) * _1091.fa_cl_grid.x)), 0, _2214 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2294 = fa_cluster_texel(param, fa_shadow_smp, _1091, fa_light_tex);\n    return int2(int(_2294.x), int(_2294.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7964 = dot(_1091.fa_ct_fwd.xyz, world_pos) + _1091.fa_ct_fwd.w;\n    float _7967 = fwidth(_7964);\n    bool _7970 = _1091.fa_ct_b.y > 0.5;\n    bool _7977;\n    if (!_7970)\n    {\n        _7977 = _1091.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7977 = _7970;\n    }\n    if (_7977)\n    {\n        fa_rt_slope = fast::min(1.5 * _7967, 0.100000001490116119384765625 * _7964);\n    }\n    fa_cl_ndir = int(_1091.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7992 = fa_cluster_lookup(param, fa_shadow_smp, _1091, fa_light_tex);\n    fa_cl_slot = _7992.x;\n    fa_cl_local = _7992.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _8232;\n    if (info.x < 0.0)\n    {\n        _8232 = (-1.0) - info.x;\n    }\n    else\n    {\n        _8232 = info.x;\n    }\n    int _8243 = int(_8232);\n    int param = _8243 + (level0 >> 1);\n    float4 _8250 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _8255;\n    if ((level0 & 1) == 0)\n    {\n        _8255 = _8250.xy;\n    }\n    else\n    {\n        _8255 = _8250.zw;\n    }\n    float2 _8273 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _8276 = fract(uv);\n    float2 _8290 = fast::min(floor((_8276 * _8273) * float2(0.0078125)), ceil(_8273 * float2(0.0078125)) - float2(1.0));\n    int _8306 = (int(_8255.x) + (int(_8290.y) * int(_8255.y))) + int(_8290.x);\n    int param_1 = (_8243 + 8) + (_8306 >> 2);\n    float4 _8314 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _8317 = _8306 & 3;\n    float _8321;\n    if (_8317 == 0)\n    {\n        _8321 = _8314.x;\n    }\n    else\n    {\n        float _8329;\n        if (_8317 == 1)\n        {\n            _8329 = _8314.y;\n        }\n        else\n        {\n            float _8337;\n            if (_8317 == 2)\n            {\n                _8337 = _8314.z;\n            }\n            else\n            {\n                _8337 = _8314.w;\n            }\n            _8329 = _8337;\n        }\n        _8321 = _8329;\n    }\n    float _8351 = fast::max(_8321 - 1.0, 0.0);\n    float _8355 = floor(_8351 * 0.000244140625);\n    float _8360 = _8351 - (_8355 * 4096.0);\n    float _8364 = floor(_8360 * 0.015625);\n    float2 _8380 = fast::max(floor(info.yz * exp2(-_8355)), float2(1.0));\n    return float4((((float2(_8360 - (_8364 * 64.0), _8364) * 136.0) + float2(4.0)) + fast::clamp((_8276 * _8380) - (fast::min(floor(_8290 * exp2(float(level0) - _8355)), ceil(_8380 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _8380 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _8433 = dx * info.yz;\n    float2 _8438 = dy * info.yz;\n    float _8442 = dot(_8433, _8433);\n    float _8446 = dot(_8438, _8438);\n    float _8467 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8476 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_8442, _8446), fast::max(_8442, _8446) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _8467);\n    float _8479 = floor(_8476);\n    weight = _8476 - _8479;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8479);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_8479 + 1.0, _8467));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _8506 = dx * tap.zw;\n    float2 _8511 = dy * tap.zw;\n    float _8519 = fast::max(length(_8506), length(_8511)) * side;\n    float _8523;\n    if (_8519 > 4.0)\n    {\n        _8523 = 4.0 / _8519;\n    }\n    else\n    {\n        _8523 = 1.0;\n    }\n    return float4(_8506 * _8523, _8511 * _8523);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _8565 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _8571 = fast::min(_8565, float2(128.0) - _8565);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_8571.x, _8571.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8637 = fa_linear_to_srgb(param);\n        c = _8637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8645 = fa_srgb_to_linear(param_1);\n            c = _8645;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _903;\n    if (bool(i.front_facing))\n    {\n        _903 = i.world_normal;\n    }\n    else\n    {\n        _903 = -i.world_normal;\n    }\n    float3 _926 = fast::normalize(i.world_tangent.xyz - (_903 * dot(_903, i.world_tangent.xyz)));\n    float3 _949 = fast::normalize(((_926 * m.x) + ((cross(_903, _926) * i.world_tangent.w) * m.y)) + (_903 * m.z));\n    float3 _952;\n    if (bool(i.front_facing))\n    {\n        _952 = _949;\n    }\n    else\n    {\n        _952 = -_949;\n    }\n    return _952;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _8782 = dfdx(i.uv);\n    float2 _8786 = dfdy(i.uv);\n    float4 base_t;\n    if (_1091.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1091.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8782;\n        float2 param_3 = _8786;\n        float param_4 = _1091.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _8782;\n        float2 param_9 = _8786;\n        float4 param_10 = param_5;\n        float param_11 = _1091.fa_vt[0].w;\n        float4 _8826 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8782;\n        float2 param_13 = _8786;\n        float4 param_14 = param_6;\n        float param_15 = _1091.fa_vt[0].w;\n        float4 _8837 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_8826.xy, _8826.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_8837.xy, _8837.zw)), float4(param_7));\n        if (_1091.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1091.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1091.fa_env_horizon.w));\n    }\n    float param_19 = _1091.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8896 = fa_tex_fix(param_21, param_22);\n    float4 _14425 = base_t;\n    _14425.x = _8896.x;\n    _14425.y = _8896.y;\n    _14425.z = _8896.z;\n    base_t = _14425;\n    float4 _8910 = (_14425 * _1091.fa_base_color) * i.vertex_color;\n    float3 _14098 = i.world_normal;\n    float2 _14121 = float2(0.0);\n    if (_1091.fa_maps.z > 0.5)\n    {\n        float2 _8930 = dfdx(i.uv);\n        float2 _8934 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1091.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1091.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8930;\n            float2 param_26 = _8934;\n            float param_27 = _1091.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _8930;\n            float2 param_32 = _8934;\n            float4 param_33 = param_28;\n            float param_34 = _1091.fa_vt[1].w;\n            float4 _8973 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8930;\n            float2 param_36 = _8934;\n            float4 param_37 = param_29;\n            float param_38 = _1091.fa_vt[1].w;\n            float4 _8984 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_8973.xy, _8973.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_8984.xy, _8984.zw)), float4(param_30));\n            if (_1091.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1091.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1091.fa_env_horizon.w));\n        }\n        float param_42 = _1091.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _9043 = fa_tex_fix(param_44, param_45);\n        float3 m = (_9043 * 2.0) - float3(1.0);\n        bool _9050 = _1091.fa_layers_f.w > 0.5;\n        bool _9057;\n        if (_9050)\n        {\n            _9057 = _1091.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _9057 = _9050;\n        }\n        if (_9057)\n        {\n            _14121 = m.xy;\n        }\n        else\n        {\n            float3 _9066 = m;\n            float2 _9068 = _9066.xy * _1091.fa_maps.x;\n            float3 _14434 = _9066;\n            _14434.x = _9068.x;\n            _14434.y = _9068.y;\n            m = _14434;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14434;\n            _14098 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _9082 = dfdx(i.uv);\n    float2 _9086 = dfdy(i.uv);\n    float4 mrt;\n    if (_1091.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1091.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _9082;\n        float2 param_51 = _9086;\n        float param_52 = _1091.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _9082;\n        float2 param_57 = _9086;\n        float4 param_58 = param_53;\n        float param_59 = _1091.fa_vt[2].w;\n        float4 _9125 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _9082;\n        float2 param_61 = _9086;\n        float4 param_62 = param_54;\n        float param_63 = _1091.fa_vt[2].w;\n        float4 _9136 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_9125.xy, _9125.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_9136.xy, _9136.zw)), float4(param_55));\n        if (_1091.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1091.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1091.fa_env_horizon.w));\n    }\n    float param_67 = _1091.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _9194 = fa_tex_fix(param_69, param_70);\n    float4 _14438 = mrt;\n    _14438.x = _9194.x;\n    _14438.y = _9194.y;\n    _14438.z = _9194.z;\n    mrt = _14438;\n    float2 _9218 = dfdx(i.uv);\n    float2 _9222 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1091.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1091.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _9218;\n        float2 param_74 = _9222;\n        float param_75 = _1091.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _9218;\n        float2 param_80 = _9222;\n        float4 param_81 = param_76;\n        float param_82 = _1091.fa_vt[3].w;\n        float4 _9261 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _9218;\n        float2 param_84 = _9222;\n        float4 param_85 = param_77;\n        float param_86 = _1091.fa_vt[3].w;\n        float4 _9272 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_9261.xy, _9261.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_9272.xy, _9272.zw)), float4(param_78));\n        if (_1091.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1091.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1091.fa_env_horizon.w));\n    }\n    float param_90 = _1091.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _9331 = fa_tex_fix(param_92, param_93);\n    float2 _9343 = dfdx(i.uv);\n    float2 _9347 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1091.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1091.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _9343;\n        float2 param_97 = _9347;\n        float param_98 = _1091.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _9343;\n        float2 param_103 = _9347;\n        float4 param_104 = param_99;\n        float param_105 = _1091.fa_vt[4].w;\n        float4 _9386 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _9343;\n        float2 param_107 = _9347;\n        float4 param_108 = param_100;\n        float param_109 = _1091.fa_vt[4].w;\n        float4 _9397 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_9386.xy, _9386.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_9397.xy, _9397.zw)), float4(param_101));\n        if (_1091.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1091.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1091.fa_env_horizon.w));\n    }\n    if (_1091.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1091.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9467 = fa_tex_fix(param_115, param_116);\n    float _14103 = _1091.fa_layers_a.x;\n    float _14104 = _1091.fa_layers_a.y;\n    float _14107 = _1091.fa_layers_a.z;\n    float _14106 = _1091.fa_layers_b.w;\n    float _14109 = _1091.fa_layers_c.x;\n    if (_1091.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1091.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14103 *= _9331.y;\n            _14104 *= _9331.z;\n            _14106 *= occ_t.w;\n        }\n        if (_1091.fa_layers_c.z > 1.5)\n        {\n            _14107 *= mrt.x;\n            _14109 *= mrt.w;\n        }\n    }\n    return Surface{ _8910.xyz, _8910.w, _14098, fast::clamp(_1091.fa_pbr.x * _9194.z, 0.0, 1.0), fast::clamp(_1091.fa_pbr.y * _9194.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1091.fa_maps.y * (_9331.x - 1.0)), _1091.fa_emissive.xyz + (_1091.fa_model_emissive.xyz * _9467), _14103, _14104, _1091.fa_layers_b.xyz, _14106, _14107, _1091.fa_layers_a.w, _14109, _1091.fa_layers_c.y, _1091.fa_layers_d.xyz, _1091.fa_tr_a.x, _1091.fa_tr_a.y, _1091.fa_tr_b.xyz, _1091.fa_tr_a.z, _1091.fa_layers_e.x, _1091.fa_layers_e.y, _1091.fa_layers_e.z, _1091.fa_layers_f.xyz, _1091.fa_layers_e.w, _14121 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _12328 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _12333;\n    if ((level0 & 1) == 0)\n    {\n        _12333 = _12328.xy;\n    }\n    else\n    {\n        _12333 = _12328.zw;\n    }\n    float2 _12351 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _12365 = fast::min(floor((uv * _12351) * float2(0.0078125)), ceil(_12351 * float2(0.0078125)) - float2(1.0));\n    int _12381 = (int(_12333.x) + (int(_12365.y) * int(_12333.y))) + int(_12365.x);\n    int param_1 = (base_levels + 8) + (_12381 >> 2);\n    float4 _12389 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _12392 = _12381 & 3;\n    float _12396;\n    if (_12392 == 0)\n    {\n        _12396 = _12389.x;\n    }\n    else\n    {\n        float _12404;\n        if (_12392 == 1)\n        {\n            _12404 = _12389.y;\n        }\n        else\n        {\n            float _12412;\n            if (_12392 == 2)\n            {\n                _12412 = _12389.z;\n            }\n            else\n            {\n                _12412 = _12389.w;\n            }\n            _12404 = _12412;\n        }\n        _12396 = _12404;\n    }\n    float _12426 = fast::max(_12396 - 1.0, 0.0);\n    float _12430 = floor(_12426 * 0.000244140625);\n    float _12435 = _12426 - (_12430 * 4096.0);\n    float _12439 = floor(_12435 * 0.015625);\n    float2 _12455 = fast::max(floor(g0.yz * exp2(-_12430)), float2(1.0));\n    return float4(((float2(_12435 - (_12439 * 64.0), _12439) * 136.0) + float2(4.0)) + fast::clamp((uv * _12455) - (fast::min(floor(_12365 * exp2(float(level0) - _12430)), ceil(_12455 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _12455);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _12502 = int(_1091.fa_retro_b.w + 0.5);\n    int param = _12502 - 1;\n    float4 _12507 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _12502;\n    float4 _12512 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _12502 + 1;\n    float4 _12517 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _12502 + 2;\n    float4 _12522 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _12502 + 3;\n    float4 _12527 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _12502 + 4;\n    float4 _12532 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _12538 = float4(world, 1.0);\n    float _12545 = dot(_12512, _12538);\n    float3 _12552 = dfdx(world);\n    float3 _12555 = dfdy(world);\n    float2 _12560 = _12527.xy;\n    float2 _12563 = (float3(dot(_12507, _12538), _12545, dot(_12517, _12538)).xz * _12560) + float2(0.5);\n    bool _12567 = any(_12563 < float2(0.0));\n    bool _12574;\n    if (!_12567)\n    {\n        _12574 = any(_12563 > float2(1.0));\n    }\n    else\n    {\n        _12574 = _12567;\n    }\n    if (_12574)\n    {\n        return;\n    }\n    float3 _12580 = _12507.xyz;\n    float3 _12584 = _12517.xyz;\n    float2 _12592 = _12522.yz;\n    float2 _12593 = (float2(dot(_12580, _12552), dot(_12584, _12552)) * _12560) * _12592;\n    float2 _12609 = (float2(dot(_12580, _12555), dot(_12584, _12555)) * _12560) * _12592;\n    float _12613 = dot(_12593, _12593);\n    float _12617 = dot(_12609, _12609);\n    float4 param_6 = _12522;\n    int param_7 = int(_12522.x + 0.5);\n    float2 param_8 = _12563;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_12613, _12617), fast::max(_12613, _12617) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _12527.z - 1.0));\n    float4 _12650 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _12655 = _12650.xy - float2(0.5);\n    float2 _12658 = floor(_12655);\n    int2 _12659 = int2(_12658);\n    float2 _12670 = _12655 - _12658;\n    float4 _12677 = fa_emissive_tex.read(uint2(_12659), 0);\n    float4 _12685 = fa_emissive_tex.read(uint2((_12659 + int2(1, 0))), 0);\n    float4 _12693 = fa_emissive_tex.read(uint2((_12659 + int2(0, 1))), 0);\n    float4 _12701 = fa_emissive_tex.read(uint2((_12659 + int2(1))), 0);\n    int2 _12708 = _12659 + int2(int(_12522.w + 0.5), 0);\n    float4 _12710 = fa_emissive_tex.read(uint2(_12708), 0);\n    float4 _12720 = fa_emissive_tex.read(uint2((_12708 + int2(1, 0))), 0);\n    float4 _12730 = fa_emissive_tex.read(uint2((_12708 + int2(0, 1))), 0);\n    float4 _12740 = fa_emissive_tex.read(uint2((_12708 + int2(1))), 0);\n    float _12751 = ((_12677.w * 65280.0) + (_12710.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12760 = ((_12685.w * 65280.0) + (_12720.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12769 = ((_12693.w * 65280.0) + (_12730.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12778 = ((_12701.w * 65280.0) + (_12740.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12785 = _12670.x;\n    float _12793 = _12670.y;\n    float _12796 = _12532.y;\n    float _12811 = 1.0 - smoothstep(0.0, _1091.fa_leaf_b.w, (_12545 - (_12532.x + (mix(mix(_12751, _12760, _12785), mix(_12769, _12778, _12785), _12793) * _12796))) * _12532.z);\n    if (_12811 <= 0.0)\n    {\n        return;\n    }\n    float4 _12822 = float4(_12785);\n    float4 _12832 = float4(_12793);\n    float4 _12833 = mix(mix(_12677, _12685, _12822), mix(_12693, _12701, _12822), _12832);\n    float4 _12850 = mix(mix(_12710, _12720, _12822), mix(_12730, _12740, _12822), _12832);\n    float2 _12860 = float2(1.0) / fast::max(_12560 * _12650.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _12898 = (_12850.xy * 2.0) - float2(1.0);\n    float3 _12918 = (fast::normalize(float3(-((mix(_12760 - _12751, _12778 - _12769, _12793) * _12796) / _12860.x), 1.0, -((mix(_12769 - _12751, _12778 - _12760, _12785) * _12796) / _12860.y))) * sqrt(fast::max(1.0 - dot(_12898, _12898), 0.0))) + float3(_12898.x, 0.0, _12898.y);\n    float3 _12943;\n    if (_12527.w > 0.5)\n    {\n        float3 param_10 = _12833.xyz;\n        float param_11 = 1.0;\n        float3 _12950 = fa_tex_fix(param_10, param_11);\n        _12943 = _12950;\n    }\n    else\n    {\n        _12943 = _12833.xyz;\n    }\n    float3 _12956 = float3(_12811);\n    s.albedo = mix(s.albedo, _12943, _12956);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_12580 * _12918.x) + (_12512.xyz * _12918.y)) + (_12584 * _12918.z)), _12956));\n    s.roughness = mix(s.roughness, _12850.z, _12811);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2374 = rect.zw - rect.xy;\n    float2 _2378 = _2374 * atlas;\n    float2 _2382 = ddx * _2378;\n    float2 _2386 = ddy * _2378;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2374)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2382, _2382), dot(_2386, _2386)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2419 = _1091.fa_counts.y < 0.5;\n    bool _2426;\n    if (!_2419)\n    {\n        _2426 = _1091.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2426 = _2419;\n    }\n    if (_2426)\n    {\n        return;\n    }\n    float3 _2432 = dfdx(world_pos);\n    float3 _2435 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2439 = fa_cluster_texel(param, fa_shadow_smp, _1091, fa_light_tex);\n    int _2443 = int(_2439.w);\n    if (_2443 < 1)\n    {\n        return;\n    }\n    int _2453 = int(_1091.fa_counts.y + 0.5);\n    int param_1 = _2453;\n    float4 _2457 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2460 = _2457.yz;\n    int _2464 = int(_2457.w);\n    int param_2 = _2453 + 1;\n    float4 _2469 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2470 = _2469.x;\n    int _2476 = int(_1091.fa_counts.w + 0.5) - 1;\n    int _2480 = int(_2439.z);\n    float3 _2745;\n    for (int k = 0; k < _2443; k++)\n    {\n        int _2493 = _2480 + k;\n        int param_3 = _2464 + (_2493 >> 2);\n        int _2510 = (_2453 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2493 & 3]) * 7);\n        int param_4 = _2510 + 6;\n        float4 _2515 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2515.w + 0.5) >> _2476) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2510;\n        float4 _2530 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2510 + 1;\n        float4 _2535 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2510 + 2;\n        float4 _2540 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2543 = _2530.xyz;\n        float _2548 = dot(_2543, world_pos) + _2530.w;\n        float3 _2550 = _2535.xyz;\n        float _2555 = dot(_2550, world_pos) + _2535.w;\n        float3 _2557 = _2540.xyz;\n        float _2562 = dot(_2557, world_pos) + _2540.w;\n        bool _2567 = abs(_2548) > 0.5;\n        bool _2575;\n        if (!_2567)\n        {\n            _2575 = abs(_2555) > 0.5;\n        }\n        else\n        {\n            _2575 = _2567;\n        }\n        bool _2583;\n        if (!_2575)\n        {\n            _2583 = abs(_2562) > 0.5;\n        }\n        else\n        {\n            _2583 = _2575;\n        }\n        if (_2583)\n        {\n            continue;\n        }\n        float _2598 = fast::clamp(dot(geo_normal, fast::normalize(_2557)) * _2515.z, 0.0, 1.0);\n        if (_2598 <= 0.0)\n        {\n            continue;\n        }\n        float _2618 = (fast::clamp((0.5 - abs(_2562)) * 10.0, 0.0, 1.0) * _2598) * _2515.x;\n        float2 _2626 = float2(_2548 + 0.5, 0.5 - _2555);\n        float2 _2636 = float2(dot(_2543, _2432), dot(_2550, _2432));\n        float2 _2646 = float2(dot(_2543, _2435), dot(_2550, _2435));\n        int param_8 = _2510 + 5;\n        float4 _2651 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2510 + 3;\n        float4 _2656 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2510 + 4;\n        float4 _2661 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2651.xyz;\n        bool _2671 = _2656.z > _2656.x;\n        if (_2671)\n        {\n            float4 param_11 = _2656;\n            float2 param_12 = _2626;\n            float2 param_13 = _2460;\n            float2 param_14 = _2636;\n            float2 param_15 = _2646;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2470 > 0.5) && (_2470 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2697 = fa_dc_to_linear(param_16);\n                float4 _14217 = tx;\n                _14217.x = _2697.x;\n                _14217.y = _2697.y;\n                _14217.z = _2697.z;\n                tx = _14217;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2618 * tex_a) * _2651.w, 0.0, 1.0)));\n        if (_2661.z > _2661.x)\n        {\n            float4 param_17 = _2661;\n            float2 param_18 = _2626;\n            float2 param_19 = _2460;\n            float2 param_20 = _2636;\n            float2 param_21 = _2646;\n            float4 _2741 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2470 > 1.5)\n            {\n                float3 param_22 = _2741.xyz;\n                float3 _2751 = fa_dc_to_srgb(param_22);\n                _2745 = _2751;\n            }\n            else\n            {\n                _2745 = _2741.xyz;\n            }\n            float3 _2760 = (_2745 * 2.0) - float3(1.0);\n            float2 _2765 = _2760.xy * _2515.y;\n            float3 _2787 = (fast::normalize(_2543) * _2765.x) + (fast::normalize(_2550) * _2765.y);\n            float3 _2790 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2790, fast::normalize((_2790 * fast::max(_2760.z, 0.0500000007450580596923828125)) + (_2787 - (_2790 * dot(_2790, _2787)))), float3(fast::clamp(_2618 * (_2671 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _9798 = ix < org.x;\n    bool _9807;\n    if (!_9798)\n    {\n        _9807 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9807 = _9798;\n    }\n    bool _9815;\n    if (!_9807)\n    {\n        _9815 = iz < org.y;\n    }\n    else\n    {\n        _9815 = _9807;\n    }\n    bool _9824;\n    if (!_9815)\n    {\n        _9824 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9824 = _9815;\n    }\n    if (_9824)\n    {\n        return 0.0;\n    }\n    int _9834 = ((ix & 31) * 32) + (iz & 31);\n    int _9839 = base + (_9834 >> 2);\n    float4 _9850 = fa_light_tex.read(uint2(int2(_9839 & 1023, _9839 >> 10)), 0);\n    int _9853 = _9834 & 3;\n    float _9857;\n    if (_9853 == 0)\n    {\n        _9857 = _9850.x;\n    }\n    else\n    {\n        float _9865;\n        if (_9853 == 1)\n        {\n            _9865 = _9850.y;\n        }\n        else\n        {\n            float _9873;\n            if (_9853 == 2)\n            {\n                _9873 = _9850.z;\n            }\n            else\n            {\n                _9873 = _9850.w;\n            }\n            _9865 = _9873;\n        }\n        _9857 = _9865;\n    }\n    return float(y < (_9857 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1091.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9903 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9908 = _9903.xz - float2(0.5);\n    float2 _9911 = floor(_9908);\n    float2 _9915 = _9908 - _9911;\n    int _9919 = int(_9911.x);\n    int _9923 = int(_9911.y);\n    int _9927 = int(_1091.fa_weather3.x);\n    int2 _9935 = int2(int(_1091.fa_weather3.y), int(_1091.fa_weather3.z));\n    int param = _9919;\n    int param_1 = _9923;\n    float _9943 = _9903.y;\n    float param_2 = _9943;\n    int param_3 = _9927;\n    int2 param_4 = _9935;\n    int _9951 = _9919 + 1;\n    int param_5 = _9951;\n    int param_6 = _9923;\n    float param_7 = _9943;\n    int param_8 = _9927;\n    int2 param_9 = _9935;\n    int _9965 = _9923 + 1;\n    int param_10 = _9919;\n    int param_11 = _9965;\n    float param_12 = _9943;\n    int param_13 = _9927;\n    int2 param_14 = _9935;\n    int param_15 = _9951;\n    int param_16 = _9965;\n    float param_17 = _9943;\n    int param_18 = _9927;\n    int2 param_19 = _9935;\n    float _9995 = _9915.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _9995), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _9995), _9915.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1091)\n{\n    return _1091.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _9585 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _9595 = _9585 + float3(dot(_9585, _9585.yzx + float3(33.3300018310546875)));\n    return fract((_9595.x + _9595.y) * _9595.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _9609 = floor(p);\n    float2 _9612 = fract(p);\n    float2 _9620 = (_9612 * _9612) * (float2(3.0) - (_9612 * 2.0));\n    float2 _9625 = mod(_9609, float2(period));\n    float2 _9632 = mod(_9609 + float2(1.0), float2(period));\n    float2 param = _9625;\n    float2 param_1 = float2(_9632.x, _9625.y);\n    float _9644 = _9620.x;\n    float2 param_2 = float2(_9625.x, _9632.y);\n    float2 param_3 = _9632;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9644), mix(fa_hash21(param_2), fa_hash21(param_3), _9644), _9620.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1091)\n{\n    float _9687 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9687 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _9695 = xz * 3.0;\n    float2 _9701 = mod(floor(_9695), float2(3840.0));\n    float2 param = _9701 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9719 = fract(_9695) - float2(0.5);\n    float2 param_1 = _9701 + float2(3.0);\n    float2 param_2 = _9701 + float2(29.0);\n    float2 _9737 = _9719 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _9701 + float2(17.0);\n    float _9749 = fract((_1091.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9752 = length(_9737);\n    float _9757 = _9752 - (_9749 * 0.3499999940395355224609375);\n    return (_9737 / float2(fast::max(_9752, 9.9999997473787516355514526367188e-05))) * ((sin(_9757 * 70.0) * (((1.0 - _9749) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9757)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9719.x), abs(_9719.y))))) * _9687);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _10011 = fast::clamp(_1091.fa_weather.x, 0.0, 1.0);\n    float wet = _10011;\n    float _10015 = fast::clamp(_1091.fa_weather.y, 0.0, 1.0);\n    float snow = _10015;\n    float _10019 = fast::clamp(_1091.fa_weather.w, 0.0, 1.0);\n    float pud = _10019;\n    if (((_10011 <= 0.0) && (_10015 <= 0.0)) && (_10019 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10037 = 1.0 - fa_shelter(param, fa_shadow_smp, _1091, fa_light_tex, fa_world_pos);\n    float _10039 = wet;\n    float _10040 = _10039 * _10037;\n    wet = _10040;\n    float _10042 = snow;\n    float _10043 = _10042 * _10037;\n    snow = _10043;\n    float _10045 = pud;\n    float _10046 = _10045 * _10037;\n    pud = _10046;\n    if (((_10040 <= 0.0) && (_10043 <= 0.0)) && (_10046 <= 0.0))\n    {\n        return;\n    }\n    float3 _10061 = s.normal;\n    float _10065 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10061).y);\n    float _10068 = s.metallic;\n    float _10070 = 1.0 - fast::clamp(_10068, 0.0, 1.0);\n    float _10074 = 1.0 - _10065;\n    float _10075 = wet * _10074;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10075) * _10070));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10075);\n    float _10098 = (0.300000011920928955078125 * _10075) * _10070;\n    if (_10098 > s.clearcoat)\n    {\n        s.clearcoat = _10098;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10111;\n    if (pud > 0.0)\n    {\n        _10111 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10111 = 0.0;\n    }\n    if (_10111 > 0.0)\n    {\n        float2 _10129 = fa_world_pos.xz + fa_weather_origin(_1091);\n        float2 param_1 = _10129 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10129 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10162 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10111) * _10074;\n        if (_10162 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10162));\n            float _10177 = fast::clamp(_1091.fa_weather2.x, 0.0, 1.0);\n            if (_10177 > 0.0)\n            {\n                float2 param_5 = _10129;\n                float param_6 = _10177;\n                float param_7 = fa_footprint;\n                float2 _10189 = fa_ripples(param_5, param_6, param_7, _1091);\n                n += (float3(_10189.x, 0.0, _10189.y) * _10162);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10162));\n            s.metallic *= (1.0 - _10162);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10162);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10162);\n            s.clearcoat = fast::max(s.clearcoat, _10162);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1091.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10065 * 0.949999988079071044921875));\n    s.metallic *= _10074;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10065);\n    s.clearcoat *= _10074;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10893 = float(3 << rootLevel);\n    float span = _10893;\n    float3 _10899 = floor(rel / float3(_10893));\n    bool _10902 = any(_10899 < float3(0.0));\n    bool _10910;\n    if (!_10902)\n    {\n        _10910 = any(_10899 >= dims);\n    }\n    else\n    {\n        _10910 = _10902;\n    }\n    if (_10910)\n    {\n        return 0;\n    }\n    int _10930 = int((_10899.x + (dims.x * (_10899.y + (dims.y * _10899.z)))) + 0.5);\n    int param = base + (_10930 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_10930 & 3]);\n    float3 org = _10899 * span;\n    int _10948 = rootLevel + 2;\n    for (int k = 0; (k < _10948) && (code > 0); k++)\n    {\n        float _10961 = span;\n        float _10962 = _10961 * 0.5;\n        span = _10962;\n        float3 _10964 = org;\n        float3 _10969 = step(_10964 + float3(_10962), rel);\n        org = _10964 + (_10969 * _10962);\n        int _10987 = int(((_10969.x + (2.0 * _10969.y)) + (4.0 * _10969.z)) + 0.5);\n        int param_1 = (base + code) + (_10987 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_10987 & 3]);\n    }\n    int _11004;\n    if (code < 0)\n    {\n        _11004 = -code;\n    }\n    else\n    {\n        _11004 = 0;\n    }\n    return _11004;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6048 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6051 = _6048.x;\n    float _6053 = _6048.z;\n    float2 e = float2(_6051, _6053);\n    if (_6048.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6053)) * ((_6051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6051)) * ((_6053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _11019 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11027 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11035 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _11039 = fast::max(_11019.w, 9.9999997473787516355514526367188e-05);\n    float3 _11047 = (fa_world_pos - _11019.xyz) / float3(_11039);\n    int _11054 = region + int(_11035.x + 0.5);\n    int param_3 = _11054;\n    float3 param_4 = _11047;\n    float3 param_5 = _11027.xyz;\n    int param_6 = int(_11027.w + 0.5);\n    int _11068 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_11068 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _11082 = _11047 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11086 = _11054 + _11068;\n    int param_7 = _11086;\n    float4 _11088 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _11092 = _11088.x < 0.0;\n    int _11095;\n    if (_11092)\n    {\n        _11095 = min(int(_11088.y + 0.5), 8);\n    }\n    else\n    {\n        _11095 = 1;\n    }\n    float _11109 = 0.3257350027561187744140625 * n.y;\n    float _11113 = 0.3257350027561187744140625 * n.z;\n    float _11117 = 0.3257350027561187744140625 * n.x;\n    float _11124 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11131 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11140 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11147 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11160 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11170 = 8 + int(_11035.w);\n    int _11182;\n    float _11338;\n    float _11351;\n    float _11365;\n    for (int i = 0; i < _11095; i++)\n    {\n        if (_11092)\n        {\n            int param_8 = (_11086 + 1) + (i / 4);\n            _11182 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _11182 = _11068;\n        }\n        float4 brick = _11088;\n        if (_11092)\n        {\n            int param_9 = _11054 + _11182;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _11215 = int(brick.x + 0.5);\n        int _11218 = _11215 & 15;\n        float _11222 = float(1 << _11218);\n        bool _11225 = !_11092;\n        bool _11231;\n        if (_11225)\n        {\n            _11231 = (_11215 & 16) != 0;\n        }\n        else\n        {\n            _11231 = _11225;\n        }\n        bool _11235 = (_11215 & 32) != 0;\n        float3 spot = _11047;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11092)\n        {\n            float3 _11244 = spot;\n            float3 _11253 = fast::clamp(_11244, brick.yzw, brick.yzw + float3(3.0 * _11222));\n            float _11260 = 1.0 - (length(_11244 - _11253) / _11222);\n            within = _11260;\n            spot = _11253;\n            if (!(_11260 > 0.0))\n            {\n                continue;\n            }\n            float _11270 = 1.0 - within;\n            pull = within / fast::max(_11270 * _11270, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11039 * _11222;\n            info.x = float(_11218);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _11297 = (spot - brick.yzw) / float3(_11222);\n        float3 _11300 = floor(_11297);\n        float3 _11301 = fast::clamp(_11300, float3(0.0), float3(2.0));\n        float3 _11306 = fast::clamp(_11297 - _11301, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _11170; k++)\n        {\n            float _11324 = float(k & 1);\n            float _11328 = float((k >> 1) & 1);\n            float _11332 = float((k >> 2) & 1);\n            if (_11324 > 0.5)\n            {\n                _11338 = _11306.x;\n            }\n            else\n            {\n                _11338 = 1.0 - _11306.x;\n            }\n            if (_11328 > 0.5)\n            {\n                _11351 = _11306.y;\n            }\n            else\n            {\n                _11351 = 1.0 - _11306.y;\n            }\n            if (_11332 > 0.5)\n            {\n                _11365 = _11306.z;\n            }\n            else\n            {\n                _11365 = 1.0 - _11306.z;\n            }\n            float w = (_11338 * _11351) * _11365;\n            float3 _11379 = _11301 + float3(_11324, _11328, _11332);\n            int _11392 = int(((_11379.x + (4.0 * _11379.y)) + (16.0 * _11379.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11054 + _11182) + 1) + (_11392 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _11412 = int(blocks[_11392 & 3]);\n            if (_11412 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_11412 < 0))\n            {\n                continue;\n            }\n            float2 _11439 = float2(float(_11412 % 102) * 10.0, 1024.0 + (float(_11412 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_11235)\n            {\n                float2 param_11 = _11439 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _11462 = ((_11082 - (brick.yzw + (_11379 * _11222))) * _11039) - moved;\n            float _11465 = length(_11462);\n            if (_11465 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _11474 = _11462 / float3(_11465);\n                float _11481 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_11474, n)) * 0.5);\n                w *= (_11481 * _11481);\n                if (!_11231)\n                {\n                    float3 param_12 = _11474;\n                    float2 param_13 = (_11439 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _11502 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _11509 = fast::min(_11465 / _11035.y, 1.0);\n                    float _11512 = _11502.x;\n                    if (_11509 > _11512)\n                    {\n                        float _11525 = fast::max(_11502.y - (_11512 * _11512), 0.0);\n                        float _11530 = _11509 - _11512;\n                        float _11539 = _11525 / fast::max(_11525 + (_11530 * _11530), 9.9999999600419720025001879548654e-13);\n                        w *= ((_11539 * _11539) * _11539);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _11439 + float2(0.5, 10.5);\n            float4 _11559 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _11439 + float2(1.5, 10.5);\n            float4 _11564 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _11439 + float2(2.5, 10.5);\n            float4 _11569 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _11439 + float2(3.5, 10.5);\n            float4 _11574 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _11439 + float2(4.5, 10.5);\n            float4 _11579 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _11439 + float2(5.5, 10.5);\n            float4 _11584 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _11439 + float2(6.5, 10.5);\n            here += ((((((((((_11559.xyz * 0.2820948064327239990234375) + (float3(_11559.w, _11564.xy) * _11109)) + (float3(_11564.zw, _11569.x) * _11113)) + (_11569.yzw * _11117)) + (_11574.xyz * _11124)) + (float3(_11574.w, _11579.xy) * _11131)) + (float3(_11579.zw, _11584.x) * _11140)) + (_11584.yzw * _11147)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _11160)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _11675 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_11675 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_11675 / total));\n        weights += _11675;\n        if (_11225 || (_11675 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11300, float3(1.0)), 2.0);\n        }\n        if (_11092 && (_11675 > strongest))\n        {\n            strongest = _11675;\n            spacing = _11039 * _11222;\n            info.x = float(_11218);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _11035.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _11749 = !moving;\n    bool _11756;\n    if (_11749)\n    {\n        _11756 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11756 = _11749;\n    }\n    if (_11756)\n    {\n        return;\n    }\n    float4 _11761 = slot;\n    float _11763 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11761;\n    spacing = _11763;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _11772 = left * layer.w;\n    bool _11775 = !(left > 0.001000000047497451305389404296875);\n    bool _11782;\n    if (!_11775)\n    {\n        _11782 = !(_11772 > 0.0);\n    }\n    else\n    {\n        _11782 = _11775;\n    }\n    if (_11782)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11772);\n    left -= _11772;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _11800 = int(_1091.fa_pv.x + 0.5);\n    int _11805 = int(_1091.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11805) && (i < 8); i++)\n    {\n        int param = _11800;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11847 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _11847;\n        if (!(_11847.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11805 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1091, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1091.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6028 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6028;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1091)\n{\n    return 1.0 + (3.0 * fast::clamp(_1091.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1091, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6680 = (1.0 - _1091.fa_rpa_tile.w) - _1091.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6685 = _1091.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6680 > 0.0005000000237487256526947021484375)\n    {\n        if (_6685)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1091.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1091, fa_env_smp, fa_probe_atlas) * _6680;\n            }\n        }\n        else\n        {\n            amb = _1091.fa_ambient.xyz * _6680;\n        }\n    }\n    bool _6735 = _1091.fa_rpa_tile.w > 0.0;\n    if (_6735)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1091.fa_rpa_tile.xy;\n            float param_4 = _1091.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1091, fa_env_smp, fa_probe_atlas) * _1091.fa_rpa_tile.w);\n        }\n    }\n    bool _6766 = _1091.fa_rpb_tile.w > 0.0;\n    if (_6766)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1091.fa_rpb_tile.xy;\n            float param_7 = _1091.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1091, fa_env_smp, fa_probe_atlas) * _1091.fa_rpb_tile.w);\n        }\n    }\n    if ((_6685 || _6735) || _6766)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1091);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10278 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _10283 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _10288 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _10293 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _10296 = _10293.z < 0.5;\n    bool _10304;\n    if (!_10296)\n    {\n        _10304 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10304 = _10296;\n    }\n    if (_10304)\n    {\n        return float3(0.0);\n    }\n    float _10311 = fast::max(_10278.w, 9.9999997473787516355514526367188e-05);\n    float3 _10314 = _10283.xyz;\n    float3 _10318 = _10278.xyz;\n    float3 _10322 = (fa_world_pos - _10318) / float3(_10311);\n    float3 _10331 = fast::min(_10322 + float3(0.5), (_10314 - float3(0.5)) - _10322);\n    float _10340 = fast::min(_10331.x, fast::min(_10331.y, _10331.z));\n    if (!(_10340 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _10355 = _10314 - float3(1.0);\n    float3 _10356 = fast::clamp(_10322, float3(0.0), _10355);\n    float3 _10364 = fast::min(floor(_10356), fast::max(_10314 - float3(2.0), float3(0.0)));\n    float3 _10368 = _10356 - _10364;\n    float3 _10379 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10311));\n    int _10384 = int(_10288.y + 0.5);\n    float _10389 = 0.3257350027561187744140625 * n.y;\n    float _10393 = 0.3257350027561187744140625 * n.z;\n    float _10397 = 0.3257350027561187744140625 * n.x;\n    float _10404 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10411 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10420 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10427 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10440 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _10447 = 8 + int(_10293.w);\n    float _10474;\n    float _10487;\n    float _10501;\n    for (int k = 0; k < _10447; k++)\n    {\n        float _10460 = float(k & 1);\n        float _10464 = float((k >> 1) & 1);\n        float _10468 = float((k >> 2) & 1);\n        if (_10460 > 0.5)\n        {\n            _10474 = _10368.x;\n        }\n        else\n        {\n            _10474 = 1.0 - _10368.x;\n        }\n        if (_10464 > 0.5)\n        {\n            _10487 = _10368.y;\n        }\n        else\n        {\n            _10487 = 1.0 - _10368.y;\n        }\n        if (_10468 > 0.5)\n        {\n            _10501 = _10368.z;\n        }\n        else\n        {\n            _10501 = 1.0 - _10368.z;\n        }\n        float _10511 = (_10474 * _10487) * _10501;\n        if (!(_10511 > 0.0))\n        {\n            continue;\n        }\n        float3 _10524 = fast::min(_10364 + float3(_10460, _10464, _10468), _10355);\n        int _10544 = int(((_10288.x + _10524.x) + (_10283.x * (_10524.y + (_10283.y * _10524.z)))) + 0.5);\n        float2 _10558 = float2(float(_10544 % _10384) * 10.0, 1024.0 + (float(_10544 / _10384) * 11.0));\n        float2 param_4 = _10558 + float2(9.5, 10.5);\n        float4 _10566 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _10569 = _10566.y < 0.5;\n        bool _10578;\n        if (!_10569)\n        {\n            _10578 = _10566.x > _10293.y;\n        }\n        else\n        {\n            _10578 = _10569;\n        }\n        if (_10578)\n        {\n            continue;\n        }\n        float3 _10590 = _10379 - (_10318 + (_10524 * _10311));\n        float _10593 = length(_10590);\n        float3 _10599 = _10590 / float3(fast::max(_10593, 9.9999997473787516355514526367188e-05));\n        float _10609 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_10599, n) + 1.0) * 0.5);\n        float w = _10511 * (_10609 * _10609);\n        float3 param_5 = _10599;\n        float2 param_6 = (_10558 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _10628 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _10635 = _10593 / fast::max(_10288.z, 9.9999997473787516355514526367188e-05);\n        float _10638 = _10628.x;\n        if (_10635 > _10638)\n        {\n            float _10651 = fast::max(_10628.y - (_10638 * _10638), 0.0);\n            float _10656 = _10635 - _10638;\n            float _10665 = _10651 / fast::max(_10651 + (_10656 * _10656), 9.9999999600419720025001879548654e-13);\n            w *= ((_10665 * _10665) * _10665);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _10558 + float2(0.5, 10.5);\n        float2 param_8 = _10558 + float2(1.5, 10.5);\n        float2 param_9 = _10558 + float2(2.5, 10.5);\n        float2 param_10 = _10558 + float2(3.5, 10.5);\n        float2 param_11 = _10558 + float2(4.5, 10.5);\n        float2 param_12 = _10558 + float2(5.5, 10.5);\n        float2 param_13 = _10558 + float2(6.5, 10.5);\n        float2 param_14 = _10558 + float2(7.5, 10.5);\n        float2 param_15 = _10558 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _10389)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _10393)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _10397)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _10404)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _10411)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _10420)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _10427)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _10440)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_10340 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10790;\n    if (_1091.fa_gi.z > 0.5)\n    {\n        _10790 = _10293.x;\n    }\n    else\n    {\n        _10790 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10288.w * _10790);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _10810 = _1091.fa_stereo_px.x > 0.0;\n    bool _10818;\n    if (_10810)\n    {\n        _10818 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n    }\n    else\n    {\n        _10818 = _10810;\n    }\n    float4 _10819;\n    if (_10818)\n    {\n        _10819 = _1091.fa_camera_pos_r;\n    }\n    else\n    {\n        _10819 = _1091.fa_camera_pos;\n    }\n    float3 _10831 = fast::normalize(_10819.xyz - fa_world_pos);\n    int _10836 = int(_1091.fa_gi.x + 0.5);\n    int _10841 = int(_1091.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10841) && (k < 8); k++)\n    {\n        int param = _10836 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10831;\n        float3 _10866 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1091, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10871 = param_3 * left;\n        acc += (_10866 * _10871);\n        left -= _10871;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _12147 = 1.0 - fa_pv_cover;\n    float left = _12147;\n    if ((_1091.fa_gi.y > 0.5) && (_12147 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12162 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1091, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _12162;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1091, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1091.fa_gi_px.x > 0.5)\n    {\n        float4 _12203 = float4(fa_world_pos, 1.0);\n        float2 _12222 = float2(dot(_1091.fa_ct_vpx, _12203), dot(_1091.fa_ct_vpy, _12203)) / float2(fast::max(dot(_1091.fa_ct_vpw, _12203), 9.9999997473787516355514526367188e-05));\n        float _12231;\n        if (_1091.fa_ct_a.y > 0.5)\n        {\n            _12231 = (_12222.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12231 = 0.5 - (_12222.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_12222.x * 0.5) + 0.5, _12231) * _1091.fa_ct_a.zw), int2(0), int2(_1091.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1091.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1091.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1091, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1091.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1091, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6868 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6876 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6879 = int(_6868);\n    int _6882 = int(_6876);\n    float _6892 = _6876 - float(_6882);\n    int _6947 = (_6879 * 9) + _6882;\n    int _6967 = ((_6879 + 1) * 9) + _6882;\n    return mix(mix(_6943[_6947], _6943[_6947 + 1], _6892), mix(_6943[_6967], _6943[_6967 + 1], _6892), _6868 - float(_6879));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13922 = false;\n    float _13923 = 1.0;\n    float _13924 = 1.0;\n    float _13925 = 1.0;\n    float _13926 = 0.0;\n    float _13927 = 0.0;\n    float _13928 = 0.0;\n    float _13929 = 0.0;\n    float _13931 = 1.0;\n    bool _13932 = false;\n    float3 _13933 = float3(0.0);\n    float _13934 = 1.0;\n    float _13935 = 1.0;\n    float _13936 = 1.0;\n    float _13937 = 0.0;\n    float _13938 = 0.0;\n    float3 _13939 = float3(1.0, 0.0, 0.0);\n    float3 _13940 = float3(0.0, 0.0, 1.0);\n    float _13941 = 1.0;\n    float _13942 = 1.0;\n    bool _13943 = false;\n    float _13944 = 0.0;\n    float3 _13945 = float3(1.0, 0.0, 0.0);\n    float _13946 = 0.0;\n    float _13947 = 0.0;\n    float3 _13948 = float3(1.0);\n    float _13949 = 0.0;\n    float _7026 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7030 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7035 = (_7026 != 1.0) || (_7030 != 1.5);\n    bool _7043;\n    if (!_7035)\n    {\n        _7043 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7043 = _7035;\n    }\n    if (_7043)\n    {\n        float _7051 = (_7030 - 1.0) / (_7030 + 1.0);\n        f0 = mix(fast::min(float3(_7051 * _7051) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7026, s.albedo, float3(metallic));\n        _13923 = mix(_7026, 1.0, metallic);\n        _13922 = true;\n    }\n    float _7078 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7078 > 0.0)\n    {\n        float _7086 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13926 = _7078;\n        _13927 = _7086;\n        float _7093 = _7086 * _7086;\n        _13928 = _7093;\n        _13929 = _7093 * _7093;\n        float _7105 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13931 = _7105;\n        _13924 = 1.0 - (_7078 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7105, 0.0, 1.0), 5.0))));\n        _13922 = true;\n    }\n    float3 _7124 = fast::max(s.sheen_color, float3(0.0));\n    float _7133 = fast::max(_7124.x, fast::max(_7124.y, _7124.z));\n    if (_7133 > 0.0)\n    {\n        float _7141 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13932 = true;\n        _13933 = _7124;\n        _13934 = _7141;\n        _13935 = _7141 * _7141;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7141;\n        float _7158 = fa_sheen_albedo(param, param_1);\n        _13937 = _7158;\n        _13936 = 1.0 - fast::min(_7133 * _7158, 1.0);\n        _13922 = true;\n    }\n    _13925 = _13924 * _13936;\n    float _7177 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7177 != 0.0)\n    {\n        float3 _7192 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7192;\n        if (dot(_7192, _7192) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7208 = t;\n        float3 _7209 = fast::normalize(_7208);\n        t = _7209;\n        float3 _7234 = fast::normalize((_7209 * cos(s.anisotropy_rotation)) + ((cross(n, _7209) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13939 = _7234;\n        _13940 = cross(n, _7234);\n        float _7244 = roughness * roughness;\n        float _7250 = mix(_7244, 1.0, _7177 * _7177);\n        bool _7252 = _7177 > 0.0;\n        _13941 = _7252 ? _7250 : _7244;\n        _13942 = _7252 ? _7244 : _7250;\n        _13938 = _7177;\n        _13922 = true;\n    }\n    float _7269 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7269 > 0.0)\n    {\n        float3 _7284 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7284;\n        if (dot(_7284, _7284) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7299 = t_1;\n        float3 _7300 = fast::normalize(_7299);\n        t_1 = _7300;\n        float3 _7309 = cross(n, _7300) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13945 = fast::normalize((t_1 * s.hair_flow.x) + (_7309 * s.hair_flow.y));\n        }\n        else\n        {\n            _13945 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7309 * sin(s.anisotropy_rotation)));\n        }\n        _13943 = true;\n        _13944 = _7269;\n        _13946 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13947 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13948 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13949 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7269;\n        _13922 = true;\n    }\n    return FaLayers{ short(_13922), _13923, _13924, _13925, _13926, _13927, _13928, _13929, i.world_normal, _13931, short(_13932), _13933, _13934, _13935, _13936, _13937, _13938, _13939, _13940, _13941, _13942, short(_13943), _13944, _13945, _13946, _13947, _13948, _13949 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6832 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6835 = _6832.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6835 * _6835, exp2((-9.27999973297119140625) * ndv)) * _6835) + _6832.y)) + _6832.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6267 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6274 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6281 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6287 = dot(bx.xyz, d);\n    float _6291 = dot(by.xyz, d);\n    float _6295 = dot(bz.xyz, d);\n    float _6301;\n    if (_6287 > 9.9999999747524270787835121154785e-07)\n    {\n        _6301 = (1.0 - _6267) / _6287;\n    }\n    else\n    {\n        float _6315;\n        if (_6287 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6315 = ((-1.0) - _6267) / _6287;\n        }\n        else\n        {\n            _6315 = 1000000015047466219876688855040.0;\n        }\n        _6301 = _6315;\n    }\n    float tx = _6301;\n    float _6332;\n    if (_6291 > 9.9999999747524270787835121154785e-07)\n    {\n        _6332 = (1.0 - _6274) / _6291;\n    }\n    else\n    {\n        float _6345;\n        if (_6291 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6345 = ((-1.0) - _6274) / _6291;\n        }\n        else\n        {\n            _6345 = 1000000015047466219876688855040.0;\n        }\n        _6332 = _6345;\n    }\n    float ty = _6332;\n    float _6361;\n    if (_6295 > 9.9999999747524270787835121154785e-07)\n    {\n        _6361 = (1.0 - _6281) / _6295;\n    }\n    else\n    {\n        float _6374;\n        if (_6295 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6374 = ((-1.0) - _6281) / _6295;\n        }\n        else\n        {\n            _6374 = 1000000015047466219876688855040.0;\n        }\n        _6361 = _6374;\n    }\n    float _6386 = tx;\n    float _6389 = (_6386 > 0.0) ? _6386 : 1000000015047466219876688855040.0;\n    tx = _6389;\n    float _6390 = ty;\n    float _6393 = (_6390 > 0.0) ? _6390 : 1000000015047466219876688855040.0;\n    ty = _6393;\n    float _6403 = fast::min(_6389, fast::min(_6393, (_6361 > 0.0) ? _6361 : 1000000015047466219876688855040.0));\n    if (_6403 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6419 = (fa_world_pos + (d * _6403)) - posw.xyz;\n    float3 _6424;\n    if (dot(_6419, _6419) > 1.0000000133514319600180897396058e-10)\n    {\n        _6424 = fast::normalize(_6419);\n    }\n    else\n    {\n        _6424 = d;\n    }\n    return _6424;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6100;\n    if (lv == 0)\n    {\n        _6100 = 0.0;\n    }\n    else\n    {\n        _6100 = res + 2.0;\n    }\n    float _6110;\n    if (lv == 0)\n    {\n        _6110 = 0.0;\n    }\n    else\n    {\n        _6110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6100, _6110)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6156;\n    if (res > 64.5)\n    {\n        _6156 = 5.0;\n    }\n    else\n    {\n        _6156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6171 = fast::clamp(rough, 0.0, 1.0) * (_6156 - 1.0);\n    int _6178 = int(fast::min(floor(_6171), _6156 - 2.0));\n    float _6183 = _6171 - float(_6178);\n    float3 param = d;\n    float2 _6187 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6178;\n    float2 param_4 = _6187;\n    float3 _6197 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6183 < 0.00200000009499490261077880859375)\n    {\n        return _6197;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6178 + 1;\n    float2 param_8 = _6187;\n    return mix(_6197, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6183));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1091, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6450 = (1.0 - _1091.fa_rpa_tile.w) - _1091.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6454 = _6450 > 0.0005000000237487256526947021484375;\n    bool _6460;\n    if (_6454)\n    {\n        _6460 = _1091.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6460 = _6454;\n    }\n    if (_6460)\n    {\n        float _6466 = rough * rough;\n        float _6495 = 0.60000002384185791015625 * _6466;\n        outc = mix(mix(_1091.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1091.fa_env_horizon.xyz, _1091.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6466)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6495, 0.0500000007450580596923828125 + _6495, d.y))), ((_1091.fa_env_sky.xyz + _1091.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6466 * 0.60000002384185791015625)) * _6450;\n    }\n    float4 _6559;\n    float4 _6580;\n    float4 _6594;\n    float4 _6608;\n    float4 _6622;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1091.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6450;\n        bool _6549;\n        if (_6454)\n        {\n            _6549 = _1091.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6549 = _6454;\n        }\n        bool run = _6549;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6559 = _1091.fa_rpa_tile;\n            }\n            else\n            {\n                _6559 = _1091.fa_rpb_tile;\n            }\n            origin = _6559.xy;\n            res = _6559.z;\n            wgt = _6559.w;\n            run = _6559.w > 0.0;\n            if (t == 1)\n            {\n                _6580 = _1091.fa_rpa_pos;\n            }\n            else\n            {\n                _6580 = _1091.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6594 = _1091.fa_rpa_bx;\n            }\n            else\n            {\n                _6594 = _1091.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6608 = _1091.fa_rpa_by;\n            }\n            else\n            {\n                _6608 = _1091.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6622 = _1091.fa_rpa_bz;\n            }\n            else\n            {\n                _6622 = _1091.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6580;\n                float4 param_2 = _6594;\n                float4 param_3 = _6608;\n                float4 param_4 = _6622;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1091);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1091, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7388 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7388, _7388) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7388), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7416;\n            if (L.aniso >= 0.0)\n            {\n                _7416 = L.b;\n            }\n            else\n            {\n                _7416 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7416, v), _7416), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7447 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7447.x) + (float3(L.f90) * _7447.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7517 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7517.x) + _7517.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1091, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _1091, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _7568 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _7572 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _7583 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7583;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7568;\n    float param_5 = _7572;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_7568));\n    FaLayers _7600 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7600;\n    float3 param_8 = _7583;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7572;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _1091, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _1091, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _1091, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1091.fa_cl_info.x) + int(_1091.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1091, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1091)\n{\n    return li * ((_1091.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _7894;\n    if (fa_lm.z > 0.5)\n    {\n        _7894 = 0.0;\n    }\n    else\n    {\n        _7894 = (1.0 - fast::clamp(_1091.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7910 = _1091.fa_gi_px.y > 0.5;\n    if ((_7894 >= 1.0) && (!_7910))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1091) + 3;\n    float4 _7925 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _7940;\n    if (_7910)\n    {\n        _7940 = (int(_7925.y + 0.5) & (int(_1091.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7940 = _7910;\n    }\n    if (_7940)\n    {\n        return 0.0;\n    }\n    bool _7945 = _7894 < 1.0;\n    bool _7951;\n    if (_7945)\n    {\n        _7951 = _7925.w > 0.5;\n    }\n    else\n    {\n        _7951 = _7945;\n    }\n    return _7951 ? _7894 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1091) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1338 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1351 = (c - (ru * hx)) - p;\n        float3 _1357 = ru * (2.0 * hx);\n        float _1363 = fast::max(dot(_1357, _1357), 9.9999999392252902907785028219223e-09);\n        float _1367 = dot(_1351, _1357);\n        float t = fast::clamp((-_1367) / _1363, 0.0, 1.0);\n        if (_1338)\n        {\n            float _1382 = dot(r, _1357);\n            float _1388 = _1363 - (_1382 * _1382);\n            if (abs(_1388) > (9.9999997473787516355514526367188e-06 * _1363))\n            {\n                t = fast::clamp(((dot(r, _1351) * _1382) - _1367) / _1388, 0.0, 1.0);\n            }\n        }\n        return (p + _1351) + (_1357 * t);\n    }\n    float3 q = p;\n    float _1420 = dot(r, axis);\n    bool _1427;\n    if (_1338)\n    {\n        _1427 = abs(_1420) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1427 = _1338;\n    }\n    if (_1427)\n    {\n        float _1437 = dot(c - p, axis) / _1420;\n        if (_1437 > 0.0)\n        {\n            q = p + (r * _1437);\n        }\n    }\n    float3 _1450 = q - c;\n    float2 xy = float2(dot(_1450, ru), dot(_1450, uu));\n    if (shape > 0.5)\n    {\n        float _1465 = length(xy);\n        if (_1465 > hx)\n        {\n            xy *= (hx / _1465);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1258 = dot(d, right);\n    float _1262 = dot(d, up);\n    float _1273;\n    if (((_1258 * _1258) + (_1262 * _1262)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1273 = precise::atan2(_1262, _1258) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1273 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1273 - floor(_1273)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _964 = abs(d);\n    float _966 = _964.x;\n    float _968 = _964.y;\n    bool _969 = _966 >= _968;\n    bool _977;\n    if (_969)\n    {\n        _977 = _966 >= _964.z;\n    }\n    else\n    {\n        _977 = _969;\n    }\n    int _978;\n    if (_977)\n    {\n        _978 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _991;\n        if (_968 >= _964.z)\n        {\n            _991 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _991 = (d.z > 0.0) ? 4 : 5;\n        }\n        _978 = _991;\n    }\n    return _978;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1184 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1197 = abs(_1184 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1203 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1203 * 4096.0), _1203);\n    float2 param_1 = fract(_1184);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1197.x, _1197.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1503 = fa_light_base(param, _1091);\n    bool _1507 = _1091.fa_ambient.w > 4.5;\n    int param_1 = _1503;\n    float4 _1511 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1503 + 1;\n    float4 _1516 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1519 = _1516.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1529 = _1507 && (_1519 > 2.5);\n    fa_light_is_area = _1529;\n    bool _1531 = _1519 < 0.5;\n    float3 l;\n    if (_1531)\n    {\n        l = fast::normalize(_1511.xyz);\n        if (_1507)\n        {\n            int param_3 = _1503 + 6;\n            float4 _1545 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1547 = _1545.z;\n            if (_1547 > 0.5)\n            {\n                int param_4 = _1503 + 4;\n                float4 _1555 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1503 + 5;\n                float4 _1560 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1581 = _1547 < 1.5;\n                bool _1588;\n                if (!_1581)\n                {\n                    _1588 = _1547 > 2.5;\n                }\n                else\n                {\n                    _1588 = _1581;\n                }\n                if (_1588)\n                {\n                    float2 param_6 = _1545.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1555.xyz) * _1555.w, (-dot(world_pos, _1560.xyz)) * _1560.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1547 > 1.5)\n                {\n                    int param_8 = _1503 + 7;\n                    int param_9 = _1503 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1545.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1628 = _1511.xyz;\n        float3 _1630 = _1628 - world_pos;\n        float3 to_light = _1630;\n        float _1633 = length(_1630);\n        float reach = _1633;\n        bool front = true;\n        if (_1529)\n        {\n            int param_14 = _1503 + 7;\n            reach = fast::max(_1633 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1503 + 4;\n            float4 _1656 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1503 + 5;\n            float4 _1661 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1503 + 6;\n            float4 _1666 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1667 = _1666.w;\n            int param_18 = _1503 + 2;\n            float3 _1674 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1676 = _1667 > 1.5;\n            bool _1684;\n            if (!_1676)\n            {\n                _1684 = dot(_1674, to_light) < 0.0;\n            }\n            else\n            {\n                _1684 = _1676;\n            }\n            front = _1684;\n            float3 r = float3(0.0);\n            bool _1690 = _1091.fa_stereo_px.x > 0.0;\n            bool _1701;\n            if (_1690)\n            {\n                _1701 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n            }\n            else\n            {\n                _1701 = _1690;\n            }\n            float4 _1702;\n            if (_1701)\n            {\n                _1702 = _1091.fa_camera_pos_r;\n            }\n            else\n            {\n                _1702 = _1091.fa_camera_pos;\n            }\n            float3 _1715 = _1702.xyz - world_pos;\n            bool _1719 = dot(n, n) > 0.5;\n            bool _1727;\n            if (_1719)\n            {\n                _1727 = dot(_1715, _1715) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1727 = _1719;\n            }\n            if (_1727)\n            {\n                r = reflect(-fast::normalize(_1715), fast::normalize(n));\n            }\n            float3 param_19 = _1628;\n            float3 param_20 = _1674;\n            float3 param_21 = _1656.xyz;\n            float3 param_22 = _1661.xyz;\n            float param_23 = _1656.w;\n            float param_24 = _1661.w;\n            float param_25 = _1667;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1763 = length(to_light);\n        dist = _1763;\n        l = to_light / float3(fast::max(_1763, 9.9999997473787516355514526367188e-05));\n        float _1777 = reach / fast::max(_1511.w, 0.001000000047497451305389404296875);\n        float _1783 = fast::clamp(1.0 - (_1777 * _1777), 0.0, 1.0);\n        float _1785;\n        if (front)\n        {\n            _1785 = _1783 * _1783;\n        }\n        else\n        {\n            _1785 = 0.0;\n        }\n        atten = _1785;\n        bool _1796 = _1519 < 2.5;\n        if ((_1519 > 1.5) && _1796)\n        {\n            int param_28 = _1503 + 2;\n            float4 _1804 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _1814 = _1804.w;\n            int param_29 = _1503 + 3;\n            float4 _1819 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _1820 = _1819.x;\n            float cos_inner = _1820;\n            if (_1820 > 1.5)\n            {\n                cos_inner = mix(_1814, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1814, cos_inner, dot(-l, fast::normalize(_1804.xyz)));\n        }\n        if (_1507 && (_1519 < 1.5))\n        {\n            int param_30 = _1503 + 6;\n            float4 _1844 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_1844.z > 0.5)\n            {\n                float3 _1852 = -to_light;\n                int param_31 = _1503 + 4;\n                int param_32 = _1503 + 5;\n                float3 _1866 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1870 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1879 = float3(dot(_1852, _1866), dot(_1852, _1870), dot(_1852, cross(_1866, _1870)));\n                float3 param_33 = _1879;\n                int _1883 = fa_cube_face(param_33);\n                int param_34 = _1883;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1910 = float2(dot(_1879, cross(param_35, param_36)), dot(_1879, param_36)) / float2(fast::max(dot(_1879, param_35), 9.9999997473787516355514526367188e-05));\n                int _1914 = _1883 / 3;\n                float2 param_37 = _1844.xy + (float2(float(_1883 - (_1914 * 3)), float(_1914)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _1910.x), 0.5 - (0.5 * _1910.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1503 + 7;\n            float4 _1944 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_1944.z > 0.5)\n            {\n                int param_40 = _1503 + 2;\n                int param_41 = _1503 + 4;\n                int param_42 = _1503 + 5;\n                float2 param_43 = _1944.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1507 && _1796)\n            {\n                int param_48 = _1503 + 6;\n                float4 _1991 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1503 + 7;\n                float4 _1996 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _1999 = _1991.z > 0.5;\n                bool _2006;\n                if (!_1999)\n                {\n                    _2006 = _1996.z > 0.5;\n                }\n                else\n                {\n                    _2006 = _1999;\n                }\n                if (_2006)\n                {\n                    int param_50 = _1503 + 2;\n                    float4 _2013 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2017 = fast::normalize(_2013.xyz);\n                    int param_51 = _1503 + 4;\n                    float4 _2022 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1503 + 5;\n                    float4 _2027 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_1999)\n                    {\n                        float3 _2035 = -to_light;\n                        float _2042 = _2013.w;\n                        float _2058 = 0.5 / fast::max(dot(_2035, _2017) * (sqrt(fast::max(1.0 - (_2042 * _2042), 0.0)) / fast::max(_2042, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _1991.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2035, _2022.xyz) * _2058), 0.5 - (dot(_2035, _2027.xyz) * _2058));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1996.z > 0.5)\n                    {\n                        float2 param_55 = _1996.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2017;\n                        float3 param_58 = _2022.xyz;\n                        float3 param_59 = _2027.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13910 = _1516.xyz * atten;\n    if (_1507)\n    {\n        _13910 *= fa_light_tint;\n    }\n    int _2126;\n    if (_1531)\n    {\n        _2126 = 0;\n    }\n    else\n    {\n        _2126 = ((_1519 > 1.5) && (_1519 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13910, atten, 1.0, dist, _2126 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5518 = clamp(p, int2(0), size - int2(1));\n    float4 _5525 = fa_screen_tex.read(uint2(_5518), 0);\n    bool _5528 = _5525.w > 0.5;\n    bool _5538;\n    if (_5528)\n    {\n        _5538 = abs(d - _5525.x) <= tol;\n    }\n    else\n    {\n        _5538 = _5528;\n    }\n    if (_5538)\n    {\n        best = fast::min(best, mod(floor(_5525.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5518;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2881)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3715 = int(face.y + 0.5);\n    int _3726 = 32 >> _3715;\n    int _3729 = 32 >> ((want < _3715) ? _3715 : want);\n    int n = _3729;\n    float2 _3741 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3753 = int2(fast::clamp(floor(_3741 * float(_3729)), float2(0.0), float2(float(_3729 - 1))));\n    int2 page = _3753;\n    int _3771 = (((((_3726 * _3726) - (_3729 * _3729)) * 4) / 3) + (_3753.y * _3729)) + _3753.x;\n    int param = int(face.x + 0.5) + (_3771 >> 2);\n    float4 _3781 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3784 = _3771 & 3;\n    float _3788;\n    if (_3784 == 0)\n    {\n        _3788 = _3781.x;\n    }\n    else\n    {\n        float _3796;\n        if (_3784 == 1)\n        {\n            _3796 = _3781.y;\n        }\n        else\n        {\n            float _3804;\n            if (_3784 == 2)\n            {\n                _3804 = _3781.z;\n            }\n            else\n            {\n                _3804 = _3781.w;\n            }\n            _3796 = _3804;\n        }\n        _3788 = _3796;\n    }\n    if (_3788 < 0.5)\n    {\n        return -1;\n    }\n    int _3823 = int(_3788 + 0.5);\n    int _3827 = (_3823 >> 14) & 15;\n    int _3829 = 32 >> _3827;\n    n = _3829;\n    float _3832 = float(_3829);\n    page = int2(fast::clamp(floor(_3741 * _3832), float2(0.0), float2(float(_3829 - 1))));\n    int _3844 = (_3823 & 16383) - 1;\n    int _3849 = int(_2881.fa_vsm_az.w + 0.5);\n    float _3860 = ((2.0 * face.z) * q.z) / (_3832 * 128.0);\n    float _3865;\n    if (biases.y > 0.0)\n    {\n        _3865 = biases.y;\n    }\n    else\n    {\n        _3865 = 1.5 * _3860;\n    }\n    float3 _3879 = q + (dq * _3865);\n    float _3887 = _3879.z;\n    int _3907 = _3844 / _3849;\n    float2 _3917 = float2(float(_3844 - (_3907 * _3849)), float(_3907)) * 136.0;\n    uv = ((_3917 + float2(4.0)) + fast::clamp(((((_3879.xy / float2((2.0 * face.z) * fast::max(_3887, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2881.fa_vsm_atlas.xy;\n    rect = float4((_3917 + float2(0.5)) / _2881.fa_vsm_atlas.xy, (_3917 + float2(135.5)) / _2881.fa_vsm_atlas.xy);\n    float _3947;\n    if (biases.x > 0.0)\n    {\n        _3947 = biases.x;\n    }\n    else\n    {\n        _3947 = 1.5 * _3860;\n    }\n    z = float4(_3887 - (_3947 * (1.0 + (0.5 * biases.z))), _3860, (_3860 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3823 >> 18);\n    return _3827;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2928 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2932;\n    if (conv.x < 0.5)\n    {\n        _2932 = _2928;\n    }\n    else\n    {\n        _2932 = (conv.y * conv.z) / (conv.z - (_2928 * (conv.z - conv.y)));\n    }\n    return _2932;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1091, thread float4& gl_FragCoord)\n{\n    float _2830;\n    if (gl_FragCoord.x >= _1091.fa_stereo_px.x)\n    {\n        _2830 = _1091.fa_stereo_px.x;\n    }\n    else\n    {\n        _2830 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2830, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, thread float4& gl_FragCoord, constant fa_shadows& _2881, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2978 = fa_shadow_noise(_1091, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2984 = float2(cos(_2978), sin(_2978));\n    float2 dir = _2984;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2993;\n        if (k < 0.0)\n        {\n            _2993 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2993 = k;\n        }\n        float _3016 = fast::clamp((_2993 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3034 = sqrt((float(i) + 0.5) * 0.0625) * _3016;\n            float2 param_3 = uv + (dir * (_2881.fa_shadow_bias.zw * _3034));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3048 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3048 < (zr - (_3034 * plane)))\n            {\n                sum += _3048;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3076 = sum / cnt;\n        float _3086;\n        if (k < 0.0)\n        {\n            _3086 = (-k) / fast::max(_3076, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3086 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3076, 0.0) * unit) * _3086) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2984;\n    }\n    float lit = 0.0;\n    int _3120 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3120; i_1++)\n    {\n        float _3139 = sqrt((float(i_1) + 0.5) / float(_3120)) * radius;\n        float2 param_7 = uv + (dir * (_2881.fa_shadow_bias.zw * _3139));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3139 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3120);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2881, texture2d<float> fa_shadow_tex)\n{\n    bool _3981 = _1091.fa_pbr.z < 0.5;\n    bool _3988;\n    if (!_3981)\n    {\n        _3988 = _2881.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3988 = _3981;\n    }\n    if (_3988)\n    {\n        return 1.0;\n    }\n    int param = (int(_2881.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4001 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4002 = _4001.x;\n    if (_4002 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4011 = int(_4002 + 0.5);\n    int param_1 = _4011;\n    float4 _4015 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4011 + 1;\n    float4 _4020 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4023 = _4015.y;\n    if (_4023 > 0.0)\n    {\n        float _4040 = 1.0 - smoothstep(0.75 * _4023, _4023, length(world - _2881.fa_shadow_eye.xyz));\n        fade = _4040;\n        if (_4040 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4048 = _4015.x;\n    bool _4049 = _4048 > 2.5;\n    int face = 0;\n    bool _4053 = _4048 > 3.5;\n    bool _4065;\n    if (!_4053)\n    {\n        bool _4058 = !_4049;\n        bool _4064;\n        if (_4058)\n        {\n            _4064 = _4048 > 1.5;\n        }\n        else\n        {\n            _4064 = _4058;\n        }\n        _4065 = _4064;\n    }\n    else\n    {\n        _4065 = _4053;\n    }\n    if (_4065)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4079 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4085 = sqrt(1.0 - (_4079 * _4079));\n    int _4090 = int(_4015.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4049)\n    {\n        int param_4 = _4011 + 2;\n        float4 _4109 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4011 + 3) + face;\n        float4 _4116 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4116.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4127 = world - lpos;\n        float3 axis;\n        if (_4053)\n        {\n            int param_6 = face;\n            float3 param_7 = _4127;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4085;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4011 + 4;\n            float3 _4157 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4011 + 5;\n            float3 _4163 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4011 + 6;\n            float3 _4169 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4127, _4157), dot(_4127, _4163), dot(_4127, _4169));\n            float3 _4189 = float3(dot(n, _4157), dot(n, _4163), dot(n, _4169));\n            axis = _4189;\n            dq = _4189 * _4085;\n        }\n        planes = _4109.xy;\n        bool _4199 = q.z < _4109.x;\n        bool _4208;\n        if (!_4199)\n        {\n            _4208 = q.z > planes.y;\n        }\n        else\n        {\n            _4208 = _4199;\n        }\n        bool _4221;\n        if (!_4208)\n        {\n            _4221 = abs(q.x) > (_4109.w * q.z);\n        }\n        else\n        {\n            _4221 = _4208;\n        }\n        bool _4234;\n        if (!_4221)\n        {\n            _4234 = abs(q.y) > (_4109.w * q.z);\n        }\n        else\n        {\n            _4234 = _4221;\n        }\n        if (_4234)\n        {\n            return 1.0;\n        }\n        float _4241 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4020.xy, fast::min(sqrt(1.0 - (_4241 * _4241)) / fast::max(abs(dot(n, _4127)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4116.xy, _4109.w, 0.0);\n        int _4314 = clamp(int(floor(log2(fast::max(fast::max((_2881.fa_vsm_sel.x * dot(world - _2881.fa_shadow_eye.xyz, _2881.fa_shadow_fwd.xyz)) + _2881.fa_vsm_sel.y, 0.0) / fast::max(_4109.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4020.z)), int(_4116.z + 0.5), 5);\n        own = _4314;\n        bool _4319 = (_4090 == 2) && (_4314 < 5);\n        wide = _4319;\n        tries = _4319 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4328 = (_4011 + 2) + (face * 6);\n        int param_15 = _4328;\n        int param_16 = _4328 + 1;\n        int param_17 = _4328 + 3;\n        float4 _4342 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4328 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4328 + 5;\n        float4 _4351 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4363 = _4351.x * fast::max(dot(_4342, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4380 = fast::clamp(dot(n, _4342.xyz), -1.0, 1.0);\n        float _4399 = fast::min(sqrt(1.0 - (_4380 * _4380)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4342, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4402 = _4020.y;\n        float _4404;\n        if (_4402 > 0.0)\n        {\n            _4404 = _4402;\n        }\n        else\n        {\n            _4404 = 1.5 * _4363;\n        }\n        float4 _4424 = float4(world + (n * (_4404 * _4085)), 1.0);\n        float _4428 = dot(_4342, _4424);\n        if (_4428 < _4351.y)\n        {\n            return 1.0;\n        }\n        float2 _4445 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4424), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4424)) / float2(_4428);\n        uv = _4445;\n        bool _4450 = _4445.x < rect.x;\n        bool _4459;\n        if (!_4450)\n        {\n            _4459 = uv.x > rect.z;\n        }\n        else\n        {\n            _4459 = _4450;\n        }\n        bool _4468;\n        if (!_4459)\n        {\n            _4468 = uv.y < rect.y;\n        }\n        else\n        {\n            _4468 = _4459;\n        }\n        bool _4477;\n        if (!_4468)\n        {\n            _4477 = uv.y > rect.w;\n        }\n        else\n        {\n            _4477 = _4468;\n        }\n        if (_4477)\n        {\n            return 1.0;\n        }\n        float _4483 = _4020.x;\n        float _4485;\n        if (_4483 > 0.0)\n        {\n            _4485 = _4483;\n        }\n        else\n        {\n            _4485 = 1.5 * _4363;\n        }\n        z = float4(_4428 - (_4485 * (1.0 + (0.5 * _4399))), _4363, (_4363 * fast::min(_4399, 3.0)) * 0.5, 0.0);\n        planes = _4351.yz;\n    }\n    float s = -1.0;\n    int _4525;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4557;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4049)\n        {\n            if (wide)\n            {\n                _4525 = min((own + 2), 5);\n            }\n            else\n            {\n                _4525 = own;\n            }\n            int param_20 = _4525;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4546 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _2881);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4546;\n            if (_4546 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4557 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4557 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4090;\n        float param_37 = _4015.w;\n        float param_38 = _4557;\n        float _4600 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1091, gl_FragCoord, _2881, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4600 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4600;\n        if (_4049)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4620;\n    if (s < 0.0)\n    {\n        _4620 = 1.0;\n    }\n    else\n    {\n        _4620 = mix(1.0, s, fade);\n    }\n    return _4620;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2881, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5558 = _1091.fa_ct_b.w > 0.5;\n    bool _5564;\n    if (_5558)\n    {\n        _5564 = _1091.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5564 = _5558;\n    }\n    bool _5570;\n    if (_5564)\n    {\n        _5570 = _2881.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5570 = _5564;\n    }\n    if (_5570)\n    {\n        int param = (int(_2881.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5582 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _5583 = _5582.z;\n        if (_5583 > 0.5)\n        {\n            traced = true;\n            float _5596 = dot(_1091.fa_ct_fwd.xyz, world) + _1091.fa_ct_fwd.w;\n            float _5602 = ((0.00200000009499490261077880859375 * _5596) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5608 = float4(world, 1.0);\n            float _5613 = dot(_1091.fa_ct_vpw, _5608);\n            if (_5613 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5630 = float2(dot(_1091.fa_ct_vpx, _5608), dot(_1091.fa_ct_vpy, _5608)) / float2(_5613);\n                float _5635 = (_5630.x * 0.5) + 0.5;\n                float _5639;\n                if (_1091.fa_ct_a.y > 0.5)\n                {\n                    _5639 = (_5630.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5639 = 0.5 - (_5630.y * 0.5);\n                }\n                bool _5655 = _5635 >= 0.0;\n                bool _5661;\n                if (_5655)\n                {\n                    _5661 = _5635 < 1.0;\n                }\n                else\n                {\n                    _5661 = _5655;\n                }\n                bool _5667;\n                if (_5661)\n                {\n                    _5667 = _5639 >= 0.0;\n                }\n                else\n                {\n                    _5667 = _5661;\n                }\n                bool _5673;\n                if (_5667)\n                {\n                    _5673 = _5639 < 1.0;\n                }\n                else\n                {\n                    _5673 = _5667;\n                }\n                if (_5673)\n                {\n                    int2 _5680 = int2(_1091.fa_ct_a.zw);\n                    int2 _5691 = clamp(int2(float2(_5635, _5639) * _1091.fa_ct_a.zw), int2(0), _5680 - int2(1));\n                    bool _5694 = _5583 < 1.5;\n                    float _5695;\n                    if (_5694)\n                    {\n                        _5695 = 1.0;\n                    }\n                    else\n                    {\n                        _5695 = (_5583 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5709 = fa_screen_tex.read(uint2(_5691), 0);\n                    bool _5712 = _5709.w > 0.5;\n                    bool _5722;\n                    if (_5712)\n                    {\n                        _5722 = abs(_5596 - _5709.x) <= _5602;\n                    }\n                    else\n                    {\n                        _5722 = _5712;\n                    }\n                    if (_5722)\n                    {\n                        best = mod(floor(_5709.z / _5695), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5691;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5691 + int2(-1);\n                        int2 param_2 = _5680;\n                        float param_3 = _5596;\n                        float param_4 = _5602;\n                        float param_5 = _5695;\n                        float param_6 = best;\n                        float _5747 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5747;\n                        int2 param_7 = _5691 + int2(0, -1);\n                        int2 param_8 = _5680;\n                        float param_9 = _5596;\n                        float param_10 = _5602;\n                        float param_11 = _5695;\n                        float param_12 = _5747;\n                        float _5762 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5762;\n                        int2 param_13 = _5691 + int2(1, -1);\n                        int2 param_14 = _5680;\n                        float param_15 = _5596;\n                        float param_16 = _5602;\n                        float param_17 = _5695;\n                        float param_18 = _5762;\n                        float _5777 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5777;\n                        int2 param_19 = _5691 + int2(-1, 0);\n                        int2 param_20 = _5680;\n                        float param_21 = _5596;\n                        float param_22 = _5602;\n                        float param_23 = _5695;\n                        float param_24 = _5777;\n                        float _5792 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5792;\n                        int2 param_25 = _5691 + int2(1, 0);\n                        int2 param_26 = _5680;\n                        float param_27 = _5596;\n                        float param_28 = _5602;\n                        float param_29 = _5695;\n                        float param_30 = _5792;\n                        float _5807 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5807;\n                        int2 param_31 = _5691 + int2(-1, 1);\n                        int2 param_32 = _5680;\n                        float param_33 = _5596;\n                        float param_34 = _5602;\n                        float param_35 = _5695;\n                        float param_36 = _5807;\n                        float _5822 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5822;\n                        int2 param_37 = _5691 + int2(0, 1);\n                        int2 param_38 = _5680;\n                        float param_39 = _5596;\n                        float param_40 = _5602;\n                        float param_41 = _5695;\n                        float param_42 = _5822;\n                        float _5837 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5837;\n                        int2 param_43 = _5691 + int2(1);\n                        int2 param_44 = _5680;\n                        float param_45 = _5596;\n                        float param_46 = _5602;\n                        float param_47 = _5695;\n                        float param_48 = _5837;\n                        float _5852 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5852;\n                    }\n                    if ((_1091.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5871 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5680.x, 0))), 0);\n                        float _5875;\n                        if (_5694)\n                        {\n                            _5875 = _5871.y;\n                        }\n                        else\n                        {\n                            float _5883;\n                            if (_5583 < 2.5)\n                            {\n                                _5883 = _5871.z;\n                            }\n                            else\n                            {\n                                _5883 = _5871.w;\n                            }\n                            _5875 = _5883;\n                        }\n                        if (_5875 < 16777214.0)\n                        {\n                            float param_49 = _5875;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5902 = !traced;\n    bool _5909;\n    if (!_5902)\n    {\n        _5909 = _1091.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5909 = _5902;\n    }\n    if (_5909)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5922 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1091, fa_light_tex, gl_FragCoord, _2881, fa_shadow_tex);\n        m = _5922;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2881)\n{\n    float _2869;\n    if (i == 0)\n    {\n        _2869 = _2881.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2887;\n        if (i == 1)\n        {\n            _2887 = _2881.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2895;\n            if (i == 2)\n            {\n                _2895 = _2881.fa_shadow_split.z;\n            }\n            else\n            {\n                _2895 = _2881.fa_shadow_split.w;\n            }\n            _2887 = _2895;\n        }\n        _2869 = _2887;\n    }\n    return _2869;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2881)\n{\n    float _3185 = fast::max(_2881.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3190 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3196 = sqrt(1.0 - (_3190 * _3190));\n    float _3204 = fast::min(_3196 / fast::max(_3190, 0.20000000298023223876953125), 4.0);\n    float _3209;\n    if (_2881.fa_shadow_bias.y > 0.0)\n    {\n        _3209 = _2881.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3209 = 1.5 * _2881.fa_shadow_info[ci].x;\n    }\n    float4 _3234 = _2881.fa_shadow_mat[ci] * float4(world + (n * (_3209 * _3196)), 1.0);\n    rect = _2881.fa_shadow_rect[ci];\n    uv = _3234.xy;\n    z = float4(0.0);\n    float _3242 = _3234.x;\n    bool _3245 = _3242 < rect.x;\n    bool _3254;\n    if (!_3245)\n    {\n        _3254 = _3242 > rect.z;\n    }\n    else\n    {\n        _3254 = _3245;\n    }\n    bool _3263;\n    if (!_3254)\n    {\n        _3263 = _3234.y < rect.y;\n    }\n    else\n    {\n        _3263 = _3254;\n    }\n    bool _3272;\n    if (!_3263)\n    {\n        _3272 = _3234.y > rect.w;\n    }\n    else\n    {\n        _3272 = _3263;\n    }\n    bool _3279;\n    if (!_3272)\n    {\n        _3279 = _3234.z > 1.0;\n    }\n    else\n    {\n        _3279 = _3272;\n    }\n    if (_3279)\n    {\n        return false;\n    }\n    float _3288;\n    if (_2881.fa_shadow_bias.x > 0.0)\n    {\n        _3288 = _2881.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3288 = 1.5 * _2881.fa_shadow_info[ci].x;\n    }\n    z = float4(_3234.z - ((_3288 * (1.0 + (0.5 * _3204))) / _3185), _2881.fa_shadow_info[ci].x, _3185, ((_2881.fa_shadow_info[ci].x * fast::min(_3204, 3.0)) * 0.5) / _3185);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2881)\n{\n    int param = (int(_2881.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2881)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3338 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _2881);\n    int _3341 = entry & 3;\n    float _3344;\n    if (_3341 == 0)\n    {\n        _3344 = _3338.x;\n    }\n    else\n    {\n        float _3352;\n        if (_3341 == 1)\n        {\n            _3352 = _3338.y;\n        }\n        else\n        {\n            float _3360;\n            if (_3341 == 2)\n            {\n                _3360 = _3338.z;\n            }\n            else\n            {\n                _3360 = _3338.w;\n            }\n            _3352 = _3360;\n        }\n        _3344 = _3352;\n    }\n    return _3344;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2881)\n{\n    float _3387 = 0.125 * exp2(float(level0));\n    float _3393 = exp2(float(got - level0));\n    float _3416 = _3387 * _3393;\n    return float4(_2881.fa_vsm_win[got].xy + (floor((page + floor(((_2881.fa_vsm_win[level0].xy - _2881.fa_vsm_win[got].xy) / float2(_3387)) + float2(0.5))) / float2(_3393)) * _3416), _3416, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2881)\n{\n    float _3435 = 0.125 * exp2(float(level0));\n    float2 _3444 = floor((at - _2881.fa_vsm_win[level0].xy) / float2(_3435));\n    float _3446 = _3444.x;\n    bool _3447 = _3446 < 0.0;\n    bool _3454;\n    if (!_3447)\n    {\n        _3454 = _3444.y < 0.0;\n    }\n    else\n    {\n        _3454 = _3447;\n    }\n    bool _3461;\n    if (!_3454)\n    {\n        _3461 = _3446 >= 64.0;\n    }\n    else\n    {\n        _3461 = _3454;\n    }\n    bool _3468;\n    if (!_3461)\n    {\n        _3468 = _3444.y >= 64.0;\n    }\n    else\n    {\n        _3468 = _3461;\n    }\n    if (_3468)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3484 = (int2(_2881.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3444)) & int2(63);\n    int param = level0;\n    int param_1 = (_3484.y * 64) + _3484.x;\n    float _3496 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _2881);\n    if (_3496 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3508 = (int(_3496 + 0.5) >> 14) & 15;\n    if (_3508 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3508;\n        float2 param_4 = _3444;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2881).xyz, _3496);\n    }\n    return float4(_2881.fa_vsm_win[level0].xy + (_3444 * _3435), _3435, _3496);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2881)\n{\n    int _3545 = int(found.w + 0.5);\n    int _3553 = (_3545 & 16383) - 1;\n    int _3559 = int(_2881.fa_vsm_az.w + 0.5);\n    float _3563 = found.z * 0.0078125;\n    float _3568;\n    if (_2881.fa_shadow_bias.y > 0.0)\n    {\n        _3568 = _2881.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3568 = found.z * 0.01171875;\n    }\n    float _3581 = _3568 * b.z;\n    int _3607 = _3553 / _3559;\n    float2 _3618 = float2(float(_3553 - (_3607 * _3559)), float(_3607)) * 136.0;\n    uv = ((_3618 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3581)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2881.fa_vsm_atlas.xy;\n    rect = float4((_3618 + float2(0.5)) / _2881.fa_vsm_atlas.xy, (_3618 + float2(135.5)) / _2881.fa_vsm_atlas.xy);\n    float _3652 = fast::max(_2881.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3657;\n    if (_2881.fa_shadow_bias.x > 0.0)\n    {\n        _3657 = _2881.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3657 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3581)) - _2881.fa_vsm_ax.w) * _2881.fa_vsm_ay.w, 0.0, 1.0) - ((_3657 * (1.0 + (0.5 * b.w))) / _3652), _3563, _3652, ((_3563 * fast::min(b.w, 3.0)) * 0.5) / _3652);\n    fa_vsm_fresh = float(_3545 >> 18);\n    return (_3545 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2881, texture2d<float> fa_shadow_tex)\n{\n    if (_1091.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4640 = int(_2881.fa_shadow_cfg.x + 0.5);\n    if (_4640 < 1)\n    {\n        return 1.0;\n    }\n    bool _4649 = _2881.fa_shadow_lcfg.y > 0.5;\n    float _4659 = dot(world - _2881.fa_shadow_eye.xyz, _2881.fa_shadow_fwd.xyz);\n    float _4662;\n    if (_4649)\n    {\n        _4662 = _2881.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4640 - 1;\n        _4662 = fa_shadow_split_at(param, _2881);\n    }\n    if (_4659 > _4662)\n    {\n        return 1.0;\n    }\n    int _4684 = int(_2881.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4649)\n    {\n        int _4701 = int(_2881.fa_vsm_sel.w + 0.5);\n        float _4716 = log2(fast::max(((_2881.fa_vsm_sel.x * _4659) + _2881.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2881.fa_vsm_sel.z;\n        int _4721 = clamp(int(floor(_4716)), 0, _4701);\n        own = _4721;\n        if (((_2881.fa_shadow_cfg.y > 0.0) && (_4716 > 0.0)) && (_4721 < _4701))\n        {\n            t = fast::clamp((fract(_4716) - (1.0 - _2881.fa_shadow_cfg.y)) / _2881.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4746 = (_4684 == 2) && (own < _4701);\n        wide = _4746;\n        int _4748;\n        if (_4746)\n        {\n            _4748 = min((own + 2), _4701);\n        }\n        else\n        {\n            _4748 = own;\n        }\n        m = _4748;\n        end = _4701 + 1;\n        tries = _4701 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4764 = _4640 > 1;\n        bool _4771;\n        if (_4764)\n        {\n            _4771 = _4659 > _2881.fa_shadow_split.x;\n        }\n        else\n        {\n            _4771 = _4764;\n        }\n        if (_4771)\n        {\n            m = 1;\n        }\n        bool _4775 = _4640 > 2;\n        bool _4782;\n        if (_4775)\n        {\n            _4782 = _4659 > _2881.fa_shadow_split.y;\n        }\n        else\n        {\n            _4782 = _4775;\n        }\n        if (_4782)\n        {\n            m = 2;\n        }\n        bool _4786 = _4640 > 3;\n        bool _4793;\n        if (_4786)\n        {\n            _4793 = _4659 > _2881.fa_shadow_split.z;\n        }\n        else\n        {\n            _4793 = _4786;\n        }\n        if (_4793)\n        {\n            m = 3;\n        }\n        int _4797 = min(_4640, 4);\n        end = _4797;\n        tries = _4797;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4649)\n    {\n        pa = float4(dot(world, _2881.fa_vsm_ax.xyz), dot(world, _2881.fa_vsm_ay.xyz), dot(n, _2881.fa_vsm_ax.xyz), dot(n, _2881.fa_vsm_ay.xyz));\n        float _4833 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4839 = sqrt(1.0 - (_4833 * _4833));\n        pb = float4(dot(world, _2881.fa_vsm_az.xyz), dot(n, _2881.fa_vsm_az.xyz), _4839, fast::min(_4839 / fast::max(_4833, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4932;\n    int _5003;\n    float _5031;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4649)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4886 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _2881);\n            float _4888 = _4886.w;\n            bool _4889 = _4888 >= 0.0;\n            has = _4889;\n            none = (_4888 > (-1.5)) && (!_4889);\n            if (_4889)\n            {\n                float4 param_3 = _4886;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4909 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2881);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4909;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4925 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2881);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4925;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4932 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4932 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4684;\n            float param_25 = _2881.fa_shadow_cfg.w;\n            float param_26 = _4932;\n            float _4974 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1091, gl_FragCoord, _2881, fa_shadow_tex);\n            v = _4974;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5003 = end;\n            }\n            else\n            {\n                _5003 = m + 1;\n            }\n            m = _5003;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4649)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2881.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5031 = fa_shadow_split_at(param_27, _2881);\n                }\n                else\n                {\n                    _5031 = _2881.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5050 = _2881.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2881) - _5031, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4659 - (fa_shadow_split_at(param_29, _2881) - _5050)) / _5050, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4649)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4649)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5099 = fast::max(_2881.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2881.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4659 - (_2881.fa_shadow_split.x - _5099)) / _5099, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5120;\n        if ((found + 1) < _4640)\n        {\n            _5120 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5120 = 1.0;\n        }\n        s = mix(s, _5120, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2881, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5310 = _1091.fa_ct_b.y > 0.5;\n    bool _5316;\n    if (_5310)\n    {\n        _5316 = _1091.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5316 = _5310;\n    }\n    if (_5316)\n    {\n        float _5330 = dot(_1091.fa_ct_fwd.xyz, fa_world_pos) + _1091.fa_ct_fwd.w;\n        float4 _5338 = float4(fa_world_pos, 1.0);\n        float _5344 = dot(_1091.fa_ct_vpw, _5338);\n        if (_5344 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5363 = float2(dot(_1091.fa_ct_vpx, _5338), dot(_1091.fa_ct_vpy, _5338)) / float2(_5344);\n            float _5368 = (_5363.x * 0.5) + 0.5;\n            float _5372;\n            if (_1091.fa_ct_a.y > 0.5)\n            {\n                _5372 = (_5363.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5372 = 0.5 - (_5363.y * 0.5);\n            }\n            bool _5388 = _5368 >= 0.0;\n            bool _5394;\n            if (_5388)\n            {\n                _5394 = _5368 < 1.0;\n            }\n            else\n            {\n                _5394 = _5388;\n            }\n            bool _5400;\n            if (_5394)\n            {\n                _5400 = _5372 >= 0.0;\n            }\n            else\n            {\n                _5400 = _5394;\n            }\n            bool _5406;\n            if (_5400)\n            {\n                _5406 = _5372 < 1.0;\n            }\n            else\n            {\n                _5406 = _5400;\n            }\n            if (_5406)\n            {\n                int2 _5422 = clamp(int2(float2(_5368, _5372) * _1091.fa_ct_a.zw), int2(0), int2(_1091.fa_ct_a.zw) - int2(1));\n                float4 _5429 = fa_screen_tex.read(uint2(_5422), 0);\n                bool _5432 = _5429.w > 0.5;\n                bool _5448;\n                if (_5432)\n                {\n                    _5448 = abs(_5330 - _5429.x) <= (((0.00200000009499490261077880859375 * _5330) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5448 = _5432;\n                }\n                if (_5448)\n                {\n                    rt_hit = true;\n                    rt_vis = _5429.y;\n                    if (_1091.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5468 = fa_screen_tex.read(uint2((_5422 + int2(int(_1091.fa_ct_a.z), 0))), 0);\n                        float _5469 = _5468.x;\n                        if (_5469 < 16777214.0)\n                        {\n                            float param = _5469;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5482 = _1091.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5482)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5495 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1091, fa_light_tex, gl_FragCoord, _2881, fa_shadow_tex);\n        sun = _5495;\n    }\n    if (rt_hit)\n    {\n        float _5500;\n        if (_5482)\n        {\n            _5500 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5500 = rt_vis;\n        }\n        return _5500;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2881)\n{\n    bool _7621 = _1091.fa_ct_a.x < 0.5;\n    bool _7628;\n    if (!_7621)\n    {\n        _7628 = _2881.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7628 = _7621;\n    }\n    if (_7628)\n    {\n        return 1.0;\n    }\n    int param = (int(_2881.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7641 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _7642 = _7641.y;\n    float len = _7642;\n    if (_7642 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7652 = _1091.fa_stereo_px.x > 0.0;\n    bool _7660;\n    if (_7652)\n    {\n        _7660 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n    }\n    else\n    {\n        _7660 = _7652;\n    }\n    float4 _7661;\n    if (_7660)\n    {\n        _7661 = _1091.fa_camera_pos_r;\n    }\n    else\n    {\n        _7661 = _1091.fa_camera_pos;\n    }\n    float _7672 = length(world - _7661.xyz);\n    float _7681 = 1.0 - smoothstep(0.5 * _1091.fa_ct_b.x, _1091.fa_ct_b.x, _7672);\n    if (_7681 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7687 = len;\n    float _7690 = fast::min(_7687, 0.89999997615814208984375 * dist);\n    len = _7690;\n    float _7695 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7672);\n    float _7700 = _7695 + (0.5 * _7690);\n    float3 _7706 = world + (gn * _7695);\n    float _7708 = fa_shadow_noise(_1091, gl_FragCoord);\n    float occ = 0.0;\n    float _7769;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7723 = (float(k) + _7708) * 0.083333335816860198974609375;\n        float3 _7731 = _7706 + (l * (_7723 * len));\n        float4 _7737 = float4(_7731, 1.0);\n        float _7742 = dot(_1091.fa_ct_vpw, _7737);\n        if (_7742 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7760 = float2(dot(_1091.fa_ct_vpx, _7737), dot(_1091.fa_ct_vpy, _7737)) / float2(_7742);\n        float _7764 = _7760.x * 0.5;\n        float _7765 = _7764 + 0.5;\n        if (_1091.fa_ct_a.y > 0.5)\n        {\n            _7769 = (_7760.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7769 = 0.5 - (_7760.y * 0.5);\n        }\n        bool _7785 = _7765 < 0.0;\n        bool _7792;\n        if (!_7785)\n        {\n            _7792 = _7765 >= 1.0;\n        }\n        else\n        {\n            _7792 = _7785;\n        }\n        bool _7799;\n        if (!_7792)\n        {\n            _7799 = _7769 < 0.0;\n        }\n        else\n        {\n            _7799 = _7792;\n        }\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7769 >= 1.0;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        if (_7806)\n        {\n            break;\n        }\n        float4 _7830 = fa_screen_tex.read(uint2(clamp(int2(float2(_7765, _7769) * _1091.fa_ct_a.zw), int2(0), int2(_1091.fa_ct_a.zw) - int2(1))), 0);\n        if (_7830.w < 0.5)\n        {\n            continue;\n        }\n        float _7848 = (dot(_1091.fa_ct_fwd.xyz, _7731) + _1091.fa_ct_fwd.w) - _7830.x;\n        if ((_7848 > _7695) && (_7848 < _7700))\n        {\n            occ = fast::max(occ, (1.0 - (_7723 * _7723)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7765, 0.5 - _7764), fast::min(_7769, 1.0 - _7769))));\n        }\n    }\n    return 1.0 - (occ * _7681);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1091, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2881, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _8018 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1091, fa_light_tex, fa_lm);\n    if (_8018 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1091, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8044 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1091, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _14078 = _8044.color;\n    float _14079 = _8044.attenuation;\n    float _14080 = _8044.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _8048 = shadow_always || fa_light_is_area;\n    bool _8055;\n    if (!_8048)\n    {\n        _8055 = _2881.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8055 = _8048;\n    }\n    bool _8064;\n    if (!_8055)\n    {\n        _8064 = dot(seen, _8044.direction) > 0.0;\n    }\n    else\n    {\n        _8064 = _8055;\n    }\n    bool _8073;\n    if (!_8064)\n    {\n        _8073 = dot(coat, _8044.direction) > 0.0;\n    }\n    else\n    {\n        _8073 = _8064;\n    }\n    bool _8080;\n    if (_8073)\n    {\n        _8080 = _8044.type == 0;\n    }\n    else\n    {\n        _8080 = _8073;\n    }\n    if (_8080 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8044.direction;\n        float _8091 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1091, fa_light_tex, gl_FragCoord, _2881, fa_shadow_tex, fa_world_pos);\n        _14080 = _8091;\n        _14078 = (_14078 * _8091) * fa_rt_tint;\n    }\n    else\n    {\n        bool _8108;\n        if (_8073)\n        {\n            _8108 = _8044.type != 0;\n        }\n        else\n        {\n            _8108 = _8073;\n        }\n        bool _8114;\n        if (_8108)\n        {\n            _8114 = _14079 > 0.0;\n        }\n        else\n        {\n            _8114 = _8108;\n        }\n        if (_8114)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1091);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8044.direction;\n            float _8133 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1091, fa_light_tex, gl_FragCoord, _2881, fa_shadow_tex);\n            _14080 = _8133;\n            _14078 = (_14078 * _8133) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _8152;\n    if (_8073)\n    {\n        _8152 = _1091.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8152 = _8073;\n    }\n    bool _8158;\n    if (_8152)\n    {\n        _8158 = _14079 > 0.0;\n    }\n    else\n    {\n        _8158 = _8152;\n    }\n    if (_8158)\n    {\n        float _8165;\n        if (_8044.type == 0)\n        {\n            _8165 = 1000000000.0;\n        }\n        else\n        {\n            _8165 = _8044._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8044.direction;\n        float param_18 = _8165;\n        float _8183 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1091, fa_light_tex, gl_FragCoord, _2881);\n        _14080 *= _8183;\n        _14078 *= _8183;\n    }\n    float _8196 = _14079;\n    float _8197 = _8196 * _8018;\n    _14079 = _8197;\n    float3 _8201 = _14078;\n    float3 _8202 = _8201 * _8018;\n    _14078 = _8202;\n    return LightSample{ _8044.direction, _8202, _8197, _14080, _8044._distance, _8044.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2881)\n{\n    if (_2881.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2881.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5164 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5167;\n            if (_5164 == 0)\n            {\n                _5167 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5175;\n                if (_5164 == 1)\n                {\n                    _5175 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5183;\n                    if (_5164 == 2)\n                    {\n                        _5183 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5191;\n                        if (_5164 == 3)\n                        {\n                            _5191 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5191 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5164 == 4));\n                        }\n                        _5183 = _5191;\n                    }\n                    _5175 = _5183;\n                }\n                _5167 = _5175;\n            }\n            paint = mix(_5167, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5223 = int(_2881.fa_shadow_cfg.x + 0.5);\n    float _5233 = dot(world - _2881.fa_shadow_eye.xyz, _2881.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5236 = _5223 > 0;\n    bool _5245;\n    if (_5236)\n    {\n        int param = _5223 - 1;\n        _5245 = _5233 <= fa_shadow_split_at(param, _2881);\n    }\n    else\n    {\n        _5245 = _5236;\n    }\n    if (_5245)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5249 = _5223 > 1;\n        bool _5256;\n        if (_5249)\n        {\n            _5256 = _5233 > _2881.fa_shadow_split.x;\n        }\n        else\n        {\n            _5256 = _5249;\n        }\n        if (_5256)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5260 = _5223 > 2;\n        bool _5267;\n        if (_5260)\n        {\n            _5267 = _5233 > _2881.fa_shadow_split.y;\n        }\n        else\n        {\n            _5267 = _5260;\n        }\n        if (_5267)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5271 = _5223 > 3;\n        bool _5278;\n        if (_5271)\n        {\n            _5278 = _5233 > _2881.fa_shadow_split.z;\n        }\n        else\n        {\n            _5278 = _5271;\n        }\n        if (_5278)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1091)\n{\n    if (_1091.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12096 = int(fa_pv_info.x + 0.5);\n    float3 _12100;\n    if (_12096 == 0)\n    {\n        _12100 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _12107;\n        if (_12096 == 1)\n        {\n            _12107 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _12107 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_12096 == 2));\n        }\n        _12100 = _12107;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12100 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _614 = int(g0.w);\n    float2 _628 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _631 = int2(_628);\n    int2 _642 = min((_631 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _647 = _628 - float2(_631);\n    int2 _673 = int2((k - ((k / _614) * _614)) * int(g0.x), ((k / _614) * int(g0.y)) + int(g1.w));\n    float4 _704 = float4(_647.x);\n    return mix(mix(fa_screen_tex.read(uint2((_673 + _631)), 0), fa_screen_tex.read(uint2((_673 + int2(_642.x, _631.y))), 0), _704), mix(fa_screen_tex.read(uint2((_673 + int2(_631.x, _642.y))), 0), fa_screen_tex.read(uint2((_673 + _642)), 0), _704), float4(_647.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _750 = fast::clamp(r, 0.0, g1.y);\n    float _755;\n    if (_750 < g1.x)\n    {\n        _755 = _750 / g1.x;\n    }\n    else\n    {\n        _755 = 1.0 + (((g0.z - 1.0) * log(_750 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _780 = g0.z - 1.0;\n    int _782 = int(fast::clamp(floor(_755), 0.0, _780));\n    float _786;\n    if (_782 == 0)\n    {\n        _786 = 0.0;\n    }\n    else\n    {\n        _786 = g1.x * exp((g1.z * float(_782 - 1)) / _780);\n    }\n    float _824 = fast::clamp((_750 - _786) / fast::max((g1.x * exp((g1.z * float(_782)) / _780)) - _786, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_782 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _782 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _782;\n    float2 param_7 = s;\n    float4 _850 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _853 = _850.w;\n    float _857 = fast::max(_853 - lo.w, 0.0);\n    float _861;\n    if (_857 > 9.9999997473787516355514526367188e-05)\n    {\n        float _865 = -_857;\n        _861 = (1.0 - exp(_865 * _824)) / (1.0 - exp(_865));\n    }\n    else\n    {\n        _861 = _824;\n    }\n    return float4(mix(lo.xyz, _850.xyz, float3(_861)), exp(-mix(lo.w, _853, _824)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8669 = int2(frag) & int2(3);\n    int _8672 = _8669.x;\n    int _8675 = _8669.y;\n    int _8676 = _8675 & 1;\n    int _8689 = _8675 >> 1;\n    return (float((4 * ((2 * ((_8672 & 1) ^ _8676)) + _8676)) + ((2 * ((_8672 >> 1) ^ _8689)) + _8689)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1091, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8712 = _1091.fa_retro.z > 0.5;\n    if (_8712)\n    {\n        float3 param = c;\n        float3 _8717 = fa_linear_to_srgb(param);\n        c = _8717;\n    }\n    float _8722 = exp2(_1091.fa_retro.x) - 1.0;\n    float _8727;\n    if (_1091.fa_retro.y > 0.5)\n    {\n        float _8737;\n        if (gl_FragCoord.x >= _1091.fa_stereo_px.x)\n        {\n            _8737 = _1091.fa_stereo_px.x;\n        }\n        else\n        {\n            _8737 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8737, 0.0);\n        _8727 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8727 = 0.5;\n    }\n    c = floor((c * _8722) + float3(_8727)) / float3(_8722);\n    if (_8712)\n    {\n        float3 param_2 = c;\n        float3 _8767 = fa_srgb_to_linear(param_2);\n        c = _8767;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1091 [[buffer(1)]], constant fa_shadows& _2881 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13586 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13586 = -_13586;\n    }\n    float2 param = in.fa_uv;\n    float2 _13003 = fa_retro_uv(param, _1091, gl_FragCoord);\n    bool _13010 = _1091.fa_stereo_px.x > 0.0;\n    bool _13018;\n    if (_13010)\n    {\n        _13018 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n    }\n    else\n    {\n        _13018 = _13010;\n    }\n    float4 _13019;\n    if (_13018)\n    {\n        _13019 = _1091.fa_camera_pos_r;\n    }\n    else\n    {\n        _13019 = _1091.fa_camera_pos;\n    }\n    float3 _13031 = fast::normalize(_13019.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1091, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13586, in.fa_world_tangent, _13003, in.fa_vertex_color, _13031, short(gl_FrontFacing) };\n    Surface _13039 = fa_standard_surface(param_2, fa_shadow_smp, _1091, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13625 = _13039.albedo;\n    float _13626 = _13039.alpha;\n    float3 _13627 = _13039.normal;\n    float _13628 = _13039.metallic;\n    float _13629 = _13039.roughness;\n    float _13630 = _13039.occlusion;\n    float3 _13631 = _13039.emission;\n    float _13632 = _13039.clearcoat;\n    float _13633 = _13039.clearcoat_roughness;\n    float3 _13634 = _13039.sheen_color;\n    float _13635 = _13039.sheen_roughness;\n    float _13636 = _13039.anisotropy;\n    float _13637 = _13039.anisotropy_rotation;\n    float _13638 = _13039.specular;\n    float _13639 = _13039.ior;\n    float3 _13640 = _13039.specular_color;\n    float _13641 = _13039.transmission;\n    float _13642 = _13039.thickness;\n    float3 _13643 = _13039.attenuation_color;\n    float _13644 = _13039.attenuation_distance;\n    float _13645 = _13039.hair;\n    float _13646 = _13039.hair_shift;\n    float _13647 = _13039.hair_secondary_shift;\n    float3 _13648 = _13039.hair_secondary_color;\n    float _13649 = _13039.hair_wrap;\n    float2 _13650 = _13039.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13586, in.fa_world_tangent, _13003, in.fa_vertex_color, _13031, short(gl_FrontFacing) };\n    Surface param_4 = _13039;\n    surface(param_3, param_4);\n    _13625 = param_4.albedo;\n    _13626 = param_4.alpha;\n    _13627 = param_4.normal;\n    _13628 = param_4.metallic;\n    _13629 = param_4.roughness;\n    _13630 = param_4.occlusion;\n    _13631 = param_4.emission;\n    _13632 = param_4.clearcoat;\n    _13633 = param_4.clearcoat_roughness;\n    _13634 = param_4.sheen_color;\n    _13635 = param_4.sheen_roughness;\n    _13636 = param_4.anisotropy;\n    _13637 = param_4.anisotropy_rotation;\n    _13638 = param_4.specular;\n    _13639 = param_4.ior;\n    _13640 = param_4.specular_color;\n    _13641 = param_4.transmission;\n    _13642 = param_4.thickness;\n    _13643 = param_4.attenuation_color;\n    _13644 = param_4.attenuation_distance;\n    _13645 = param_4.hair;\n    _13646 = param_4.hair_shift;\n    _13647 = param_4.hair_secondary_shift;\n    _13648 = param_4.hair_secondary_color;\n    _13649 = param_4.hair_wrap;\n    _13650 = param_4.hair_flow;\n    if (_1091.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1091, fa_light_tex, fa_smp, fa_emissive_tex);\n        _13625 = param_6.albedo;\n        _13626 = param_6.alpha;\n        _13627 = param_6.normal;\n        _13628 = param_6.metallic;\n        _13629 = param_6.roughness;\n        _13630 = param_6.occlusion;\n        _13631 = param_6.emission;\n        _13632 = param_6.clearcoat;\n        _13633 = param_6.clearcoat_roughness;\n        _13634 = param_6.sheen_color;\n        _13635 = param_6.sheen_roughness;\n        _13636 = param_6.anisotropy;\n        _13637 = param_6.anisotropy_rotation;\n        _13638 = param_6.specular;\n        _13639 = param_6.ior;\n        _13640 = param_6.specular_color;\n        _13641 = param_6.transmission;\n        _13642 = param_6.thickness;\n        _13643 = param_6.attenuation_color;\n        _13644 = param_6.attenuation_distance;\n        _13645 = param_6.hair;\n        _13646 = param_6.hair_shift;\n        _13647 = param_6.hair_secondary_shift;\n        _13648 = param_6.hair_secondary_color;\n        _13649 = param_6.hair_wrap;\n        _13650 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _13586;\n    float3 param_9 = _13625;\n    float3 param_10 = _13627;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1091, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _13625 = param_9;\n    _13627 = param_10;\n    if (_1091.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n        float3 param_12 = _13586;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1091, fa_light_tex, in.fa_world_pos);\n        _13625 = param_11.albedo;\n        _13626 = param_11.alpha;\n        _13627 = param_11.normal;\n        _13628 = param_11.metallic;\n        _13629 = param_11.roughness;\n        _13630 = param_11.occlusion;\n        _13631 = param_11.emission;\n        _13632 = param_11.clearcoat;\n        _13633 = param_11.clearcoat_roughness;\n        _13634 = param_11.sheen_color;\n        _13635 = param_11.sheen_roughness;\n        _13636 = param_11.anisotropy;\n        _13637 = param_11.anisotropy_rotation;\n        _13638 = param_11.specular;\n        _13639 = param_11.ior;\n        _13640 = param_11.specular_color;\n        _13641 = param_11.transmission;\n        _13642 = param_11.thickness;\n        _13643 = param_11.attenuation_color;\n        _13644 = param_11.attenuation_distance;\n        _13645 = param_11.hair;\n        _13646 = param_11.hair_shift;\n        _13647 = param_11.hair_secondary_shift;\n        _13648 = param_11.hair_secondary_color;\n        _13649 = param_11.hair_wrap;\n        _13650 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1091.fa_emissive.w > 0.5)\n    {\n        result = _13625;\n    }\n    else\n    {\n        float3 _13102 = _13627;\n        float3 _13103 = fast::normalize(_13102);\n        bool _13109 = _1091.fa_pv.y > 0.5;\n        bool _13115;\n        if (_13109)\n        {\n            _13115 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13115 = _13109;\n        }\n        if (_13115)\n        {\n            float3 param_13 = _13103;\n            float3 param_14 = _13031;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1091, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        _13627 = _13103;\n        float3 param_15 = _13103;\n        SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _13586, in.fa_world_tangent, _13003, in.fa_vertex_color, _13031, short(gl_FrontFacing) };\n        Surface param_17 = Surface{ _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n        float3 param_18 = fa_indirect_diffuse(param_15, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1091, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_16, param_17, param_18, _1091, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _13138 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _13138; ln++)\n        {\n            int param_19 = ln;\n            int _13151 = fa_cl_light(param_19, fa_shadow_smp, _1091, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _13151;\n            if (fa_baked_keep(param_20, fa_pv_cover, fa_shadow_smp, _1091, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _13151;\n            float3 param_22 = in.fa_world_pos;\n            float3 param_23 = _13586;\n            float3 param_24 = _13586;\n            float3 param_25 = _13586;\n            bool param_26 = true;\n            LightSample _13172 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1091, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2881, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            SurfaceInput param_27 = SurfaceInput{ in.fa_world_pos, _13586, in.fa_world_tangent, _13003, in.fa_vertex_color, _13031, short(gl_FrontFacing) };\n            Surface param_28 = Surface{ _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n            LightSample param_29 = _13172;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _13187 = result;\n    float3 _13188 = _13187 + _13631;\n    result = _13188;\n    float3 param_30 = _13188;\n    float3 param_31 = in.fa_world_pos;\n    float3 _13194 = fa_shadow_debug(param_30, param_31, fa_vsm_level, fa_vsm_fresh, _2881);\n    result = _13194;\n    float3 param_32 = _13194;\n    result = fa_pv_debug(param_32, fa_pv_cover, fa_pv_info, _1091);\n    bool _13200 = _1091.fa_fog.w > 0.0;\n    bool _13207;\n    if (!_13200)\n    {\n        _13207 = _1091.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13207 = _13200;\n    }\n    if (_13207)\n    {\n        bool _13223;\n        if (_13010)\n        {\n            _13223 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n        }\n        else\n        {\n            _13223 = _13010;\n        }\n        float4 _13224;\n        if (_13223)\n        {\n            _13224 = _1091.fa_camera_pos_r;\n        }\n        else\n        {\n            _13224 = _1091.fa_camera_pos;\n        }\n        float3 _13234 = in.fa_world_pos - _13224.xyz;\n        float _13240 = dot(_13234, _1091.fa_fog_c.xyz);\n        bool _13244 = _1091.fa_fog_c.w > 0.5;\n        float _13245;\n        if (_13244)\n        {\n            _13245 = _13240;\n        }\n        else\n        {\n            _13245 = length(_13234);\n        }\n        float _13257 = _13245 - _1091.fa_fog_b.x;\n        if (_13257 > 0.0)\n        {\n            float _13266 = _1091.fa_fog.w * _13257;\n            float tau = _13266 * _13266;\n            if (_1091.fa_fog_b.y > 0.0)\n            {\n                float _13282;\n                if (_13244)\n                {\n                    _13282 = in.fa_world_pos.y - (_1091.fa_fog_c.y * _13240);\n                }\n                else\n                {\n                    bool _13302;\n                    if (_13010)\n                    {\n                        _13302 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13302 = _13010;\n                    }\n                    float4 _13303;\n                    if (_13302)\n                    {\n                        _13303 = _1091.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13303 = _1091.fa_camera_pos;\n                    }\n                    _13282 = _13303.y;\n                }\n                float _13322 = mix(_13282, in.fa_world_pos.y, fast::clamp(_1091.fa_fog_b.x / _13245, 0.0, 1.0));\n                float _13326 = in.fa_world_pos.y - _13322;\n                float _13331 = _13322 - _1091.fa_fog_b.z;\n                float _13336 = in.fa_world_pos.y - _1091.fa_fog_b.z;\n                bool _13339 = _13331 <= 0.0;\n                bool _13340 = !_13339;\n                bool _13346;\n                if (_13340)\n                {\n                    _13346 = _1091.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13346 = _13339;\n                }\n                float _13347;\n                if (_13346)\n                {\n                    _13347 = _1091.fa_fog_b.y;\n                }\n                else\n                {\n                    _13347 = _1091.fa_fog_b.y * exp(-fast::min(_1091.fa_fog_b.w * _13331, 80.0));\n                }\n                bool _13374;\n                if (_13340)\n                {\n                    _13374 = _1091.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13374 = _13339;\n                }\n                float _13375;\n                if (_13374)\n                {\n                    _13375 = _1091.fa_fog_b.y * _13331;\n                }\n                else\n                {\n                    _13375 = (_1091.fa_fog_b.y * (1.0 - exp(-fast::min(_1091.fa_fog_b.w * _13331, 80.0)))) / _1091.fa_fog_b.w;\n                }\n                bool _13400 = _13336 <= 0.0;\n                bool _13407;\n                if (!_13400)\n                {\n                    _13407 = _1091.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13407 = _13400;\n                }\n                float _13408;\n                if (_13407)\n                {\n                    _13408 = _1091.fa_fog_b.y * _13336;\n                }\n                else\n                {\n                    _13408 = (_1091.fa_fog_b.y * (1.0 - exp(-fast::min(_1091.fa_fog_b.w * _13336, 80.0)))) / _1091.fa_fog_b.w;\n                }\n                float _13435;\n                if (abs(_13326) < 0.001000000047497451305389404296875)\n                {\n                    _13435 = _13347;\n                }\n                else\n                {\n                    _13435 = (_13408 - _13375) / _13326;\n                }\n                tau += (_13257 * fast::max(_13435, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1091.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13245 - _1091.fa_retro_b.x) / fast::max(_1091.fa_retro_b.y - _1091.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1091.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_1091.fa_fg0.x > 0.0)\n    {\n        bool _13529;\n        if (_13010)\n        {\n            _13529 = gl_FragCoord.x >= _1091.fa_stereo_px.x;\n        }\n        else\n        {\n            _13529 = _13010;\n        }\n        float4 _13530;\n        if (_13529)\n        {\n            _13530 = _1091.fa_camera_pos_r;\n        }\n        else\n        {\n            _13530 = _1091.fa_camera_pos;\n        }\n        float4 param_33 = _1091.fa_fg0;\n        float4 param_34 = _1091.fa_fg1;\n        float2 param_35 = (gl_FragCoord.xy - _1091.fa_fg_rect.xy) * _1091.fa_fg_rect.zw;\n        float param_36 = length(in.fa_world_pos - _13530.xyz);\n        float4 _13550 = fa_fog_read(param_33, param_34, param_35, param_36, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _13550.w) + (_13550.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1091.fa_retro.x > 0.0)\n    {\n        float3 param_37 = result;\n        float3 _13573 = fa_retro_depth(param_37, _1091, gl_FragCoord);\n        result = _13573;\n    }\n    out.fa_frag_color = float4(result, _13626);\n    return out;\n}\n\n",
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
            "inst_name": "_1091",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int param = int(_389.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _398 = fa_morph_header(fa_anim_header, _389);\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _417)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + int(gl_VertexIndex)) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(fast::max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex)\n{\n    bool _105 = _97.fa_stereo.x > 0.5;\n    bool _115;\n    if (_105)\n    {\n        _115 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97.fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97.fa_view_proj;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _97)\n{\n    bool _134 = _97.fa_retro.x > 0.0;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97.fa_retro.x * _97.fa_retro.y, _97.fa_retro.x) * 0.5;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / float2(_158)) * _154) + float2(0.5)) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _97)\n{\n    float2 _182;\n    if (_97.fa_retro.z > 0.5)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _97, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _97);\n    float3 _811 = _623.world_pos;\n    fa_world_pos = _811;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = fa_view_proj_eye(_97, gl_InstanceIndex) * float4(_811, 1.0);\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6, _97);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _97);\n    float inside = 1.0;\n    if (_97.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _824 = clip;\n        inside = _824.w + (_670 * _824.x);\n        _824.x = (0.5 * _824.x) + ((0.5 * _670) * _824.w);\n        clip = _824;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _97 [[buffer(0)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _97, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_1091",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _779 = _596.world_pos;\n    fa_world_pos = _779;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_779, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _796 = clip;\n        inside = _796.w + (_643 * _796.x);\n        _796.x = (0.5 * _796.x) + ((0.5 * _643) * _796.w);\n        clip = _796;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_1091",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _405)\n{\n    int param = int(_405.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _657 = fa_morph_header(fa_anim_header, _405);\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _676)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + int(gl_VertexIndex)) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(fast::max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _405)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_405.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_405.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _149 = _113.fa_retro.x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / float2(_173)) * _169) + float2(0.5)) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _197;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1083 = _882.world_pos;\n    fa_world_pos = _1083;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = fa_view_proj_eye(_113, gl_InstanceIndex) * float4(_1083, 1.0);\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6, _113);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _113);\n    float inside = 1.0;\n    if (_113.fa_stereo.x > 0.5)\n    {\n        float _929 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1108 = clip;\n        inside = _1108.w + (_929 * _1108.x);\n        _1108.x = (0.5 * _1108.x) + ((0.5 * _929) * _1108.w);\n        clip = _1108;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_skin& _405 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _966 = int(in.fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _405, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _405);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1046;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _113, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_1091",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_639 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _655, thread float4& gl_FragCoord)\n{\n    float2 _661;\n    if (_655.fa_retro_b.z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level0 >> 1);\n    float4 _221 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _226;\n    if ((level0 & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    float2 _245 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _248 = fract(uv);\n    float2 _263 = fast::min(floor((_248 * _245) * float2(0.0078125)), ceil(_245 * float2(0.0078125)) - float2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    float4 _288 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = fast::max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    float2 _357 = fast::max(floor(info.yz * exp2(-_331)), float2(1.0));\n    return float4((((float2(_336 - (_341 * 64.0), _341) * 136.0) + float2(4.0)) + fast::clamp((_248 * _357) - (fast::min(floor(_263 * exp2(float(level0) - _331)), ceil(_357 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _357 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _414 = dx * info.yz;\n    float2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_423, _427), fast::max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _490 = dx * tap.zw;\n    float2 _495 = dy * tap.zw;\n    float _503 = fast::max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return float4(_490 * _507, _495 * _507);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _549 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _555 = fast::min(_549, float2(128.0) - _549);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_555.x, _555.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _655, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _688 = dfdx(i.uv);\n    float2 _692 = dfdy(i.uv);\n    float4 base_t;\n    if (_655.fa_vt[0].z > 0.5)\n    {\n        float4 param = _655.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _688;\n        float2 param_3 = _692;\n        float param_4 = _655.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _688;\n        float2 param_9 = _692;\n        float4 param_10 = param_5;\n        float param_11 = _655.fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _688;\n        float2 param_13 = _692;\n        float4 param_14 = param_6;\n        float param_15 = _655.fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_734.xy, _734.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_745.xy, _745.zw)), float4(param_7));\n        if (_655.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _655.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_19 = _655.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1961 = base_t;\n    _1961.x = _804.x;\n    _1961.y = _804.y;\n    _1961.z = _804.z;\n    base_t = _1961;\n    float4 _819 = (_1961 * _655.fa_base_color) * i.vertex_color;\n    float3 _1893 = i.world_normal;\n    float2 _1916 = float2(0.0);\n    if (_655.fa_maps.z > 0.5)\n    {\n        float2 _841 = dfdx(i.uv);\n        float2 _845 = dfdy(i.uv);\n        float4 normal_t;\n        if (_655.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _655.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _655.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _655.fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _655.fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_884.xy, _884.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_895.xy, _895.zw)), float4(param_30));\n            if (_655.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _655.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n        }\n        float param_42 = _655.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0) - float3(1.0);\n        bool _961 = _655.fa_layers_f.w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = _655.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1916 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _655.fa_maps.x;\n            float3 _1970 = _977;\n            _1970.x = _979.x;\n            _1970.y = _979.y;\n            m = _1970;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1970;\n            _1893 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = dfdx(i.uv);\n    float2 _997 = dfdy(i.uv);\n    float4 mrt;\n    if (_655.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _655.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _655.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _655.fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _655.fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1036.xy, _1036.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1047.xy, _1047.zw)), float4(param_55));\n        if (_655.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _655.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_67 = _655.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1974 = mrt;\n    _1974.x = _1105.x;\n    _1974.y = _1105.y;\n    _1974.z = _1105.z;\n    mrt = _1974;\n    float2 _1131 = dfdx(i.uv);\n    float2 _1135 = dfdy(i.uv);\n    float4 occ_t;\n    if (_655.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _655.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _655.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _655.fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _655.fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1174.xy, _1174.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1185.xy, _1185.zw)), float4(param_78));\n        if (_655.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _655.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_90 = _655.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = dfdx(i.uv);\n    float2 _1261 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_655.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _655.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _655.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _655.fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _655.fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1300.xy, _1300.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1311.xy, _1311.zw)), float4(param_101));\n        if (_655.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _655.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    if (_655.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _655.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1898 = _655.fa_layers_a.x;\n    float _1899 = _655.fa_layers_a.y;\n    float _1902 = _655.fa_layers_a.z;\n    float _1901 = _655.fa_layers_b.w;\n    float _1904 = _655.fa_layers_c.x;\n    if (_655.fa_layers_c.z > 0.5)\n    {\n        if (mod(_655.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1898 *= _1245.y;\n            _1899 *= _1245.z;\n            _1901 *= occ_t.w;\n        }\n        if (_655.fa_layers_c.z > 1.5)\n        {\n            _1902 *= mrt.x;\n            _1904 *= mrt.w;\n        }\n    }\n    return Surface{ _819.xyz, _819.w, _1893, fast::clamp(_655.fa_pbr.x * _1105.z, 0.0, 1.0), fast::clamp(_655.fa_pbr.y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_655.fa_maps.y * (_1245.x - 1.0)), _655.fa_emissive.xyz + (_655.fa_model_emissive.xyz * _1381), _1898, _1899, _655.fa_layers_b.xyz, _1901, _1902, _655.fa_layers_a.w, _1904, _655.fa_layers_c.y, _655.fa_layers_d.xyz, _655.fa_tr_a.x, _655.fa_tr_a.y, _655.fa_tr_b.xyz, _655.fa_tr_a.z, _655.fa_layers_e.x, _655.fa_layers_e.y, _655.fa_layers_e.z, _655.fa_layers_f.xyz, _655.fa_layers_e.w, _1916 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _655 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1764 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1764 = -_1764;\n    }\n    float2 param = in.fa_uv;\n    float2 _1549 = fa_retro_uv(param, _655, gl_FragCoord);\n    bool _1557 = _655.fa_stereo_px.x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= _655.fa_stereo_px.x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    float4 _1566;\n    if (_1565)\n    {\n        _1566 = _655.fa_camera_pos_r;\n    }\n    else\n    {\n        _1566 = _655.fa_camera_pos;\n    }\n    float3 _1579 = fast::normalize(_1566.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1764, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1764, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _655, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1594 = fast::normalize(param_3.normal);\n    float3 _1609 = fast::normalize(float3(dot(in.fa_pre_r0, _1594), dot(in.fa_pre_r1, _1594), dot(in.fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    float2 e = _1609.xy / float2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1664 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _414)\n{\n    int param = int(_414.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _423 = fa_morph_header(fa_anim_header, _414);\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _442)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + int(gl_VertexIndex)) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(fast::max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _127 = _119.fa_stereo.x > 0.5;\n    bool _137;\n    if (_127)\n    {\n        _137 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119.fa_view_proj;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _652)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + int(gl_VertexIndex)) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _700.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex)\n{\n    int _736 = int(_414.fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _414);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _414, thread uint& gl_VertexIndex, constant fa_vel_params& _851, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1140 = _870.world_pos;\n    float4 _880 = float4(_1140, 1.0);\n    fa_world_pos = _1140;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = fa_view_proj_eye(_119, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6, _119);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _880).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0);\n        fa_vel_cur = float3((_851.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_851.fa_vel_prev_vp * float4((_1140 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _967).xyz) - (model * _967).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _851 [[buffer(2)]], constant fa_skin& _414 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _119, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _414, gl_VertexIndex, _851, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1176 = _902.world_pos;\n    float4 _912 = float4(_1176, 1.0);\n    fa_world_pos = _1176;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1176 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _438)\n{\n    int param = int(_438.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _906 = fa_morph_header(fa_anim_header, _438);\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _925)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + int(gl_VertexIndex)) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(fast::max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _450 = int(_438.fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = as_type<float>(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0))\n        {\n            float4 _583 = float4(total);\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _143)\n{\n    return _143.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _143)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex)\n{\n    bool _150 = _143.fa_stereo.x > 0.5;\n    bool _160;\n    if (_150)\n    {\n        _160 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143.fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143.fa_view_proj;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _143)\n{\n    bool _178 = _143.fa_retro.x > 0.0;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143.fa_retro.x * _143.fa_retro.y, _143.fa_retro.x) * 0.5;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / float2(_202)) * _198) + float2(0.5)) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _143)\n{\n    float2 _226;\n    if (_143.fa_retro.z > 0.5)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_438.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _668 = int(_438.fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = as_type<float>(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0))\n        {\n            float4 _800 = float4(total);\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1135)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + int(gl_VertexIndex)) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1183.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1219 = int(_438.fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _438);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _438, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1516) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _143, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _438, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1329, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now(_143);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _143);\n    float3 _1642 = _1348.world_pos;\n    float4 _1358 = float4(_1642, 1.0);\n    fa_world_pos = _1642;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = fa_view_proj_eye(_143, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6, _143);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _143);\n    fa_pre_depth = -(_143.fa_light_vp * _1358).z;\n    fa_pre_r0 = float3(_143.fa_light_vp[0].x, _143.fa_light_vp[1].x, _143.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143.fa_light_vp[0].y, _143.fa_light_vp[1].y, _143.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143.fa_light_vp[0].z, _143.fa_light_vp[1].z, _143.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0);\n        fa_vel_cur = float3((_1329.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1329.fa_vel_prev_vp * float4((_1642 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1445).xyz) - (model * _1445).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _143 [[buffer(0)]], constant fa_vel_params& _1329 [[buffer(2)]], constant fa_skin& _438 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1525 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _438, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _438);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1601;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _143, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _438, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1329, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
