{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "metal_macos",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float4 glow;\n};\n\nconstant spvUnsafeArray<float, 63> _7064 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _970, thread float4& gl_FragCoord)\n{\n    float2 _10764;\n    if (_970.fa_retro_b.z > 0.5)\n    {\n        _10764 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10764 = uv;\n    }\n    return _10764;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1928 = _970.fa_cl_info.x < 0.0;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _970.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    bool _1943;\n    if (!_1935)\n    {\n        _1943 = _970.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1943 = _1935;\n    }\n    bool _1950;\n    if (!_1943)\n    {\n        _1950 = _970.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1950 = _1943;\n    }\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = _970.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return float4(0.0);\n    }\n    float4 _1967 = float4(world_pos, 1.0);\n    float _1973 = dot(_970.fa_cl_vpw, _1967);\n    if (!(_1973 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1995 = float2(dot(_970.fa_cl_vpx, _1967), dot(_970.fa_cl_vpy, _1967)) / float2(_1973);\n    int _1999 = int(_970.fa_cl_grid.x);\n    int _2003 = int(_970.fa_cl_grid.y);\n    int param = (int(_970.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_970.fa_cl_fwd.xyz, world_pos) + _970.fa_cl_fwd.w, _970.fa_cl_grid.w) / _970.fa_cl_grid.w) * _970.fa_cl_grid.z)), 0, int(_970.fa_cl_info.y) - 1) * _2003) + clamp(int(floor(((_1995.y * 0.5) + 0.5) * _970.fa_cl_grid.y)), 0, _2003 - 1)) * _1999)) + clamp(int(floor(((_1995.x * 0.5) + 0.5) * _970.fa_cl_grid.x)), 0, _1999 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2079 = fa_cluster_texel(param, _970, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2079.x), int(_2079.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9068 = dot(_970.fa_ct_fwd.xyz, world_pos) + _970.fa_ct_fwd.w;\n    float _9071 = fwidth(_9068);\n    bool _9074 = _970.fa_ct_b.y > 0.5;\n    bool _9081;\n    if (!_9074)\n    {\n        _9081 = _970.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9081 = _9074;\n    }\n    if (_9081)\n    {\n        fa_rt_slope = fast::min(1.5 * _9071, 0.100000001490116119384765625 * _9068);\n    }\n    fa_cl_ndir = int(_970.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9096 = fa_cluster_lookup(param, _970, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _9096.x;\n    fa_cl_local = _9096.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10333;\n    if (info.x < 0.0)\n    {\n        _10333 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10333 = info.x;\n    }\n    int _10344 = int(_10333);\n    int param = _10344 + (level0 >> 1);\n    float4 _10351 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _10356;\n    if ((level0 & 1) == 0)\n    {\n        _10356 = _10351.xy;\n    }\n    else\n    {\n        _10356 = _10351.zw;\n    }\n    float2 _10375 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _10378 = fract(uv);\n    float2 _10392 = fast::min(floor((_10378 * _10375) * float2(0.0078125)), ceil(_10375 * float2(0.0078125)) - float2(1.0));\n    int _10408 = (int(_10356.x) + (int(_10392.y) * int(_10356.y))) + int(_10392.x);\n    int param_1 = (_10344 + 8) + (_10408 >> 2);\n    float4 _10416 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10419 = _10408 & 3;\n    float _10423;\n    if (_10419 == 0)\n    {\n        _10423 = _10416.x;\n    }\n    else\n    {\n        float _10431;\n        if (_10419 == 1)\n        {\n            _10431 = _10416.y;\n        }\n        else\n        {\n            float _10439;\n            if (_10419 == 2)\n            {\n                _10439 = _10416.z;\n            }\n            else\n            {\n                _10439 = _10416.w;\n            }\n            _10431 = _10439;\n        }\n        _10423 = _10431;\n    }\n    float _10453 = fast::max(_10423 - 1.0, 0.0);\n    float _10458 = floor(_10453 * 0.000244140625);\n    float _10463 = _10453 - (_10458 * 4096.0);\n    float _10467 = floor(_10463 * 0.015625);\n    int _10477 = int(_10458);\n    float2 _10488 = float2(max((int2(info.yz + float2(0.5)) >> int2(_10477)), int2(1)));\n    return float4((((float2(_10463 - (_10467 * 64.0), _10467) * 136.0) + float2(4.0)) + fast::clamp((_10378 * _10488) - (fast::min(float2(int2(_10392 + float2(0.5)) >> int2(max((_10477 - level0), 0))), ceil(_10488 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10488 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _10544 = dx * info.yz;\n    float2 _10549 = dy * info.yz;\n    float _10553 = dot(_10544, _10544);\n    float _10557 = dot(_10549, _10549);\n    float _10578 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10587 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10553, _10557), fast::max(_10553, _10557) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10578);\n    float _10590 = floor(_10587);\n    weight = _10587 - _10590;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10590);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10590 + 1.0, _10578));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10617 = dx * tap.zw;\n    float2 _10622 = dy * tap.zw;\n    float _10630 = fast::max(length(_10617), length(_10622)) * side;\n    float _10634;\n    if (_10630 > 4.0)\n    {\n        _10634 = 4.0 / _10630;\n    }\n    else\n    {\n        _10634 = 1.0;\n    }\n    return float4(_10617 * _10634, _10622 * _10634);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10676 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10682 = fast::min(_10676, float2(128.0) - _10676);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10682.x, _10682.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10748 = fa_linear_to_srgb(param);\n        c = _10748;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10756 = fa_srgb_to_linear(param_1);\n            c = _10756;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _777;\n    if (bool(i.front_facing))\n    {\n        _777 = i.world_normal;\n    }\n    else\n    {\n        _777 = -i.world_normal;\n    }\n    float3 _801 = fast::normalize(i.world_tangent.xyz - (_777 * dot(_777, i.world_tangent.xyz)));\n    float3 _828 = fast::normalize(((_801 * m.x) + ((cross(_777, _801) * i.world_tangent.w) * m.y)) + (_777 * m.z));\n    float3 _831;\n    if (bool(i.front_facing))\n    {\n        _831 = _828;\n    }\n    else\n    {\n        _831 = -_828;\n    }\n    return _831;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10893 = dfdx(i.uv);\n    float2 _10897 = dfdy(i.uv);\n    float4 base_t;\n    if (_970.fa_vt[0].z > 0.5)\n    {\n        float4 param = _970.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10893;\n        float2 param_3 = _10897;\n        float param_4 = _970.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10893;\n        float2 param_9 = _10897;\n        float4 param_10 = param_5;\n        float param_11 = _970.fa_vt[0].w;\n        float4 _10937 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10893;\n        float2 param_13 = _10897;\n        float4 param_14 = param_6;\n        float param_15 = _970.fa_vt[0].w;\n        float4 _10948 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10937.xy, _10937.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10948.xy, _10948.zw)), float4(param_7));\n        if (_970.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _970.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_970.fa_env_horizon.w));\n    }\n    float param_19 = _970.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11007 = fa_tex_fix(param_21, param_22);\n    float4 _17035 = base_t;\n    _17035.x = _11007.x;\n    _17035.y = _11007.y;\n    _17035.z = _11007.z;\n    base_t = _17035;\n    float4 _11021 = (_17035 * _970.fa_base_color) * i.vertex_color;\n    float3 _16683 = i.world_normal;\n    float2 _16706 = float2(0.0);\n    if (_970.fa_maps.z > 0.5)\n    {\n        float2 _11041 = dfdx(i.uv);\n        float2 _11045 = dfdy(i.uv);\n        float4 normal_t;\n        if (_970.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _970.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11041;\n            float2 param_26 = _11045;\n            float param_27 = _970.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _11041;\n            float2 param_32 = _11045;\n            float4 param_33 = param_28;\n            float param_34 = _970.fa_vt[1].w;\n            float4 _11084 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11041;\n            float2 param_36 = _11045;\n            float4 param_37 = param_29;\n            float param_38 = _970.fa_vt[1].w;\n            float4 _11095 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11084.xy, _11084.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11095.xy, _11095.zw)), float4(param_30));\n            if (_970.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _970.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_970.fa_env_horizon.w));\n        }\n        float param_42 = _970.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11154 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11154 * 2.0) - float3(1.0);\n        bool _11161 = _970.fa_layers_f.w > 0.5;\n        bool _11168;\n        if (_11161)\n        {\n            _11168 = _970.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11168 = _11161;\n        }\n        if (_11168)\n        {\n            _16706 = m.xy;\n        }\n        else\n        {\n            float3 _11177 = m;\n            float2 _11179 = _11177.xy * _970.fa_maps.x;\n            float3 _17044 = _11177;\n            _17044.x = _11179.x;\n            _17044.y = _11179.y;\n            m = _17044;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17044;\n            _16683 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11193 = dfdx(i.uv);\n    float2 _11197 = dfdy(i.uv);\n    float4 mrt;\n    if (_970.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _970.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11193;\n        float2 param_51 = _11197;\n        float param_52 = _970.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _11193;\n        float2 param_57 = _11197;\n        float4 param_58 = param_53;\n        float param_59 = _970.fa_vt[2].w;\n        float4 _11236 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11193;\n        float2 param_61 = _11197;\n        float4 param_62 = param_54;\n        float param_63 = _970.fa_vt[2].w;\n        float4 _11247 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11236.xy, _11236.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11247.xy, _11247.zw)), float4(param_55));\n        if (_970.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _970.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_970.fa_env_horizon.w));\n    }\n    float param_67 = _970.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11305 = fa_tex_fix(param_69, param_70);\n    float4 _17048 = mrt;\n    _17048.x = _11305.x;\n    _17048.y = _11305.y;\n    _17048.z = _11305.z;\n    mrt = _17048;\n    float2 _11329 = dfdx(i.uv);\n    float2 _11333 = dfdy(i.uv);\n    float4 occ_t;\n    if (_970.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _970.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11329;\n        float2 param_74 = _11333;\n        float param_75 = _970.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _11329;\n        float2 param_80 = _11333;\n        float4 param_81 = param_76;\n        float param_82 = _970.fa_vt[3].w;\n        float4 _11372 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11329;\n        float2 param_84 = _11333;\n        float4 param_85 = param_77;\n        float param_86 = _970.fa_vt[3].w;\n        float4 _11383 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11372.xy, _11372.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11383.xy, _11383.zw)), float4(param_78));\n        if (_970.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _970.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_970.fa_env_horizon.w));\n    }\n    float param_90 = _970.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11442 = fa_tex_fix(param_92, param_93);\n    float2 _11454 = dfdx(i.uv);\n    float2 _11458 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_970.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _970.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11454;\n        float2 param_97 = _11458;\n        float param_98 = _970.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _11454;\n        float2 param_103 = _11458;\n        float4 param_104 = param_99;\n        float param_105 = _970.fa_vt[4].w;\n        float4 _11497 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11454;\n        float2 param_107 = _11458;\n        float4 param_108 = param_100;\n        float param_109 = _970.fa_vt[4].w;\n        float4 _11508 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11497.xy, _11497.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11508.xy, _11508.zw)), float4(param_101));\n        if (_970.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _970.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_970.fa_env_horizon.w));\n    }\n    if (_970.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _970.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11578 = fa_tex_fix(param_115, param_116);\n    float _16688 = _970.fa_layers_a.x;\n    float _16689 = _970.fa_layers_a.y;\n    float _16692 = _970.fa_layers_a.z;\n    float _16691 = _970.fa_layers_b.w;\n    float _16694 = _970.fa_layers_c.x;\n    if (_970.fa_layers_c.z > 0.5)\n    {\n        if (mod(_970.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _16688 *= _11442.y;\n            _16689 *= _11442.z;\n            _16691 *= occ_t.w;\n        }\n        if (_970.fa_layers_c.z > 1.5)\n        {\n            _16692 *= mrt.x;\n            _16694 *= mrt.w;\n        }\n    }\n    return Surface{ _11021.xyz, _11021.w, _16683, fast::clamp(_970.fa_pbr.x * _11305.z, 0.0, 1.0), fast::clamp(_970.fa_pbr.y * _11305.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_970.fa_maps.y * (_11442.x - 1.0)), _970.fa_emissive.xyz + (_970.fa_model_emissive.xyz * _11578), _16688, _16689, _970.fa_layers_b.xyz, _16691, _16692, _970.fa_layers_a.w, _16694, _970.fa_layers_c.y, _970.fa_layers_d.xyz, _970.fa_tr_a.x, _970.fa_tr_a.y, _970.fa_tr_b.xyz, _970.fa_tr_a.z, _970.fa_layers_e.x, _970.fa_layers_e.y, _970.fa_layers_e.z, _970.fa_layers_f.xyz, _970.fa_layers_e.w, _16706 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, constant fa_material& _10306)\n{\n    s.emission += (_10306.glow.xyz * _10306.glow.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14472 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _14477;\n    if ((level0 & 1) == 0)\n    {\n        _14477 = _14472.xy;\n    }\n    else\n    {\n        _14477 = _14472.zw;\n    }\n    float2 _14496 = float2(max((int2(g0.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _14510 = fast::min(floor((uv * _14496) * float2(0.0078125)), ceil(_14496 * float2(0.0078125)) - float2(1.0));\n    int _14526 = (int(_14477.x) + (int(_14510.y) * int(_14477.y))) + int(_14510.x);\n    int param_1 = (base_levels + 8) + (_14526 >> 2);\n    float4 _14534 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _14537 = _14526 & 3;\n    float _14541;\n    if (_14537 == 0)\n    {\n        _14541 = _14534.x;\n    }\n    else\n    {\n        float _14549;\n        if (_14537 == 1)\n        {\n            _14549 = _14534.y;\n        }\n        else\n        {\n            float _14557;\n            if (_14537 == 2)\n            {\n                _14557 = _14534.z;\n            }\n            else\n            {\n                _14557 = _14534.w;\n            }\n            _14549 = _14557;\n        }\n        _14541 = _14549;\n    }\n    float _14571 = fast::max(_14541 - 1.0, 0.0);\n    float _14575 = floor(_14571 * 0.000244140625);\n    float _14580 = _14571 - (_14575 * 4096.0);\n    float _14584 = floor(_14580 * 0.015625);\n    int _14594 = int(_14575);\n    float2 _14605 = float2(max((int2(g0.yz + float2(0.5)) >> int2(_14594)), int2(1)));\n    return float4(((float2(_14580 - (_14584 * 64.0), _14584) * 136.0) + float2(4.0)) + fast::clamp((uv * _14605) - (fast::min(float2(int2(_14510 + float2(0.5)) >> int2(max((_14594 - level0), 0))), ceil(_14605 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14605);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _14655 = int(_970.fa_retro_b.w + 0.5);\n    int param = _14655 - 1;\n    float4 _14660 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = _14655;\n    float4 _14665 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _14655 + 1;\n    float4 _14670 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = _14655 + 2;\n    float4 _14675 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    int param_4 = _14655 + 3;\n    float4 _14680 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _14655 + 4;\n    float4 _14685 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    float4 _14691 = float4(world, 1.0);\n    float _14698 = dot(_14665, _14691);\n    float3 _14705 = dfdx(world);\n    float3 _14708 = dfdy(world);\n    float2 _14713 = _14680.xy;\n    float2 _14716 = (float3(dot(_14660, _14691), _14698, dot(_14670, _14691)).xz * _14713) + float2(0.5);\n    bool _14720 = any(_14716 < float2(0.0));\n    bool _14727;\n    if (!_14720)\n    {\n        _14727 = any(_14716 > float2(1.0));\n    }\n    else\n    {\n        _14727 = _14720;\n    }\n    if (_14727)\n    {\n        return;\n    }\n    float3 _14733 = _14660.xyz;\n    float3 _14737 = _14670.xyz;\n    float2 _14745 = _14675.yz;\n    float2 _14746 = (float2(dot(_14733, _14705), dot(_14737, _14705)) * _14713) * _14745;\n    float2 _14762 = (float2(dot(_14733, _14708), dot(_14737, _14708)) * _14713) * _14745;\n    float _14766 = dot(_14746, _14746);\n    float _14770 = dot(_14762, _14762);\n    float4 param_6 = _14675;\n    int param_7 = int(_14675.x + 0.5);\n    float2 param_8 = _14716;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_14766, _14770), fast::max(_14766, _14770) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _14680.z - 1.0));\n    float4 _14803 = fa_ground_page(param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp);\n    float2 _14808 = _14803.xy - float2(0.5);\n    float2 _14811 = floor(_14808);\n    int2 _14812 = int2(_14811);\n    float2 _14823 = _14808 - _14811;\n    float4 _14830 = fa_emissive_tex.read(uint2(_14812), 0);\n    float4 _14838 = fa_emissive_tex.read(uint2((_14812 + int2(1, 0))), 0);\n    float4 _14846 = fa_emissive_tex.read(uint2((_14812 + int2(0, 1))), 0);\n    float4 _14854 = fa_emissive_tex.read(uint2((_14812 + int2(1))), 0);\n    int2 _14861 = _14812 + int2(int(_14675.w + 0.5), 0);\n    float4 _14863 = fa_emissive_tex.read(uint2(_14861), 0);\n    float4 _14873 = fa_emissive_tex.read(uint2((_14861 + int2(1, 0))), 0);\n    float4 _14883 = fa_emissive_tex.read(uint2((_14861 + int2(0, 1))), 0);\n    float4 _14893 = fa_emissive_tex.read(uint2((_14861 + int2(1))), 0);\n    float _14904 = ((_14830.w * 65280.0) + (_14863.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14913 = ((_14838.w * 65280.0) + (_14873.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14922 = ((_14846.w * 65280.0) + (_14883.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14931 = ((_14854.w * 65280.0) + (_14893.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14938 = _14823.x;\n    float _14946 = _14823.y;\n    float _14949 = _14685.y;\n    float _14964 = 1.0 - smoothstep(0.0, _970.fa_leaf_b.w, (_14698 - (_14685.x + (mix(mix(_14904, _14913, _14938), mix(_14922, _14931, _14938), _14946) * _14949))) * _14685.z);\n    if (_14964 <= 0.0)\n    {\n        return;\n    }\n    float4 _14975 = float4(_14938);\n    float4 _14985 = float4(_14946);\n    float4 _14986 = mix(mix(_14830, _14838, _14975), mix(_14846, _14854, _14975), _14985);\n    float4 _15003 = mix(mix(_14863, _14873, _14975), mix(_14883, _14893, _14975), _14985);\n    float2 _15013 = float2(1.0) / fast::max(_14713 * _14803.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15051 = (_15003.xy * 2.0) - float2(1.0);\n    float3 _15071 = (fast::normalize(float3(-((mix(_14913 - _14904, _14931 - _14922, _14946) * _14949) / _15013.x), 1.0, -((mix(_14922 - _14904, _14931 - _14913, _14938) * _14949) / _15013.y))) * sqrt(fast::max(1.0 - dot(_15051, _15051), 0.0))) + float3(_15051.x, 0.0, _15051.y);\n    float3 _15096;\n    if (_14680.w > 0.5)\n    {\n        float3 param_10 = _14986.xyz;\n        float param_11 = 1.0;\n        float3 _15103 = fa_tex_fix(param_10, param_11);\n        _15096 = _15103;\n    }\n    else\n    {\n        _15096 = _14986.xyz;\n    }\n    float3 _15109 = float3(_14964);\n    s.albedo = mix(s.albedo, _15096, _15109);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_14733 * _15071.x) + (_14665.xyz * _15071.y)) + (_14737 * _15071.z)), _15109));\n    s.roughness = mix(s.roughness, _15003.z, _14964);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2159 = rect.zw - rect.xy;\n    float2 _2163 = _2159 * atlas;\n    float2 _2167 = ddx * _2163;\n    float2 _2171 = ddy * _2163;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2159)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2167, _2167), dot(_2171, _2171)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2204 = _970.fa_counts.y < 0.5;\n    bool _2211;\n    if (!_2204)\n    {\n        _2211 = _970.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2211 = _2204;\n    }\n    if (_2211)\n    {\n        return;\n    }\n    float3 _2217 = dfdx(world_pos);\n    float3 _2220 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2224 = fa_cluster_texel(param, _970, fa_light_tex, fa_shadow_smp);\n    int _2228 = int(_2224.w);\n    if (_2228 < 1)\n    {\n        return;\n    }\n    int _2238 = int(_970.fa_counts.y + 0.5);\n    int param_1 = _2238;\n    float4 _2242 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2245 = _2242.yz;\n    int _2249 = int(_2242.w);\n    int param_2 = _2238 + 1;\n    float4 _2254 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2255 = _2254.x;\n    int _2261 = int(_970.fa_counts.w + 0.5) - 1;\n    int _2265 = int(_2224.z);\n    float3 _2530;\n    for (int k = 0; k < _2228; k++)\n    {\n        int _2278 = _2265 + k;\n        int param_3 = _2249 + (_2278 >> 2);\n        int _2295 = (_2238 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2278 & 3]) * 7);\n        int param_4 = _2295 + 6;\n        float4 _2300 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2300.w + 0.5) >> _2261) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2295;\n        float4 _2315 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2295 + 1;\n        float4 _2320 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2295 + 2;\n        float4 _2325 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2328 = _2315.xyz;\n        float _2333 = dot(_2328, world_pos) + _2315.w;\n        float3 _2335 = _2320.xyz;\n        float _2340 = dot(_2335, world_pos) + _2320.w;\n        float3 _2342 = _2325.xyz;\n        float _2347 = dot(_2342, world_pos) + _2325.w;\n        bool _2352 = abs(_2333) > 0.5;\n        bool _2360;\n        if (!_2352)\n        {\n            _2360 = abs(_2340) > 0.5;\n        }\n        else\n        {\n            _2360 = _2352;\n        }\n        bool _2368;\n        if (!_2360)\n        {\n            _2368 = abs(_2347) > 0.5;\n        }\n        else\n        {\n            _2368 = _2360;\n        }\n        if (_2368)\n        {\n            continue;\n        }\n        float _2383 = fast::clamp(dot(geo_normal, fast::normalize(_2342)) * _2300.z, 0.0, 1.0);\n        if (_2383 <= 0.0)\n        {\n            continue;\n        }\n        float _2403 = (fast::clamp((0.5 - abs(_2347)) * 10.0, 0.0, 1.0) * _2383) * _2300.x;\n        float2 _2411 = float2(_2333 + 0.5, 0.5 - _2340);\n        float2 _2421 = float2(dot(_2328, _2217), dot(_2335, _2217));\n        float2 _2431 = float2(dot(_2328, _2220), dot(_2335, _2220));\n        int param_8 = _2295 + 5;\n        float4 _2436 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2295 + 3;\n        float4 _2441 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2295 + 4;\n        float4 _2446 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2436.xyz;\n        bool _2456 = _2441.z > _2441.x;\n        if (_2456)\n        {\n            float4 param_11 = _2441;\n            float2 param_12 = _2411;\n            float2 param_13 = _2245;\n            float2 param_14 = _2421;\n            float2 param_15 = _2431;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2255 > 0.5) && (_2255 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2482 = fa_dc_to_linear(param_16);\n                float4 _16784 = tx;\n                _16784.x = _2482.x;\n                _16784.y = _2482.y;\n                _16784.z = _2482.z;\n                tx = _16784;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2403 * tex_a) * _2436.w, 0.0, 1.0)));\n        if (_2446.z > _2446.x)\n        {\n            float4 param_17 = _2446;\n            float2 param_18 = _2411;\n            float2 param_19 = _2245;\n            float2 param_20 = _2421;\n            float2 param_21 = _2431;\n            float4 _2526 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2255 > 1.5)\n            {\n                float3 param_22 = _2526.xyz;\n                float3 _2536 = fa_dc_to_srgb(param_22);\n                _2530 = _2536;\n            }\n            else\n            {\n                _2530 = _2526.xyz;\n            }\n            float3 _2545 = (_2530 * 2.0) - float3(1.0);\n            float2 _2550 = _2545.xy * _2300.y;\n            float3 _2572 = (fast::normalize(_2328) * _2550.x) + (fast::normalize(_2335) * _2550.y);\n            float3 _2575 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2575, fast::normalize((_2575 * fast::max(_2545.z, 0.0500000007450580596923828125)) + (_2572 - (_2575 * dot(_2575, _2572)))), float3(fast::clamp(_2403 * (_2456 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11907 = ix < org.x;\n    bool _11916;\n    if (!_11907)\n    {\n        _11916 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11916 = _11907;\n    }\n    bool _11924;\n    if (!_11916)\n    {\n        _11924 = iz < org.y;\n    }\n    else\n    {\n        _11924 = _11916;\n    }\n    bool _11933;\n    if (!_11924)\n    {\n        _11933 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11933 = _11924;\n    }\n    if (_11933)\n    {\n        return 0.0;\n    }\n    int _11943 = ((ix & 31) * 32) + (iz & 31);\n    int _11948 = base + (_11943 >> 2);\n    float4 _11959 = fa_light_tex.read(uint2(int2(_11948 & 1023, _11948 >> 10)), 0);\n    int _11962 = _11943 & 3;\n    float _11966;\n    if (_11962 == 0)\n    {\n        _11966 = _11959.x;\n    }\n    else\n    {\n        float _11974;\n        if (_11962 == 1)\n        {\n            _11974 = _11959.y;\n        }\n        else\n        {\n            float _11982;\n            if (_11962 == 2)\n            {\n                _11982 = _11959.z;\n            }\n            else\n            {\n                _11982 = _11959.w;\n            }\n            _11974 = _11982;\n        }\n        _11966 = _11974;\n    }\n    return float(y < (_11966 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_970.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12012 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12017 = _12012.xz - float2(0.5);\n    float2 _12020 = floor(_12017);\n    float2 _12024 = _12017 - _12020;\n    int _12028 = int(_12020.x);\n    int _12032 = int(_12020.y);\n    int _12036 = int(_970.fa_weather3.x);\n    int2 _12044 = int2(int(_970.fa_weather3.y), int(_970.fa_weather3.z));\n    int param = _12028;\n    int param_1 = _12032;\n    float _12052 = _12012.y;\n    float param_2 = _12052;\n    int param_3 = _12036;\n    int2 param_4 = _12044;\n    int _12060 = _12028 + 1;\n    int param_5 = _12060;\n    int param_6 = _12032;\n    float param_7 = _12052;\n    int param_8 = _12036;\n    int2 param_9 = _12044;\n    int _12074 = _12032 + 1;\n    int param_10 = _12028;\n    int param_11 = _12074;\n    float param_12 = _12052;\n    int param_13 = _12036;\n    int2 param_14 = _12044;\n    int param_15 = _12060;\n    int param_16 = _12074;\n    float param_17 = _12052;\n    int param_18 = _12036;\n    int2 param_19 = _12044;\n    float _12104 = _12024.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _12104), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _12104), _12024.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _970)\n{\n    return _970.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11694 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11704 = _11694 + float3(dot(_11694, _11694.yzx + float3(33.3300018310546875)));\n    return fract((_11704.x + _11704.y) * _11704.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11718 = floor(p);\n    float2 _11721 = fract(p);\n    float2 _11729 = (_11721 * _11721) * (float2(3.0) - (_11721 * 2.0));\n    float2 _11734 = mod(_11718, float2(period));\n    float2 _11741 = mod(_11718 + float2(1.0), float2(period));\n    float2 param = _11734;\n    float2 param_1 = float2(_11741.x, _11734.y);\n    float _11753 = _11729.x;\n    float2 param_2 = float2(_11734.x, _11741.y);\n    float2 param_3 = _11741;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11753), mix(fa_hash21(param_2), fa_hash21(param_3), _11753), _11729.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _970)\n{\n    float _11796 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11796 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11804 = xz * 3.0;\n    float2 _11810 = mod(floor(_11804), float2(3840.0));\n    float2 param = _11810 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11828 = fract(_11804) - float2(0.5);\n    float2 param_1 = _11810 + float2(3.0);\n    float2 param_2 = _11810 + float2(29.0);\n    float2 _11846 = _11828 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11810 + float2(17.0);\n    float _11858 = fract((_970.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11861 = length(_11846);\n    float _11866 = _11861 - (_11858 * 0.3499999940395355224609375);\n    return (_11846 / float2(fast::max(_11861, 9.9999997473787516355514526367188e-05))) * ((sin(_11866 * 70.0) * (((1.0 - _11858) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11866)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11828.x), abs(_11828.y))))) * _11796);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _12120 = fast::clamp(_970.fa_weather.x, 0.0, 1.0);\n    float wet = _12120;\n    float _12124 = fast::clamp(_970.fa_weather.y, 0.0, 1.0);\n    float snow = _12124;\n    float _12128 = fast::clamp(_970.fa_weather.w, 0.0, 1.0);\n    float pud = _12128;\n    if (((_12120 <= 0.0) && (_12124 <= 0.0)) && (_12128 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12146 = 1.0 - fa_shelter(param, _970, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _12148 = wet;\n    float _12149 = _12148 * _12146;\n    wet = _12149;\n    float _12151 = snow;\n    float _12152 = _12151 * _12146;\n    snow = _12152;\n    float _12154 = pud;\n    float _12155 = _12154 * _12146;\n    pud = _12155;\n    if (((_12149 <= 0.0) && (_12152 <= 0.0)) && (_12155 <= 0.0))\n    {\n        return;\n    }\n    float3 _12170 = s.normal;\n    float _12174 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12170).y);\n    float _12177 = s.metallic;\n    float _12179 = 1.0 - fast::clamp(_12177, 0.0, 1.0);\n    float _12183 = 1.0 - _12174;\n    float _12184 = wet * _12183;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12184) * _12179));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12184);\n    float _12207 = (0.300000011920928955078125 * _12184) * _12179;\n    if (_12207 > s.clearcoat)\n    {\n        s.clearcoat = _12207;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12220;\n    if (pud > 0.0)\n    {\n        _12220 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12220 = 0.0;\n    }\n    if (_12220 > 0.0)\n    {\n        float2 _12238 = fa_world_pos.xz + fa_weather_origin(_970);\n        float2 param_1 = _12238 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12238 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12271 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12220) * _12183;\n        if (_12271 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12271));\n            float _12286 = fast::clamp(_970.fa_weather2.x, 0.0, 1.0);\n            if (_12286 > 0.0)\n            {\n                float2 param_5 = _12238;\n                float param_6 = _12286;\n                float param_7 = fa_footprint;\n                float2 _12298 = fa_ripples(param_5, param_6, param_7, _970);\n                n += (float3(_12298.x, 0.0, _12298.y) * _12271);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12271));\n            s.metallic *= (1.0 - _12271);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12271);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12271);\n            s.clearcoat = fast::max(s.clearcoat, _12271);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_970.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12174 * 0.949999988079071044921875));\n    s.metallic *= _12183;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12174);\n    s.clearcoat *= _12183;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _13000 = float(3 << rootLevel);\n    float span = _13000;\n    float3 _13006 = floor(rel / float3(_13000));\n    bool _13009 = any(_13006 < float3(0.0));\n    bool _13017;\n    if (!_13009)\n    {\n        _13017 = any(_13006 >= dims);\n    }\n    else\n    {\n        _13017 = _13009;\n    }\n    if (_13017)\n    {\n        return 0;\n    }\n    int _13037 = int((_13006.x + (dims.x * (_13006.y + (dims.y * _13006.z)))) + 0.5);\n    int param = base + (_13037 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_13037 & 3]);\n    float3 org = _13006 * span;\n    int _13055 = rootLevel + 2;\n    for (int k = 0; (k < _13055) && (code > 0); k++)\n    {\n        float _13068 = span;\n        float _13069 = _13068 * 0.5;\n        span = _13069;\n        float3 _13071 = org;\n        float3 _13076 = step(_13071 + float3(_13069), rel);\n        org = _13071 + (_13076 * _13069);\n        int _13094 = int(((_13076.x + (2.0 * _13076.y)) + (4.0 * _13076.z)) + 0.5);\n        int param_1 = (base + code) + (_13094 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_13094 & 3]);\n    }\n    int _13111;\n    if (code < 0)\n    {\n        _13111 = -code;\n    }\n    else\n    {\n        _13111 = 0;\n    }\n    return _13111;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6170 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6173 = _6170.x;\n    float _6175 = _6170.z;\n    float2 e = float2(_6173, _6175);\n    if (_6170.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6175)) * ((_6173 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6173)) * ((_6175 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13126 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13134 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13142 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _13146 = fast::max(_13126.w, 9.9999997473787516355514526367188e-05);\n    float3 _13154 = (fa_world_pos - _13126.xyz) / float3(_13146);\n    int _13161 = region + int(_13142.x + 0.5);\n    int param_3 = _13161;\n    float3 param_4 = _13154;\n    float3 param_5 = _13134.xyz;\n    int param_6 = int(_13134.w + 0.5);\n    int _13175 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_13175 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13189 = _13154 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13193 = _13161 + _13175;\n    int param_7 = _13193;\n    float4 _13195 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _13199 = _13195.x < 0.0;\n    int _13202;\n    if (_13199)\n    {\n        _13202 = min(int(_13195.y + 0.5), 8);\n    }\n    else\n    {\n        _13202 = 1;\n    }\n    float _13216 = 0.3257350027561187744140625 * n.y;\n    float _13220 = 0.3257350027561187744140625 * n.z;\n    float _13224 = 0.3257350027561187744140625 * n.x;\n    float _13231 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13238 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13247 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13254 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13267 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13277 = 8 + int(_13142.w);\n    int _13289;\n    float _13445;\n    float _13458;\n    float _13472;\n    for (int i = 0; i < _13202; i++)\n    {\n        if (_13199)\n        {\n            int param_8 = (_13193 + 1) + (i / 4);\n            _13289 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _13289 = _13175;\n        }\n        float4 brick = _13195;\n        if (_13199)\n        {\n            int param_9 = _13161 + _13289;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _13322 = int(brick.x + 0.5);\n        int _13325 = _13322 & 15;\n        float _13329 = float(1 << _13325);\n        bool _13332 = !_13199;\n        bool _13338;\n        if (_13332)\n        {\n            _13338 = (_13322 & 16) != 0;\n        }\n        else\n        {\n            _13338 = _13332;\n        }\n        bool _13342 = (_13322 & 32) != 0;\n        float3 spot = _13154;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13199)\n        {\n            float3 _13351 = spot;\n            float3 _13360 = fast::clamp(_13351, brick.yzw, brick.yzw + float3(3.0 * _13329));\n            float _13367 = 1.0 - (length(_13351 - _13360) / _13329);\n            within = _13367;\n            spot = _13360;\n            if (!(_13367 > 0.0))\n            {\n                continue;\n            }\n            float _13377 = 1.0 - within;\n            pull = within / fast::max(_13377 * _13377, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13146 * _13329;\n            info.x = float(_13325);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13404 = (spot - brick.yzw) / float3(_13329);\n        float3 _13407 = floor(_13404);\n        float3 _13408 = fast::clamp(_13407, float3(0.0), float3(2.0));\n        float3 _13413 = fast::clamp(_13404 - _13408, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13277; k++)\n        {\n            float _13431 = float(k & 1);\n            float _13435 = float((k >> 1) & 1);\n            float _13439 = float((k >> 2) & 1);\n            if (_13431 > 0.5)\n            {\n                _13445 = _13413.x;\n            }\n            else\n            {\n                _13445 = 1.0 - _13413.x;\n            }\n            if (_13435 > 0.5)\n            {\n                _13458 = _13413.y;\n            }\n            else\n            {\n                _13458 = 1.0 - _13413.y;\n            }\n            if (_13439 > 0.5)\n            {\n                _13472 = _13413.z;\n            }\n            else\n            {\n                _13472 = 1.0 - _13413.z;\n            }\n            float w = (_13445 * _13458) * _13472;\n            float3 _13486 = _13408 + float3(_13431, _13435, _13439);\n            int _13499 = int(((_13486.x + (4.0 * _13486.y)) + (16.0 * _13486.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13161 + _13289) + 1) + (_13499 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _13519 = int(blocks[_13499 & 3]);\n            if (_13519 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13519 < 0))\n            {\n                continue;\n            }\n            float2 _13546 = float2(float(_13519 % 102) * 10.0, 1024.0 + (float(_13519 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13342)\n            {\n                float2 param_11 = _13546 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13569 = ((_13189 - (brick.yzw + (_13486 * _13329))) * _13146) - moved;\n            float _13572 = length(_13569);\n            if (_13572 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13581 = _13569 / float3(_13572);\n                float _13588 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13581, n)) * 0.5);\n                w *= (_13588 * _13588);\n                if (!_13338)\n                {\n                    float3 param_12 = _13581;\n                    float2 param_13 = (_13546 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13609 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _13616 = fast::min(_13572 / _13142.y, 1.0);\n                    float _13619 = _13609.x;\n                    if (_13616 > _13619)\n                    {\n                        float _13632 = fast::max(_13609.y - (_13619 * _13619), 0.0);\n                        float _13637 = _13616 - _13619;\n                        float _13646 = _13632 / fast::max(_13632 + (_13637 * _13637), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13646 * _13646) * _13646);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13546 + float2(0.5, 10.5);\n            float4 _13666 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13546 + float2(1.5, 10.5);\n            float4 _13671 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13546 + float2(2.5, 10.5);\n            float4 _13676 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13546 + float2(3.5, 10.5);\n            float4 _13681 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13546 + float2(4.5, 10.5);\n            float4 _13686 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13546 + float2(5.5, 10.5);\n            float4 _13691 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13546 + float2(6.5, 10.5);\n            here += ((((((((((_13666.xyz * 0.2820948064327239990234375) + (float3(_13666.w, _13671.xy) * _13216)) + (float3(_13671.zw, _13676.x) * _13220)) + (_13676.yzw * _13224)) + (_13681.xyz * _13231)) + (float3(_13681.w, _13686.xy) * _13238)) + (float3(_13686.zw, _13691.x) * _13247)) + (_13691.yzw * _13254)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13267)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13782 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13782 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13782 / total));\n        weights += _13782;\n        if (_13332 || (_13782 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13407, float3(1.0)), 2.0);\n        }\n        if (_13199 && (_13782 > strongest))\n        {\n            strongest = _13782;\n            spacing = _13146 * _13329;\n            info.x = float(_13325);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13142.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _13856 = !moving;\n    bool _13863;\n    if (_13856)\n    {\n        _13863 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13863 = _13856;\n    }\n    if (_13863)\n    {\n        return;\n    }\n    float4 _13868 = slot;\n    float _13870 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13868;\n    spacing = _13870;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _13879 = left * layer.w;\n    bool _13882 = !(left > 0.001000000047497451305389404296875);\n    bool _13889;\n    if (!_13882)\n    {\n        _13889 = !(_13879 > 0.0);\n    }\n    else\n    {\n        _13889 = _13882;\n    }\n    if (_13889)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13879);\n    left -= _13879;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _13907 = int(_970.fa_pv.x + 0.5);\n    int _13912 = int(_970.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13912) && (i < 8); i++)\n    {\n        int param = _13907;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13954 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _13954;\n        if (!(_13954.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13912 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6990 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6998 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7001 = int(_6990);\n    int _7004 = int(_6998);\n    float _7014 = _6998 - float(_7004);\n    int _7068 = (_7001 * 9) + _7004;\n    int _7088 = ((_7001 + 1) * 9) + _7004;\n    return mix(mix(_7064[_7068], _7064[_7068 + 1], _7014), mix(_7064[_7088], _7064[_7088 + 1], _7014), _6990 - float(_7001));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _16592 = false;\n    float _16593 = 1.0;\n    float _16594 = 1.0;\n    float _16595 = 1.0;\n    float _16596 = 0.0;\n    float _16597 = 0.0;\n    float _16598 = 0.0;\n    float _16599 = 0.0;\n    float _16601 = 1.0;\n    bool _16602 = false;\n    float3 _16603 = float3(0.0);\n    float _16604 = 1.0;\n    float _16605 = 1.0;\n    float _16606 = 1.0;\n    float _16607 = 0.0;\n    float _16608 = 0.0;\n    float3 _16609 = float3(1.0, 0.0, 0.0);\n    float3 _16610 = float3(0.0, 0.0, 1.0);\n    float _16611 = 1.0;\n    float _16612 = 1.0;\n    bool _16613 = false;\n    float _16614 = 0.0;\n    float3 _16615 = float3(1.0, 0.0, 0.0);\n    float _16616 = 0.0;\n    float _16617 = 0.0;\n    float3 _16618 = float3(1.0);\n    float _16619 = 0.0;\n    float _7147 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7151 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7156 = (_7147 != 1.0) || (_7151 != 1.5);\n    bool _7164;\n    if (!_7156)\n    {\n        _7164 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7164 = _7156;\n    }\n    if (_7164)\n    {\n        float _7172 = (_7151 - 1.0) / (_7151 + 1.0);\n        f0 = mix(fast::min(float3(_7172 * _7172) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7147, s.albedo, float3(metallic));\n        _16593 = mix(_7147, 1.0, metallic);\n        _16592 = true;\n    }\n    float _7199 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7199 > 0.0)\n    {\n        float _7207 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _16596 = _7199;\n        _16597 = _7207;\n        float _7214 = _7207 * _7207;\n        _16598 = _7214;\n        _16599 = _7214 * _7214;\n        float _7226 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _16601 = _7226;\n        _16594 = 1.0 - (_7199 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7226, 0.0, 1.0), 5.0))));\n        _16592 = true;\n    }\n    float3 _7245 = fast::max(s.sheen_color, float3(0.0));\n    float _7254 = fast::max(_7245.x, fast::max(_7245.y, _7245.z));\n    if (_7254 > 0.0)\n    {\n        float _7262 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _16602 = true;\n        _16603 = _7245;\n        _16604 = _7262;\n        _16605 = _7262 * _7262;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7262;\n        float _7279 = fa_sheen_albedo(param, param_1);\n        _16607 = _7279;\n        _16606 = 1.0 - fast::min(_7254 * _7279, 1.0);\n        _16592 = true;\n    }\n    _16595 = _16594 * _16606;\n    float _7298 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7298 != 0.0)\n    {\n        float3 _7313 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7313;\n        if (dot(_7313, _7313) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7329 = t;\n        float3 _7330 = fast::normalize(_7329);\n        t = _7330;\n        float3 _7355 = fast::normalize((_7330 * cos(s.anisotropy_rotation)) + ((cross(n, _7330) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _16609 = _7355;\n        _16610 = cross(n, _7355);\n        float _7365 = roughness * roughness;\n        float _7371 = mix(_7365, 1.0, _7298 * _7298);\n        bool _7373 = _7298 > 0.0;\n        _16611 = _7373 ? _7371 : _7365;\n        _16612 = _7373 ? _7365 : _7371;\n        _16608 = _7298;\n        _16592 = true;\n    }\n    float _7390 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7390 > 0.0)\n    {\n        float3 _7405 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7405;\n        if (dot(_7405, _7405) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7420 = t_1;\n        float3 _7421 = fast::normalize(_7420);\n        t_1 = _7421;\n        float3 _7430 = cross(n, _7421) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _16615 = fast::normalize((t_1 * s.hair_flow.x) + (_7430 * s.hair_flow.y));\n        }\n        else\n        {\n            _16615 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7430 * sin(s.anisotropy_rotation)));\n        }\n        _16613 = true;\n        _16614 = _7390;\n        _16616 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _16617 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _16618 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _16619 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7390;\n        _16592 = true;\n    }\n    return FaLayers{ short(_16592), _16593, _16594, _16595, _16596, _16597, _16598, _16599, i.world_normal, _16601, short(_16602), _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, short(_16613), _16614, _16615, _16616, _16617, _16618, _16619 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _970, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_970.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6150 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6150;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _970)\n{\n    return 1.0 + (3.0 * fast::clamp(_970.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _970, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6802 = (1.0 - _970.fa_rpa_tile.w) - _970.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6807 = _970.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6802 > 0.0005000000237487256526947021484375)\n    {\n        if (_6807)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _970.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _970, fa_env_smp, fa_probe_atlas) * _6802;\n            }\n        }\n        else\n        {\n            amb = _970.fa_ambient.xyz * _6802;\n        }\n    }\n    bool _6857 = _970.fa_rpa_tile.w > 0.0;\n    if (_6857)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _970.fa_rpa_tile.xy;\n            float param_4 = _970.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _970, fa_env_smp, fa_probe_atlas) * _970.fa_rpa_tile.w);\n        }\n    }\n    bool _6888 = _970.fa_rpb_tile.w > 0.0;\n    if (_6888)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _970.fa_rpb_tile.xy;\n            float param_7 = _970.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _970, fa_env_smp, fa_probe_atlas) * _970.fa_rpb_tile.w);\n        }\n    }\n    if ((_6807 || _6857) || _6888)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_970);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12386 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _12391 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _12396 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _12401 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _12404 = _12401.z < 0.5;\n    bool _12412;\n    if (!_12404)\n    {\n        _12412 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12412 = _12404;\n    }\n    if (_12412)\n    {\n        return float3(0.0);\n    }\n    float _12419 = fast::max(_12386.w, 9.9999997473787516355514526367188e-05);\n    float3 _12422 = _12391.xyz;\n    float3 _12426 = _12386.xyz;\n    float3 _12430 = (fa_world_pos - _12426) / float3(_12419);\n    float3 _12439 = fast::min(_12430 + float3(0.5), (_12422 - float3(0.5)) - _12430);\n    float _12448 = fast::min(_12439.x, fast::min(_12439.y, _12439.z));\n    if (!(_12448 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12463 = _12422 - float3(1.0);\n    float3 _12464 = fast::clamp(_12430, float3(0.0), _12463);\n    float3 _12472 = fast::min(floor(_12464), fast::max(_12422 - float3(2.0), float3(0.0)));\n    float3 _12476 = _12464 - _12472;\n    float3 _12487 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12419));\n    int _12492 = int(_12396.y + 0.5);\n    float _12497 = 0.3257350027561187744140625 * n.y;\n    float _12501 = 0.3257350027561187744140625 * n.z;\n    float _12505 = 0.3257350027561187744140625 * n.x;\n    float _12512 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12519 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12528 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12535 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12548 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12555 = 8 + int(_12401.w);\n    float _12582;\n    float _12595;\n    float _12609;\n    for (int k = 0; k < _12555; k++)\n    {\n        float _12568 = float(k & 1);\n        float _12572 = float((k >> 1) & 1);\n        float _12576 = float((k >> 2) & 1);\n        if (_12568 > 0.5)\n        {\n            _12582 = _12476.x;\n        }\n        else\n        {\n            _12582 = 1.0 - _12476.x;\n        }\n        if (_12572 > 0.5)\n        {\n            _12595 = _12476.y;\n        }\n        else\n        {\n            _12595 = 1.0 - _12476.y;\n        }\n        if (_12576 > 0.5)\n        {\n            _12609 = _12476.z;\n        }\n        else\n        {\n            _12609 = 1.0 - _12476.z;\n        }\n        float _12619 = (_12582 * _12595) * _12609;\n        if (!(_12619 > 0.0))\n        {\n            continue;\n        }\n        float3 _12632 = fast::min(_12472 + float3(_12568, _12572, _12576), _12463);\n        int _12652 = int(((_12396.x + _12632.x) + (_12391.x * (_12632.y + (_12391.y * _12632.z)))) + 0.5);\n        float2 _12666 = float2(float(_12652 % _12492) * 10.0, 1024.0 + (float(_12652 / _12492) * 11.0));\n        float2 param_4 = _12666 + float2(9.5, 10.5);\n        float4 _12674 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12677 = _12674.y < 0.5;\n        bool _12686;\n        if (!_12677)\n        {\n            _12686 = _12674.x > _12401.y;\n        }\n        else\n        {\n            _12686 = _12677;\n        }\n        if (_12686)\n        {\n            continue;\n        }\n        float3 _12698 = _12487 - (_12426 + (_12632 * _12419));\n        float _12701 = length(_12698);\n        float3 _12707 = _12698 / float3(fast::max(_12701, 9.9999997473787516355514526367188e-05));\n        float _12717 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12707, n) + 1.0) * 0.5);\n        float w = _12619 * (_12717 * _12717);\n        float3 param_5 = _12707;\n        float2 param_6 = (_12666 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12736 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12743 = _12701 / fast::max(_12396.z, 9.9999997473787516355514526367188e-05);\n        float _12746 = _12736.x;\n        if (_12743 > _12746)\n        {\n            float _12759 = fast::max(_12736.y - (_12746 * _12746), 0.0);\n            float _12764 = _12743 - _12746;\n            float _12773 = _12759 / fast::max(_12759 + (_12764 * _12764), 9.9999999600419720025001879548654e-13);\n            w *= ((_12773 * _12773) * _12773);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12666 + float2(0.5, 10.5);\n        float2 param_8 = _12666 + float2(1.5, 10.5);\n        float2 param_9 = _12666 + float2(2.5, 10.5);\n        float2 param_10 = _12666 + float2(3.5, 10.5);\n        float2 param_11 = _12666 + float2(4.5, 10.5);\n        float2 param_12 = _12666 + float2(5.5, 10.5);\n        float2 param_13 = _12666 + float2(6.5, 10.5);\n        float2 param_14 = _12666 + float2(7.5, 10.5);\n        float2 param_15 = _12666 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12497)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12501)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12505)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12512)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12519)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12528)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12535)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12548)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12448 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12897;\n    if (_970.fa_gi.z > 0.5)\n    {\n        _12897 = _12401.x;\n    }\n    else\n    {\n        _12897 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12396.w * _12897);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _12917 = _970.fa_stereo_px.x > 0.0;\n    bool _12925;\n    if (_12917)\n    {\n        _12925 = gl_FragCoord.x >= _970.fa_stereo_px.x;\n    }\n    else\n    {\n        _12925 = _12917;\n    }\n    float4 _12926;\n    if (_12925)\n    {\n        _12926 = _970.fa_camera_pos_r;\n    }\n    else\n    {\n        _12926 = _970.fa_camera_pos;\n    }\n    float3 _12938 = fast::normalize(_12926.xyz - fa_world_pos);\n    int _12943 = int(_970.fa_gi.x + 0.5);\n    int _12948 = int(_970.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12948) && (k < 8); k++)\n    {\n        int param = _12943 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12938;\n        float3 _12973 = fa_gi_grid(param, param_1, param_2, param_3, _970, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12978 = param_3 * left;\n        acc += (_12973 * _12978);\n        left -= _12978;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14291 = 1.0 - fa_pv_cover;\n    float left = _14291;\n    if ((_970.fa_gi.y > 0.5) && (_14291 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14306 = fa_gi_light(param, param_1, param_2, _970, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14306;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _970, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_970.fa_gi_px.x > 0.5)\n    {\n        float4 _14347 = float4(fa_world_pos, 1.0);\n        float2 _14366 = float2(dot(_970.fa_ct_vpx, _14347), dot(_970.fa_ct_vpy, _14347)) / float2(fast::max(dot(_970.fa_ct_vpw, _14347), 9.9999997473787516355514526367188e-05));\n        float _14375;\n        if (_970.fa_ct_a.y > 0.5)\n        {\n            _14375 = (_14366.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14375 = 0.5 - (_14366.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14366.x * 0.5) + 0.5, _14375) * _970.fa_ct_a.zw), int2(0), int2(_970.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_970.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _970.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _970, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_970.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _970, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_970.fa_cl_info.x) + int(_970.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _970, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _970)\n{\n    return li * ((_970.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8998;\n    if (fa_lm.z > 0.5)\n    {\n        _8998 = 0.0;\n    }\n    else\n    {\n        _8998 = (1.0 - fast::clamp(_970.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9014 = _970.fa_gi_px.y > 0.5;\n    if ((_8998 >= 1.0) && (!_9014))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _970) + 3;\n    float4 _9029 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _9044;\n    if (_9014)\n    {\n        _9044 = (int(_9029.y + 0.5) & (int(_970.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9044 = _9014;\n    }\n    if (_9044)\n    {\n        return 0.0;\n    }\n    bool _9049 = _8998 < 1.0;\n    bool _9055;\n    if (_9049)\n    {\n        _9055 = _9029.w > 0.5;\n    }\n    else\n    {\n        _9055 = _9049;\n    }\n    return _9055 ? _8998 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _970) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _970) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _970);\n    float3 _9317 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _9323;\n    if (fa_light_type(param_2, _970, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _9323 = fast::normalize(_9317);\n    }\n    else\n    {\n        _9323 = fast::normalize(_9317 - world_pos);\n    }\n    float3 _9338;\n    if (dot(gn, _9323) < 0.0)\n    {\n        _9338 = -gn;\n    }\n    else\n    {\n        _9338 = gn;\n    }\n    return _9338;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1157 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1170 = (c - (ru * hx)) - p;\n        float3 _1176 = ru * (2.0 * hx);\n        float _1182 = fast::max(dot(_1176, _1176), 9.9999999392252902907785028219223e-09);\n        float _1186 = dot(_1170, _1176);\n        float t = fast::clamp((-_1186) / _1182, 0.0, 1.0);\n        if (_1157)\n        {\n            float _1201 = dot(r, _1176);\n            float _1207 = _1182 - (_1201 * _1201);\n            if (abs(_1207) > (9.9999997473787516355514526367188e-06 * _1182))\n            {\n                t = fast::clamp(((dot(r, _1170) * _1201) - _1186) / _1207, 0.0, 1.0);\n            }\n        }\n        return (p + _1170) + (_1176 * t);\n    }\n    float3 q = p;\n    float _1239 = dot(r, axis);\n    bool _1247;\n    if (_1157)\n    {\n        _1247 = abs(_1239) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1247 = _1157;\n    }\n    if (_1247)\n    {\n        float _1257 = dot(c - p, axis) / _1239;\n        if (_1257 > 0.0)\n        {\n            q = p + (r * _1257);\n        }\n    }\n    float3 _1270 = q - c;\n    float2 xy = float2(dot(_1270, ru), dot(_1270, uu));\n    if (shape > 0.5)\n    {\n        float _1285 = length(xy);\n        if (_1285 > hx)\n        {\n            xy *= (hx / _1285);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _843 = abs(d);\n    float _845 = _843.x;\n    float _847 = _843.y;\n    bool _848 = _845 >= _847;\n    bool _856;\n    if (_848)\n    {\n        _856 = _845 >= _843.z;\n    }\n    else\n    {\n        _856 = _848;\n    }\n    int _857;\n    if (_856)\n    {\n        _857 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _870;\n        if (_847 >= _843.z)\n        {\n            _870 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _870 = (d.z > 0.0) ? 4 : 5;\n        }\n        _857 = _870;\n    }\n    return _857;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1076 = dot(d, right);\n    float _1080 = dot(d, up);\n    float _1091;\n    if (((_1076 * _1076) + (_1080 * _1080)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1091 = precise::atan2(_1080, _1076) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1091 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1091 - floor(_1091)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1323 = fa_light_base(param, _970);\n    bool _1327 = _970.fa_ambient.w > 4.5;\n    int param_1 = _1323;\n    float4 _1331 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1323 + 1;\n    float4 _1336 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1339 = _1336.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1349 = _1327 && (_1339 > 2.5);\n    fa_light_is_area = _1349;\n    bool _1351 = _1339 < 0.5;\n    float3 l;\n    if (_1351)\n    {\n        l = fast::normalize(_1331.xyz);\n        if (_1327)\n        {\n            int param_3 = _1323 + 6;\n            float4 _1365 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1365.z > 0.5)\n            {\n                int param_4 = _1323 + 4;\n                float4 _1375 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1323 + 5;\n                float4 _1380 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1365.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1375.xyz) * _1375.w, (-dot(world_pos, _1380.xyz)) * _1380.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1410 = _1331.xyz;\n        float3 _1412 = _1410 - world_pos;\n        float3 to_light = _1412;\n        float _1415 = length(_1412);\n        float reach = _1415;\n        bool front = true;\n        if (_1349)\n        {\n            int param_8 = _1323 + 7;\n            reach = fast::max(_1415 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1323 + 4;\n            float4 _1439 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1323 + 5;\n            float4 _1444 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1323 + 6;\n            float4 _1449 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1450 = _1449.w;\n            int param_12 = _1323 + 2;\n            float3 _1457 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1459 = _1450 > 1.5;\n            bool _1467;\n            if (!_1459)\n            {\n                _1467 = dot(_1457, to_light) < 0.0;\n            }\n            else\n            {\n                _1467 = _1459;\n            }\n            front = _1467;\n            float3 r = float3(0.0);\n            bool _1473 = _970.fa_stereo_px.x > 0.0;\n            bool _1484;\n            if (_1473)\n            {\n                _1484 = gl_FragCoord.x >= _970.fa_stereo_px.x;\n            }\n            else\n            {\n                _1484 = _1473;\n            }\n            float4 _1485;\n            if (_1484)\n            {\n                _1485 = _970.fa_camera_pos_r;\n            }\n            else\n            {\n                _1485 = _970.fa_camera_pos;\n            }\n            float3 _1498 = _1485.xyz - world_pos;\n            bool _1502 = dot(n, n) > 0.5;\n            bool _1510;\n            if (_1502)\n            {\n                _1510 = dot(_1498, _1498) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1510 = _1502;\n            }\n            if (_1510)\n            {\n                r = reflect(-fast::normalize(_1498), fast::normalize(n));\n            }\n            float3 param_13 = _1410;\n            float3 param_14 = _1457;\n            float3 param_15 = _1439.xyz;\n            float3 param_16 = _1444.xyz;\n            float param_17 = _1439.w;\n            float param_18 = _1444.w;\n            float param_19 = _1450;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1546 = length(to_light);\n        dist = _1546;\n        l = to_light / float3(fast::max(_1546, 9.9999997473787516355514526367188e-05));\n        float _1560 = reach / fast::max(_1331.w, 0.001000000047497451305389404296875);\n        float _1566 = fast::clamp(1.0 - (_1560 * _1560), 0.0, 1.0);\n        float _1568;\n        if (front)\n        {\n            _1568 = _1566 * _1566;\n        }\n        else\n        {\n            _1568 = 0.0;\n        }\n        atten = _1568;\n        bool _1579 = _1339 < 2.5;\n        if ((_1339 > 1.5) && _1579)\n        {\n            int param_22 = _1323 + 2;\n            float4 _1587 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1597 = _1587.w;\n            int param_23 = _1323 + 3;\n            float4 _1602 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1603 = _1602.x;\n            float cos_inner = _1603;\n            if (_1603 > 1.5)\n            {\n                cos_inner = mix(_1597, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1597, cos_inner, dot(-l, fast::normalize(_1587.xyz)));\n        }\n        if (_1327 && (_1339 < 1.5))\n        {\n            int param_24 = _1323 + 6;\n            float4 _1627 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1627.z > 0.5)\n            {\n                float3 _1635 = -to_light;\n                int param_25 = _1323 + 4;\n                int param_26 = _1323 + 5;\n                float3 _1649 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1653 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1662 = float3(dot(_1635, _1649), dot(_1635, _1653), dot(_1635, cross(_1649, _1653)));\n                float3 param_27 = _1662;\n                int _1666 = fa_cube_face(param_27);\n                int param_28 = _1666;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1693 = float2(dot(_1662, cross(param_29, param_30)), dot(_1662, param_30)) / float2(fast::max(dot(_1662, param_29), 9.9999997473787516355514526367188e-05));\n                int _1697 = _1666 / 3;\n                float2 param_31 = _1627.xy + (float2(float(_1666 - (_1697 * 3)), float(_1697)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1693.x), 0.5 - (0.5 * _1693.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1323 + 7;\n            float4 _1727 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1727.z > 0.5)\n            {\n                int param_34 = _1323 + 2;\n                int param_35 = _1323 + 4;\n                int param_36 = _1323 + 5;\n                float2 param_37 = _1727.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1327 && _1579)\n            {\n                int param_42 = _1323 + 6;\n                float4 _1774 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1323 + 7;\n                float4 _1779 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1782 = _1774.z > 0.5;\n                bool _1789;\n                if (!_1782)\n                {\n                    _1789 = _1779.z > 0.5;\n                }\n                else\n                {\n                    _1789 = _1782;\n                }\n                if (_1789)\n                {\n                    int param_44 = _1323 + 2;\n                    float4 _1796 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1800 = fast::normalize(_1796.xyz);\n                    int param_45 = _1323 + 4;\n                    float4 _1805 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1323 + 5;\n                    float4 _1810 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1782)\n                    {\n                        float3 _1818 = -to_light;\n                        float _1825 = _1796.w;\n                        float _1841 = 0.5 / fast::max(dot(_1818, _1800) * (sqrt(fast::max(1.0 - (_1825 * _1825), 0.0)) / fast::max(_1825, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1774.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1818, _1805.xyz) * _1841), 0.5 - (dot(_1818, _1810.xyz) * _1841));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1779.z > 0.5)\n                    {\n                        float2 param_49 = _1779.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1800;\n                        float3 param_52 = _1805.xyz;\n                        float3 param_53 = _1810.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16580 = _1336.xyz * atten;\n    if (_1327)\n    {\n        _16580 *= fa_light_tint;\n    }\n    int _1910;\n    if (_1351)\n    {\n        _1910 = 0;\n    }\n    else\n    {\n        _1910 = ((_1339 > 1.5) && (_1339 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _16580, atten, 1.0, dist, _1910 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2666)\n{\n    float _2654;\n    if (i == 0)\n    {\n        _2654 = _2666.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2672;\n        if (i == 1)\n        {\n            _2672 = _2666.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2680;\n            if (i == 2)\n            {\n                _2680 = _2666.fa_shadow_split.z;\n            }\n            else\n            {\n                _2680 = _2666.fa_shadow_split.w;\n            }\n            _2672 = _2680;\n        }\n        _2654 = _2672;\n    }\n    return _2654;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2666)\n{\n    int param = (int(_2666.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2666)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3122 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2666);\n    int _3125 = entry & 3;\n    float _3128;\n    if (_3125 == 0)\n    {\n        _3128 = _3122.x;\n    }\n    else\n    {\n        float _3136;\n        if (_3125 == 1)\n        {\n            _3136 = _3122.y;\n        }\n        else\n        {\n            float _3144;\n            if (_3125 == 2)\n            {\n                _3144 = _3122.z;\n            }\n            else\n            {\n                _3144 = _3122.w;\n            }\n            _3136 = _3144;\n        }\n        _3128 = _3136;\n    }\n    return _3128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2666)\n{\n    float _3171 = 0.125 * exp2(float(level0));\n    float _3177 = exp2(float(got - level0));\n    float _3200 = _3171 * _3177;\n    return float4(_2666.fa_vsm_win[got].xy + (floor((page + floor(((_2666.fa_vsm_win[level0].xy - _2666.fa_vsm_win[got].xy) / float2(_3171)) + float2(0.5))) / float2(_3177)) * _3200), _3200, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2666)\n{\n    float _3219 = 0.125 * exp2(float(level0));\n    float2 _3228 = floor((at - _2666.fa_vsm_win[level0].xy) / float2(_3219));\n    float _3230 = _3228.x;\n    bool _3231 = _3230 < 0.0;\n    bool _3238;\n    if (!_3231)\n    {\n        _3238 = _3228.y < 0.0;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    bool _3245;\n    if (!_3238)\n    {\n        _3245 = _3230 >= 64.0;\n    }\n    else\n    {\n        _3245 = _3238;\n    }\n    bool _3252;\n    if (!_3245)\n    {\n        _3252 = _3228.y >= 64.0;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3268 = (int2(_2666.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3228)) & int2(63);\n    int param = level0;\n    int param_1 = (_3268.y * 64) + _3268.x;\n    float _3280 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2666);\n    if (_3280 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3292 = (int(_3280 + 0.5) >> 14) & 15;\n    if (_3292 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3292;\n        float2 param_4 = _3228;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2666).xyz, _3280);\n    }\n    return float4(_2666.fa_vsm_win[level0].xy + (_3228 * _3219), _3219, _3280);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2666)\n{\n    int _3329 = int(found.w + 0.5);\n    int _3337 = (_3329 & 16383) - 1;\n    int _3343 = int(_2666.fa_vsm_az.w + 0.5);\n    float _3347 = found.z * 0.0078125;\n    float _3352;\n    if (_2666.fa_shadow_bias.y > 0.0)\n    {\n        _3352 = _2666.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3352 = found.z * 0.01171875;\n    }\n    float _3365 = _3352 * b.z;\n    int _3391 = _3337 / _3343;\n    float2 _3402 = float2(float(_3337 - (_3391 * _3343)), float(_3391)) * 136.0;\n    uv = ((_3402 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3365)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2666.fa_vsm_atlas.xy;\n    rect = float4((_3402 + float2(0.5)) / _2666.fa_vsm_atlas.xy, (_3402 + float2(135.5)) / _2666.fa_vsm_atlas.xy);\n    float _3436 = fast::max(_2666.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3441;\n    if (_2666.fa_shadow_bias.x > 0.0)\n    {\n        _3441 = _2666.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3441 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3365)) - _2666.fa_vsm_ax.w) * _2666.fa_vsm_ay.w, 0.0, 1.0) - ((_3441 * (1.0 + (0.5 * b.w))) / _3436), _3347, _3436, ((_3347 * fast::min(b.w, 3.0)) * 0.5) / _3436);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return (_3329 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2666)\n{\n    float _2969 = fast::max(_2666.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2974 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2980 = sqrt(1.0 - (_2974 * _2974));\n    float _2988 = fast::min(_2980 / fast::max(_2974, 0.20000000298023223876953125), 4.0);\n    float _2993;\n    if (_2666.fa_shadow_bias.y > 0.0)\n    {\n        _2993 = _2666.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2993 = 1.5 * _2666.fa_shadow_info[ci].x;\n    }\n    float4 _3018 = _2666.fa_shadow_mat[ci] * float4(world + (n * (_2993 * _2980)), 1.0);\n    rect = _2666.fa_shadow_rect[ci];\n    uv = _3018.xy;\n    z = float4(0.0);\n    float _3026 = _3018.x;\n    bool _3029 = _3026 < rect.x;\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3026 > rect.z;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3018.y < rect.y;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3018.y > rect.w;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3063;\n    if (!_3056)\n    {\n        _3063 = _3018.z > 1.0;\n    }\n    else\n    {\n        _3063 = _3056;\n    }\n    if (_3063)\n    {\n        return false;\n    }\n    float _3072;\n    if (_2666.fa_shadow_bias.x > 0.0)\n    {\n        _3072 = _2666.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3072 = 1.5 * _2666.fa_shadow_info[ci].x;\n    }\n    z = float4(_3018.z - ((_3072 * (1.0 + (0.5 * _2988))) / _2969), _2666.fa_shadow_info[ci].x, _2969, ((_2666.fa_shadow_info[ci].x * fast::min(_2988, 3.0)) * 0.5) / _2969);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2713 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2717;\n    if (conv.x < 0.5)\n    {\n        _2717 = _2713;\n    }\n    else\n    {\n        _2717 = (conv.y * conv.z) / (conv.z - (_2713 * (conv.z - conv.y)));\n    }\n    return _2717;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _970, thread float4& gl_FragCoord)\n{\n    float _2615;\n    if (gl_FragCoord.x >= _970.fa_stereo_px.x)\n    {\n        _2615 = _970.fa_stereo_px.x;\n    }\n    else\n    {\n        _2615 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2615, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _970, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2763 = fa_shadow_noise(_970, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2769 = float2(cos(_2763), sin(_2763));\n    float2 dir = _2769;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2778;\n        if (k < 0.0)\n        {\n            _2778 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2778 = k;\n        }\n        float _2800 = fast::clamp((_2778 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2818 = sqrt((float(i) + 0.5) * 0.0625) * _2800;\n            float2 param_3 = uv + (dir * (_2666.fa_shadow_bias.zw * _2818));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2832 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2832 < (zr - (_2818 * plane)))\n            {\n                sum += _2832;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2860 = sum / cnt;\n        float _2870;\n        if (k < 0.0)\n        {\n            _2870 = (-k) / fast::max(_2860, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2870 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2860, 0.0) * unit) * _2870) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2769;\n    }\n    float lit = 0.0;\n    int _2904 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2904; i_1++)\n    {\n        float _2923 = sqrt((float(i_1) + 0.5) / float(_2904)) * radius;\n        float2 param_7 = uv + (dir * (_2666.fa_shadow_bias.zw * _2923));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2923 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2904);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_shadow_tex)\n{\n    if (_970.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4425 = int(_2666.fa_shadow_cfg.x + 0.5);\n    if (_4425 < 1)\n    {\n        return 1.0;\n    }\n    bool _4434 = _2666.fa_shadow_lcfg.y > 0.5;\n    float _4444 = dot(world - _2666.fa_shadow_eye.xyz, _2666.fa_shadow_fwd.xyz);\n    float _4447;\n    if (_4434)\n    {\n        _4447 = _2666.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4425 - 1;\n        _4447 = fa_shadow_split_at(param, _2666);\n    }\n    if (_4444 > _4447)\n    {\n        return 1.0;\n    }\n    int _4469 = int(_2666.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4434)\n    {\n        int _4486 = int(_2666.fa_vsm_sel.w + 0.5);\n        float _4501 = log2(fast::max(((_2666.fa_vsm_sel.x * _4444) + _2666.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2666.fa_vsm_sel.z;\n        int _4506 = clamp(int(floor(_4501)), 0, _4486);\n        own = _4506;\n        if (((_2666.fa_shadow_cfg.y > 0.0) && (_4501 > 0.0)) && (_4506 < _4486))\n        {\n            t = fast::clamp((fract(_4501) - (1.0 - _2666.fa_shadow_cfg.y)) / _2666.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4531 = (_4469 == 2) && (own < _4486);\n        wide = _4531;\n        int _4533;\n        if (_4531)\n        {\n            _4533 = min((own + 2), _4486);\n        }\n        else\n        {\n            _4533 = own;\n        }\n        m = _4533;\n        end = _4486 + 1;\n        tries = _4486 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4549 = _4425 > 1;\n        bool _4556;\n        if (_4549)\n        {\n            _4556 = _4444 > _2666.fa_shadow_split.x;\n        }\n        else\n        {\n            _4556 = _4549;\n        }\n        if (_4556)\n        {\n            m = 1;\n        }\n        bool _4560 = _4425 > 2;\n        bool _4567;\n        if (_4560)\n        {\n            _4567 = _4444 > _2666.fa_shadow_split.y;\n        }\n        else\n        {\n            _4567 = _4560;\n        }\n        if (_4567)\n        {\n            m = 2;\n        }\n        bool _4571 = _4425 > 3;\n        bool _4578;\n        if (_4571)\n        {\n            _4578 = _4444 > _2666.fa_shadow_split.z;\n        }\n        else\n        {\n            _4578 = _4571;\n        }\n        if (_4578)\n        {\n            m = 3;\n        }\n        int _4582 = min(_4425, 4);\n        end = _4582;\n        tries = _4582;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4434)\n    {\n        pa = float4(dot(world, _2666.fa_vsm_ax.xyz), dot(world, _2666.fa_vsm_ay.xyz), dot(n, _2666.fa_vsm_ax.xyz), dot(n, _2666.fa_vsm_ay.xyz));\n        float _4618 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4624 = sqrt(1.0 - (_4618 * _4618));\n        pb = float4(dot(world, _2666.fa_vsm_az.xyz), dot(n, _2666.fa_vsm_az.xyz), _4624, fast::min(_4624 / fast::max(_4618, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4717;\n    int _4788;\n    float _4816;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4434)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4671 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2666);\n            float _4673 = _4671.w;\n            bool _4674 = _4673 >= 0.0;\n            has = _4674;\n            none = (_4673 > (-1.5)) && (!_4674);\n            if (_4674)\n            {\n                float4 param_3 = _4671;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4694 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2666);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4694;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4710 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2666);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4710;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4717 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4717 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4469;\n            float param_25 = _2666.fa_shadow_cfg.w;\n            float param_26 = _4717;\n            float _4759 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _970, fa_shadow_smp, gl_FragCoord, _2666, fa_shadow_tex);\n            v = _4759;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4788 = end;\n            }\n            else\n            {\n                _4788 = m + 1;\n            }\n            m = _4788;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4434)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2666.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4816 = fa_shadow_split_at(param_27, _2666);\n                }\n                else\n                {\n                    _4816 = _2666.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4835 = _2666.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2666) - _4816, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4444 - (fa_shadow_split_at(param_29, _2666) - _4835)) / _4835, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4434)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4434)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4884 = fast::max(_2666.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2666.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4444 - (_2666.fa_shadow_split.x - _4884)) / _4884, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4905;\n        if ((found + 1) < _4425)\n        {\n            _4905 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4905 = 1.0;\n        }\n        s = mix(s, _4905, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5095 = _970.fa_ct_b.y > 0.5;\n    bool _5101;\n    if (_5095)\n    {\n        _5101 = _970.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5101 = _5095;\n    }\n    if (_5101)\n    {\n        float _5115 = dot(_970.fa_ct_fwd.xyz, fa_world_pos) + _970.fa_ct_fwd.w;\n        float4 _5123 = float4(fa_world_pos, 1.0);\n        float _5129 = dot(_970.fa_ct_vpw, _5123);\n        if (_5129 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5148 = float2(dot(_970.fa_ct_vpx, _5123), dot(_970.fa_ct_vpy, _5123)) / float2(_5129);\n            float _5153 = (_5148.x * 0.5) + 0.5;\n            float _5157;\n            if (_970.fa_ct_a.y > 0.5)\n            {\n                _5157 = (_5148.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5157 = 0.5 - (_5148.y * 0.5);\n            }\n            bool _5173 = _5153 >= 0.0;\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5153 < 1.0;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5157 >= 0.0;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5157 < 1.0;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            if (_5191)\n            {\n                int2 _5207 = clamp(int2(float2(_5153, _5157) * _970.fa_ct_a.zw), int2(0), int2(_970.fa_ct_a.zw) - int2(1));\n                float4 _5215 = fa_screen_tex.read(uint2(_5207), 0);\n                bool _5218 = _5215.w > 0.5;\n                bool _5234;\n                if (_5218)\n                {\n                    _5234 = abs(_5115 - _5215.x) <= (((0.00200000009499490261077880859375 * _5115) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5234 = _5218;\n                }\n                if (_5234)\n                {\n                    rt_hit = true;\n                    rt_vis = _5215.y;\n                    if (_970.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5254 = fa_screen_tex.read(uint2((_5207 + int2(int(_970.fa_ct_a.z), 0))), 0);\n                        float _5255 = _5254.x;\n                        if (_5255 < 16777214.0)\n                        {\n                            float param = _5255;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5268 = _970.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5268)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5281 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _970, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2666, fa_shadow_tex);\n        sun = _5281;\n    }\n    if (rt_hit)\n    {\n        float _5286;\n        if (_5268)\n        {\n            _5286 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5286 = rt_vis;\n        }\n        return _5286;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5304 = clamp(p, int2(0), size - int2(1));\n    float4 _5311 = fa_screen_tex.read(uint2(_5304), 0);\n    bool _5314 = _5311.w > 0.5;\n    bool _5324;\n    if (_5314)\n    {\n        _5324 = abs(d - _5311.x) <= tol;\n    }\n    else\n    {\n        _5324 = _5314;\n    }\n    if (_5324)\n    {\n        best = fast::min(best, mod(floor(_5311.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5304;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2666)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3500 = int(face.y + 0.5);\n    int _3511 = 32 >> _3500;\n    int _3514 = 32 >> ((want < _3500) ? _3500 : want);\n    int n = _3514;\n    float2 _3526 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3538 = int2(fast::clamp(floor(_3526 * float(_3514)), float2(0.0), float2(float(_3514 - 1))));\n    int2 page = _3538;\n    int _3556 = (((((_3511 * _3511) - (_3514 * _3514)) * 4) / 3) + (_3538.y * _3514)) + _3538.x;\n    int param = int(face.x + 0.5) + (_3556 >> 2);\n    float4 _3566 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3569 = _3556 & 3;\n    float _3573;\n    if (_3569 == 0)\n    {\n        _3573 = _3566.x;\n    }\n    else\n    {\n        float _3581;\n        if (_3569 == 1)\n        {\n            _3581 = _3566.y;\n        }\n        else\n        {\n            float _3589;\n            if (_3569 == 2)\n            {\n                _3589 = _3566.z;\n            }\n            else\n            {\n                _3589 = _3566.w;\n            }\n            _3581 = _3589;\n        }\n        _3573 = _3581;\n    }\n    if (_3573 < 0.5)\n    {\n        return -1;\n    }\n    int _3608 = int(_3573 + 0.5);\n    int _3612 = (_3608 >> 14) & 15;\n    int _3614 = 32 >> _3612;\n    n = _3614;\n    float _3617 = float(_3614);\n    page = int2(fast::clamp(floor(_3526 * _3617), float2(0.0), float2(float(_3614 - 1))));\n    int _3629 = (_3608 & 16383) - 1;\n    int _3634 = int(_2666.fa_vsm_az.w + 0.5);\n    float _3645 = ((2.0 * face.z) * q.z) / (_3617 * 128.0);\n    float _3650;\n    if (biases.y > 0.0)\n    {\n        _3650 = biases.y;\n    }\n    else\n    {\n        _3650 = 1.5 * _3645;\n    }\n    float3 _3664 = q + (dq * _3650);\n    float _3672 = _3664.z;\n    int _3692 = _3629 / _3634;\n    float2 _3702 = float2(float(_3629 - (_3692 * _3634)), float(_3692)) * 136.0;\n    uv = ((_3702 + float2(4.0)) + fast::clamp(((((_3664.xy / float2((2.0 * face.z) * fast::max(_3672, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2666.fa_vsm_atlas.xy;\n    rect = float4((_3702 + float2(0.5)) / _2666.fa_vsm_atlas.xy, (_3702 + float2(135.5)) / _2666.fa_vsm_atlas.xy);\n    float _3732;\n    if (biases.x > 0.0)\n    {\n        _3732 = biases.x;\n    }\n    else\n    {\n        _3732 = 1.5 * _3645;\n    }\n    z = float4(_3672 - (_3732 * (1.0 + (0.5 * biases.z))), _3645, (_3645 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3608 >> 18);\n    return _3612;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_shadow_tex)\n{\n    bool _3766 = _970.fa_pbr.z < 0.5;\n    bool _3773;\n    if (!_3766)\n    {\n        _3773 = _2666.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3773 = _3766;\n    }\n    if (_3773)\n    {\n        return 1.0;\n    }\n    int param = (int(_2666.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3786 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3787 = _3786.x;\n    if (_3787 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3796 = int(_3787 + 0.5);\n    int param_1 = _3796;\n    float4 _3800 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3796 + 1;\n    float4 _3805 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3808 = _3800.y;\n    if (_3808 > 0.0)\n    {\n        float _3825 = 1.0 - smoothstep(0.75 * _3808, _3808, length(world - _2666.fa_shadow_eye.xyz));\n        fade = _3825;\n        if (_3825 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3833 = _3800.x;\n    bool _3834 = _3833 > 2.5;\n    int face = 0;\n    bool _3838 = _3833 > 3.5;\n    bool _3850;\n    if (!_3838)\n    {\n        bool _3843 = !_3834;\n        bool _3849;\n        if (_3843)\n        {\n            _3849 = _3833 > 1.5;\n        }\n        else\n        {\n            _3849 = _3843;\n        }\n        _3850 = _3849;\n    }\n    else\n    {\n        _3850 = _3838;\n    }\n    if (_3850)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3864 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3870 = sqrt(1.0 - (_3864 * _3864));\n    int _3875 = int(_3800.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3834)\n    {\n        int param_4 = _3796 + 2;\n        float4 _3894 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3796 + 3) + face;\n        float4 _3901 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3901.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3912 = world - lpos;\n        float3 axis;\n        if (_3838)\n        {\n            int param_6 = face;\n            float3 param_7 = _3912;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3870;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3796 + 4;\n            float3 _3942 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3796 + 5;\n            float3 _3948 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3796 + 6;\n            float3 _3954 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3912, _3942), dot(_3912, _3948), dot(_3912, _3954));\n            float3 _3974 = float3(dot(n, _3942), dot(n, _3948), dot(n, _3954));\n            axis = _3974;\n            dq = _3974 * _3870;\n        }\n        planes = _3894.xy;\n        bool _3984 = q.z < _3894.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = q.z > planes.y;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4006;\n        if (!_3993)\n        {\n            _4006 = abs(q.x) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4006 = _3993;\n        }\n        bool _4019;\n        if (!_4006)\n        {\n            _4019 = abs(q.y) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4019 = _4006;\n        }\n        if (_4019)\n        {\n            return 1.0;\n        }\n        float _4026 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3805.xy, fast::min(sqrt(1.0 - (_4026 * _4026)) / fast::max(abs(dot(n, _3912)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3901.xy, _3894.w, 0.0);\n        int _4099 = clamp(int(floor(log2(fast::max(fast::max((_2666.fa_vsm_sel.x * dot(world - _2666.fa_shadow_eye.xyz, _2666.fa_shadow_fwd.xyz)) + _2666.fa_vsm_sel.y, 0.0) / fast::max(_3894.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3805.z)), int(_3901.z + 0.5), 5);\n        own = _4099;\n        bool _4104 = (_3875 == 2) && (_4099 < 5);\n        wide = _4104;\n        tries = _4104 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4113 = (_3796 + 2) + (face * 6);\n        int param_15 = _4113;\n        int param_16 = _4113 + 1;\n        int param_17 = _4113 + 3;\n        float4 _4127 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4113 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4113 + 5;\n        float4 _4136 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4148 = _4136.x * fast::max(dot(_4127, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4165 = fast::clamp(dot(n, _4127.xyz), -1.0, 1.0);\n        float _4184 = fast::min(sqrt(1.0 - (_4165 * _4165)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4127, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4187 = _3805.y;\n        float _4189;\n        if (_4187 > 0.0)\n        {\n            _4189 = _4187;\n        }\n        else\n        {\n            _4189 = 1.5 * _4148;\n        }\n        float4 _4209 = float4(world + (n * (_4189 * _3870)), 1.0);\n        float _4213 = dot(_4127, _4209);\n        if (_4213 < _4136.y)\n        {\n            return 1.0;\n        }\n        float2 _4230 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4209), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4209)) / float2(_4213);\n        uv = _4230;\n        bool _4235 = _4230.x < rect.x;\n        bool _4244;\n        if (!_4235)\n        {\n            _4244 = uv.x > rect.z;\n        }\n        else\n        {\n            _4244 = _4235;\n        }\n        bool _4253;\n        if (!_4244)\n        {\n            _4253 = uv.y < rect.y;\n        }\n        else\n        {\n            _4253 = _4244;\n        }\n        bool _4262;\n        if (!_4253)\n        {\n            _4262 = uv.y > rect.w;\n        }\n        else\n        {\n            _4262 = _4253;\n        }\n        if (_4262)\n        {\n            return 1.0;\n        }\n        float _4268 = _3805.x;\n        float _4270;\n        if (_4268 > 0.0)\n        {\n            _4270 = _4268;\n        }\n        else\n        {\n            _4270 = 1.5 * _4148;\n        }\n        z = float4(_4213 - (_4270 * (1.0 + (0.5 * _4184))), _4148, (_4148 * fast::min(_4184, 3.0)) * 0.5, 0.0);\n        planes = _4136.yz;\n    }\n    float s = -1.0;\n    int _4310;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4342;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3834)\n        {\n            if (wide)\n            {\n                _4310 = min((own + 2), 5);\n            }\n            else\n            {\n                _4310 = own;\n            }\n            int param_20 = _4310;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4331 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2666);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4331;\n            if (_4331 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4342 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4342 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3875;\n        float param_37 = _3800.w;\n        float param_38 = _4342;\n        float _4385 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _970, fa_shadow_smp, gl_FragCoord, _2666, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4385 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4385;\n        if (_3834)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4405;\n    if (s < 0.0)\n    {\n        _4405 = 1.0;\n    }\n    else\n    {\n        _4405 = mix(1.0, s, fade);\n    }\n    return _4405;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5687 = _970.fa_ct_b.w > 0.5;\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = _970.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = _2666.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    if (_5699)\n    {\n        int param = (int(_2666.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5711 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5712 = _5711.z;\n        if (_5712 > 0.5)\n        {\n            traced = true;\n            float _5725 = dot(_970.fa_ct_fwd.xyz, world) + _970.fa_ct_fwd.w;\n            float _5731 = ((0.00200000009499490261077880859375 * _5725) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5737 = float4(world, 1.0);\n            float _5742 = dot(_970.fa_ct_vpw, _5737);\n            if (_5742 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5759 = float2(dot(_970.fa_ct_vpx, _5737), dot(_970.fa_ct_vpy, _5737)) / float2(_5742);\n                float _5764 = (_5759.x * 0.5) + 0.5;\n                float _5768;\n                if (_970.fa_ct_a.y > 0.5)\n                {\n                    _5768 = (_5759.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5768 = 0.5 - (_5759.y * 0.5);\n                }\n                bool _5784 = _5764 >= 0.0;\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5764 < 1.0;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5768 >= 0.0;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5768 < 1.0;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                if (_5802)\n                {\n                    int2 _5809 = int2(_970.fa_ct_a.zw);\n                    int2 _5820 = clamp(int2(float2(_5764, _5768) * _970.fa_ct_a.zw), int2(0), _5809 - int2(1));\n                    bool _5823 = _5712 < 1.5;\n                    float _5824;\n                    if (_5823)\n                    {\n                        _5824 = 1.0;\n                    }\n                    else\n                    {\n                        _5824 = (_5712 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5838 = fa_screen_tex.read(uint2(_5820), 0);\n                    bool _5841 = _5838.w > 0.5;\n                    bool _5851;\n                    if (_5841)\n                    {\n                        _5851 = abs(_5725 - _5838.x) <= _5731;\n                    }\n                    else\n                    {\n                        _5851 = _5841;\n                    }\n                    if (_5851)\n                    {\n                        best = mod(floor(_5838.z / _5824), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5820;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5820 + int2(-1);\n                        int2 param_2 = _5809;\n                        float param_3 = _5725;\n                        float param_4 = _5731;\n                        float param_5 = _5824;\n                        float param_6 = best;\n                        float _5876 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5876;\n                        int2 param_7 = _5820 + int2(0, -1);\n                        int2 param_8 = _5809;\n                        float param_9 = _5725;\n                        float param_10 = _5731;\n                        float param_11 = _5824;\n                        float param_12 = _5876;\n                        float _5890 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5890;\n                        int2 param_13 = _5820 + int2(1, -1);\n                        int2 param_14 = _5809;\n                        float param_15 = _5725;\n                        float param_16 = _5731;\n                        float param_17 = _5824;\n                        float param_18 = _5890;\n                        float _5904 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5904;\n                        int2 param_19 = _5820 + int2(-1, 0);\n                        int2 param_20 = _5809;\n                        float param_21 = _5725;\n                        float param_22 = _5731;\n                        float param_23 = _5824;\n                        float param_24 = _5904;\n                        float _5918 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5918;\n                        int2 param_25 = _5820 + int2(1, 0);\n                        int2 param_26 = _5809;\n                        float param_27 = _5725;\n                        float param_28 = _5731;\n                        float param_29 = _5824;\n                        float param_30 = _5918;\n                        float _5932 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5932;\n                        int2 param_31 = _5820 + int2(-1, 1);\n                        int2 param_32 = _5809;\n                        float param_33 = _5725;\n                        float param_34 = _5731;\n                        float param_35 = _5824;\n                        float param_36 = _5932;\n                        float _5946 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5946;\n                        int2 param_37 = _5820 + int2(0, 1);\n                        int2 param_38 = _5809;\n                        float param_39 = _5725;\n                        float param_40 = _5731;\n                        float param_41 = _5824;\n                        float param_42 = _5946;\n                        float _5960 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5960;\n                        int2 param_43 = _5820 + int2(1);\n                        int2 param_44 = _5809;\n                        float param_45 = _5725;\n                        float param_46 = _5731;\n                        float param_47 = _5824;\n                        float param_48 = _5960;\n                        float _5974 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5974;\n                    }\n                    if ((_970.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5993 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5809.x, 0))), 0);\n                        float _5997;\n                        if (_5823)\n                        {\n                            _5997 = _5993.y;\n                        }\n                        else\n                        {\n                            float _6005;\n                            if (_5712 < 2.5)\n                            {\n                                _6005 = _5993.z;\n                            }\n                            else\n                            {\n                                _6005 = _5993.w;\n                            }\n                            _5997 = _6005;\n                        }\n                        if (_5997 < 16777214.0)\n                        {\n                            float param_49 = _5997;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6024 = !traced;\n    bool _6031;\n    if (!_6024)\n    {\n        _6031 = _970.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6031 = _6024;\n    }\n    if (_6031)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6044 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _970, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2666, fa_shadow_tex);\n        m = _6044;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_screen_tex)\n{\n    bool _8175 = _970.fa_ct_a.x < 0.5;\n    bool _8182;\n    if (!_8175)\n    {\n        _8182 = _2666.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8182 = _8175;\n    }\n    if (_8182)\n    {\n        return 1.0;\n    }\n    int param = (int(_2666.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8195 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _8196 = _8195.y;\n    float len = _8196;\n    if (_8196 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8206 = _970.fa_stereo_px.x > 0.0;\n    bool _8214;\n    if (_8206)\n    {\n        _8214 = gl_FragCoord.x >= _970.fa_stereo_px.x;\n    }\n    else\n    {\n        _8214 = _8206;\n    }\n    float4 _8215;\n    if (_8214)\n    {\n        _8215 = _970.fa_camera_pos_r;\n    }\n    else\n    {\n        _8215 = _970.fa_camera_pos;\n    }\n    float _8226 = length(world - _8215.xyz);\n    float _8235 = 1.0 - smoothstep(0.5 * _970.fa_ct_b.x, _970.fa_ct_b.x, _8226);\n    if (_8235 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8241 = len;\n    float _8244 = fast::min(_8241, 0.89999997615814208984375 * dist);\n    len = _8244;\n    float _8249 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8226);\n    float _8254 = _8249 + (0.5 * _8244);\n    float3 _8260 = world + (gn * _8249);\n    float _8262 = fa_shadow_noise(_970, gl_FragCoord);\n    float occ = 0.0;\n    float _8323;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8277 = (float(k) + _8262) * 0.083333335816860198974609375;\n        float3 _8285 = _8260 + (l * (_8277 * len));\n        float4 _8291 = float4(_8285, 1.0);\n        float _8296 = dot(_970.fa_ct_vpw, _8291);\n        if (_8296 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8314 = float2(dot(_970.fa_ct_vpx, _8291), dot(_970.fa_ct_vpy, _8291)) / float2(_8296);\n        float _8318 = _8314.x * 0.5;\n        float _8319 = _8318 + 0.5;\n        if (_970.fa_ct_a.y > 0.5)\n        {\n            _8323 = (_8314.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8323 = 0.5 - (_8314.y * 0.5);\n        }\n        bool _8339 = _8319 < 0.0;\n        bool _8346;\n        if (!_8339)\n        {\n            _8346 = _8319 >= 1.0;\n        }\n        else\n        {\n            _8346 = _8339;\n        }\n        bool _8353;\n        if (!_8346)\n        {\n            _8353 = _8323 < 0.0;\n        }\n        else\n        {\n            _8353 = _8346;\n        }\n        bool _8360;\n        if (!_8353)\n        {\n            _8360 = _8323 >= 1.0;\n        }\n        else\n        {\n            _8360 = _8353;\n        }\n        if (_8360)\n        {\n            break;\n        }\n        float4 _8384 = fa_screen_tex.read(uint2(clamp(int2(float2(_8319, _8323) * _970.fa_ct_a.zw), int2(0), int2(_970.fa_ct_a.zw) - int2(1))), 0);\n        if (_8384.w < 0.5)\n        {\n            continue;\n        }\n        float _8402 = (dot(_970.fa_ct_fwd.xyz, _8285) + _970.fa_ct_fwd.w) - _8384.x;\n        if ((_8402 > _8249) && (_8402 < _8254))\n        {\n            occ = fast::max(occ, (1.0 - (_8277 * _8277)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8319, 0.5 - _8318), fast::min(_8323, 1.0 - _8323))));\n        }\n    }\n    return 1.0 - (occ * _8235);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2666, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _9122 = fa_baked_keep(param, fa_pv_cover, _970, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_9122 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _970, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9148 = fa_light_sample_n(param_2, param_3, param_4, _970, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _16663 = _9148.color;\n    float _16664 = _9148.attenuation;\n    float _16665 = _9148.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9152 = shadow_always || fa_light_is_area;\n    bool _9159;\n    if (!_9152)\n    {\n        _9159 = _2666.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9159 = _9152;\n    }\n    bool _9168;\n    if (!_9159)\n    {\n        _9168 = dot(seen, _9148.direction) > 0.0;\n    }\n    else\n    {\n        _9168 = _9159;\n    }\n    bool _9177;\n    if (!_9168)\n    {\n        _9177 = dot(coat, _9148.direction) > 0.0;\n    }\n    else\n    {\n        _9177 = _9168;\n    }\n    bool _9184;\n    if (_9177)\n    {\n        _9184 = _9148.type == 0;\n    }\n    else\n    {\n        _9184 = _9177;\n    }\n    if (_9184 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9148.direction;\n        float _9195 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _970, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2666, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _16665 = _9195;\n        _16663 = (_16663 * _9195) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9212;\n        if (_9177)\n        {\n            _9212 = _9148.type != 0;\n        }\n        else\n        {\n            _9212 = _9177;\n        }\n        bool _9218;\n        if (_9212)\n        {\n            _9218 = _16664 > 0.0;\n        }\n        else\n        {\n            _9218 = _9212;\n        }\n        if (_9218)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _970);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9148.direction;\n            float _9237 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _970, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2666, fa_shadow_tex, fa_screen_tex);\n            _16665 = _9237;\n            _16663 = (_16663 * _9237) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9256;\n    if (_9177)\n    {\n        _9256 = _970.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9256 = _9177;\n    }\n    bool _9262;\n    if (_9256)\n    {\n        _9262 = _16664 > 0.0;\n    }\n    else\n    {\n        _9262 = _9256;\n    }\n    if (_9262)\n    {\n        float _9269;\n        if (_9148.type == 0)\n        {\n            _9269 = 1000000000.0;\n        }\n        else\n        {\n            _9269 = _9148._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9148.direction;\n        float param_18 = _9269;\n        float _9287 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _970, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2666, fa_screen_tex);\n        _16665 *= _9287;\n        _16663 *= _9287;\n    }\n    float _9300 = _16664;\n    float _9301 = _9300 * _9122;\n    _16664 = _9301;\n    float3 _9305 = _16663;\n    float3 _9306 = _9305 * _9122;\n    _16663 = _9306;\n    return LightSample{ _9148.direction, _9306, _9301, _16665, _9148._distance, _9148.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9377 = v - (n * dot(v, n));\n    float3 t = _9377;\n    float _9381 = dot(_9377, _9377);\n    float l2 = _9381;\n    if (_9381 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9391;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9391 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9391 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9391;\n        l2 = dot(_9391, _9391);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9778;\n    if ((j == 0) || (j == 7))\n    {\n        _9778 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9788;\n        if ((j == 3) || (j == 4))\n        {\n            _9788 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9788 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9778 = _9788;\n    }\n    float _9809;\n    if ((j == 1) || (j == 2))\n    {\n        _9809 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9818;\n        if ((j == 5) || (j == 6))\n        {\n            _9818 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9818 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9809 = _9818;\n    }\n    return (pc + (ex * _9778)) + (ey * _9809);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9426 = dot(a, a);\n    float _9430 = dot(b, b);\n    if ((_9426 < 1.0000000195414813782625560981111e-24) || (_9430 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9444 = a * rsqrt(_9426);\n    float3 _9449 = b * rsqrt(_9430);\n    float _9453 = dot(_9444, _9449);\n    float _9456 = abs(_9453);\n    float g = (((((((((((0.0416471660137176513671875 * _9456) - 0.1924748718738555908203125) * _9456) + 0.4179156124591827392578125) * _9456) - 0.616057217121124267578125) * _9456) + 0.777722418308258056640625) * _9456) - 0.999542415142059326171875) * _9456) + 1.570791721343994140625;\n    if (_9453 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9453 * _9453), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9444, _9449) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9513 = a.z > 0.0;\n    bool _9517 = b.z > 0.0;\n    if (_9513 && _9517)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9513 != _9517)\n        {\n            float3 _9552 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9552.z = 0.0;\n            if (_9513)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9552;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9552;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9552;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9552;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9601 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9627 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9653 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9679 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9601;\n    float3 param_1 = _9627;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9627;\n    float3 param_7 = _9653;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9653;\n    float3 param_13 = _9679;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9679;\n    float3 param_19 = _9601;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9847 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9865;\n    for (int k = 0; k < (2 * _9847); k++)\n    {\n        bool _9862 = k >= _9847;\n        if (_9862)\n        {\n            _9865 = k - _9847;\n        }\n        else\n        {\n            _9865 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9847 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9911 = 2 * _9865;\n            int param_4 = _9911 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9911 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9911 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9862));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9959 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9862)\n        {\n            float2 _17001 = sum;\n            _17001.y = _17001.y + _9959;\n            sum = _17001;\n        }\n        else\n        {\n            float2 _17004 = sum;\n            _17004.x = _17004.x + _9959;\n            sum = _17004;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9983 = fa_light_base(param, _970);\n    int param_1 = _9983;\n    int param_2 = _9983 + 1;\n    int param_3 = _9983 + 2;\n    int param_4 = _9983 + 4;\n    float4 _10005 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9983 + 5;\n    float4 _10010 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9983 + 6;\n    float4 _10015 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _10016 = _10015.w;\n    float3 _10021 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _10023 = _10016 < 1.5;\n    bool _10030;\n    if (_10023)\n    {\n        _10030 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _10021) >= 0.0;\n    }\n    else\n    {\n        _10030 = _10023;\n    }\n    if (_10030)\n    {\n        return float3(0.0);\n    }\n    bool _10039 = (_10016 > 0.5) && _10023;\n    float _10043 = _10039 ? 1.0539000034332275390625 : 1.0;\n    float3 _10046 = _10005.xyz;\n    float _10048 = _10005.w;\n    float3 _10054 = _10010.xyz;\n    float _10056 = _10010.w;\n    float3 up = _10054 * (_10056 * _10043);\n    float _10062;\n    if (_10039)\n    {\n        _10062 = (3.1415927410125732421875 * _10048) * _10048;\n    }\n    else\n    {\n        _10062 = (4.0 * _10048) * _10056;\n    }\n    if (_10016 > 1.5)\n    {\n        float3 _10088 = cross(_10046, -_10021);\n        float3 perp = _10088;\n        float _10092 = dot(_10088, _10088);\n        float3 _10095;\n        if (_10092 > 1.0000000133514319600180897396058e-10)\n        {\n            _10095 = perp * rsqrt(_10092);\n        }\n        else\n        {\n            _10095 = _10054;\n        }\n        perp = _10095;\n        up = _10095 * _10056;\n    }\n    float _10116 = fast::max(_10062, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10126 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10126;\n    float3 param_10 = n;\n    float3 param_11 = _10021;\n    float3 param_12 = _10126;\n    float3 param_13 = n;\n    float3 param_14 = _10046 * (_10048 * _10043);\n    float3 param_15 = _10126;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10157 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10157;\n    float2 param_21 = _10157 + float2(64.0, 0.0);\n    float4 _10167 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10016;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10179 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10179.x) + (((f0 * _10167.x) + ((float3(f90) - f0) * _10167.y)) * _10179.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_10021, _10021)) + _10116) / _10116) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _970) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7786 = 1.0 / alpha;\n    return ((2.0 + _7786) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7786)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7821 = fast::max(dot(L.nc, l), 0.0);\n    float _7827 = fast::max(dot(L.nc, h), 0.0);\n    float _7836 = ((_7827 * _7827) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7836) * _7836)) * (0.5 / fast::max(mix((2.0 * _7821) * L.coat_ndv, _7821 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7821)) * _7821;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _970, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10216;\n    if (bool(L.sheen_on))\n    {\n        _10216 = L.sheen_scale;\n    }\n    else\n    {\n        _10216 = 1.0;\n    }\n    float3 result = base * (L.keep * _10216);\n    float3 _10229 = fast::normalize(l + v);\n    int param = li;\n    float3 _10240 = fa_light_rgb(param, _970, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10249 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10229), 0.0);\n        float param_3 = _10249;\n        float param_4 = ndv;\n        result += ((L.sheen * _10240) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10249)) * _10249) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10229;\n        float param_8 = fast::max(dot(v, _10229), 0.0);\n        result += (_10240 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7689 = tdh / at;\n    float _7693 = bdh / ab;\n    float _7705 = ((_7689 * _7689) + (_7693 * _7693)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7705) * _7705);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7889 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7893 = fast::max(_7889 * 0.25, 1.0);\n    float _7915 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7919 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7915) * powr(sqrt(fast::max(1.0 - (_7915 * _7915), 0.0)), _7889)) * (_7889 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7919) * powr(sqrt(fast::max(1.0 - (_7919 * _7919), 0.0)), _7893)) * (_7893 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7966 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7979 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8045 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8045) * _8045);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7979 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7966);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7979;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7979 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7966, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7966));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5345 = clamp(p, int2(0), size - int2(1));\n    float4 _5352 = fa_screen_tex.read(uint2(_5345), 0);\n    float _5358 = abs(d - _5352.x);\n    if ((_5352.w > 0.5) && (_5358 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5358;\n        fa_rt_many_px = _5345;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _970, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5375 = float4(world, 1.0);\n    float2 _5394 = float2(dot(_970.fa_ct_vpx, _5375), dot(_970.fa_ct_vpy, _5375)) / float2(fast::max(dot(_970.fa_ct_vpw, _5375), 9.9999997473787516355514526367188e-05));\n    float _5403;\n    if (_970.fa_ct_a.y > 0.5)\n    {\n        _5403 = (_5394.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5403 = 0.5 - (_5394.y * 0.5);\n    }\n    int2 _5421 = int2(_970.fa_ct_a.zw);\n    int2 _5432 = clamp(int2(float2((_5394.x * 0.5) + 0.5, _5403) * _970.fa_ct_a.zw), int2(0), _5421 - int2(1));\n    float _5441 = dot(_970.fa_ct_fwd.xyz, world) + _970.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5432;\n    int2 param_1 = _5421;\n    float param_2 = _5441;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5441)))\n    {\n        int2 param_3 = _5432 + int2(-1, 0);\n        int2 param_4 = _5421;\n        float param_5 = _5441;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _5432 + int2(1, 0);\n        int2 param_7 = _5421;\n        float param_8 = _5441;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _5432 + int2(0, -1);\n        int2 param_10 = _5421;\n        float param_11 = _5441;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _5432 + int2(0, 1);\n        int2 param_13 = _5421;\n        float param_14 = _5441;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _5432 + int2(-1);\n        int2 param_16 = _5421;\n        float param_17 = _5441;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _5432 + int2(1, -1);\n        int2 param_19 = _5421;\n        float param_20 = _5441;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _5432 + int2(-1, 1);\n        int2 param_22 = _5421;\n        float param_23 = _5441;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _5432 + int2(1);\n        int2 param_25 = _5421;\n        float param_26 = _5441;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5432 + int2(-2, 0);\n        int2 param_28 = _5421;\n        float param_29 = _5441;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _5432 + int2(2, 0);\n        int2 param_31 = _5421;\n        float param_32 = _5441;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _5432 + int2(0, -2);\n        int2 param_34 = _5421;\n        float param_35 = _5441;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _5432 + int2(0, 2);\n        int2 param_37 = _5421;\n        float param_38 = _5441;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _5432 + int2(-2);\n        int2 param_40 = _5421;\n        float param_41 = _5441;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _5432 + int2(2, -2);\n        int2 param_43 = _5421;\n        float param_44 = _5441;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _5432 + int2(-2, 2);\n        int2 param_46 = _5421;\n        float param_47 = _5441;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _5432 + int2(2);\n        int2 param_49 = _5421;\n        float param_50 = _5441;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _5432 + int2(-3, 0);\n        int2 param_52 = _5421;\n        float param_53 = _5441;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _5432 + int2(3, 0);\n        int2 param_55 = _5421;\n        float param_56 = _5441;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _5432 + int2(0, -3);\n        int2 param_58 = _5421;\n        float param_59 = _5441;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _5432 + int2(0, 3);\n        int2 param_61 = _5421;\n        float param_62 = _5441;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _5655 = _5421.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _5655, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_5655, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6954 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6957 = _6954.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6957 * _6957, exp2((-9.27999973297119140625) * ndv)) * _6957) + _6954.y)) + _6954.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6389 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6396 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6403 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6409 = dot(bx.xyz, d);\n    float _6413 = dot(by.xyz, d);\n    float _6417 = dot(bz.xyz, d);\n    float _6423;\n    if (_6409 > 9.9999999747524270787835121154785e-07)\n    {\n        _6423 = (1.0 - _6389) / _6409;\n    }\n    else\n    {\n        float _6437;\n        if (_6409 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6437 = ((-1.0) - _6389) / _6409;\n        }\n        else\n        {\n            _6437 = 1000000015047466219876688855040.0;\n        }\n        _6423 = _6437;\n    }\n    float tx = _6423;\n    float _6454;\n    if (_6413 > 9.9999999747524270787835121154785e-07)\n    {\n        _6454 = (1.0 - _6396) / _6413;\n    }\n    else\n    {\n        float _6467;\n        if (_6413 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6467 = ((-1.0) - _6396) / _6413;\n        }\n        else\n        {\n            _6467 = 1000000015047466219876688855040.0;\n        }\n        _6454 = _6467;\n    }\n    float ty = _6454;\n    float _6483;\n    if (_6417 > 9.9999999747524270787835121154785e-07)\n    {\n        _6483 = (1.0 - _6403) / _6417;\n    }\n    else\n    {\n        float _6496;\n        if (_6417 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6496 = ((-1.0) - _6403) / _6417;\n        }\n        else\n        {\n            _6496 = 1000000015047466219876688855040.0;\n        }\n        _6483 = _6496;\n    }\n    float _6508 = tx;\n    float _6511 = (_6508 > 0.0) ? _6508 : 1000000015047466219876688855040.0;\n    tx = _6511;\n    float _6512 = ty;\n    float _6515 = (_6512 > 0.0) ? _6512 : 1000000015047466219876688855040.0;\n    ty = _6515;\n    float _6525 = fast::min(_6511, fast::min(_6515, (_6483 > 0.0) ? _6483 : 1000000015047466219876688855040.0));\n    if (_6525 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6541 = (fa_world_pos + (d * _6525)) - posw.xyz;\n    float3 _6546;\n    if (dot(_6541, _6541) > 1.0000000133514319600180897396058e-10)\n    {\n        _6546 = fast::normalize(_6541);\n    }\n    else\n    {\n        _6546 = d;\n    }\n    return _6546;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6222;\n    if (lv == 0)\n    {\n        _6222 = 0.0;\n    }\n    else\n    {\n        _6222 = res + 2.0;\n    }\n    float _6232;\n    if (lv == 0)\n    {\n        _6232 = 0.0;\n    }\n    else\n    {\n        _6232 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6222, _6232)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6278;\n    if (res > 64.5)\n    {\n        _6278 = 5.0;\n    }\n    else\n    {\n        _6278 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6293 = fast::clamp(rough, 0.0, 1.0) * (_6278 - 1.0);\n    int _6300 = int(fast::min(floor(_6293), _6278 - 2.0));\n    float _6305 = _6293 - float(_6300);\n    float3 param = d;\n    float2 _6309 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6300;\n    float2 param_4 = _6309;\n    float3 _6319 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6305 < 0.00200000009499490261077880859375)\n    {\n        return _6319;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6300 + 1;\n    float2 param_8 = _6309;\n    return mix(_6319, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6305));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _970, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6572 = (1.0 - _970.fa_rpa_tile.w) - _970.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6576 = _6572 > 0.0005000000237487256526947021484375;\n    bool _6582;\n    if (_6576)\n    {\n        _6582 = _970.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6582 = _6576;\n    }\n    if (_6582)\n    {\n        float _6588 = rough * rough;\n        float _6617 = 0.60000002384185791015625 * _6588;\n        outc = mix(mix(_970.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_970.fa_env_horizon.xyz, _970.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6588)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6617, 0.0500000007450580596923828125 + _6617, d.y))), ((_970.fa_env_sky.xyz + _970.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6588 * 0.60000002384185791015625)) * _6572;\n    }\n    float4 _6681;\n    float4 _6702;\n    float4 _6716;\n    float4 _6730;\n    float4 _6744;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _970.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6572;\n        bool _6671;\n        if (_6576)\n        {\n            _6671 = _970.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6671 = _6576;\n        }\n        bool run = _6671;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6681 = _970.fa_rpa_tile;\n            }\n            else\n            {\n                _6681 = _970.fa_rpb_tile;\n            }\n            origin = _6681.xy;\n            res = _6681.z;\n            wgt = _6681.w;\n            run = _6681.w > 0.0;\n            if (t == 1)\n            {\n                _6702 = _970.fa_rpa_pos;\n            }\n            else\n            {\n                _6702 = _970.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6716 = _970.fa_rpa_bx;\n            }\n            else\n            {\n                _6716 = _970.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6730 = _970.fa_rpa_by;\n            }\n            else\n            {\n                _6730 = _970.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6744 = _970.fa_rpa_bz;\n            }\n            else\n            {\n                _6744 = _970.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6702;\n                float4 param_2 = _6716;\n                float4 param_3 = _6730;\n                float4 param_4 = _6744;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_970);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _970, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7509 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7509, _7509) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7509), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7537;\n            if (L.aniso >= 0.0)\n            {\n                _7537 = L.b;\n            }\n            else\n            {\n                _7537 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7537, v), _7537), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7568 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7568.x) + (float3(L.f90) * _7568.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7638 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7638.x) + _7638.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _970, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _970, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14188 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14188 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _970, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14188);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _970)\n{\n    return fast::max(floor(_970.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _970)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _970).y;\n    }\n    return float2(_970.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _970, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8504 = fa_xm_size(param, _970);\n    int param_1 = k;\n    float2 _8508 = fa_xm_origin(param_1, _970);\n    float2 _8514 = (uv * _8504) - float2(0.5);\n    float2 _8517 = fract(_8514);\n    float2 _8520 = floor(_8514);\n    float2 param_2 = _8504;\n    float2 param_3 = _8508;\n    float2 param_4 = _8520;\n    float2 param_5 = _8504;\n    float2 param_6 = _8508;\n    float2 param_7 = _8520 + float2(1.0, 0.0);\n    float2 param_8 = _8504;\n    float2 param_9 = _8508;\n    float2 param_10 = _8520 + float2(0.0, 1.0);\n    float2 param_11 = _8504;\n    float2 param_12 = _8508;\n    float2 param_13 = _8520 + float2(1.0);\n    float4 _8562 = float4(_8517.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8562), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8562), float4(_8517.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _970, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8581 = fast::max(_970.fa_tr_b.w - 1.0, 0.0);\n    float _8585 = fast::clamp(lod, 0.0, _8581);\n    int _8589 = int(floor(_8585));\n    int param = _8589;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1, _970, fa_shadow_smp, fa_screen_tex);\n    float _8599 = float(_8589);\n    float _8600 = _8585 - _8599;\n    bool _8602 = _8600 > 0.001000000047497451305389404296875;\n    bool _8609;\n    if (_8602)\n    {\n        _8609 = _8599 < _8581;\n    }\n    else\n    {\n        _8609 = _8602;\n    }\n    if (_8609)\n    {\n        int param_2 = _8589 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _970, fa_shadow_smp, fa_screen_tex), float4(_8600));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _970, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8635 = fa_env_brdf(param, param_1);\n    float3 _8659 = ((float3(1.0) - fast::clamp((f0 * _8635.x) + (float3(f90) * _8635.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8659;\n    float _8665 = fast::max(s.thickness, 0.0);\n    bool _8670 = _8665 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8670)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8665);\n    }\n    bool _8695 = _970.fa_tr_a.w > 1.5;\n    bool _8701;\n    if (_8695)\n    {\n        _8701 = _970.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8701 = _8695;\n    }\n    bool _8708;\n    if (!_8701)\n    {\n        _8708 = _970.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8708 = _8701;\n    }\n    if (_8708)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8723 = float4(fa_world_pos, 1.0);\n    float _8728 = dot(_970.fa_ct_vpw, _8723);\n    float2 uv0 = float2(0.5);\n    if (_8728 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8746 = float2(dot(_970.fa_ct_vpx, _8723), dot(_970.fa_ct_vpy, _8723)) / float2(_8728);\n        float _8754;\n        if (_970.fa_ct_a.y > 0.5)\n        {\n            _8754 = (_8746.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8754 = 0.5 - (_8746.y * 0.5);\n        }\n        uv0 = float2((_8746.x * 0.5) + 0.5, _8754);\n    }\n    if (_970.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8775 = fa_xm_size(param_2, _970);\n        float2 _8783 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8775);\n        if (fa_screen_tex.read(uint2(int2(_8783)), 0).w > 0.5)\n        {\n            int _8803 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8825 = abs(dx) > _8803;\n                    bool _8833;\n                    if (!_8825)\n                    {\n                        _8833 = abs(dy) > _8803;\n                    }\n                    else\n                    {\n                        _8833 = _8825;\n                    }\n                    if (_8833)\n                    {\n                        continue;\n                    }\n                    float4 _8854 = fa_screen_tex.read(uint2(int2(fast::clamp(_8783 + float2(float(dx), float(dy)), float2(0.0), _8775 - float2(1.0)))), 0);\n                    if (_8854.w > 0.5)\n                    {\n                        acc += _8854.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8659 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8670)\n    {\n        float4 _8902 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8665), 1.0);\n        float _8907 = dot(_970.fa_ct_vpw, _8902);\n        uv = float2(0.5);\n        if (_8907 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8924 = float2(dot(_970.fa_ct_vpx, _8902), dot(_970.fa_ct_vpy, _8902)) / float2(_8907);\n            float _8932;\n            if (_970.fa_ct_a.y > 0.5)\n            {\n                _8932 = (_8924.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8932 = 0.5 - (_8924.y * 0.5);\n            }\n            uv = float2((_8924.x * 0.5) + 0.5, _8932);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_970.fa_tr_b.w - 1.0, 0.0);\n    float4 _8966 = fa_xm_sample(param_3, param_4, _970, fa_shadow_smp, fa_screen_tex);\n    bool _8970 = _970.fa_tr_a.w > 1.10000002384185791015625;\n    bool _8976;\n    if (_8970)\n    {\n        _8976 = _970.fa_tr_a.w < 1.5;\n    }\n    else\n    {\n        _8976 = _8970;\n    }\n    if (_8976)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)) * (1.0 - fast::clamp(_8966.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _8966.xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2666)\n{\n    if (_2666.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2666.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4949 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4952;\n            if (_4949 == 0)\n            {\n                _4952 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4960;\n                if (_4949 == 1)\n                {\n                    _4960 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4968;\n                    if (_4949 == 2)\n                    {\n                        _4968 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4976;\n                        if (_4949 == 3)\n                        {\n                            _4976 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4976 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4949 == 4));\n                        }\n                        _4968 = _4976;\n                    }\n                    _4960 = _4968;\n                }\n                _4952 = _4960;\n            }\n            paint = mix(_4952, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5008 = int(_2666.fa_shadow_cfg.x + 0.5);\n    float _5018 = dot(world - _2666.fa_shadow_eye.xyz, _2666.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5021 = _5008 > 0;\n    bool _5030;\n    if (_5021)\n    {\n        int param = _5008 - 1;\n        _5030 = _5018 <= fa_shadow_split_at(param, _2666);\n    }\n    else\n    {\n        _5030 = _5021;\n    }\n    if (_5030)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5034 = _5008 > 1;\n        bool _5041;\n        if (_5034)\n        {\n            _5041 = _5018 > _2666.fa_shadow_split.x;\n        }\n        else\n        {\n            _5041 = _5034;\n        }\n        if (_5041)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5045 = _5008 > 2;\n        bool _5052;\n        if (_5045)\n        {\n            _5052 = _5018 > _2666.fa_shadow_split.y;\n        }\n        else\n        {\n            _5052 = _5045;\n        }\n        if (_5052)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5056 = _5008 > 3;\n        bool _5063;\n        if (_5056)\n        {\n            _5063 = _5018 > _2666.fa_shadow_split.z;\n        }\n        else\n        {\n            _5063 = _5056;\n        }\n        if (_5063)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _970)\n{\n    if (_970.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14240 = int(fa_pv_info.x + 0.5);\n    float3 _14244;\n    if (_14240 == 0)\n    {\n        _14244 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14251;\n        if (_14240 == 1)\n        {\n            _14251 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14251 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14240 == 2));\n        }\n        _14244 = _14251;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14244 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10780 = int2(frag) & int2(3);\n    int _10783 = _10780.x;\n    int _10786 = _10780.y;\n    int _10787 = _10786 & 1;\n    int _10800 = _10786 >> 1;\n    return (float((4 * ((2 * ((_10783 & 1) ^ _10787)) + _10787)) + ((2 * ((_10783 >> 1) ^ _10800)) + _10800)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _970, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10823 = _970.fa_retro.z > 0.5;\n    if (_10823)\n    {\n        float3 param = c;\n        float3 _10828 = fa_linear_to_srgb(param);\n        c = _10828;\n    }\n    float _10833 = exp2(_970.fa_retro.x) - 1.0;\n    float _10838;\n    if (_970.fa_retro.y > 0.5)\n    {\n        float _10848;\n        if (gl_FragCoord.x >= _970.fa_stereo_px.x)\n        {\n            _10848 = _970.fa_stereo_px.x;\n        }\n        else\n        {\n            _10848 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10848, 0.0);\n        _10838 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10838 = 0.5;\n    }\n    c = floor((c * _10833) + float3(_10838)) / float3(_10833);\n    if (_10823)\n    {\n        float3 param_2 = c;\n        float3 _10878 = fa_srgb_to_linear(param_2);\n        c = _10878;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _970 [[buffer(1)]], constant fa_material& _10306 [[buffer(5)]], constant fa_shadows& _2666 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16131 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16131 = -_16131;\n    }\n    float2 param = in.fa_uv;\n    float2 _15156 = fa_retro_uv(param, _970, gl_FragCoord);\n    bool _15163 = _970.fa_stereo_px.x > 0.0;\n    bool _15171;\n    if (_15163)\n    {\n        _15171 = gl_FragCoord.x >= _970.fa_stereo_px.x;\n    }\n    else\n    {\n        _15171 = _15163;\n    }\n    float4 _15172;\n    if (_15171)\n    {\n        _15172 = _970.fa_camera_pos_r;\n    }\n    else\n    {\n        _15172 = _970.fa_camera_pos;\n    }\n    float3 _15184 = fast::normalize(_15172.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _970, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16131, in.fa_world_tangent, _15156, in.fa_vertex_color, _15184, short(gl_FrontFacing) };\n    Surface _15192 = fa_standard_surface(param_2, _970, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16162 = _15192.albedo;\n    float _16163 = _15192.alpha;\n    float3 _16164 = _15192.normal;\n    float _16165 = _15192.metallic;\n    float _16166 = _15192.roughness;\n    float _16167 = _15192.occlusion;\n    float3 _16168 = _15192.emission;\n    float _16169 = _15192.clearcoat;\n    float _16170 = _15192.clearcoat_roughness;\n    float3 _16171 = _15192.sheen_color;\n    float _16172 = _15192.sheen_roughness;\n    float _16173 = _15192.anisotropy;\n    float _16174 = _15192.anisotropy_rotation;\n    float _16175 = _15192.specular;\n    float _16176 = _15192.ior;\n    float3 _16177 = _15192.specular_color;\n    float _16178 = _15192.transmission;\n    float _16179 = _15192.thickness;\n    float3 _16180 = _15192.attenuation_color;\n    float _16181 = _15192.attenuation_distance;\n    float _16182 = _15192.hair;\n    float _16183 = _15192.hair_shift;\n    float _16184 = _15192.hair_secondary_shift;\n    float3 _16185 = _15192.hair_secondary_color;\n    float _16186 = _15192.hair_wrap;\n    float2 _16187 = _15192.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16131, in.fa_world_tangent, _15156, in.fa_vertex_color, _15184, short(gl_FrontFacing) };\n    Surface param_4 = _15192;\n    surface(param_3, param_4, _10306);\n    _16162 = param_4.albedo;\n    _16163 = param_4.alpha;\n    _16164 = param_4.normal;\n    _16165 = param_4.metallic;\n    _16166 = param_4.roughness;\n    _16167 = param_4.occlusion;\n    _16168 = param_4.emission;\n    _16169 = param_4.clearcoat;\n    _16170 = param_4.clearcoat_roughness;\n    _16171 = param_4.sheen_color;\n    _16172 = param_4.sheen_roughness;\n    _16173 = param_4.anisotropy;\n    _16174 = param_4.anisotropy_rotation;\n    _16175 = param_4.specular;\n    _16176 = param_4.ior;\n    _16177 = param_4.specular_color;\n    _16178 = param_4.transmission;\n    _16179 = param_4.thickness;\n    _16180 = param_4.attenuation_color;\n    _16181 = param_4.attenuation_distance;\n    _16182 = param_4.hair;\n    _16183 = param_4.hair_shift;\n    _16184 = param_4.hair_secondary_shift;\n    _16185 = param_4.hair_secondary_color;\n    _16186 = param_4.hair_wrap;\n    _16187 = param_4.hair_flow;\n    if (_970.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187 };\n        fa_ground_blend(param_5, param_6, _970, fa_light_tex, fa_shadow_smp, fa_smp, fa_emissive_tex);\n        _16162 = param_6.albedo;\n        _16163 = param_6.alpha;\n        _16164 = param_6.normal;\n        _16165 = param_6.metallic;\n        _16166 = param_6.roughness;\n        _16167 = param_6.occlusion;\n        _16168 = param_6.emission;\n        _16169 = param_6.clearcoat;\n        _16170 = param_6.clearcoat_roughness;\n        _16171 = param_6.sheen_color;\n        _16172 = param_6.sheen_roughness;\n        _16173 = param_6.anisotropy;\n        _16174 = param_6.anisotropy_rotation;\n        _16175 = param_6.specular;\n        _16176 = param_6.ior;\n        _16177 = param_6.specular_color;\n        _16178 = param_6.transmission;\n        _16179 = param_6.thickness;\n        _16180 = param_6.attenuation_color;\n        _16181 = param_6.attenuation_distance;\n        _16182 = param_6.hair;\n        _16183 = param_6.hair_shift;\n        _16184 = param_6.hair_secondary_shift;\n        _16185 = param_6.hair_secondary_color;\n        _16186 = param_6.hair_wrap;\n        _16187 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16131;\n    float3 param_9 = _16162;\n    float3 param_10 = _16164;\n    fa_apply_decals(param_7, param_8, param_9, param_10, _970, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _16162 = param_9;\n    _16164 = param_10;\n    if (_970.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187 };\n        float3 param_12 = _16131;\n        fa_apply_weather(param_11, param_12, fa_footprint, _970, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _16162 = param_11.albedo;\n        _16163 = param_11.alpha;\n        _16164 = param_11.normal;\n        _16165 = param_11.metallic;\n        _16166 = param_11.roughness;\n        _16167 = param_11.occlusion;\n        _16168 = param_11.emission;\n        _16169 = param_11.clearcoat;\n        _16170 = param_11.clearcoat_roughness;\n        _16171 = param_11.sheen_color;\n        _16172 = param_11.sheen_roughness;\n        _16173 = param_11.anisotropy;\n        _16174 = param_11.anisotropy_rotation;\n        _16175 = param_11.specular;\n        _16176 = param_11.ior;\n        _16177 = param_11.specular_color;\n        _16178 = param_11.transmission;\n        _16179 = param_11.thickness;\n        _16180 = param_11.attenuation_color;\n        _16181 = param_11.attenuation_distance;\n        _16182 = param_11.hair;\n        _16183 = param_11.hair_shift;\n        _16184 = param_11.hair_secondary_shift;\n        _16185 = param_11.hair_secondary_color;\n        _16186 = param_11.hair_wrap;\n        _16187 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_970.fa_emissive.w > 0.5)\n    {\n        result = _16162;\n    }\n    else\n    {\n        float3 _15256 = fast::normalize(_16164);\n        bool _15262 = _970.fa_pv.y > 0.5;\n        bool _15268;\n        if (_15262)\n        {\n            _15268 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15268 = _15262;\n        }\n        if (_15268)\n        {\n            float3 param_13 = _15256;\n            float3 param_14 = _15184;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, _970, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15279 = fast::clamp(_16165, 0.0, 1.0);\n        float _15283 = fast::clamp(_16166, 0.0500000007450580596923828125, 1.0);\n        float _15287 = _15283 * _15283;\n        float _15291 = _15287 * _15287;\n        float _15296 = fast::max(dot(_15256, _15184), 9.9999997473787516355514526367188e-05);\n        float _15302 = 1.0 - _15279;\n        float _15303 = fast::clamp(_16178, 0.0, 1.0) * _15302;\n        float3 _15312 = (_16162 * _15302) * (1.0 - _15303);\n        float3 _15319 = mix(float3(0.039999999105930328369140625), _16162, float3(_15279));\n        float3 f0 = _15319;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _16131, in.fa_world_tangent, _15156, in.fa_vertex_color, _15184, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187 };\n        float3 param_17 = _15256;\n        float3 param_18 = _15184;\n        float param_19 = _15279;\n        float param_20 = _15283;\n        float3 param_21 = _15319;\n        FaLayers _15335 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15256;\n        float3 lit = (fa_indirect_diffuse(param_22, fa_pv_light, fa_pv_cover, _970, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15312) * _16167;\n        if (_15335.on)\n        {\n            lit *= _15335.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_970.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15433;\n        float _15504;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15376 = fa_cl_light(param_23, _970, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_24 = _15376;\n            if (fa_baked_keep(param_24, fa_pv_cover, _970, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15390 = (_970.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15397;\n            if (_15390)\n            {\n                int param_25 = _15376;\n                _15397 = !fa_light_looped(param_25, _970, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _15397 = _15390;\n            }\n            if (_15397)\n            {\n                continue;\n            }\n            float3 sgn = _16131;\n            bool _15406 = _970.fa_leaf_a.x > 0.0;\n            bool _15413;\n            if (_15406)\n            {\n                int param_26 = _15376;\n                _15413 = fa_light_type(param_26, _970, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _15413 = _15406;\n            }\n            if (_15413)\n            {\n                int param_27 = _15376;\n                float3 param_28 = in.fa_world_pos;\n                float3 param_29 = _16131;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29, _970, fa_light_tex, fa_shadow_smp);\n            }\n            bool _15432;\n            if (_15335.on)\n            {\n                _15432 = _15335.coat > 0.0;\n            }\n            else\n            {\n                _15432 = _15335.on;\n            }\n            if (_15432)\n            {\n                _15433 = _15335.nc;\n            }\n            else\n            {\n                _15433 = _15256;\n            }\n            bool _15453;\n            if (!_15406)\n            {\n                _15453 = _15335.on && _15335.hair_on;\n            }\n            else\n            {\n                _15453 = _15406;\n            }\n            int param_30 = _15376;\n            float3 param_31 = in.fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15256;\n            float3 param_34 = _15433;\n            bool param_35 = _15453;\n            LightSample _15468 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _970, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2666, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _15475 = dot(_15256, _15468.direction);\n            float _15476 = fast::max(_15475, 0.0);\n            float _15482 = _15468.attenuation * _15468.shadow;\n            float3 _15487 = fast::normalize(_15468.direction + _15184);\n            float _15492 = fast::max(dot(_15256, _15487), 0.0);\n            float _15497 = fast::max(dot(_15184, _15487), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15335.on)\n                {\n                    _15504 = _15335.f90;\n                }\n                else\n                {\n                    _15504 = 1.0;\n                }\n                int param_36 = _15376;\n                float3 param_37 = in.fa_world_pos;\n                float3 param_38 = _15256;\n                float3 param_39 = _15184;\n                float3 param_40 = _15312;\n                float3 param_41 = f0;\n                float param_42 = _15504;\n                float param_43 = _15283;\n                float param_44 = _15296;\n                float param_45 = _15482;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _970, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_15335.on)\n                {\n                    FaLayers param_46 = _15335;\n                    float3 param_47 = area;\n                    int param_48 = _15376;\n                    float3 param_49 = _15256;\n                    float3 param_50 = _15184;\n                    float3 param_51 = _15468.direction;\n                    float param_52 = _15296;\n                    float param_53 = _15482;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, _970, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15335.on)\n                {\n                    FaLayers param_54 = _15335;\n                    float3 param_55 = _15312;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15256;\n                    float3 param_58 = _15184;\n                    float3 param_59 = _15468.direction;\n                    float3 param_60 = _15487;\n                    float param_61 = _15476;\n                    float param_62 = _15296;\n                    float param_63 = _15492;\n                    float param_64 = _15497;\n                    float param_65 = _15287;\n                    float param_66 = _15291;\n                    int param_67 = _15376;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67, _970, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _15482));\n                }\n                else\n                {\n                    float _15608 = ((_15492 * _15492) * (_15291 - 1.0)) + 1.0;\n                    int param_68 = _15376;\n                    lit += (((_15312 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15497, 5.0))) * (((_15291 / ((3.1415927410125732421875 * _15608) * _15608)) * (0.5 / fast::max(mix((2.0 * _15476) * _15296, _15476 + _15296, _15287), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15476))) * (fa_light_rgb(param_68, _970, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_15476 * _15482));\n                }\n            }\n            if (_15406 && (!fa_light_is_area))\n            {\n                float _15676 = fast::clamp(-_15475, 0.0, 1.0);\n                if (_15676 > 0.0)\n                {\n                    int param_69 = _15376;\n                    lit += (((_15312 * _970.fa_leaf_b.xyz) * (fa_light_rgb(param_69, _970, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_15482 * _15676) * powr(fast::clamp(dot(_15184, -_15468.direction), 9.9999997473787516355514526367188e-05, 1.0), _970.fa_leaf_a.y)) * _970.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_970.fa_gi_px.z > 0.5)\n        {\n            float3 param_70 = in.fa_world_pos;\n            float3 param_71 = _15312;\n            float3 param_72 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _15727 = fa_rt_many(param_70, param_71, param_72, fa_rt_many_px, fa_rt_many_err, _970, fa_shadow_smp, fa_screen_tex);\n            lit += _15727;\n        }\n        FaLayers param_73 = _15335;\n        float3 param_74 = _15256;\n        float3 param_75 = _15184;\n        float3 param_76 = f0;\n        float param_77 = _15283;\n        float param_78 = _16167;\n        float3 param_79 = _15256;\n        float param_80 = _15283;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78, _970, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_79, param_80, fa_pv_light, fa_pv_cover, _970, fa_env_smp, fa_probe_atlas));\n        if (_15303 > 0.0)\n        {\n            float _15758;\n            if (_15335.on)\n            {\n                _15758 = _15335.f90;\n            }\n            else\n            {\n                _15758 = 1.0;\n            }\n            float _15766;\n            if (_15335.on)\n            {\n                _15766 = _15335.base_scale;\n            }\n            else\n            {\n                _15766 = 1.0;\n            }\n            Surface param_81 = Surface{ _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187 };\n            float3 param_82 = _15256;\n            float3 param_83 = _15184;\n            float param_84 = _15283;\n            float3 param_85 = f0;\n            float param_86 = _15758;\n            float param_87 = _15766;\n            float param_88 = _15303;\n            float param_89 = fa_tr_blend;\n            float3 _15790 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, _970, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_89;\n            lit += _15790;\n        }\n        result = lit;\n    }\n    float3 _15797 = result;\n    float3 _15798 = _15797 + _16168;\n    result = _15798;\n    float3 param_90 = _15798;\n    float3 param_91 = in.fa_world_pos;\n    float3 _15804 = fa_shadow_debug(param_90, param_91, fa_vsm_level, fa_vsm_fresh, _2666);\n    result = _15804;\n    float3 param_92 = _15804;\n    result = fa_pv_debug(param_92, fa_pv_cover, fa_pv_info, _970);\n    bool _15810 = _970.fa_fog.w > 0.0;\n    bool _15817;\n    if (!_15810)\n    {\n        _15817 = _970.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _15817 = _15810;\n    }\n    if (_15817)\n    {\n        bool _15833;\n        if (_15163)\n        {\n            _15833 = gl_FragCoord.x >= _970.fa_stereo_px.x;\n        }\n        else\n        {\n            _15833 = _15163;\n        }\n        float4 _15834;\n        if (_15833)\n        {\n            _15834 = _970.fa_camera_pos_r;\n        }\n        else\n        {\n            _15834 = _970.fa_camera_pos;\n        }\n        float3 _15844 = in.fa_world_pos - _15834.xyz;\n        float _15850 = dot(_15844, _970.fa_fog_c.xyz);\n        bool _15854 = _970.fa_fog_c.w > 0.5;\n        float _15855;\n        if (_15854)\n        {\n            _15855 = _15850;\n        }\n        else\n        {\n            _15855 = length(_15844);\n        }\n        float _15867 = _15855 - _970.fa_fog_b.x;\n        if (_15867 > 0.0)\n        {\n            float _15876 = _970.fa_fog.w * _15867;\n            float tau = _15876 * _15876;\n            if (_970.fa_fog_b.y > 0.0)\n            {\n                float _15892;\n                if (_15854)\n                {\n                    _15892 = in.fa_world_pos.y - (_970.fa_fog_c.y * _15850);\n                }\n                else\n                {\n                    bool _15912;\n                    if (_15163)\n                    {\n                        _15912 = gl_FragCoord.x >= _970.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15912 = _15163;\n                    }\n                    float4 _15913;\n                    if (_15912)\n                    {\n                        _15913 = _970.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15913 = _970.fa_camera_pos;\n                    }\n                    _15892 = _15913.y;\n                }\n                float _15932 = mix(_15892, in.fa_world_pos.y, fast::clamp(_970.fa_fog_b.x / _15855, 0.0, 1.0));\n                float _15936 = in.fa_world_pos.y - _15932;\n                float _15941 = _15932 - _970.fa_fog_b.z;\n                float _15946 = in.fa_world_pos.y - _970.fa_fog_b.z;\n                bool _15949 = _15941 <= 0.0;\n                bool _15950 = !_15949;\n                bool _15956;\n                if (_15950)\n                {\n                    _15956 = _970.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15956 = _15949;\n                }\n                float _15957;\n                if (_15956)\n                {\n                    _15957 = _970.fa_fog_b.y;\n                }\n                else\n                {\n                    _15957 = _970.fa_fog_b.y * exp(-fast::min(_970.fa_fog_b.w * _15941, 80.0));\n                }\n                bool _15984;\n                if (_15950)\n                {\n                    _15984 = _970.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15984 = _15949;\n                }\n                float _15985;\n                if (_15984)\n                {\n                    _15985 = _970.fa_fog_b.y * _15941;\n                }\n                else\n                {\n                    _15985 = (_970.fa_fog_b.y * (1.0 - exp(-fast::min(_970.fa_fog_b.w * _15941, 80.0)))) / _970.fa_fog_b.w;\n                }\n                bool _16010 = _15946 <= 0.0;\n                bool _16017;\n                if (!_16010)\n                {\n                    _16017 = _970.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16017 = _16010;\n                }\n                float _16018;\n                if (_16017)\n                {\n                    _16018 = _970.fa_fog_b.y * _15946;\n                }\n                else\n                {\n                    _16018 = (_970.fa_fog_b.y * (1.0 - exp(-fast::min(_970.fa_fog_b.w * _15946, 80.0)))) / _970.fa_fog_b.w;\n                }\n                float _16045;\n                if (abs(_15936) < 0.001000000047497451305389404296875)\n                {\n                    _16045 = _15957;\n                }\n                else\n                {\n                    _16045 = (_16018 - _15985) / _15936;\n                }\n                tau += (_15867 * fast::max(_16045, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_970.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_15855 - _970.fa_retro_b.x) / fast::max(_970.fa_retro_b.y - _970.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _970.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _16093 = fa_tr_blend;\n    float _16096 = fast::max(_16093, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _16096;\n    if (_16096 > 0.0)\n    {\n        float _16102 = 1.0 - fa_tr_blend;\n        result /= float3(_16102);\n        _16163 *= _16102;\n    }\n    if (_970.fa_retro.x > 0.0)\n    {\n        float3 param_93 = result;\n        float3 _16119 = fa_retro_depth(param_93, _970, gl_FragCoord);\n        result = _16119;\n    }\n    out.fa_frag_color = float4(result, _16163);\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10306",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10306",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10306",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10306",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_642 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float4 glow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _678, thread float4& gl_FragCoord)\n{\n    float2 _683;\n    if (_678.fa_retro_b.z > 0.5)\n    {\n        _683 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _683 = uv;\n    }\n    return _683;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _216;\n    if (info.x < 0.0)\n    {\n        _216 = (-1.0) - info.x;\n    }\n    else\n    {\n        _216 = info.x;\n    }\n    int _228 = int(_216);\n    int param = _228 + (level0 >> 1);\n    float4 _235 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _240;\n    if ((level0 & 1) == 0)\n    {\n        _240 = _235.xy;\n    }\n    else\n    {\n        _240 = _235.zw;\n    }\n    float2 _261 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _264 = fract(uv);\n    float2 _279 = fast::min(floor((_264 * _261) * float2(0.0078125)), ceil(_261 * float2(0.0078125)) - float2(1.0));\n    int _295 = (int(_240.x) + (int(_279.y) * int(_240.y))) + int(_279.x);\n    int param_1 = (_228 + 8) + (_295 >> 2);\n    float4 _304 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _308 = _295 & 3;\n    float _312;\n    if (_308 == 0)\n    {\n        _312 = _304.x;\n    }\n    else\n    {\n        float _320;\n        if (_308 == 1)\n        {\n            _320 = _304.y;\n        }\n        else\n        {\n            float _328;\n            if (_308 == 2)\n            {\n                _328 = _304.z;\n            }\n            else\n            {\n                _328 = _304.w;\n            }\n            _320 = _328;\n        }\n        _312 = _320;\n    }\n    float _342 = fast::max(_312 - 1.0, 0.0);\n    float _347 = floor(_342 * 0.000244140625);\n    float _352 = _342 - (_347 * 4096.0);\n    float _357 = floor(_352 * 0.015625);\n    int _367 = int(_347);\n    float2 _378 = float2(max((int2(info.yz + float2(0.5)) >> int2(_367)), int2(1)));\n    return float4((((float2(_352 - (_357 * 64.0), _357) * 136.0) + float2(4.0)) + fast::clamp((_264 * _378) - (fast::min(float2(int2(_279 + float2(0.5)) >> int2(max((_367 - level0), 0))), ceil(_378 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _378 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _438 = dx * info.yz;\n    float2 _443 = dy * info.yz;\n    float _447 = dot(_438, _438);\n    float _451 = dot(_443, _443);\n    float _473 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _483 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_447, _451), fast::max(_447, _451) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _473);\n    float _486 = floor(_483);\n    weight = _483 - _486;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_486);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_486 + 1.0, _473));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _513 = dx * tap.zw;\n    float2 _518 = dy * tap.zw;\n    float _526 = fast::max(length(_513), length(_518)) * side;\n    float _530;\n    if (_526 > 4.0)\n    {\n        _530 = 4.0 / _526;\n    }\n    else\n    {\n        _530 = 1.0;\n    }\n    return float4(_513 * _530, _518 * _530);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _572 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _578 = fast::min(_572, float2(128.0) - _572);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_578.x, _578.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _660 = fa_linear_to_srgb(param);\n        c = _660;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _668 = fa_srgb_to_linear(param_1);\n            c = _668;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _109;\n    if (bool(i.front_facing))\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = fast::normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = fast::normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (bool(i.front_facing))\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _678, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _710 = dfdx(i.uv);\n    float2 _714 = dfdy(i.uv);\n    float4 base_t;\n    if (_678.fa_vt[0].z > 0.5)\n    {\n        float4 param = _678.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _710;\n        float2 param_3 = _714;\n        float param_4 = _678.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _710;\n        float2 param_9 = _714;\n        float4 param_10 = param_5;\n        float param_11 = _678.fa_vt[0].w;\n        float4 _755 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _710;\n        float2 param_13 = _714;\n        float4 param_14 = param_6;\n        float param_15 = _678.fa_vt[0].w;\n        float4 _766 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_755.xy, _755.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_766.xy, _766.zw)), float4(param_7));\n        if (_678.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _678.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_678.fa_env_horizon.w));\n    }\n    float param_19 = _678.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _825 = fa_tex_fix(param_21, param_22);\n    float4 _1933 = base_t;\n    _1933.x = _825.x;\n    _1933.y = _825.y;\n    _1933.z = _825.z;\n    base_t = _1933;\n    float4 _840 = (_1933 * _678.fa_base_color) * i.vertex_color;\n    float3 _1865 = i.world_normal;\n    float2 _1888 = float2(0.0);\n    if (_678.fa_maps.z > 0.5)\n    {\n        float2 _862 = dfdx(i.uv);\n        float2 _866 = dfdy(i.uv);\n        float4 normal_t;\n        if (_678.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _678.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _862;\n            float2 param_26 = _866;\n            float param_27 = _678.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _862;\n            float2 param_32 = _866;\n            float4 param_33 = param_28;\n            float param_34 = _678.fa_vt[1].w;\n            float4 _905 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _862;\n            float2 param_36 = _866;\n            float4 param_37 = param_29;\n            float param_38 = _678.fa_vt[1].w;\n            float4 _916 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_905.xy, _905.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_916.xy, _916.zw)), float4(param_30));\n            if (_678.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _678.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_678.fa_env_horizon.w));\n        }\n        float param_42 = _678.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _975 = fa_tex_fix(param_44, param_45);\n        float3 m = (_975 * 2.0) - float3(1.0);\n        bool _982 = _678.fa_layers_f.w > 0.5;\n        bool _989;\n        if (_982)\n        {\n            _989 = _678.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _989 = _982;\n        }\n        if (_989)\n        {\n            _1888 = m.xy;\n        }\n        else\n        {\n            float3 _998 = m;\n            float2 _1000 = _998.xy * _678.fa_maps.x;\n            float3 _1942 = _998;\n            _1942.x = _1000.x;\n            _1942.y = _1000.y;\n            m = _1942;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1942;\n            _1865 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1014 = dfdx(i.uv);\n    float2 _1018 = dfdy(i.uv);\n    float4 mrt;\n    if (_678.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _678.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1014;\n        float2 param_51 = _1018;\n        float param_52 = _678.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1014;\n        float2 param_57 = _1018;\n        float4 param_58 = param_53;\n        float param_59 = _678.fa_vt[2].w;\n        float4 _1057 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1014;\n        float2 param_61 = _1018;\n        float4 param_62 = param_54;\n        float param_63 = _678.fa_vt[2].w;\n        float4 _1068 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1057.xy, _1057.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1068.xy, _1068.zw)), float4(param_55));\n        if (_678.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _678.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_678.fa_env_horizon.w));\n    }\n    float param_67 = _678.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1126 = fa_tex_fix(param_69, param_70);\n    float4 _1946 = mrt;\n    _1946.x = _1126.x;\n    _1946.y = _1126.y;\n    _1946.z = _1126.z;\n    mrt = _1946;\n    float2 _1152 = dfdx(i.uv);\n    float2 _1156 = dfdy(i.uv);\n    float4 occ_t;\n    if (_678.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _678.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1152;\n        float2 param_74 = _1156;\n        float param_75 = _678.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1152;\n        float2 param_80 = _1156;\n        float4 param_81 = param_76;\n        float param_82 = _678.fa_vt[3].w;\n        float4 _1195 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1152;\n        float2 param_84 = _1156;\n        float4 param_85 = param_77;\n        float param_86 = _678.fa_vt[3].w;\n        float4 _1206 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1195.xy, _1195.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1206.xy, _1206.zw)), float4(param_78));\n        if (_678.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _678.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_678.fa_env_horizon.w));\n    }\n    float param_90 = _678.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1266 = fa_tex_fix(param_92, param_93);\n    float2 _1278 = dfdx(i.uv);\n    float2 _1282 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_678.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _678.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1278;\n        float2 param_97 = _1282;\n        float param_98 = _678.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1278;\n        float2 param_103 = _1282;\n        float4 param_104 = param_99;\n        float param_105 = _678.fa_vt[4].w;\n        float4 _1321 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1278;\n        float2 param_107 = _1282;\n        float4 param_108 = param_100;\n        float param_109 = _678.fa_vt[4].w;\n        float4 _1332 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1321.xy, _1321.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1332.xy, _1332.zw)), float4(param_101));\n        if (_678.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _678.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_678.fa_env_horizon.w));\n    }\n    if (_678.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _678.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1402 = fa_tex_fix(param_115, param_116);\n    float _1870 = _678.fa_layers_a.x;\n    float _1871 = _678.fa_layers_a.y;\n    float _1874 = _678.fa_layers_a.z;\n    float _1873 = _678.fa_layers_b.w;\n    float _1876 = _678.fa_layers_c.x;\n    if (_678.fa_layers_c.z > 0.5)\n    {\n        if (mod(_678.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1870 *= _1266.y;\n            _1871 *= _1266.z;\n            _1873 *= occ_t.w;\n        }\n        if (_678.fa_layers_c.z > 1.5)\n        {\n            _1874 *= mrt.x;\n            _1876 *= mrt.w;\n        }\n    }\n    return Surface{ _840.xyz, _840.w, _1865, fast::clamp(_678.fa_pbr.x * _1126.z, 0.0, 1.0), fast::clamp(_678.fa_pbr.y * _1126.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_678.fa_maps.y * (_1266.x - 1.0)), _678.fa_emissive.xyz + (_678.fa_model_emissive.xyz * _1402), _1870, _1871, _678.fa_layers_b.xyz, _1873, _1874, _678.fa_layers_a.w, _1876, _678.fa_layers_c.y, _678.fa_layers_d.xyz, _678.fa_tr_a.x, _678.fa_tr_a.y, _678.fa_tr_b.xyz, _678.fa_tr_a.z, _678.fa_layers_e.x, _678.fa_layers_e.y, _678.fa_layers_e.z, _678.fa_layers_f.xyz, _678.fa_layers_e.w, _1888 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, constant fa_material& _176)\n{\n    s.emission += (_176.glow.xyz * _176.glow.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _678 [[buffer(1)]], constant fa_material& _176 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1736 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1736 = -_1736;\n    }\n    float2 param = in.fa_uv;\n    float2 _1570 = fa_retro_uv(param, _678, gl_FragCoord);\n    bool _1578 = _678.fa_stereo_px.x > 0.0;\n    bool _1586;\n    if (_1578)\n    {\n        _1586 = gl_FragCoord.x >= _678.fa_stereo_px.x;\n    }\n    else\n    {\n        _1586 = _1578;\n    }\n    float4 _1587;\n    if (_1586)\n    {\n        _1587 = _678.fa_camera_pos_r;\n    }\n    else\n    {\n        _1587 = _678.fa_camera_pos;\n    }\n    float3 _1600 = fast::normalize(_1587.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1736, in.fa_world_tangent, _1570, in.fa_vertex_color, _1600, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1736, in.fa_world_tangent, _1570, in.fa_vertex_color, _1600, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _678, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, _176);\n    float3 _1615 = fast::normalize(param_3.normal);\n    float3 _1630 = fast::normalize(float3(dot(in.fa_pre_r0, _1615), dot(in.fa_pre_r1, _1615), dot(in.fa_pre_r2, _1615)));\n    float _1642 = _1630.z;\n    float2 e = _1630.xy / float2((abs(_1630.x) + abs(_1630.y)) + abs(_1642));\n    if (_1642 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1685 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1692;\n    if (_1685)\n    {\n        _1692 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1692 = _1685;\n    }\n    if (_1692)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_176",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_678",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_176",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_678",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_176",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_678",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_176",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_678",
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
