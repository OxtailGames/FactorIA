{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "metal_macos",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _6604 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771)\n{\n    float2 _10264;\n    if (_771.fa_retro_b.z > 0.5)\n    {\n        _10264 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10264 = uv;\n    }\n    return _10264;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1893 = _771.fa_cl_info.x < 0.0;\n    bool _1900;\n    if (!_1893)\n    {\n        _1900 = _771.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1900 = _1893;\n    }\n    bool _1908;\n    if (!_1900)\n    {\n        _1908 = _771.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1908 = _1900;\n    }\n    bool _1915;\n    if (!_1908)\n    {\n        _1915 = _771.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1915 = _1908;\n    }\n    bool _1922;\n    if (!_1915)\n    {\n        _1922 = _771.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1922 = _1915;\n    }\n    if (_1922)\n    {\n        return float4(0.0);\n    }\n    float4 _1932 = float4(world_pos, 1.0);\n    float _1938 = dot(_771.fa_cl_vpw, _1932);\n    if (!(_1938 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1960 = float2(dot(_771.fa_cl_vpx, _1932), dot(_771.fa_cl_vpy, _1932)) / float2(_1938);\n    int _1964 = int(_771.fa_cl_grid.x);\n    int _1968 = int(_771.fa_cl_grid.y);\n    int param = (int(_771.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_771.fa_cl_fwd.xyz, world_pos) + _771.fa_cl_fwd.w, _771.fa_cl_grid.w) / _771.fa_cl_grid.w) * _771.fa_cl_grid.z)), 0, int(_771.fa_cl_info.y) - 1) * _1968) + clamp(int(floor(((_1960.y * 0.5) + 0.5) * _771.fa_cl_grid.y)), 0, _1968 - 1)) * _1964)) + clamp(int(floor(((_1960.x * 0.5) + 0.5) * _771.fa_cl_grid.x)), 0, _1964 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2044 = fa_cluster_texel(param, _771, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2044.x), int(_2044.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8584 = dot(_771.fa_ct_fwd.xyz, world_pos) + _771.fa_ct_fwd.w;\n    float _8587 = fwidth(_8584);\n    bool _8590 = _771.fa_ct_b.y > 0.5;\n    bool _8597;\n    if (!_8590)\n    {\n        _8597 = _771.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8597 = _8590;\n    }\n    if (_8597)\n    {\n        fa_rt_slope = fast::min(1.5 * _8587, 0.100000001490116119384765625 * _8584);\n    }\n    fa_cl_ndir = int(_771.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8612 = fa_cluster_lookup(param, _771, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8612.x;\n    fa_cl_local = _8612.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9829;\n    if (info.x < 0.0)\n    {\n        _9829 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9829 = info.x;\n    }\n    int _9840 = int(_9829);\n    int param = _9840 + (level0 >> 1);\n    float4 _9847 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _9852;\n    if ((level0 & 1) == 0)\n    {\n        _9852 = _9847.xy;\n    }\n    else\n    {\n        _9852 = _9847.zw;\n    }\n    float2 _9870 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _9873 = fract(uv);\n    float2 _9887 = fast::min(floor((_9873 * _9870) * float2(0.0078125)), ceil(_9870 * float2(0.0078125)) - float2(1.0));\n    int _9903 = (int(_9852.x) + (int(_9887.y) * int(_9852.y))) + int(_9887.x);\n    int param_1 = (_9840 + 8) + (_9903 >> 2);\n    float4 _9911 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _9914 = _9903 & 3;\n    float _9918;\n    if (_9914 == 0)\n    {\n        _9918 = _9911.x;\n    }\n    else\n    {\n        float _9926;\n        if (_9914 == 1)\n        {\n            _9926 = _9911.y;\n        }\n        else\n        {\n            float _9934;\n            if (_9914 == 2)\n            {\n                _9934 = _9911.z;\n            }\n            else\n            {\n                _9934 = _9911.w;\n            }\n            _9926 = _9934;\n        }\n        _9918 = _9926;\n    }\n    float _9948 = fast::max(_9918 - 1.0, 0.0);\n    float _9953 = floor(_9948 * 0.000244140625);\n    float _9958 = _9948 - (_9953 * 4096.0);\n    float _9962 = floor(_9958 * 0.015625);\n    float2 _9978 = fast::max(floor(info.yz * exp2(-_9953)), float2(1.0));\n    return float4((((float2(_9958 - (_9962 * 64.0), _9962) * 136.0) + float2(4.0)) + fast::clamp((_9873 * _9978) - (fast::min(floor(_9887 * exp2(float(level0) - _9953)), ceil(_9978 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _9978 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _10031 = dx * info.yz;\n    float2 _10036 = dy * info.yz;\n    float _10040 = dot(_10031, _10031);\n    float _10044 = dot(_10036, _10036);\n    float _10065 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10074 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10040, _10044), fast::max(_10040, _10044) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10065);\n    float _10077 = floor(_10074);\n    weight = _10074 - _10077;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10077);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10077 + 1.0, _10065));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _10104 = dx * tap.zw;\n    float2 _10109 = dy * tap.zw;\n    float _10117 = fast::max(length(_10104), length(_10109)) * side;\n    float _10121;\n    if (_10117 > 4.0)\n    {\n        _10121 = 4.0 / _10117;\n    }\n    else\n    {\n        _10121 = 1.0;\n    }\n    return float4(_10104 * _10121, _10109 * _10121);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _10163 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _10169 = fast::min(_10163, float2(128.0) - _10163);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_10169.x, _10169.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10248 = fa_linear_to_srgb(param);\n        c = _10248;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10256 = fa_srgb_to_linear(param_1);\n            c = _10256;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _693;\n    if (bool(i.front_facing))\n    {\n        _693 = i.world_normal;\n    }\n    else\n    {\n        _693 = -i.world_normal;\n    }\n    float3 _717 = fast::normalize(i.world_tangent.xyz - (_693 * dot(_693, i.world_tangent.xyz)));\n    float3 _744 = fast::normalize(((_717 * m.x) + ((cross(_693, _717) * i.world_tangent.w) * m.y)) + (_693 * m.z));\n    float3 _747;\n    if (bool(i.front_facing))\n    {\n        _747 = _744;\n    }\n    else\n    {\n        _747 = -_744;\n    }\n    return _747;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _10393 = dfdx(i.uv);\n    float2 _10397 = dfdy(i.uv);\n    float4 base_t;\n    if (_771.fa_vt[0].z > 0.5)\n    {\n        float4 param = _771.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10393;\n        float2 param_3 = _10397;\n        float param_4 = _771.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _10393;\n        float2 param_9 = _10397;\n        float4 param_10 = param_5;\n        float param_11 = _771.fa_vt[0].w;\n        float4 _10437 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10393;\n        float2 param_13 = _10397;\n        float4 param_14 = param_6;\n        float param_15 = _771.fa_vt[0].w;\n        float4 _10448 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_10437.xy, _10437.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_10448.xy, _10448.zw)), float4(param_7));\n        if (_771.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _771.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_771.fa_env_horizon.w));\n    }\n    float param_19 = _771.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10507 = fa_tex_fix(param_21, param_22);\n    float4 _14415 = base_t;\n    _14415.x = _10507.x;\n    _14415.y = _10507.y;\n    _14415.z = _10507.z;\n    base_t = _14415;\n    float4 _10521 = (_14415 * _771.fa_base_color) * i.vertex_color;\n    float3 _14075 = i.world_normal;\n    float2 _14098 = float2(0.0);\n    if (_771.fa_maps.z > 0.5)\n    {\n        float2 _10541 = dfdx(i.uv);\n        float2 _10545 = dfdy(i.uv);\n        float4 normal_t;\n        if (_771.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _771.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10541;\n            float2 param_26 = _10545;\n            float param_27 = _771.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _10541;\n            float2 param_32 = _10545;\n            float4 param_33 = param_28;\n            float param_34 = _771.fa_vt[1].w;\n            float4 _10584 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10541;\n            float2 param_36 = _10545;\n            float4 param_37 = param_29;\n            float param_38 = _771.fa_vt[1].w;\n            float4 _10595 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_10584.xy, _10584.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_10595.xy, _10595.zw)), float4(param_30));\n            if (_771.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _771.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_771.fa_env_horizon.w));\n        }\n        float param_42 = _771.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _10654 = fa_tex_fix(param_44, param_45);\n        float3 m = (_10654 * 2.0) - float3(1.0);\n        bool _10661 = _771.fa_layers_f.w > 0.5;\n        bool _10668;\n        if (_10661)\n        {\n            _10668 = _771.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10668 = _10661;\n        }\n        if (_10668)\n        {\n            _14098 = m.xy;\n        }\n        else\n        {\n            float3 _10677 = m;\n            float2 _10679 = _10677.xy * _771.fa_maps.x;\n            float3 _14424 = _10677;\n            _14424.x = _10679.x;\n            _14424.y = _10679.y;\n            m = _14424;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14424;\n            _14075 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _10693 = dfdx(i.uv);\n    float2 _10697 = dfdy(i.uv);\n    float4 mrt;\n    if (_771.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _771.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _10693;\n        float2 param_51 = _10697;\n        float param_52 = _771.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _10693;\n        float2 param_57 = _10697;\n        float4 param_58 = param_53;\n        float param_59 = _771.fa_vt[2].w;\n        float4 _10736 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _10693;\n        float2 param_61 = _10697;\n        float4 param_62 = param_54;\n        float param_63 = _771.fa_vt[2].w;\n        float4 _10747 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_10736.xy, _10736.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_10747.xy, _10747.zw)), float4(param_55));\n        if (_771.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _771.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_771.fa_env_horizon.w));\n    }\n    float param_67 = _771.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _10805 = fa_tex_fix(param_69, param_70);\n    float4 _14428 = mrt;\n    _14428.x = _10805.x;\n    _14428.y = _10805.y;\n    _14428.z = _10805.z;\n    mrt = _14428;\n    float2 _10829 = dfdx(i.uv);\n    float2 _10833 = dfdy(i.uv);\n    float4 occ_t;\n    if (_771.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _771.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _10829;\n        float2 param_74 = _10833;\n        float param_75 = _771.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _10829;\n        float2 param_80 = _10833;\n        float4 param_81 = param_76;\n        float param_82 = _771.fa_vt[3].w;\n        float4 _10872 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _10829;\n        float2 param_84 = _10833;\n        float4 param_85 = param_77;\n        float param_86 = _771.fa_vt[3].w;\n        float4 _10883 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_10872.xy, _10872.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_10883.xy, _10883.zw)), float4(param_78));\n        if (_771.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _771.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_771.fa_env_horizon.w));\n    }\n    float param_90 = _771.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _10942 = fa_tex_fix(param_92, param_93);\n    float2 _10954 = dfdx(i.uv);\n    float2 _10958 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_771.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _771.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _10954;\n        float2 param_97 = _10958;\n        float param_98 = _771.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _10954;\n        float2 param_103 = _10958;\n        float4 param_104 = param_99;\n        float param_105 = _771.fa_vt[4].w;\n        float4 _10997 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _10954;\n        float2 param_107 = _10958;\n        float4 param_108 = param_100;\n        float param_109 = _771.fa_vt[4].w;\n        float4 _11008 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_10997.xy, _10997.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11008.xy, _11008.zw)), float4(param_101));\n        if (_771.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _771.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_771.fa_env_horizon.w));\n    }\n    float param_113 = _771.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11072 = fa_tex_fix(param_115, param_116);\n    float _14080 = _771.fa_layers_a.x;\n    float _14081 = _771.fa_layers_a.y;\n    float _14084 = _771.fa_layers_a.z;\n    float _14083 = _771.fa_layers_b.w;\n    float _14086 = _771.fa_layers_c.x;\n    if (_771.fa_layers_c.z > 0.5)\n    {\n        if (mod(_771.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _14080 *= _10942.y;\n            _14081 *= _10942.z;\n            _14083 *= occ_t.w;\n        }\n        if (_771.fa_layers_c.z > 1.5)\n        {\n            _14084 *= mrt.x;\n            _14086 *= mrt.w;\n        }\n    }\n    return Surface{ _10521.xyz, _10521.w, _14075, fast::clamp(_771.fa_pbr.x * _10805.z, 0.0, 1.0), fast::clamp(_771.fa_pbr.y * _10805.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_771.fa_maps.y * (_10942.x - 1.0)), _771.fa_emissive.xyz + (_771.fa_model_emissive.xyz * _11072), _14080, _14081, _771.fa_layers_b.xyz, _14083, _14084, _771.fa_layers_a.w, _14086, _771.fa_layers_c.y, _771.fa_layers_d.xyz, _771.fa_tr_a.x, _771.fa_tr_a.y, _771.fa_tr_b.xyz, _771.fa_tr_a.z, _771.fa_layers_e.x, _771.fa_layers_e.y, _771.fa_layers_e.z, _771.fa_layers_f.xyz, _771.fa_layers_e.w, _14098 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2124 = rect.zw - rect.xy;\n    float2 _2128 = _2124 * atlas;\n    float2 _2132 = ddx * _2128;\n    float2 _2136 = ddy * _2128;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2124)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2132, _2132), dot(_2136, _2136)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2169 = _771.fa_counts.y < 0.5;\n    bool _2176;\n    if (!_2169)\n    {\n        _2176 = _771.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2176 = _2169;\n    }\n    if (_2176)\n    {\n        return;\n    }\n    float3 _2182 = dfdx(world_pos);\n    float3 _2185 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2189 = fa_cluster_texel(param, _771, fa_light_tex, fa_shadow_smp);\n    int _2193 = int(_2189.w);\n    if (_2193 < 1)\n    {\n        return;\n    }\n    int _2203 = int(_771.fa_counts.y + 0.5);\n    int param_1 = _2203;\n    float4 _2207 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2210 = _2207.yz;\n    int _2214 = int(_2207.w);\n    int param_2 = _2203 + 1;\n    float4 _2219 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2220 = _2219.x;\n    int _2226 = int(_771.fa_counts.w + 0.5) - 1;\n    int _2230 = int(_2189.z);\n    float3 _2495;\n    for (int k = 0; k < _2193; k++)\n    {\n        int _2243 = _2230 + k;\n        int param_3 = _2214 + (_2243 >> 2);\n        int _2260 = (_2203 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2243 & 3]) * 7);\n        int param_4 = _2260 + 6;\n        float4 _2265 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2265.w + 0.5) >> _2226) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2260;\n        float4 _2280 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2260 + 1;\n        float4 _2285 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2260 + 2;\n        float4 _2290 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2293 = _2280.xyz;\n        float _2298 = dot(_2293, world_pos) + _2280.w;\n        float3 _2300 = _2285.xyz;\n        float _2305 = dot(_2300, world_pos) + _2285.w;\n        float3 _2307 = _2290.xyz;\n        float _2312 = dot(_2307, world_pos) + _2290.w;\n        bool _2317 = abs(_2298) > 0.5;\n        bool _2325;\n        if (!_2317)\n        {\n            _2325 = abs(_2305) > 0.5;\n        }\n        else\n        {\n            _2325 = _2317;\n        }\n        bool _2333;\n        if (!_2325)\n        {\n            _2333 = abs(_2312) > 0.5;\n        }\n        else\n        {\n            _2333 = _2325;\n        }\n        if (_2333)\n        {\n            continue;\n        }\n        float _2348 = fast::clamp(dot(geo_normal, fast::normalize(_2307)) * _2265.z, 0.0, 1.0);\n        if (_2348 <= 0.0)\n        {\n            continue;\n        }\n        float _2368 = (fast::clamp((0.5 - abs(_2312)) * 10.0, 0.0, 1.0) * _2348) * _2265.x;\n        float2 _2376 = float2(_2298 + 0.5, 0.5 - _2305);\n        float2 _2386 = float2(dot(_2293, _2182), dot(_2300, _2182));\n        float2 _2396 = float2(dot(_2293, _2185), dot(_2300, _2185));\n        int param_8 = _2260 + 5;\n        float4 _2401 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2260 + 3;\n        float4 _2406 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2260 + 4;\n        float4 _2411 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2401.xyz;\n        bool _2421 = _2406.z > _2406.x;\n        if (_2421)\n        {\n            float4 param_11 = _2406;\n            float2 param_12 = _2376;\n            float2 param_13 = _2210;\n            float2 param_14 = _2386;\n            float2 param_15 = _2396;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2220 > 0.5) && (_2220 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2447 = fa_dc_to_linear(param_16);\n                float4 _14176 = tx;\n                _14176.x = _2447.x;\n                _14176.y = _2447.y;\n                _14176.z = _2447.z;\n                tx = _14176;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2368 * tex_a) * _2401.w, 0.0, 1.0)));\n        if (_2411.z > _2411.x)\n        {\n            float4 param_17 = _2411;\n            float2 param_18 = _2376;\n            float2 param_19 = _2210;\n            float2 param_20 = _2386;\n            float2 param_21 = _2396;\n            float4 _2491 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2220 > 1.5)\n            {\n                float3 param_22 = _2491.xyz;\n                float3 _2501 = fa_dc_to_srgb(param_22);\n                _2495 = _2501;\n            }\n            else\n            {\n                _2495 = _2491.xyz;\n            }\n            float3 _2510 = (_2495 * 2.0) - float3(1.0);\n            float2 _2515 = _2510.xy * _2265.y;\n            float3 _2537 = (fast::normalize(_2293) * _2515.x) + (fast::normalize(_2300) * _2515.y);\n            float3 _2540 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2540, fast::normalize((_2540 * fast::max(_2510.z, 0.0500000007450580596923828125)) + (_2537 - (_2540 * dot(_2540, _2537)))), float3(fast::clamp(_2368 * (_2421 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _11401 = ix < org.x;\n    bool _11410;\n    if (!_11401)\n    {\n        _11410 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11410 = _11401;\n    }\n    bool _11418;\n    if (!_11410)\n    {\n        _11418 = iz < org.y;\n    }\n    else\n    {\n        _11418 = _11410;\n    }\n    bool _11427;\n    if (!_11418)\n    {\n        _11427 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11427 = _11418;\n    }\n    if (_11427)\n    {\n        return 0.0;\n    }\n    int _11437 = ((ix & 31) * 32) + (iz & 31);\n    int _11442 = base + (_11437 >> 2);\n    float4 _11453 = fa_light_tex.read(uint2(int2(_11442 & 1023, _11442 >> 10)), 0);\n    int _11456 = _11437 & 3;\n    float _11460;\n    if (_11456 == 0)\n    {\n        _11460 = _11453.x;\n    }\n    else\n    {\n        float _11468;\n        if (_11456 == 1)\n        {\n            _11468 = _11453.y;\n        }\n        else\n        {\n            float _11476;\n            if (_11456 == 2)\n            {\n                _11476 = _11453.z;\n            }\n            else\n            {\n                _11476 = _11453.w;\n            }\n            _11468 = _11476;\n        }\n        _11460 = _11468;\n    }\n    return float(y < (_11460 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_771.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _11506 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _11511 = _11506.xz - float2(0.5);\n    float2 _11514 = floor(_11511);\n    float2 _11518 = _11511 - _11514;\n    int _11522 = int(_11514.x);\n    int _11526 = int(_11514.y);\n    int _11530 = int(_771.fa_weather3.x);\n    int2 _11538 = int2(int(_771.fa_weather3.y), int(_771.fa_weather3.z));\n    int param = _11522;\n    int param_1 = _11526;\n    float _11546 = _11506.y;\n    float param_2 = _11546;\n    int param_3 = _11530;\n    int2 param_4 = _11538;\n    int _11554 = _11522 + 1;\n    int param_5 = _11554;\n    int param_6 = _11526;\n    float param_7 = _11546;\n    int param_8 = _11530;\n    int2 param_9 = _11538;\n    int _11568 = _11526 + 1;\n    int param_10 = _11522;\n    int param_11 = _11568;\n    float param_12 = _11546;\n    int param_13 = _11530;\n    int2 param_14 = _11538;\n    int param_15 = _11554;\n    int param_16 = _11568;\n    float param_17 = _11546;\n    int param_18 = _11530;\n    int2 param_19 = _11538;\n    float _11598 = _11518.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _11598), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _11598), _11518.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _771)\n{\n    return _771.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _11188 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _11198 = _11188 + float3(dot(_11188, _11188.yzx + float3(33.3300018310546875)));\n    return fract((_11198.x + _11198.y) * _11198.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _11212 = floor(p);\n    float2 _11215 = fract(p);\n    float2 _11223 = (_11215 * _11215) * (float2(3.0) - (_11215 * 2.0));\n    float2 _11228 = mod(_11212, float2(period));\n    float2 _11235 = mod(_11212 + float2(1.0), float2(period));\n    float2 param = _11228;\n    float2 param_1 = float2(_11235.x, _11228.y);\n    float _11247 = _11223.x;\n    float2 param_2 = float2(_11228.x, _11235.y);\n    float2 param_3 = _11235;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11247), mix(fa_hash21(param_2), fa_hash21(param_3), _11247), _11223.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _771)\n{\n    float _11290 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11290 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _11298 = xz * 3.0;\n    float2 _11304 = mod(floor(_11298), float2(3840.0));\n    float2 param = _11304 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _11322 = fract(_11298) - float2(0.5);\n    float2 param_1 = _11304 + float2(3.0);\n    float2 param_2 = _11304 + float2(29.0);\n    float2 _11340 = _11322 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _11304 + float2(17.0);\n    float _11352 = fract((_771.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _11355 = length(_11340);\n    float _11360 = _11355 - (_11352 * 0.3499999940395355224609375);\n    return (_11340 / float2(fast::max(_11355, 9.9999997473787516355514526367188e-05))) * ((sin(_11360 * 70.0) * (((1.0 - _11352) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11360)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_11322.x), abs(_11322.y))))) * _11290);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _11614 = fast::clamp(_771.fa_weather.x, 0.0, 1.0);\n    float wet = _11614;\n    float _11618 = fast::clamp(_771.fa_weather.y, 0.0, 1.0);\n    float snow = _11618;\n    float _11622 = fast::clamp(_771.fa_weather.w, 0.0, 1.0);\n    float pud = _11622;\n    if (((_11614 <= 0.0) && (_11618 <= 0.0)) && (_11622 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11640 = 1.0 - fa_shelter(param, _771, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _11642 = wet;\n    float _11643 = _11642 * _11640;\n    wet = _11643;\n    float _11645 = snow;\n    float _11646 = _11645 * _11640;\n    snow = _11646;\n    float _11648 = pud;\n    float _11649 = _11648 * _11640;\n    pud = _11649;\n    if (((_11643 <= 0.0) && (_11646 <= 0.0)) && (_11649 <= 0.0))\n    {\n        return;\n    }\n    float3 _11664 = s.normal;\n    float _11668 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_11664).y);\n    float _11671 = s.metallic;\n    float _11673 = 1.0 - fast::clamp(_11671, 0.0, 1.0);\n    float _11677 = 1.0 - _11668;\n    float _11678 = wet * _11677;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11678) * _11673));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _11678);\n    float _11701 = (0.300000011920928955078125 * _11678) * _11673;\n    if (_11701 > s.clearcoat)\n    {\n        s.clearcoat = _11701;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11714;\n    if (pud > 0.0)\n    {\n        _11714 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11714 = 0.0;\n    }\n    if (_11714 > 0.0)\n    {\n        float2 _11732 = fa_world_pos.xz + fa_weather_origin(_771);\n        float2 param_1 = _11732 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_11732 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11765 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11714) * _11677;\n        if (_11765 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_11765));\n            float _11780 = fast::clamp(_771.fa_weather2.x, 0.0, 1.0);\n            if (_11780 > 0.0)\n            {\n                float2 param_5 = _11732;\n                float param_6 = _11780;\n                float param_7 = fa_footprint;\n                float2 _11792 = fa_ripples(param_5, param_6, param_7, _771);\n                n += (float3(_11792.x, 0.0, _11792.y) * _11765);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11765));\n            s.metallic *= (1.0 - _11765);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11765);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11765);\n            s.clearcoat = fast::max(s.clearcoat, _11765);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_771.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_11668 * 0.949999988079071044921875));\n    s.metallic *= _11677;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11668);\n    s.clearcoat *= _11677;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _10202)\n{\n    if (alpha < _10202.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771)\n{\n    float _777;\n    if (gl_FragCoord.x >= _771.fa_stereo_px.x)\n    {\n        _777 = _771.fa_stereo_px.x;\n    }\n    else\n    {\n        _777 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_777, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771)\n{\n    if (_771.fa_gi.w != 0.0)\n    {\n        float _805 = fa_dither_noise(gl_FragCoord, _771);\n        bool _808;\n        if (_771.fa_gi.w > 0.0)\n        {\n            _808 = _805 >= _771.fa_gi.w;\n        }\n        else\n        {\n            _808 = _805 < (-_771.fa_gi.w);\n        }\n        if (_808)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6529 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6537 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6540 = int(_6529);\n    int _6543 = int(_6537);\n    float _6553 = _6537 - float(_6543);\n    int _6608 = (_6540 * 9) + _6543;\n    int _6628 = ((_6540 + 1) * 9) + _6543;\n    return mix(mix(_6604[_6608], _6604[_6608 + 1], _6553), mix(_6604[_6628], _6604[_6628 + 1], _6553), _6529 - float(_6540));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13984 = false;\n    float _13985 = 1.0;\n    float _13986 = 1.0;\n    float _13987 = 1.0;\n    float _13988 = 0.0;\n    float _13989 = 0.0;\n    float _13990 = 0.0;\n    float _13991 = 0.0;\n    float _13993 = 1.0;\n    bool _13994 = false;\n    float3 _13995 = float3(0.0);\n    float _13996 = 1.0;\n    float _13997 = 1.0;\n    float _13998 = 1.0;\n    float _13999 = 0.0;\n    float _14000 = 0.0;\n    float3 _14001 = float3(1.0, 0.0, 0.0);\n    float3 _14002 = float3(0.0, 0.0, 1.0);\n    float _14003 = 1.0;\n    float _14004 = 1.0;\n    bool _14005 = false;\n    float _14006 = 0.0;\n    float3 _14007 = float3(1.0, 0.0, 0.0);\n    float _14008 = 0.0;\n    float _14009 = 0.0;\n    float3 _14010 = float3(1.0);\n    float _14011 = 0.0;\n    float _6687 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6691 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6696 = (_6687 != 1.0) || (_6691 != 1.5);\n    bool _6704;\n    if (!_6696)\n    {\n        _6704 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6704 = _6696;\n    }\n    if (_6704)\n    {\n        float _6712 = (_6691 - 1.0) / (_6691 + 1.0);\n        f0 = mix(fast::min(float3(_6712 * _6712) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6687, s.albedo, float3(metallic));\n        _13985 = mix(_6687, 1.0, metallic);\n        _13984 = true;\n    }\n    float _6739 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6739 > 0.0)\n    {\n        float _6747 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13988 = _6739;\n        _13989 = _6747;\n        float _6754 = _6747 * _6747;\n        _13990 = _6754;\n        _13991 = _6754 * _6754;\n        float _6766 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13993 = _6766;\n        _13986 = 1.0 - (_6739 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6766, 0.0, 1.0), 5.0))));\n        _13984 = true;\n    }\n    float3 _6785 = fast::max(s.sheen_color, float3(0.0));\n    float _6794 = fast::max(_6785.x, fast::max(_6785.y, _6785.z));\n    if (_6794 > 0.0)\n    {\n        float _6802 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13994 = true;\n        _13995 = _6785;\n        _13996 = _6802;\n        _13997 = _6802 * _6802;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6802;\n        float _6819 = fa_sheen_albedo(param, param_1);\n        _13999 = _6819;\n        _13998 = 1.0 - fast::min(_6794 * _6819, 1.0);\n        _13984 = true;\n    }\n    _13987 = _13986 * _13998;\n    float _6838 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6838 != 0.0)\n    {\n        float3 _6853 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6853;\n        if (dot(_6853, _6853) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6869 = t;\n        float3 _6870 = fast::normalize(_6869);\n        t = _6870;\n        float3 _6895 = fast::normalize((_6870 * cos(s.anisotropy_rotation)) + ((cross(n, _6870) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14001 = _6895;\n        _14002 = cross(n, _6895);\n        float _6905 = roughness * roughness;\n        float _6911 = mix(_6905, 1.0, _6838 * _6838);\n        bool _6913 = _6838 > 0.0;\n        _14003 = _6913 ? _6911 : _6905;\n        _14004 = _6913 ? _6905 : _6911;\n        _14000 = _6838;\n        _13984 = true;\n    }\n    float _6930 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6930 > 0.0)\n    {\n        float3 _6945 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6945;\n        if (dot(_6945, _6945) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6960 = t_1;\n        float3 _6961 = fast::normalize(_6960);\n        t_1 = _6961;\n        float3 _6970 = cross(n, _6961) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14007 = fast::normalize((t_1 * s.hair_flow.x) + (_6970 * s.hair_flow.y));\n        }\n        else\n        {\n            _14007 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6970 * sin(s.anisotropy_rotation)));\n        }\n        _14005 = true;\n        _14006 = _6930;\n        _14008 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _14009 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14010 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _14011 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6930;\n        _13984 = true;\n    }\n    return FaLayers{ short(_13984), _13985, _13986, _13987, _13988, _13989, _13990, _13991, i.world_normal, _13993, short(_13994), _13995, _13996, _13997, _13998, _13999, _14000, _14001, _14002, _14003, _14004, short(_14005), _14006, _14007, _14008, _14009, _14010, _14011 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _771, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_771.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5689 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5689;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _771)\n{\n    return 1.0 + (3.0 * fast::clamp(_771.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _771, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6341 = (1.0 - _771.fa_rpa_tile.w) - _771.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6346 = _771.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6341 > 0.0005000000237487256526947021484375)\n    {\n        if (_6346)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _771.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _771, fa_env_smp, fa_probe_atlas) * _6341;\n            }\n        }\n        else\n        {\n            amb = _771.fa_ambient.xyz * _6341;\n        }\n    }\n    bool _6396 = _771.fa_rpa_tile.w > 0.0;\n    if (_6396)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _771.fa_rpa_tile.xy;\n            float param_4 = _771.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _771, fa_env_smp, fa_probe_atlas) * _771.fa_rpa_tile.w);\n        }\n    }\n    bool _6427 = _771.fa_rpb_tile.w > 0.0;\n    if (_6427)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _771.fa_rpb_tile.xy;\n            float param_7 = _771.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _771, fa_env_smp, fa_probe_atlas) * _771.fa_rpb_tile.w);\n        }\n    }\n    if ((_6346 || _6396) || _6427)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_771);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5709 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5712 = _5709.x;\n    float _5714 = _5709.z;\n    float2 e = float2(_5712, _5714);\n    if (_5709.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5714)) * ((_5712 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5712)) * ((_5714 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _11880 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _11885 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _11890 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11895 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11898 = _11895.z < 0.5;\n    bool _11906;\n    if (!_11898)\n    {\n        _11906 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11906 = _11898;\n    }\n    if (_11906)\n    {\n        return float3(0.0);\n    }\n    float _11913 = fast::max(_11880.w, 9.9999997473787516355514526367188e-05);\n    float3 _11916 = _11885.xyz;\n    float3 _11920 = _11880.xyz;\n    float3 _11924 = (fa_world_pos - _11920) / float3(_11913);\n    float3 _11933 = fast::min(_11924 + float3(0.5), (_11916 - float3(0.5)) - _11924);\n    float _11942 = fast::min(_11933.x, fast::min(_11933.y, _11933.z));\n    if (!(_11942 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11957 = _11916 - float3(1.0);\n    float3 _11958 = fast::clamp(_11924, float3(0.0), _11957);\n    float3 _11966 = fast::min(floor(_11958), fast::max(_11916 - float3(2.0), float3(0.0)));\n    float3 _11970 = _11958 - _11966;\n    float3 _11981 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11913));\n    int _11986 = int(_11890.y + 0.5);\n    float _11991 = 0.3257350027561187744140625 * n.y;\n    float _11995 = 0.3257350027561187744140625 * n.z;\n    float _11999 = 0.3257350027561187744140625 * n.x;\n    float _12006 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12013 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12022 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12029 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12042 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12049 = 8 + int(_11895.w);\n    float _12076;\n    float _12089;\n    float _12103;\n    for (int k = 0; k < _12049; k++)\n    {\n        float _12062 = float(k & 1);\n        float _12066 = float((k >> 1) & 1);\n        float _12070 = float((k >> 2) & 1);\n        if (_12062 > 0.5)\n        {\n            _12076 = _11970.x;\n        }\n        else\n        {\n            _12076 = 1.0 - _11970.x;\n        }\n        if (_12066 > 0.5)\n        {\n            _12089 = _11970.y;\n        }\n        else\n        {\n            _12089 = 1.0 - _11970.y;\n        }\n        if (_12070 > 0.5)\n        {\n            _12103 = _11970.z;\n        }\n        else\n        {\n            _12103 = 1.0 - _11970.z;\n        }\n        float _12113 = (_12076 * _12089) * _12103;\n        if (!(_12113 > 0.0))\n        {\n            continue;\n        }\n        float3 _12126 = fast::min(_11966 + float3(_12062, _12066, _12070), _11957);\n        int _12146 = int(((_11890.x + _12126.x) + (_11885.x * (_12126.y + (_11885.y * _12126.z)))) + 0.5);\n        float2 _12160 = float2(float(_12146 % _11986) * 10.0, 1024.0 + (float(_12146 / _11986) * 11.0));\n        float2 param_4 = _12160 + float2(9.5, 10.5);\n        float4 _12168 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _12171 = _12168.y < 0.5;\n        bool _12180;\n        if (!_12171)\n        {\n            _12180 = _12168.x > _11895.y;\n        }\n        else\n        {\n            _12180 = _12171;\n        }\n        if (_12180)\n        {\n            continue;\n        }\n        float3 _12192 = _11981 - (_11920 + (_12126 * _11913));\n        float _12195 = length(_12192);\n        float3 _12201 = _12192 / float3(fast::max(_12195, 9.9999997473787516355514526367188e-05));\n        float _12211 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_12201, n) + 1.0) * 0.5);\n        float w = _12113 * (_12211 * _12211);\n        float3 param_5 = _12201;\n        float2 param_6 = (_12160 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _12230 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _12237 = _12195 / fast::max(_11890.z, 9.9999997473787516355514526367188e-05);\n        float _12240 = _12230.x;\n        if (_12237 > _12240)\n        {\n            float _12253 = fast::max(_12230.y - (_12240 * _12240), 0.0);\n            float _12258 = _12237 - _12240;\n            float _12267 = _12253 / fast::max(_12253 + (_12258 * _12258), 9.9999999600419720025001879548654e-13);\n            w *= ((_12267 * _12267) * _12267);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _12160 + float2(0.5, 10.5);\n        float2 param_8 = _12160 + float2(1.5, 10.5);\n        float2 param_9 = _12160 + float2(2.5, 10.5);\n        float2 param_10 = _12160 + float2(3.5, 10.5);\n        float2 param_11 = _12160 + float2(4.5, 10.5);\n        float2 param_12 = _12160 + float2(5.5, 10.5);\n        float2 param_13 = _12160 + float2(6.5, 10.5);\n        float2 param_14 = _12160 + float2(7.5, 10.5);\n        float2 param_15 = _12160 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11991)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11995)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11999)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12006)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12013)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12022)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12029)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12042)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11942 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12390;\n    if (_771.fa_gi.z > 0.5)\n    {\n        _12390 = _11895.x;\n    }\n    else\n    {\n        _12390 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_11890.w * _12390);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _12411 = _771.fa_stereo_px.x > 0.0;\n    bool _12419;\n    if (_12411)\n    {\n        _12419 = gl_FragCoord.x >= _771.fa_stereo_px.x;\n    }\n    else\n    {\n        _12419 = _12411;\n    }\n    float4 _12420;\n    if (_12419)\n    {\n        _12420 = _771.fa_camera_pos_r;\n    }\n    else\n    {\n        _12420 = _771.fa_camera_pos;\n    }\n    float3 _12432 = fast::normalize(_12420.xyz - fa_world_pos);\n    int _12437 = int(_771.fa_gi.x + 0.5);\n    int _12442 = int(_771.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12442) && (k < 8); k++)\n    {\n        int param = _12437 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12432;\n        float3 _12467 = fa_gi_grid(param, param_1, param_2, param_3, _771, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _12472 = param_3 * left;\n        acc += (_12467 * _12472);\n        left -= _12472;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_771.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12501 = fa_gi_light(param, param_1, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _12501;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _771, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_771.fa_gi_px.x > 0.5)\n    {\n        float4 _12542 = float4(fa_world_pos, 1.0);\n        float2 _12561 = float2(dot(_771.fa_ct_vpx, _12542), dot(_771.fa_ct_vpy, _12542)) / float2(fast::max(dot(_771.fa_ct_vpw, _12542), 9.9999997473787516355514526367188e-05));\n        float _12570;\n        if (_771.fa_ct_a.y > 0.5)\n        {\n            _12570 = (_12561.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12570 = 0.5 - (_12561.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_12561.x * 0.5) + 0.5, _12570) * _771.fa_ct_a.zw), int2(0), int2(_771.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_771.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _771.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _771, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_771.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_771.fa_cl_info.x) + int(_771.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _771, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _771)\n{\n    return li * ((_771.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8517;\n    if (fa_lm.z > 0.5)\n    {\n        _8517 = 0.0;\n    }\n    else\n    {\n        _8517 = 1.0 - fast::clamp(_771.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8530 = _771.fa_gi_px.y > 0.5;\n    if ((_8517 >= 1.0) && (!_8530))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _771) + 3;\n    float4 _8545 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8560;\n    if (_8530)\n    {\n        _8560 = (int(_8545.y + 0.5) & (int(_771.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8560 = _8530;\n    }\n    if (_8560)\n    {\n        return 0.0;\n    }\n    bool _8565 = _8517 < 1.0;\n    bool _8571;\n    if (_8565)\n    {\n        _8571 = _8545.w > 0.5;\n    }\n    else\n    {\n        _8571 = _8565;\n    }\n    return _8571 ? _8517 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _771) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _771);\n    float3 _8826 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8832;\n    if (fa_light_type(param_2, _771, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8832 = fast::normalize(_8826);\n    }\n    else\n    {\n        _8832 = fast::normalize(_8826 - world_pos);\n    }\n    float3 _8847;\n    if (dot(gn, _8832) < 0.0)\n    {\n        _8847 = -gn;\n    }\n    else\n    {\n        _8847 = gn;\n    }\n    return _8847;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1123 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1136 = (c - (ru * hx)) - p;\n        float3 _1142 = ru * (2.0 * hx);\n        float _1148 = fast::max(dot(_1142, _1142), 9.9999999392252902907785028219223e-09);\n        float _1152 = dot(_1136, _1142);\n        float t = fast::clamp((-_1152) / _1148, 0.0, 1.0);\n        if (_1123)\n        {\n            float _1167 = dot(r, _1142);\n            float _1173 = _1148 - (_1167 * _1167);\n            if (abs(_1173) > (9.9999997473787516355514526367188e-06 * _1148))\n            {\n                t = fast::clamp(((dot(r, _1136) * _1167) - _1152) / _1173, 0.0, 1.0);\n            }\n        }\n        return (p + _1136) + (_1142 * t);\n    }\n    float3 q = p;\n    float _1205 = dot(r, axis);\n    bool _1213;\n    if (_1123)\n    {\n        _1213 = abs(_1205) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1213 = _1123;\n    }\n    if (_1213)\n    {\n        float _1223 = dot(c - p, axis) / _1205;\n        if (_1223 > 0.0)\n        {\n            q = p + (r * _1223);\n        }\n    }\n    float3 _1236 = q - c;\n    float2 xy = float2(dot(_1236, ru), dot(_1236, uu));\n    if (shape > 0.5)\n    {\n        float _1251 = length(xy);\n        if (_1251 > hx)\n        {\n            xy *= (hx / _1251);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _825 = abs(d);\n    float _827 = _825.x;\n    float _829 = _825.y;\n    bool _830 = _827 >= _829;\n    bool _838;\n    if (_830)\n    {\n        _838 = _827 >= _825.z;\n    }\n    else\n    {\n        _838 = _830;\n    }\n    int _839;\n    if (_838)\n    {\n        _839 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _853;\n        if (_829 >= _825.z)\n        {\n            _853 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _853 = (d.z > 0.0) ? 4 : 5;\n        }\n        _839 = _853;\n    }\n    return _839;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1042 = dot(d, right);\n    float _1046 = dot(d, up);\n    float _1057;\n    if (((_1042 * _1042) + (_1046 * _1046)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1057 = precise::atan2(_1046, _1042) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1057 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1057 - floor(_1057)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1289 = fa_light_base(param, _771);\n    bool _1293 = _771.fa_ambient.w > 4.5;\n    int param_1 = _1289;\n    float4 _1297 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1289 + 1;\n    float4 _1302 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1305 = _1302.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1317 = _1293 && (_1305 > 2.5);\n    fa_light_is_area = _1317;\n    bool _1319 = _1305 < 0.5;\n    float3 l;\n    if (_1319)\n    {\n        l = fast::normalize(_1297.xyz);\n        if (_1293)\n        {\n            int param_3 = _1289 + 6;\n            float4 _1333 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1333.z > 0.5)\n            {\n                int param_4 = _1289 + 4;\n                float4 _1343 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1289 + 5;\n                float4 _1348 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1333.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1343.xyz) * _1343.w, (-dot(world_pos, _1348.xyz)) * _1348.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1378 = _1297.xyz;\n        float3 _1380 = _1378 - world_pos;\n        float3 to_light = _1380;\n        float _1383 = length(_1380);\n        float reach = _1383;\n        bool front = true;\n        if (_1317)\n        {\n            int param_8 = _1289 + 7;\n            reach = fast::max(_1383 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1289 + 4;\n            float4 _1407 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1289 + 5;\n            float4 _1412 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1289 + 6;\n            float4 _1417 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1418 = _1417.w;\n            int param_12 = _1289 + 2;\n            float3 _1425 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1427 = _1418 > 1.5;\n            bool _1435;\n            if (!_1427)\n            {\n                _1435 = dot(_1425, to_light) < 0.0;\n            }\n            else\n            {\n                _1435 = _1427;\n            }\n            front = _1435;\n            float3 r = float3(0.0);\n            bool _1441 = _771.fa_stereo_px.x > 0.0;\n            bool _1449;\n            if (_1441)\n            {\n                _1449 = gl_FragCoord.x >= _771.fa_stereo_px.x;\n            }\n            else\n            {\n                _1449 = _1441;\n            }\n            float4 _1450;\n            if (_1449)\n            {\n                _1450 = _771.fa_camera_pos_r;\n            }\n            else\n            {\n                _1450 = _771.fa_camera_pos;\n            }\n            float3 _1463 = _1450.xyz - world_pos;\n            bool _1467 = dot(n, n) > 0.5;\n            bool _1475;\n            if (_1467)\n            {\n                _1475 = dot(_1463, _1463) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1475 = _1467;\n            }\n            if (_1475)\n            {\n                r = reflect(-fast::normalize(_1463), fast::normalize(n));\n            }\n            float3 param_13 = _1378;\n            float3 param_14 = _1425;\n            float3 param_15 = _1407.xyz;\n            float3 param_16 = _1412.xyz;\n            float param_17 = _1407.w;\n            float param_18 = _1412.w;\n            float param_19 = _1418;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1511 = length(to_light);\n        dist = _1511;\n        l = to_light / float3(fast::max(_1511, 9.9999997473787516355514526367188e-05));\n        float _1525 = reach / fast::max(_1297.w, 0.001000000047497451305389404296875);\n        float _1531 = fast::clamp(1.0 - (_1525 * _1525), 0.0, 1.0);\n        float _1533;\n        if (front)\n        {\n            _1533 = _1531 * _1531;\n        }\n        else\n        {\n            _1533 = 0.0;\n        }\n        atten = _1533;\n        bool _1544 = _1305 < 2.5;\n        if ((_1305 > 1.5) && _1544)\n        {\n            int param_22 = _1289 + 2;\n            float4 _1552 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1562 = _1552.w;\n            int param_23 = _1289 + 3;\n            float4 _1567 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1568 = _1567.x;\n            float cos_inner = _1568;\n            if (_1568 > 1.5)\n            {\n                cos_inner = mix(_1562, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1562, cos_inner, dot(-l, fast::normalize(_1552.xyz)));\n        }\n        if (_1293 && (_1305 < 1.5))\n        {\n            int param_24 = _1289 + 6;\n            float4 _1592 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1592.z > 0.5)\n            {\n                float3 _1600 = -to_light;\n                int param_25 = _1289 + 4;\n                int param_26 = _1289 + 5;\n                float3 _1614 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1618 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1627 = float3(dot(_1600, _1614), dot(_1600, _1618), dot(_1600, cross(_1614, _1618)));\n                float3 param_27 = _1627;\n                int _1631 = fa_cube_face(param_27);\n                int param_28 = _1631;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1658 = float2(dot(_1627, cross(param_29, param_30)), dot(_1627, param_30)) / float2(fast::max(dot(_1627, param_29), 9.9999997473787516355514526367188e-05));\n                int _1662 = _1631 / 3;\n                float2 param_31 = _1592.xy + (float2(float(_1631 - (_1662 * 3)), float(_1662)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1658.x), 0.5 - (0.5 * _1658.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1289 + 7;\n            float4 _1692 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1692.z > 0.5)\n            {\n                int param_34 = _1289 + 2;\n                int param_35 = _1289 + 4;\n                int param_36 = _1289 + 5;\n                float2 param_37 = _1692.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1293 && _1544)\n            {\n                int param_42 = _1289 + 6;\n                float4 _1739 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1289 + 7;\n                float4 _1744 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1747 = _1739.z > 0.5;\n                bool _1754;\n                if (!_1747)\n                {\n                    _1754 = _1744.z > 0.5;\n                }\n                else\n                {\n                    _1754 = _1747;\n                }\n                if (_1754)\n                {\n                    int param_44 = _1289 + 2;\n                    float4 _1761 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1765 = fast::normalize(_1761.xyz);\n                    int param_45 = _1289 + 4;\n                    float4 _1770 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1289 + 5;\n                    float4 _1775 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1747)\n                    {\n                        float3 _1783 = -to_light;\n                        float _1790 = _1761.w;\n                        float _1806 = 0.5 / fast::max(dot(_1783, _1765) * (sqrt(fast::max(1.0 - (_1790 * _1790), 0.0)) / fast::max(_1790, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1739.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1783, _1770.xyz) * _1806), 0.5 - (dot(_1783, _1775.xyz) * _1806));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1744.z > 0.5)\n                    {\n                        float2 param_49 = _1744.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1765;\n                        float3 param_52 = _1770.xyz;\n                        float3 param_53 = _1775.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13972 = _1302.xyz * atten;\n    if (_1293)\n    {\n        _13972 *= fa_light_tint;\n    }\n    int _1875;\n    if (_1319)\n    {\n        _1875 = 0;\n    }\n    else\n    {\n        _1875 = ((_1305 > 1.5) && (_1305 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13972, atten, 1.0, dist, _1875 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2627)\n{\n    float _2615;\n    if (i == 0)\n    {\n        _2615 = _2627.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2633;\n        if (i == 1)\n        {\n            _2633 = _2627.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2641;\n            if (i == 2)\n            {\n                _2641 = _2627.fa_shadow_split.z;\n            }\n            else\n            {\n                _2641 = _2627.fa_shadow_split.w;\n            }\n            _2633 = _2641;\n        }\n        _2615 = _2633;\n    }\n    return _2615;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627)\n{\n    int param = (int(_2627.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3084 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2627);\n    int _3087 = entry & 3;\n    float _3090;\n    if (_3087 == 0)\n    {\n        _3090 = _3084.x;\n    }\n    else\n    {\n        float _3098;\n        if (_3087 == 1)\n        {\n            _3098 = _3084.y;\n        }\n        else\n        {\n            float _3106;\n            if (_3087 == 2)\n            {\n                _3106 = _3084.z;\n            }\n            else\n            {\n                _3106 = _3084.w;\n            }\n            _3098 = _3106;\n        }\n        _3090 = _3098;\n    }\n    return _3090;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2627)\n{\n    float _3133 = 0.125 * exp2(float(level0));\n    float _3139 = exp2(float(got - level0));\n    float _3162 = _3133 * _3139;\n    return float4(_2627.fa_vsm_win[got].xy + (floor((page + floor(((_2627.fa_vsm_win[level0].xy - _2627.fa_vsm_win[got].xy) / float2(_3133)) + float2(0.5))) / float2(_3139)) * _3162), _3162, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627)\n{\n    float _3181 = 0.125 * exp2(float(level0));\n    float2 _3190 = floor((at - _2627.fa_vsm_win[level0].xy) / float2(_3181));\n    float _3192 = _3190.x;\n    bool _3193 = _3192 < 0.0;\n    bool _3200;\n    if (!_3193)\n    {\n        _3200 = _3190.y < 0.0;\n    }\n    else\n    {\n        _3200 = _3193;\n    }\n    bool _3207;\n    if (!_3200)\n    {\n        _3207 = _3192 >= 64.0;\n    }\n    else\n    {\n        _3207 = _3200;\n    }\n    bool _3214;\n    if (!_3207)\n    {\n        _3214 = _3190.y >= 64.0;\n    }\n    else\n    {\n        _3214 = _3207;\n    }\n    if (_3214)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3230 = (int2(_2627.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3190)) & int2(63);\n    int param = level0;\n    int param_1 = (_3230.y * 64) + _3230.x;\n    float _3242 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2627);\n    if (_3242 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3254 = (int(_3242 + 0.5) >> 14) & 15;\n    if (_3254 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3254;\n        float2 param_4 = _3190;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2627).xyz, _3242);\n    }\n    return float4(_2627.fa_vsm_win[level0].xy + (_3190 * _3181), _3181, _3242);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2627)\n{\n    int _3291 = int(found.w + 0.5);\n    int _3299 = (_3291 & 16383) - 1;\n    int _3305 = int(_2627.fa_vsm_az.w + 0.5);\n    float _3309 = found.z * 0.0078125;\n    float _3314;\n    if (_2627.fa_shadow_bias.y > 0.0)\n    {\n        _3314 = _2627.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3314 = found.z * 0.01171875;\n    }\n    float _3327 = _3314 * b.z;\n    int _3353 = _3299 / _3305;\n    float2 _3364 = float2(float(_3299 - (_3353 * _3305)), float(_3353)) * 136.0;\n    uv = ((_3364 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3327)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2627.fa_vsm_atlas.xy;\n    rect = float4((_3364 + float2(0.5)) / _2627.fa_vsm_atlas.xy, (_3364 + float2(135.5)) / _2627.fa_vsm_atlas.xy);\n    float _3398 = fast::max(_2627.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3403;\n    if (_2627.fa_shadow_bias.x > 0.0)\n    {\n        _3403 = _2627.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3403 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3327)) - _2627.fa_vsm_ax.w) * _2627.fa_vsm_ay.w, 0.0, 1.0) - ((_3403 * (1.0 + (0.5 * b.w))) / _3398), _3309, _3398, ((_3309 * fast::min(b.w, 3.0)) * 0.5) / _3398);\n    fa_vsm_fresh = float(_3291 >> 18);\n    return (_3291 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2627)\n{\n    float _2931 = fast::max(_2627.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2936 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2942 = sqrt(1.0 - (_2936 * _2936));\n    float _2950 = fast::min(_2942 / fast::max(_2936, 0.20000000298023223876953125), 4.0);\n    float _2955;\n    if (_2627.fa_shadow_bias.y > 0.0)\n    {\n        _2955 = _2627.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2955 = 1.5 * _2627.fa_shadow_info[ci].x;\n    }\n    float4 _2980 = _2627.fa_shadow_mat[ci] * float4(world + (n * (_2955 * _2942)), 1.0);\n    rect = _2627.fa_shadow_rect[ci];\n    uv = _2980.xy;\n    z = float4(0.0);\n    float _2988 = _2980.x;\n    bool _2991 = _2988 < rect.x;\n    bool _3000;\n    if (!_2991)\n    {\n        _3000 = _2988 > rect.z;\n    }\n    else\n    {\n        _3000 = _2991;\n    }\n    bool _3009;\n    if (!_3000)\n    {\n        _3009 = _2980.y < rect.y;\n    }\n    else\n    {\n        _3009 = _3000;\n    }\n    bool _3018;\n    if (!_3009)\n    {\n        _3018 = _2980.y > rect.w;\n    }\n    else\n    {\n        _3018 = _3009;\n    }\n    bool _3025;\n    if (!_3018)\n    {\n        _3025 = _2980.z > 1.0;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    if (_3025)\n    {\n        return false;\n    }\n    float _3034;\n    if (_2627.fa_shadow_bias.x > 0.0)\n    {\n        _3034 = _2627.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3034 = 1.5 * _2627.fa_shadow_info[ci].x;\n    }\n    z = float4(_2980.z - ((_3034 * (1.0 + (0.5 * _2950))) / _2931), _2627.fa_shadow_info[ci].x, _2931, ((_2627.fa_shadow_info[ci].x * fast::min(_2950, 3.0)) * 0.5) / _2931);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2674 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2678;\n    if (conv.x < 0.5)\n    {\n        _2678 = _2674;\n    }\n    else\n    {\n        _2678 = (conv.y * conv.z) / (conv.z - (_2674 * (conv.z - conv.y)));\n    }\n    return _2678;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771)\n{\n    float _2579;\n    if (gl_FragCoord.x >= _771.fa_stereo_px.x)\n    {\n        _2579 = _771.fa_stereo_px.x;\n    }\n    else\n    {\n        _2579 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2579, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, sampler fa_shadow_smp, constant fa_shadows& _2627, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2724 = fa_shadow_noise(gl_FragCoord, _771) * 6.283185482025146484375;\n    float2 _2730 = float2(cos(_2724), sin(_2724));\n    float2 dir = _2730;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2739;\n        if (k < 0.0)\n        {\n            _2739 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2739 = k;\n        }\n        float _2762 = fast::clamp((_2739 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2780 = sqrt((float(i) + 0.5) * 0.0625) * _2762;\n            float2 param_3 = uv + (dir * (_2627.fa_shadow_bias.zw * _2780));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2794 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2794 < (zr - (_2780 * plane)))\n            {\n                sum += _2794;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2822 = sum / cnt;\n        float _2832;\n        if (k < 0.0)\n        {\n            _2832 = (-k) / fast::max(_2822, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2832 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2822, 0.0) * unit) * _2832) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2730;\n    }\n    float lit = 0.0;\n    int _2866 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2866; i_1++)\n    {\n        float _2885 = sqrt((float(i_1) + 0.5) / float(_2866)) * radius;\n        float2 param_7 = uv + (dir * (_2627.fa_shadow_bias.zw * _2885));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2885 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2866);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627, texture2d<float> fa_shadow_tex)\n{\n    if (_771.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4387 = int(_2627.fa_shadow_cfg.x + 0.5);\n    if (_4387 < 1)\n    {\n        return 1.0;\n    }\n    bool _4396 = _2627.fa_shadow_lcfg.y > 0.5;\n    float _4406 = dot(world - _2627.fa_shadow_eye.xyz, _2627.fa_shadow_fwd.xyz);\n    float _4409;\n    if (_4396)\n    {\n        _4409 = _2627.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4387 - 1;\n        _4409 = fa_shadow_split_at(param, _2627);\n    }\n    if (_4406 > _4409)\n    {\n        return 1.0;\n    }\n    int _4431 = int(_2627.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4396)\n    {\n        int _4448 = int(_2627.fa_vsm_sel.w + 0.5);\n        float _4463 = log2(fast::max(((_2627.fa_vsm_sel.x * _4406) + _2627.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2627.fa_vsm_sel.z;\n        int _4468 = clamp(int(floor(_4463)), 0, _4448);\n        own = _4468;\n        if (((_2627.fa_shadow_cfg.y > 0.0) && (_4463 > 0.0)) && (_4468 < _4448))\n        {\n            t = fast::clamp((fract(_4463) - (1.0 - _2627.fa_shadow_cfg.y)) / _2627.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4493 = (_4431 == 2) && (own < _4448);\n        wide = _4493;\n        int _4495;\n        if (_4493)\n        {\n            _4495 = min((own + 2), _4448);\n        }\n        else\n        {\n            _4495 = own;\n        }\n        m = _4495;\n        end = _4448 + 1;\n        tries = _4448 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4511 = _4387 > 1;\n        bool _4518;\n        if (_4511)\n        {\n            _4518 = _4406 > _2627.fa_shadow_split.x;\n        }\n        else\n        {\n            _4518 = _4511;\n        }\n        if (_4518)\n        {\n            m = 1;\n        }\n        bool _4522 = _4387 > 2;\n        bool _4529;\n        if (_4522)\n        {\n            _4529 = _4406 > _2627.fa_shadow_split.y;\n        }\n        else\n        {\n            _4529 = _4522;\n        }\n        if (_4529)\n        {\n            m = 2;\n        }\n        bool _4533 = _4387 > 3;\n        bool _4540;\n        if (_4533)\n        {\n            _4540 = _4406 > _2627.fa_shadow_split.z;\n        }\n        else\n        {\n            _4540 = _4533;\n        }\n        if (_4540)\n        {\n            m = 3;\n        }\n        int _4544 = min(_4387, 4);\n        end = _4544;\n        tries = _4544;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4396)\n    {\n        pa = float4(dot(world, _2627.fa_vsm_ax.xyz), dot(world, _2627.fa_vsm_ay.xyz), dot(n, _2627.fa_vsm_ax.xyz), dot(n, _2627.fa_vsm_ay.xyz));\n        float _4580 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4586 = sqrt(1.0 - (_4580 * _4580));\n        pb = float4(dot(world, _2627.fa_vsm_az.xyz), dot(n, _2627.fa_vsm_az.xyz), _4586, fast::min(_4586 / fast::max(_4580, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4679;\n    int _4750;\n    float _4778;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4396)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4633 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2627);\n            float _4635 = _4633.w;\n            bool _4636 = _4635 >= 0.0;\n            has = _4636;\n            none = (_4635 > (-1.5)) && (!_4636);\n            if (_4636)\n            {\n                float4 param_3 = _4633;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4656 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2627);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4656;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4672 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2627);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4672;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4679 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4679 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4431;\n            float param_25 = _2627.fa_shadow_cfg.w;\n            float param_26 = _4679;\n            float _4721 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _771, fa_shadow_smp, _2627, fa_shadow_tex);\n            v = _4721;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4750 = end;\n            }\n            else\n            {\n                _4750 = m + 1;\n            }\n            m = _4750;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4396)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2627.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4778 = fa_shadow_split_at(param_27, _2627);\n                }\n                else\n                {\n                    _4778 = _2627.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4797 = _2627.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2627) - _4778, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4406 - (fa_shadow_split_at(param_29, _2627) - _4797)) / _4797, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4396)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4396)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4846 = fast::max(_2627.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2627.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4406 - (_2627.fa_shadow_split.x - _4846)) / _4846, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4867;\n        if ((found + 1) < _4387)\n        {\n            _4867 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4867 = 1.0;\n        }\n        s = mix(s, _4867, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5039 = _771.fa_ct_b.y > 0.5;\n    bool _5045;\n    if (_5039)\n    {\n        _5045 = _771.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5045 = _5039;\n    }\n    if (_5045)\n    {\n        float _5059 = dot(_771.fa_ct_fwd.xyz, fa_world_pos) + _771.fa_ct_fwd.w;\n        float4 _5067 = float4(fa_world_pos, 1.0);\n        float _5073 = dot(_771.fa_ct_vpw, _5067);\n        if (_5073 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5092 = float2(dot(_771.fa_ct_vpx, _5067), dot(_771.fa_ct_vpy, _5067)) / float2(_5073);\n            float _5097 = (_5092.x * 0.5) + 0.5;\n            float _5101;\n            if (_771.fa_ct_a.y > 0.5)\n            {\n                _5101 = (_5092.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5101 = 0.5 - (_5092.y * 0.5);\n            }\n            bool _5117 = _5097 >= 0.0;\n            bool _5123;\n            if (_5117)\n            {\n                _5123 = _5097 < 1.0;\n            }\n            else\n            {\n                _5123 = _5117;\n            }\n            bool _5129;\n            if (_5123)\n            {\n                _5129 = _5101 >= 0.0;\n            }\n            else\n            {\n                _5129 = _5123;\n            }\n            bool _5135;\n            if (_5129)\n            {\n                _5135 = _5101 < 1.0;\n            }\n            else\n            {\n                _5135 = _5129;\n            }\n            if (_5135)\n            {\n                float4 _5160 = fa_screen_tex.read(uint2(clamp(int2(float2(_5097, _5101) * _771.fa_ct_a.zw), int2(0), int2(_771.fa_ct_a.zw) - int2(1))), 0);\n                bool _5163 = _5160.w > 0.5;\n                bool _5179;\n                if (_5163)\n                {\n                    _5179 = abs(_5059 - _5160.x) <= (((0.00200000009499490261077880859375 * _5059) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5179 = _5163;\n                }\n                if (_5179)\n                {\n                    rt_hit = true;\n                    rt_vis = _5160.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5186 = !rt_hit;\n    bool _5193;\n    if (!_5186)\n    {\n        _5193 = _771.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5193 = _5186;\n    }\n    if (_5193)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5202 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, _2627, fa_shadow_tex);\n        sun = _5202;\n    }\n    if (rt_hit)\n    {\n        float _5209;\n        if (_771.fa_ct_b.z > 0.5)\n        {\n            _5209 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5209 = rt_vis;\n        }\n        return _5209;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5232 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5235 = _5232.w > 0.5;\n    bool _5245;\n    if (_5235)\n    {\n        _5245 = abs(d - _5232.x) <= tol;\n    }\n    else\n    {\n        _5245 = _5235;\n    }\n    if (_5245)\n    {\n        best = fast::min(best, mod(floor(_5232.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3462 = int(face.y + 0.5);\n    int _3473 = 32 >> _3462;\n    int _3476 = 32 >> ((want < _3462) ? _3462 : want);\n    int n = _3476;\n    float2 _3488 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3500 = int2(fast::clamp(floor(_3488 * float(_3476)), float2(0.0), float2(float(_3476 - 1))));\n    int2 page = _3500;\n    int _3518 = (((((_3473 * _3473) - (_3476 * _3476)) * 4) / 3) + (_3500.y * _3476)) + _3500.x;\n    int param = int(face.x + 0.5) + (_3518 >> 2);\n    float4 _3528 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3531 = _3518 & 3;\n    float _3535;\n    if (_3531 == 0)\n    {\n        _3535 = _3528.x;\n    }\n    else\n    {\n        float _3543;\n        if (_3531 == 1)\n        {\n            _3543 = _3528.y;\n        }\n        else\n        {\n            float _3551;\n            if (_3531 == 2)\n            {\n                _3551 = _3528.z;\n            }\n            else\n            {\n                _3551 = _3528.w;\n            }\n            _3543 = _3551;\n        }\n        _3535 = _3543;\n    }\n    if (_3535 < 0.5)\n    {\n        return -1;\n    }\n    int _3570 = int(_3535 + 0.5);\n    int _3574 = (_3570 >> 14) & 15;\n    int _3576 = 32 >> _3574;\n    n = _3576;\n    float _3579 = float(_3576);\n    page = int2(fast::clamp(floor(_3488 * _3579), float2(0.0), float2(float(_3576 - 1))));\n    int _3591 = (_3570 & 16383) - 1;\n    int _3596 = int(_2627.fa_vsm_az.w + 0.5);\n    float _3607 = ((2.0 * face.z) * q.z) / (_3579 * 128.0);\n    float _3612;\n    if (biases.y > 0.0)\n    {\n        _3612 = biases.y;\n    }\n    else\n    {\n        _3612 = 1.5 * _3607;\n    }\n    float3 _3626 = q + (dq * _3612);\n    float _3634 = _3626.z;\n    int _3654 = _3591 / _3596;\n    float2 _3664 = float2(float(_3591 - (_3654 * _3596)), float(_3654)) * 136.0;\n    uv = ((_3664 + float2(4.0)) + fast::clamp(((((_3626.xy / float2((2.0 * face.z) * fast::max(_3634, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2627.fa_vsm_atlas.xy;\n    rect = float4((_3664 + float2(0.5)) / _2627.fa_vsm_atlas.xy, (_3664 + float2(135.5)) / _2627.fa_vsm_atlas.xy);\n    float _3694;\n    if (biases.x > 0.0)\n    {\n        _3694 = biases.x;\n    }\n    else\n    {\n        _3694 = 1.5 * _3607;\n    }\n    z = float4(_3634 - (_3694 * (1.0 + (0.5 * biases.z))), _3607, (_3607 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3570 >> 18);\n    return _3574;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627, texture2d<float> fa_shadow_tex)\n{\n    bool _3728 = _771.fa_pbr.z < 0.5;\n    bool _3735;\n    if (!_3728)\n    {\n        _3735 = _2627.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3735 = _3728;\n    }\n    if (_3735)\n    {\n        return 1.0;\n    }\n    int param = (int(_2627.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3748 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3749 = _3748.x;\n    if (_3749 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3758 = int(_3749 + 0.5);\n    int param_1 = _3758;\n    float4 _3762 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3758 + 1;\n    float4 _3767 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3770 = _3762.y;\n    if (_3770 > 0.0)\n    {\n        float _3787 = 1.0 - smoothstep(0.75 * _3770, _3770, length(world - _2627.fa_shadow_eye.xyz));\n        fade = _3787;\n        if (_3787 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3795 = _3762.x;\n    bool _3796 = _3795 > 2.5;\n    int face = 0;\n    bool _3800 = _3795 > 3.5;\n    bool _3812;\n    if (!_3800)\n    {\n        bool _3805 = !_3796;\n        bool _3811;\n        if (_3805)\n        {\n            _3811 = _3795 > 1.5;\n        }\n        else\n        {\n            _3811 = _3805;\n        }\n        _3812 = _3811;\n    }\n    else\n    {\n        _3812 = _3800;\n    }\n    if (_3812)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3826 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3832 = sqrt(1.0 - (_3826 * _3826));\n    int _3837 = int(_3762.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3796)\n    {\n        int param_4 = _3758 + 2;\n        float4 _3856 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3758 + 3) + face;\n        float4 _3863 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3863.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3874 = world - lpos;\n        float3 axis;\n        if (_3800)\n        {\n            int param_6 = face;\n            float3 param_7 = _3874;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3832;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3758 + 4;\n            float3 _3904 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3758 + 5;\n            float3 _3910 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3758 + 6;\n            float3 _3916 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3874, _3904), dot(_3874, _3910), dot(_3874, _3916));\n            float3 _3936 = float3(dot(n, _3904), dot(n, _3910), dot(n, _3916));\n            axis = _3936;\n            dq = _3936 * _3832;\n        }\n        planes = _3856.xy;\n        bool _3946 = q.z < _3856.x;\n        bool _3955;\n        if (!_3946)\n        {\n            _3955 = q.z > planes.y;\n        }\n        else\n        {\n            _3955 = _3946;\n        }\n        bool _3968;\n        if (!_3955)\n        {\n            _3968 = abs(q.x) > (_3856.w * q.z);\n        }\n        else\n        {\n            _3968 = _3955;\n        }\n        bool _3981;\n        if (!_3968)\n        {\n            _3981 = abs(q.y) > (_3856.w * q.z);\n        }\n        else\n        {\n            _3981 = _3968;\n        }\n        if (_3981)\n        {\n            return 1.0;\n        }\n        float _3988 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3767.xy, fast::min(sqrt(1.0 - (_3988 * _3988)) / fast::max(abs(dot(n, _3874)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3863.xy, _3856.w, 0.0);\n        int _4061 = clamp(int(floor(log2(fast::max(fast::max((_2627.fa_vsm_sel.x * dot(world - _2627.fa_shadow_eye.xyz, _2627.fa_shadow_fwd.xyz)) + _2627.fa_vsm_sel.y, 0.0) / fast::max(_3856.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3767.z)), int(_3863.z + 0.5), 5);\n        own = _4061;\n        bool _4066 = (_3837 == 2) && (_4061 < 5);\n        wide = _4066;\n        tries = _4066 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4075 = (_3758 + 2) + (face * 6);\n        int param_15 = _4075;\n        int param_16 = _4075 + 1;\n        int param_17 = _4075 + 3;\n        float4 _4089 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4075 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4075 + 5;\n        float4 _4098 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4110 = _4098.x * fast::max(dot(_4089, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4127 = fast::clamp(dot(n, _4089.xyz), -1.0, 1.0);\n        float _4146 = fast::min(sqrt(1.0 - (_4127 * _4127)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4089, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4149 = _3767.y;\n        float _4151;\n        if (_4149 > 0.0)\n        {\n            _4151 = _4149;\n        }\n        else\n        {\n            _4151 = 1.5 * _4110;\n        }\n        float4 _4171 = float4(world + (n * (_4151 * _3832)), 1.0);\n        float _4175 = dot(_4089, _4171);\n        if (_4175 < _4098.y)\n        {\n            return 1.0;\n        }\n        float2 _4192 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4171), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4171)) / float2(_4175);\n        uv = _4192;\n        bool _4197 = _4192.x < rect.x;\n        bool _4206;\n        if (!_4197)\n        {\n            _4206 = uv.x > rect.z;\n        }\n        else\n        {\n            _4206 = _4197;\n        }\n        bool _4215;\n        if (!_4206)\n        {\n            _4215 = uv.y < rect.y;\n        }\n        else\n        {\n            _4215 = _4206;\n        }\n        bool _4224;\n        if (!_4215)\n        {\n            _4224 = uv.y > rect.w;\n        }\n        else\n        {\n            _4224 = _4215;\n        }\n        if (_4224)\n        {\n            return 1.0;\n        }\n        float _4230 = _3767.x;\n        float _4232;\n        if (_4230 > 0.0)\n        {\n            _4232 = _4230;\n        }\n        else\n        {\n            _4232 = 1.5 * _4110;\n        }\n        z = float4(_4175 - (_4232 * (1.0 + (0.5 * _4146))), _4110, (_4110 * fast::min(_4146, 3.0)) * 0.5, 0.0);\n        planes = _4098.yz;\n    }\n    float s = -1.0;\n    int _4272;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4304;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3796)\n        {\n            if (wide)\n            {\n                _4272 = min((own + 2), 5);\n            }\n            else\n            {\n                _4272 = own;\n            }\n            int param_20 = _4272;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4293 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2627);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4293;\n            if (_4293 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4304 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4304 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3837;\n        float param_37 = _3762.w;\n        float param_38 = _4304;\n        float _4347 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _771, fa_shadow_smp, _2627, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4347 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4347;\n        if (_3796)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4367;\n    if (s < 0.0)\n    {\n        _4367 = 1.0;\n    }\n    else\n    {\n        _4367 = mix(1.0, s, fade);\n    }\n    return _4367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5265 = _771.fa_ct_b.w > 0.5;\n    bool _5271;\n    if (_5265)\n    {\n        _5271 = _771.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5271 = _5265;\n    }\n    bool _5277;\n    if (_5271)\n    {\n        _5277 = _2627.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5277 = _5271;\n    }\n    if (_5277)\n    {\n        int param = (int(_2627.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5289 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5290 = _5289.z;\n        if (_5290 > 0.5)\n        {\n            traced = true;\n            float _5303 = dot(_771.fa_ct_fwd.xyz, world) + _771.fa_ct_fwd.w;\n            float _5309 = ((0.00200000009499490261077880859375 * _5303) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5315 = float4(world, 1.0);\n            float _5320 = dot(_771.fa_ct_vpw, _5315);\n            if (_5320 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5337 = float2(dot(_771.fa_ct_vpx, _5315), dot(_771.fa_ct_vpy, _5315)) / float2(_5320);\n                float _5342 = (_5337.x * 0.5) + 0.5;\n                float _5346;\n                if (_771.fa_ct_a.y > 0.5)\n                {\n                    _5346 = (_5337.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5346 = 0.5 - (_5337.y * 0.5);\n                }\n                bool _5362 = _5342 >= 0.0;\n                bool _5368;\n                if (_5362)\n                {\n                    _5368 = _5342 < 1.0;\n                }\n                else\n                {\n                    _5368 = _5362;\n                }\n                bool _5374;\n                if (_5368)\n                {\n                    _5374 = _5346 >= 0.0;\n                }\n                else\n                {\n                    _5374 = _5368;\n                }\n                bool _5380;\n                if (_5374)\n                {\n                    _5380 = _5346 < 1.0;\n                }\n                else\n                {\n                    _5380 = _5374;\n                }\n                if (_5380)\n                {\n                    int2 _5387 = int2(_771.fa_ct_a.zw);\n                    int2 _5398 = clamp(int2(float2(_5342, _5346) * _771.fa_ct_a.zw), int2(0), _5387 - int2(1));\n                    float _5402;\n                    if (_5290 < 1.5)\n                    {\n                        _5402 = 1.0;\n                    }\n                    else\n                    {\n                        _5402 = (_5290 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5417 = fa_screen_tex.read(uint2(_5398), 0);\n                    bool _5420 = _5417.w > 0.5;\n                    bool _5430;\n                    if (_5420)\n                    {\n                        _5430 = abs(_5303 - _5417.x) <= _5309;\n                    }\n                    else\n                    {\n                        _5430 = _5420;\n                    }\n                    if (_5430)\n                    {\n                        best = mod(floor(_5417.z / _5402), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5398 + int2(-1);\n                        int2 param_2 = _5387;\n                        float param_3 = _5303;\n                        float param_4 = _5309;\n                        float param_5 = _5402;\n                        float param_6 = best;\n                        float _5455 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5455;\n                        int2 param_7 = _5398 + int2(0, -1);\n                        int2 param_8 = _5387;\n                        float param_9 = _5303;\n                        float param_10 = _5309;\n                        float param_11 = _5402;\n                        float param_12 = _5455;\n                        float _5470 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5470;\n                        int2 param_13 = _5398 + int2(1, -1);\n                        int2 param_14 = _5387;\n                        float param_15 = _5303;\n                        float param_16 = _5309;\n                        float param_17 = _5402;\n                        float param_18 = _5470;\n                        float _5485 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5485;\n                        int2 param_19 = _5398 + int2(-1, 0);\n                        int2 param_20 = _5387;\n                        float param_21 = _5303;\n                        float param_22 = _5309;\n                        float param_23 = _5402;\n                        float param_24 = _5485;\n                        float _5500 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5500;\n                        int2 param_25 = _5398 + int2(1, 0);\n                        int2 param_26 = _5387;\n                        float param_27 = _5303;\n                        float param_28 = _5309;\n                        float param_29 = _5402;\n                        float param_30 = _5500;\n                        float _5515 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5515;\n                        int2 param_31 = _5398 + int2(-1, 1);\n                        int2 param_32 = _5387;\n                        float param_33 = _5303;\n                        float param_34 = _5309;\n                        float param_35 = _5402;\n                        float param_36 = _5515;\n                        float _5530 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5530;\n                        int2 param_37 = _5398 + int2(0, 1);\n                        int2 param_38 = _5387;\n                        float param_39 = _5303;\n                        float param_40 = _5309;\n                        float param_41 = _5402;\n                        float param_42 = _5530;\n                        float _5545 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5545;\n                        int2 param_43 = _5398 + int2(1);\n                        int2 param_44 = _5387;\n                        float param_45 = _5303;\n                        float param_46 = _5309;\n                        float param_47 = _5402;\n                        float param_48 = _5545;\n                        float _5560 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5560;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5563 = !traced;\n    bool _5570;\n    if (!_5563)\n    {\n        _5570 = _771.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5570 = _5563;\n    }\n    if (_5570)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5583 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, _2627, fa_shadow_tex);\n        m = _5583;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2627, texture2d<float> fa_screen_tex)\n{\n    bool _7715 = _771.fa_ct_a.x < 0.5;\n    bool _7722;\n    if (!_7715)\n    {\n        _7722 = _2627.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7722 = _7715;\n    }\n    if (_7722)\n    {\n        return 1.0;\n    }\n    int param = (int(_2627.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7735 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7736 = _7735.y;\n    float len = _7736;\n    if (_7736 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7746 = _771.fa_stereo_px.x > 0.0;\n    bool _7754;\n    if (_7746)\n    {\n        _7754 = gl_FragCoord.x >= _771.fa_stereo_px.x;\n    }\n    else\n    {\n        _7754 = _7746;\n    }\n    float4 _7755;\n    if (_7754)\n    {\n        _7755 = _771.fa_camera_pos_r;\n    }\n    else\n    {\n        _7755 = _771.fa_camera_pos;\n    }\n    float _7766 = length(world - _7755.xyz);\n    float _7775 = 1.0 - smoothstep(0.5 * _771.fa_ct_b.x, _771.fa_ct_b.x, _7766);\n    if (_7775 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7781 = len;\n    float _7784 = fast::min(_7781, 0.89999997615814208984375 * dist);\n    len = _7784;\n    float _7789 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7766);\n    float _7794 = _7789 + (0.5 * _7784);\n    float3 _7800 = world + (gn * _7789);\n    float _7802 = fa_shadow_noise(gl_FragCoord, _771);\n    float occ = 0.0;\n    float _7863;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7817 = (float(k) + _7802) * 0.083333335816860198974609375;\n        float3 _7825 = _7800 + (l * (_7817 * len));\n        float4 _7831 = float4(_7825, 1.0);\n        float _7836 = dot(_771.fa_ct_vpw, _7831);\n        if (_7836 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7854 = float2(dot(_771.fa_ct_vpx, _7831), dot(_771.fa_ct_vpy, _7831)) / float2(_7836);\n        float _7858 = _7854.x * 0.5;\n        float _7859 = _7858 + 0.5;\n        if (_771.fa_ct_a.y > 0.5)\n        {\n            _7863 = (_7854.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7863 = 0.5 - (_7854.y * 0.5);\n        }\n        bool _7879 = _7859 < 0.0;\n        bool _7886;\n        if (!_7879)\n        {\n            _7886 = _7859 >= 1.0;\n        }\n        else\n        {\n            _7886 = _7879;\n        }\n        bool _7893;\n        if (!_7886)\n        {\n            _7893 = _7863 < 0.0;\n        }\n        else\n        {\n            _7893 = _7886;\n        }\n        bool _7900;\n        if (!_7893)\n        {\n            _7900 = _7863 >= 1.0;\n        }\n        else\n        {\n            _7900 = _7893;\n        }\n        if (_7900)\n        {\n            break;\n        }\n        float4 _7924 = fa_screen_tex.read(uint2(clamp(int2(float2(_7859, _7863) * _771.fa_ct_a.zw), int2(0), int2(_771.fa_ct_a.zw) - int2(1))), 0);\n        if (_7924.w < 0.5)\n        {\n            continue;\n        }\n        float _7942 = (dot(_771.fa_ct_fwd.xyz, _7825) + _771.fa_ct_fwd.w) - _7924.x;\n        if ((_7942 > _7789) && (_7942 < _7794))\n        {\n            occ = fast::max(occ, (1.0 - (_7817 * _7817)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7859, 0.5 - _7858), fast::min(_7863, 1.0 - _7863))));\n        }\n    }\n    return 1.0 - (occ * _7775);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _2627, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8638 = fa_baked_keep(param, _771, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8638 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _771, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8664 = fa_light_sample_n(param_2, param_3, param_4, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _14055 = _8664.color;\n    float _14056 = _8664.attenuation;\n    float _14057 = _8664.shadow;\n    bool _8668 = shadow_always || fa_light_is_area;\n    bool _8675;\n    if (!_8668)\n    {\n        _8675 = _2627.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8675 = _8668;\n    }\n    bool _8684;\n    if (!_8675)\n    {\n        _8684 = dot(seen, _8664.direction) > 0.0;\n    }\n    else\n    {\n        _8684 = _8675;\n    }\n    bool _8693;\n    if (!_8684)\n    {\n        _8693 = dot(coat, _8664.direction) > 0.0;\n    }\n    else\n    {\n        _8693 = _8684;\n    }\n    bool _8700;\n    if (_8693)\n    {\n        _8700 = _8664.type == 0;\n    }\n    else\n    {\n        _8700 = _8693;\n    }\n    if (_8700 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8664.direction;\n        float _8711 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, _2627, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _14057 = _8711;\n        _14055 *= _8711;\n    }\n    else\n    {\n        bool _8726;\n        if (_8693)\n        {\n            _8726 = _8664.type != 0;\n        }\n        else\n        {\n            _8726 = _8693;\n        }\n        bool _8732;\n        if (_8726)\n        {\n            _8732 = _14056 > 0.0;\n        }\n        else\n        {\n            _8732 = _8726;\n        }\n        if (_8732)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _771);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8664.direction;\n            float _8751 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, _2627, fa_shadow_tex, fa_screen_tex);\n            _14057 = _8751;\n            _14055 *= _8751;\n        }\n    }\n    bool _8765;\n    if (_8693)\n    {\n        _8765 = _771.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8765 = _8693;\n    }\n    bool _8771;\n    if (_8765)\n    {\n        _8771 = _14056 > 0.0;\n    }\n    else\n    {\n        _8771 = _8765;\n    }\n    if (_8771)\n    {\n        float _8778;\n        if (_8664.type == 0)\n        {\n            _8778 = 1000000000.0;\n        }\n        else\n        {\n            _8778 = _8664._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8664.direction;\n        float param_18 = _8778;\n        float _8796 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, _2627, fa_screen_tex);\n        _14057 *= _8796;\n        _14055 *= _8796;\n    }\n    float _8809 = _14056;\n    float _8810 = _8809 * _8638;\n    _14056 = _8810;\n    float3 _8814 = _14055;\n    float3 _8815 = _8814 * _8638;\n    _14055 = _8815;\n    return LightSample{ _8664.direction, _8815, _8810, _14057, _8664._distance, _8664.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8886 = v - (n * dot(v, n));\n    float3 t = _8886;\n    float _8890 = dot(_8886, _8886);\n    float l2 = _8890;\n    if (_8890 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8900;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8900 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8900 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8900;\n        l2 = dot(_8900, _8900);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9287;\n    if ((j == 0) || (j == 7))\n    {\n        _9287 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9297;\n        if ((j == 3) || (j == 4))\n        {\n            _9297 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9297 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9287 = _9297;\n    }\n    float _9318;\n    if ((j == 1) || (j == 2))\n    {\n        _9318 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9327;\n        if ((j == 5) || (j == 6))\n        {\n            _9327 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9327 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9318 = _9327;\n    }\n    return (pc + (ex * _9287)) + (ey * _9318);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8935 = dot(a, a);\n    float _8939 = dot(b, b);\n    if ((_8935 < 1.0000000195414813782625560981111e-24) || (_8939 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8953 = a * rsqrt(_8935);\n    float3 _8958 = b * rsqrt(_8939);\n    float _8962 = dot(_8953, _8958);\n    float _8965 = abs(_8962);\n    float g = (((((((((((0.0416471660137176513671875 * _8965) - 0.1924748718738555908203125) * _8965) + 0.4179156124591827392578125) * _8965) - 0.616057217121124267578125) * _8965) + 0.777722418308258056640625) * _8965) - 0.999542415142059326171875) * _8965) + 1.570791721343994140625;\n    if (_8962 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8962 * _8962), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8953, _8958) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9022 = a.z > 0.0;\n    bool _9026 = b.z > 0.0;\n    if (_9022 && _9026)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9022 != _9026)\n        {\n            float3 _9061 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9061.z = 0.0;\n            if (_9022)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9061;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9061;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9061;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9061;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9110 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9136 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9162 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9188 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9110;\n    float3 param_1 = _9136;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9136;\n    float3 param_7 = _9162;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9162;\n    float3 param_13 = _9188;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9188;\n    float3 param_19 = _9110;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9356 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9374;\n    for (int k = 0; k < (2 * _9356); k++)\n    {\n        bool _9371 = k >= _9356;\n        if (_9371)\n        {\n            _9374 = k - _9356;\n        }\n        else\n        {\n            _9374 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9356 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9420 = 2 * _9374;\n            int param_4 = _9420 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9420 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9420 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9371));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9468 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9371)\n        {\n            float2 _14381 = sum;\n            _14381.y = _14381.y + _9468;\n            sum = _14381;\n        }\n        else\n        {\n            float2 _14384 = sum;\n            _14384.x = _14384.x + _9468;\n            sum = _14384;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9492 = fa_light_base(param, _771);\n    int param_1 = _9492;\n    int param_2 = _9492 + 1;\n    int param_3 = _9492 + 2;\n    int param_4 = _9492 + 4;\n    float4 _9514 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9492 + 5;\n    float4 _9519 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9492 + 6;\n    float4 _9524 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9525 = _9524.w;\n    float3 _9530 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9532 = _9525 < 1.5;\n    bool _9539;\n    if (_9532)\n    {\n        _9539 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9530) >= 0.0;\n    }\n    else\n    {\n        _9539 = _9532;\n    }\n    if (_9539)\n    {\n        return float3(0.0);\n    }\n    bool _9548 = (_9525 > 0.5) && _9532;\n    float _9552 = _9548 ? 1.0539000034332275390625 : 1.0;\n    float3 _9555 = _9514.xyz;\n    float _9557 = _9514.w;\n    float3 _9563 = _9519.xyz;\n    float _9565 = _9519.w;\n    float3 up = _9563 * (_9565 * _9552);\n    float _9571;\n    if (_9548)\n    {\n        _9571 = (3.1415927410125732421875 * _9557) * _9557;\n    }\n    else\n    {\n        _9571 = (4.0 * _9557) * _9565;\n    }\n    if (_9525 > 1.5)\n    {\n        float3 _9597 = cross(_9555, -_9530);\n        float3 perp = _9597;\n        float _9601 = dot(_9597, _9597);\n        float3 _9604;\n        if (_9601 > 1.0000000133514319600180897396058e-10)\n        {\n            _9604 = perp * rsqrt(_9601);\n        }\n        else\n        {\n            _9604 = _9563;\n        }\n        perp = _9604;\n        up = _9604 * _9565;\n    }\n    float _9625 = fast::max(_9571, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9635 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9635;\n    float3 param_10 = n;\n    float3 param_11 = _9530;\n    float3 param_12 = _9635;\n    float3 param_13 = n;\n    float3 param_14 = _9555 * (_9557 * _9552);\n    float3 param_15 = _9635;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9666 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9666;\n    float2 param_21 = _9666 + float2(64.0, 0.0);\n    float4 _9676 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9525;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9688 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9688.x) + (((f0 * _9676.x) + ((float3(f90) - f0) * _9676.y)) * _9688.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9530, _9530)) + _9625) / _9625) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _771) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7326 = 1.0 / alpha;\n    return ((2.0 + _7326) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7326)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7361 = fast::max(dot(L.nc, l), 0.0);\n    float _7367 = fast::max(dot(L.nc, h), 0.0);\n    float _7376 = ((_7367 * _7367) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7376) * _7376)) * (0.5 / fast::max(mix((2.0 * _7361) * L.coat_ndv, _7361 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7361)) * _7361;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _771, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9725;\n    if (bool(L.sheen_on))\n    {\n        _9725 = L.sheen_scale;\n    }\n    else\n    {\n        _9725 = 1.0;\n    }\n    float3 result = base * (L.keep * _9725);\n    float3 _9738 = fast::normalize(l + v);\n    int param = li;\n    float3 _9749 = fa_light_rgb(param, _771, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9758 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9738), 0.0);\n        float param_3 = _9758;\n        float param_4 = ndv;\n        result += ((L.sheen * _9749) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9758)) * _9758) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9738;\n        float param_8 = fast::max(dot(v, _9738), 0.0);\n        result += (_9749 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7229 = tdh / at;\n    float _7233 = bdh / ab;\n    float _7245 = ((_7229 * _7229) + (_7233 * _7233)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7245) * _7245);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7429 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7433 = fast::max(_7429 * 0.25, 1.0);\n    float _7455 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7459 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7455) * powr(sqrt(fast::max(1.0 - (_7455 * _7455), 0.0)), _7429)) * (_7429 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7459) * powr(sqrt(fast::max(1.0 - (_7459 * _7459), 0.0)), _7433)) * (_7433 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7506 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7519 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7585 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7585) * _7585);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7519 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7506);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7519;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7519 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7506, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7506));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6493 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6496 = _6493.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6496 * _6496, exp2((-9.27999973297119140625) * ndv)) * _6496) + _6493.y)) + _6493.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5928 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5935 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5942 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5948 = dot(bx.xyz, d);\n    float _5952 = dot(by.xyz, d);\n    float _5956 = dot(bz.xyz, d);\n    float _5962;\n    if (_5948 > 9.9999999747524270787835121154785e-07)\n    {\n        _5962 = (1.0 - _5928) / _5948;\n    }\n    else\n    {\n        float _5976;\n        if (_5948 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5976 = ((-1.0) - _5928) / _5948;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0;\n        }\n        _5962 = _5976;\n    }\n    float tx = _5962;\n    float _5993;\n    if (_5952 > 9.9999999747524270787835121154785e-07)\n    {\n        _5993 = (1.0 - _5935) / _5952;\n    }\n    else\n    {\n        float _6006;\n        if (_5952 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6006 = ((-1.0) - _5935) / _5952;\n        }\n        else\n        {\n            _6006 = 1000000015047466219876688855040.0;\n        }\n        _5993 = _6006;\n    }\n    float ty = _5993;\n    float _6022;\n    if (_5956 > 9.9999999747524270787835121154785e-07)\n    {\n        _6022 = (1.0 - _5942) / _5956;\n    }\n    else\n    {\n        float _6035;\n        if (_5956 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6035 = ((-1.0) - _5942) / _5956;\n        }\n        else\n        {\n            _6035 = 1000000015047466219876688855040.0;\n        }\n        _6022 = _6035;\n    }\n    float _6047 = tx;\n    float _6050 = (_6047 > 0.0) ? _6047 : 1000000015047466219876688855040.0;\n    tx = _6050;\n    float _6051 = ty;\n    float _6054 = (_6051 > 0.0) ? _6051 : 1000000015047466219876688855040.0;\n    ty = _6054;\n    float _6064 = fast::min(_6050, fast::min(_6054, (_6022 > 0.0) ? _6022 : 1000000015047466219876688855040.0));\n    if (_6064 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6080 = (fa_world_pos + (d * _6064)) - posw.xyz;\n    float3 _6085;\n    if (dot(_6080, _6080) > 1.0000000133514319600180897396058e-10)\n    {\n        _6085 = fast::normalize(_6080);\n    }\n    else\n    {\n        _6085 = d;\n    }\n    return _6085;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5761;\n    if (lv == 0)\n    {\n        _5761 = 0.0;\n    }\n    else\n    {\n        _5761 = res + 2.0;\n    }\n    float _5771;\n    if (lv == 0)\n    {\n        _5771 = 0.0;\n    }\n    else\n    {\n        _5771 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5761, _5771)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5817;\n    if (res > 64.5)\n    {\n        _5817 = 5.0;\n    }\n    else\n    {\n        _5817 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5832 = fast::clamp(rough, 0.0, 1.0) * (_5817 - 1.0);\n    int _5839 = int(fast::min(floor(_5832), _5817 - 2.0));\n    float _5844 = _5832 - float(_5839);\n    float3 param = d;\n    float2 _5848 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5839;\n    float2 param_4 = _5848;\n    float3 _5858 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5844 < 0.00200000009499490261077880859375)\n    {\n        return _5858;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5839 + 1;\n    float2 param_8 = _5848;\n    return mix(_5858, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5844));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _771, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6111 = (1.0 - _771.fa_rpa_tile.w) - _771.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6115 = _6111 > 0.0005000000237487256526947021484375;\n    bool _6121;\n    if (_6115)\n    {\n        _6121 = _771.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6121 = _6115;\n    }\n    if (_6121)\n    {\n        float _6127 = rough * rough;\n        float _6156 = 0.60000002384185791015625 * _6127;\n        outc = mix(mix(_771.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_771.fa_env_horizon.xyz, _771.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6127)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6156, 0.0500000007450580596923828125 + _6156, d.y))), ((_771.fa_env_sky.xyz + _771.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6127 * 0.60000002384185791015625)) * _6111;\n    }\n    float4 _6220;\n    float4 _6241;\n    float4 _6255;\n    float4 _6269;\n    float4 _6283;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _771.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6111;\n        bool _6210;\n        if (_6115)\n        {\n            _6210 = _771.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6210 = _6115;\n        }\n        bool run = _6210;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6220 = _771.fa_rpa_tile;\n            }\n            else\n            {\n                _6220 = _771.fa_rpb_tile;\n            }\n            origin = _6220.xy;\n            res = _6220.z;\n            wgt = _6220.w;\n            run = _6220.w > 0.0;\n            if (t == 1)\n            {\n                _6241 = _771.fa_rpa_pos;\n            }\n            else\n            {\n                _6241 = _771.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6255 = _771.fa_rpa_bx;\n            }\n            else\n            {\n                _6255 = _771.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6269 = _771.fa_rpa_by;\n            }\n            else\n            {\n                _6269 = _771.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6283 = _771.fa_rpa_bz;\n            }\n            else\n            {\n                _6283 = _771.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6241;\n                float4 param_2 = _6255;\n                float4 param_3 = _6269;\n                float4 param_4 = _6283;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_771);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _771, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7049 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7049, _7049) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7049), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7077;\n            if (L.aniso >= 0.0)\n            {\n                _7077 = L.b;\n            }\n            else\n            {\n                _7077 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7077, v), _7077), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7108 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7108.x) + (float3(L.f90) * _7108.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7178 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7178.x) + _7178.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _771, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _771)\n{\n    return fast::max(floor(_771.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _771)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _771).y;\n    }\n    return float2(_771.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _771, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8045 = fa_xm_size(param, _771);\n    int param_1 = k;\n    float2 _8049 = fa_xm_origin(param_1, _771);\n    float2 _8055 = (uv * _8045) - float2(0.5);\n    float2 _8058 = fract(_8055);\n    float2 _8061 = floor(_8055);\n    float2 param_2 = _8045;\n    float2 param_3 = _8049;\n    float2 param_4 = _8061;\n    float2 param_5 = _8045;\n    float2 param_6 = _8049;\n    float2 param_7 = _8061 + float2(1.0, 0.0);\n    float2 param_8 = _8045;\n    float2 param_9 = _8049;\n    float2 param_10 = _8061 + float2(0.0, 1.0);\n    float2 param_11 = _8045;\n    float2 param_12 = _8049;\n    float2 param_13 = _8061 + float2(1.0);\n    float3 _8103 = float3(_8058.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8103), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8103), float3(_8058.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _771, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8122 = fast::max(_771.fa_tr_b.w - 1.0, 0.0);\n    float _8126 = fast::clamp(lod, 0.0, _8122);\n    int _8130 = int(floor(_8126));\n    int param = _8130;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _771, fa_shadow_smp, fa_screen_tex);\n    float _8140 = float(_8130);\n    float _8141 = _8126 - _8140;\n    bool _8143 = _8141 > 0.001000000047497451305389404296875;\n    bool _8150;\n    if (_8143)\n    {\n        _8150 = _8140 < _8122;\n    }\n    else\n    {\n        _8150 = _8143;\n    }\n    if (_8150)\n    {\n        int param_2 = _8130 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _771, fa_shadow_smp, fa_screen_tex), float3(_8141));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _771, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8176 = fa_env_brdf(param, param_1);\n    float3 _8200 = ((float3(1.0) - fast::clamp((f0 * _8176.x) + (float3(f90) * _8176.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8200;\n    float _8206 = fast::max(s.thickness, 0.0);\n    bool _8211 = _8206 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8211)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8206);\n    }\n    bool _8236 = _771.fa_tr_a.w > 1.5;\n    bool _8242;\n    if (_8236)\n    {\n        _8242 = _771.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8242 = _8236;\n    }\n    bool _8249;\n    if (!_8242)\n    {\n        _8249 = _771.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8249 = _8242;\n    }\n    if (_8249)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8264 = float4(fa_world_pos, 1.0);\n    float _8269 = dot(_771.fa_ct_vpw, _8264);\n    float2 uv0 = float2(0.5);\n    if (_8269 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8287 = float2(dot(_771.fa_ct_vpx, _8264), dot(_771.fa_ct_vpy, _8264)) / float2(_8269);\n        float _8295;\n        if (_771.fa_ct_a.y > 0.5)\n        {\n            _8295 = (_8287.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8295 = 0.5 - (_8287.y * 0.5);\n        }\n        uv0 = float2((_8287.x * 0.5) + 0.5, _8295);\n    }\n    if (_771.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8316 = fa_xm_size(param_2, _771);\n        float2 _8324 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8316);\n        if (fa_screen_tex.read(uint2(int2(_8324)), 0).w > 0.5)\n        {\n            int _8344 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8367 = abs(dx) > _8344;\n                    bool _8375;\n                    if (!_8367)\n                    {\n                        _8375 = abs(dy) > _8344;\n                    }\n                    else\n                    {\n                        _8375 = _8367;\n                    }\n                    if (_8375)\n                    {\n                        continue;\n                    }\n                    float4 _8396 = fa_screen_tex.read(uint2(int2(fast::clamp(_8324 + float2(float(dx), float(dy)), float2(0.0), _8316 - float2(1.0)))), 0);\n                    if (_8396.w > 0.5)\n                    {\n                        acc += _8396.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8200 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8211)\n    {\n        float4 _8444 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8206), 1.0);\n        float _8449 = dot(_771.fa_ct_vpw, _8444);\n        uv = float2(0.5);\n        if (_8449 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8466 = float2(dot(_771.fa_ct_vpx, _8444), dot(_771.fa_ct_vpy, _8444)) / float2(_8449);\n            float _8474;\n            if (_771.fa_ct_a.y > 0.5)\n            {\n                _8474 = (_8466.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8474 = 0.5 - (_8466.y * 0.5);\n            }\n            uv = float2((_8466.x * 0.5) + 0.5, _8474);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_771.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _771, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2627)\n{\n    if (_2627.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2627.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4911 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4914;\n            if (_4911 == 0)\n            {\n                _4914 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4922;\n                if (_4911 == 1)\n                {\n                    _4922 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4930;\n                    if (_4911 == 2)\n                    {\n                        _4930 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4938;\n                        if (_4911 == 3)\n                        {\n                            _4938 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4938 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4911 == 4));\n                        }\n                        _4930 = _4938;\n                    }\n                    _4922 = _4930;\n                }\n                _4914 = _4922;\n            }\n            paint = mix(_4914, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4970 = int(_2627.fa_shadow_cfg.x + 0.5);\n    float _4980 = dot(world - _2627.fa_shadow_eye.xyz, _2627.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4983 = _4970 > 0;\n    bool _4992;\n    if (_4983)\n    {\n        int param = _4970 - 1;\n        _4992 = _4980 <= fa_shadow_split_at(param, _2627);\n    }\n    else\n    {\n        _4992 = _4983;\n    }\n    if (_4992)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4996 = _4970 > 1;\n        bool _5003;\n        if (_4996)\n        {\n            _5003 = _4980 > _2627.fa_shadow_split.x;\n        }\n        else\n        {\n            _5003 = _4996;\n        }\n        if (_5003)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5007 = _4970 > 2;\n        bool _5014;\n        if (_5007)\n        {\n            _5014 = _4980 > _2627.fa_shadow_split.y;\n        }\n        else\n        {\n            _5014 = _5007;\n        }\n        if (_5014)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5018 = _4970 > 3;\n        bool _5025;\n        if (_5018)\n        {\n            _5025 = _4980 > _2627.fa_shadow_split.z;\n        }\n        else\n        {\n            _5025 = _5018;\n        }\n        if (_5025)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10280 = int2(frag) & int2(3);\n    int _10283 = _10280.x;\n    int _10286 = _10280.y;\n    int _10287 = _10286 & 1;\n    int _10300 = _10286 >> 1;\n    return (float((4 * ((2 * ((_10283 & 1) ^ _10287)) + _10287)) + ((2 * ((_10283 >> 1) ^ _10300)) + _10300)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _771)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10323 = _771.fa_retro.z > 0.5;\n    if (_10323)\n    {\n        float3 param = c;\n        float3 _10328 = fa_linear_to_srgb(param);\n        c = _10328;\n    }\n    float _10333 = exp2(_771.fa_retro.x) - 1.0;\n    float _10338;\n    if (_771.fa_retro.y > 0.5)\n    {\n        float _10348;\n        if (gl_FragCoord.x >= _771.fa_stereo_px.x)\n        {\n            _10348 = _771.fa_stereo_px.x;\n        }\n        else\n        {\n            _10348 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10348, 0.0);\n        _10338 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10338 = 0.5;\n    }\n    c = floor((c * _10333) + float3(_10338)) / float3(_10333);\n    if (_10323)\n    {\n        float3 param_2 = c;\n        float3 _10378 = fa_srgb_to_linear(param_2);\n        c = _10378;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _771 [[buffer(1)]], constant fa_material& _10202 [[buffer(5)]], constant fa_shadows& _2627 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13576 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13576 = -_13576;\n    }\n    float2 param = in.fa_uv;\n    float2 _12676 = fa_retro_uv(param, gl_FragCoord, _771);\n    bool _12683 = _771.fa_stereo_px.x > 0.0;\n    bool _12691;\n    if (_12683)\n    {\n        _12691 = gl_FragCoord.x >= _771.fa_stereo_px.x;\n    }\n    else\n    {\n        _12691 = _12683;\n    }\n    float4 _12692;\n    if (_12691)\n    {\n        _12692 = _771.fa_camera_pos_r;\n    }\n    else\n    {\n        _12692 = _771.fa_camera_pos;\n    }\n    float3 _12704 = fast::normalize(_12692.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _771, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13576, in.fa_world_tangent, _12676, in.fa_vertex_color, _12704, short(gl_FrontFacing) };\n    Surface _12712 = fa_standard_surface(param_2, _771, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13607 = _12712.albedo;\n    float _13608 = _12712.alpha;\n    float3 _13609 = _12712.normal;\n    float _13610 = _12712.metallic;\n    float _13611 = _12712.roughness;\n    float _13612 = _12712.occlusion;\n    float3 _13613 = _12712.emission;\n    float _13614 = _12712.clearcoat;\n    float _13615 = _12712.clearcoat_roughness;\n    float3 _13616 = _12712.sheen_color;\n    float _13617 = _12712.sheen_roughness;\n    float _13618 = _12712.anisotropy;\n    float _13619 = _12712.anisotropy_rotation;\n    float _13620 = _12712.specular;\n    float _13621 = _12712.ior;\n    float3 _13622 = _12712.specular_color;\n    float _13623 = _12712.transmission;\n    float _13624 = _12712.thickness;\n    float3 _13625 = _12712.attenuation_color;\n    float _13626 = _12712.attenuation_distance;\n    float _13627 = _12712.hair;\n    float _13628 = _12712.hair_shift;\n    float _13629 = _12712.hair_secondary_shift;\n    float3 _13630 = _12712.hair_secondary_color;\n    float _13631 = _12712.hair_wrap;\n    float2 _13632 = _12712.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13576, in.fa_world_tangent, _12676, in.fa_vertex_color, _12704, short(gl_FrontFacing) };\n    Surface param_4 = _12712;\n    surface(param_3, param_4);\n    _13607 = param_4.albedo;\n    _13608 = param_4.alpha;\n    _13609 = param_4.normal;\n    _13610 = param_4.metallic;\n    _13611 = param_4.roughness;\n    _13612 = param_4.occlusion;\n    _13613 = param_4.emission;\n    _13614 = param_4.clearcoat;\n    _13615 = param_4.clearcoat_roughness;\n    _13616 = param_4.sheen_color;\n    _13617 = param_4.sheen_roughness;\n    _13618 = param_4.anisotropy;\n    _13619 = param_4.anisotropy_rotation;\n    _13620 = param_4.specular;\n    _13621 = param_4.ior;\n    _13622 = param_4.specular_color;\n    _13623 = param_4.transmission;\n    _13624 = param_4.thickness;\n    _13625 = param_4.attenuation_color;\n    _13626 = param_4.attenuation_distance;\n    _13627 = param_4.hair;\n    _13628 = param_4.hair_shift;\n    _13629 = param_4.hair_secondary_shift;\n    _13630 = param_4.hair_secondary_color;\n    _13631 = param_4.hair_wrap;\n    _13632 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13576;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _771, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13607 = param_7;\n    _13609 = param_8;\n    if (_771.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13607, _13608, _13609, _13610, _13611, _13612, _13613, _13614, _13615, _13616, _13617, _13618, _13619, _13620, _13621, _13622, _13623, _13624, _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632 };\n        float3 param_10 = _13576;\n        fa_apply_weather(param_9, param_10, fa_footprint, _771, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13607 = param_9.albedo;\n        _13608 = param_9.alpha;\n        _13609 = param_9.normal;\n        _13610 = param_9.metallic;\n        _13611 = param_9.roughness;\n        _13612 = param_9.occlusion;\n        _13613 = param_9.emission;\n        _13614 = param_9.clearcoat;\n        _13615 = param_9.clearcoat_roughness;\n        _13616 = param_9.sheen_color;\n        _13617 = param_9.sheen_roughness;\n        _13618 = param_9.anisotropy;\n        _13619 = param_9.anisotropy_rotation;\n        _13620 = param_9.specular;\n        _13621 = param_9.ior;\n        _13622 = param_9.specular_color;\n        _13623 = param_9.transmission;\n        _13624 = param_9.thickness;\n        _13625 = param_9.attenuation_color;\n        _13626 = param_9.attenuation_distance;\n        _13627 = param_9.hair;\n        _13628 = param_9.hair_shift;\n        _13629 = param_9.hair_secondary_shift;\n        _13630 = param_9.hair_secondary_color;\n        _13631 = param_9.hair_wrap;\n        _13632 = param_9.hair_flow;\n    }\n    float param_11 = _13608;\n    float _12751 = fa_alpha_clip(param_11, _10202);\n    _13608 = _12751;\n    fa_lod_dither(gl_FragCoord, _771);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_771.fa_emissive.w > 0.5)\n    {\n        result = _13607;\n    }\n    else\n    {\n        float3 _12770 = fast::normalize(_13609);\n        float _12777 = fast::clamp(_13610, 0.0, 1.0);\n        float _12781 = fast::clamp(_13611, 0.0500000007450580596923828125, 1.0);\n        float _12785 = _12781 * _12781;\n        float _12789 = _12785 * _12785;\n        float _12794 = fast::max(dot(_12770, _12704), 9.9999997473787516355514526367188e-05);\n        float _12800 = 1.0 - _12777;\n        float _12801 = fast::clamp(_13623, 0.0, 1.0) * _12800;\n        float3 _12810 = (_13607 * _12800) * (1.0 - _12801);\n        float3 _12817 = mix(float3(0.039999999105930328369140625), _13607, float3(_12777));\n        float3 f0 = _12817;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _13576, in.fa_world_tangent, _12676, in.fa_vertex_color, _12704, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _13607, _13608, _13609, _13610, _13611, _13612, _13613, _13614, _13615, _13616, _13617, _13618, _13619, _13620, _13621, _13622, _13623, _13624, _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632 };\n        float3 param_14 = _12770;\n        float3 param_15 = _12704;\n        float param_16 = _12777;\n        float param_17 = _12781;\n        float3 param_18 = _12817;\n        FaLayers _12833 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _12770;\n        float3 lit = (fa_indirect_diffuse(param_19, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12810) * _13612;\n        if (_12833.on)\n        {\n            lit *= _12833.base_scale;\n        }\n        int _12855 = fa_cl_ndir + fa_cl_local;\n        float3 _12908;\n        float _12979;\n        for (int ln = 0; ln < _12855; ln++)\n        {\n            int param_20 = ln;\n            int _12868 = fa_cl_light(param_20, _771, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_21 = _12868;\n            if (fa_baked_keep(param_21, _771, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _13576;\n            bool _12881 = _771.fa_leaf_a.x > 0.0;\n            bool _12888;\n            if (_12881)\n            {\n                int param_22 = _12868;\n                _12888 = fa_light_type(param_22, _771, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _12888 = _12881;\n            }\n            if (_12888)\n            {\n                int param_23 = _12868;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _13576;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _771, fa_light_tex, fa_shadow_smp);\n            }\n            bool _12907;\n            if (_12833.on)\n            {\n                _12907 = _12833.coat > 0.0;\n            }\n            else\n            {\n                _12907 = _12833.on;\n            }\n            if (_12907)\n            {\n                _12908 = _12833.nc;\n            }\n            else\n            {\n                _12908 = _12770;\n            }\n            bool _12928;\n            if (!_12881)\n            {\n                _12928 = _12833.on && _12833.hair_on;\n            }\n            else\n            {\n                _12928 = _12881;\n            }\n            int param_26 = _12868;\n            float3 param_27 = in.fa_world_pos;\n            float3 param_28 = sgn;\n            float3 param_29 = _12770;\n            float3 param_30 = _12908;\n            bool param_31 = _12928;\n            LightSample _12943 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _771, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _2627, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _12950 = dot(_12770, _12943.direction);\n            float _12951 = fast::max(_12950, 0.0);\n            float _12957 = _12943.attenuation * _12943.shadow;\n            float3 _12962 = fast::normalize(_12943.direction + _12704);\n            float _12967 = fast::max(dot(_12770, _12962), 0.0);\n            float _12972 = fast::max(dot(_12704, _12962), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12833.on)\n                {\n                    _12979 = _12833.f90;\n                }\n                else\n                {\n                    _12979 = 1.0;\n                }\n                int param_32 = _12868;\n                float3 param_33 = in.fa_world_pos;\n                float3 param_34 = _12770;\n                float3 param_35 = _12704;\n                float3 param_36 = _12810;\n                float3 param_37 = f0;\n                float param_38 = _12979;\n                float param_39 = _12781;\n                float param_40 = _12794;\n                float param_41 = _12957;\n                float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _771, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_12833.on)\n                {\n                    FaLayers param_42 = _12833;\n                    float3 param_43 = area;\n                    int param_44 = _12868;\n                    float3 param_45 = _12770;\n                    float3 param_46 = _12704;\n                    float3 param_47 = _12943.direction;\n                    float param_48 = _12794;\n                    float param_49 = _12957;\n                    area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, _771, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12833.on)\n                {\n                    FaLayers param_50 = _12833;\n                    float3 param_51 = _12810;\n                    float3 param_52 = f0;\n                    float3 param_53 = _12770;\n                    float3 param_54 = _12704;\n                    float3 param_55 = _12943.direction;\n                    float3 param_56 = _12962;\n                    float param_57 = _12951;\n                    float param_58 = _12794;\n                    float param_59 = _12967;\n                    float param_60 = _12972;\n                    float param_61 = _12785;\n                    float param_62 = _12789;\n                    int param_63 = _12868;\n                    lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63, _771, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12957));\n                }\n                else\n                {\n                    float _13081 = ((_12967 * _12967) * (_12789 - 1.0)) + 1.0;\n                    int param_64 = _12868;\n                    lit += (((_12810 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12972, 5.0))) * (((_12789 / ((3.1415927410125732421875 * _13081) * _13081)) * (0.5 / fast::max(mix((2.0 * _12951) * _12794, _12951 + _12794, _12785), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12951))) * (fa_light_rgb(param_64, _771, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12951 * _12957));\n                }\n            }\n            if (_12881 && (!fa_light_is_area))\n            {\n                float _13149 = fast::clamp(-_12950, 0.0, 1.0);\n                if (_13149 > 0.0)\n                {\n                    int param_65 = _12868;\n                    lit += (((_12810 * _771.fa_leaf_b.xyz) * (fa_light_rgb(param_65, _771, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12957 * _13149) * powr(fast::clamp(dot(_12704, -_12943.direction), 9.9999997473787516355514526367188e-05, 1.0), _771.fa_leaf_a.y)) * _771.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_66 = _12833;\n        float3 param_67 = _12770;\n        float3 param_68 = _12704;\n        float3 param_69 = f0;\n        float param_70 = _12781;\n        float param_71 = _13612;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _771, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_12801 > 0.0)\n        {\n            float _13210;\n            if (_12833.on)\n            {\n                _13210 = _12833.f90;\n            }\n            else\n            {\n                _13210 = 1.0;\n            }\n            float _13218;\n            if (_12833.on)\n            {\n                _13218 = _12833.base_scale;\n            }\n            else\n            {\n                _13218 = 1.0;\n            }\n            Surface param_72 = Surface{ _13607, _13608, _13609, _13610, _13611, _13612, _13613, _13614, _13615, _13616, _13617, _13618, _13619, _13620, _13621, _13622, _13623, _13624, _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632 };\n            float3 param_73 = _12770;\n            float3 param_74 = _12704;\n            float param_75 = _12781;\n            float3 param_76 = f0;\n            float param_77 = _13210;\n            float param_78 = _13218;\n            float param_79 = _12801;\n            float param_80 = fa_tr_blend;\n            float3 _13242 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _771, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_80;\n            lit += _13242;\n        }\n        result = lit;\n    }\n    float3 _13249 = result;\n    float3 _13250 = _13249 + _13613;\n    result = _13250;\n    float3 param_81 = _13250;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, fa_vsm_level, fa_vsm_fresh, _2627);\n    bool _13259 = _771.fa_fog.w > 0.0;\n    bool _13266;\n    if (!_13259)\n    {\n        _13266 = _771.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _13266 = _13259;\n    }\n    if (_13266)\n    {\n        bool _13282;\n        if (_12683)\n        {\n            _13282 = gl_FragCoord.x >= _771.fa_stereo_px.x;\n        }\n        else\n        {\n            _13282 = _12683;\n        }\n        float4 _13283;\n        if (_13282)\n        {\n            _13283 = _771.fa_camera_pos_r;\n        }\n        else\n        {\n            _13283 = _771.fa_camera_pos;\n        }\n        float3 _13293 = in.fa_world_pos - _13283.xyz;\n        float _13299 = dot(_13293, _771.fa_fog_c.xyz);\n        bool _13303 = _771.fa_fog_c.w > 0.5;\n        float _13304;\n        if (_13303)\n        {\n            _13304 = _13299;\n        }\n        else\n        {\n            _13304 = length(_13293);\n        }\n        float _13316 = _13304 - _771.fa_fog_b.x;\n        if (_13316 > 0.0)\n        {\n            float _13325 = _771.fa_fog.w * _13316;\n            float tau = _13325 * _13325;\n            if (_771.fa_fog_b.y > 0.0)\n            {\n                float _13341;\n                if (_13303)\n                {\n                    _13341 = in.fa_world_pos.y - (_771.fa_fog_c.y * _13299);\n                }\n                else\n                {\n                    bool _13361;\n                    if (_12683)\n                    {\n                        _13361 = gl_FragCoord.x >= _771.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13361 = _12683;\n                    }\n                    float4 _13362;\n                    if (_13361)\n                    {\n                        _13362 = _771.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13362 = _771.fa_camera_pos;\n                    }\n                    _13341 = _13362.y;\n                }\n                float _13381 = mix(_13341, in.fa_world_pos.y, fast::clamp(_771.fa_fog_b.x / _13304, 0.0, 1.0));\n                float _13385 = in.fa_world_pos.y - _13381;\n                float _13390 = _13381 - _771.fa_fog_b.z;\n                float _13395 = in.fa_world_pos.y - _771.fa_fog_b.z;\n                bool _13398 = _13390 <= 0.0;\n                bool _13399 = !_13398;\n                bool _13405;\n                if (_13399)\n                {\n                    _13405 = _771.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13405 = _13398;\n                }\n                float _13406;\n                if (_13405)\n                {\n                    _13406 = _771.fa_fog_b.y;\n                }\n                else\n                {\n                    _13406 = _771.fa_fog_b.y * exp(-fast::min(_771.fa_fog_b.w * _13390, 80.0));\n                }\n                bool _13433;\n                if (_13399)\n                {\n                    _13433 = _771.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13433 = _13398;\n                }\n                float _13434;\n                if (_13433)\n                {\n                    _13434 = _771.fa_fog_b.y * _13390;\n                }\n                else\n                {\n                    _13434 = (_771.fa_fog_b.y * (1.0 - exp(-fast::min(_771.fa_fog_b.w * _13390, 80.0)))) / _771.fa_fog_b.w;\n                }\n                bool _13459 = _13395 <= 0.0;\n                bool _13466;\n                if (!_13459)\n                {\n                    _13466 = _771.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13466 = _13459;\n                }\n                float _13467;\n                if (_13466)\n                {\n                    _13467 = _771.fa_fog_b.y * _13395;\n                }\n                else\n                {\n                    _13467 = (_771.fa_fog_b.y * (1.0 - exp(-fast::min(_771.fa_fog_b.w * _13395, 80.0)))) / _771.fa_fog_b.w;\n                }\n                float _13494;\n                if (abs(_13385) < 0.001000000047497451305389404296875)\n                {\n                    _13494 = _13406;\n                }\n                else\n                {\n                    _13494 = (_13467 - _13434) / _13385;\n                }\n                tau += (_13316 * fast::max(_13494, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_771.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_13304 - _771.fa_retro_b.x) / fast::max(_771.fa_retro_b.y - _771.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _771.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13547 = 1.0 - fa_tr_blend;\n        result /= float3(_13547);\n        _13608 *= _13547;\n    }\n    if (_771.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _13564 = fa_retro_depth(param_83, gl_FragCoord, _771);\n        result = _13564;\n    }\n    out.fa_frag_color = float4(result, _13608);\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _364)\n{\n    int _367 = int(_364.fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    int _377 = fa_morph_header(fa_anim_header, _364);\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _396)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + int(gl_VertexIndex)) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(fast::max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _178;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float3 _793 = _602.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(_793, 1.0);\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6, _93);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _649 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _806 = clip;\n        inside = _806.w + (_649 * _806.x);\n        _806.x = (0.5 * _806.x) + ((0.5 * _649) * _806.w);\n        clip = _806;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _364 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_89",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_335",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _401)\n{\n    int _626 = int(_401.fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _636 = fa_morph_header(fa_anim_header, _401);\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _655)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + int(gl_VertexIndex)) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(fast::max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_401.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _414 = int(_401.fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = as_type<float>(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0))\n        {\n            float4 _547 = float4(total);\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _193;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float3 _1062 = _861.world_pos;\n    fa_world_pos = _1062;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(_1062, 1.0);\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6, _109);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _908 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1087 = clip;\n        inside = _1087.w + (_908 * _1087.x);\n        _1087.x = (0.5 * _1087.x) + ((0.5 * _908) * _1087.w);\n        clip = _1087;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _401 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _401);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1022;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_105",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_771",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2627",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10202",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_642 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _191)\n{\n    float2 _735;\n    if (_191.fa_retro_b.z > 0.5)\n    {\n        _735 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _735 = uv;\n    }\n    return _735;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _270;\n    if (info.x < 0.0)\n    {\n        _270 = (-1.0) - info.x;\n    }\n    else\n    {\n        _270 = info.x;\n    }\n    int _282 = int(_270);\n    int param = _282 + (level0 >> 1);\n    float4 _289 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _294;\n    if ((level0 & 1) == 0)\n    {\n        _294 = _289.xy;\n    }\n    else\n    {\n        _294 = _289.zw;\n    }\n    float2 _313 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _316 = fract(uv);\n    float2 _331 = fast::min(floor((_316 * _313) * float2(0.0078125)), ceil(_313 * float2(0.0078125)) - float2(1.0));\n    int _347 = (int(_294.x) + (int(_331.y) * int(_294.y))) + int(_331.x);\n    int param_1 = (_282 + 8) + (_347 >> 2);\n    float4 _356 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _360 = _347 & 3;\n    float _364;\n    if (_360 == 0)\n    {\n        _364 = _356.x;\n    }\n    else\n    {\n        float _372;\n        if (_360 == 1)\n        {\n            _372 = _356.y;\n        }\n        else\n        {\n            float _380;\n            if (_360 == 2)\n            {\n                _380 = _356.z;\n            }\n            else\n            {\n                _380 = _356.w;\n            }\n            _372 = _380;\n        }\n        _364 = _372;\n    }\n    float _394 = fast::max(_364 - 1.0, 0.0);\n    float _399 = floor(_394 * 0.000244140625);\n    float _404 = _394 - (_399 * 4096.0);\n    float _409 = floor(_404 * 0.015625);\n    float2 _425 = fast::max(floor(info.yz * exp2(-_399)), float2(1.0));\n    return float4((((float2(_404 - (_409 * 64.0), _409) * 136.0) + float2(4.0)) + fast::clamp((_316 * _425) - (fast::min(floor(_331 * exp2(float(level0) - _399)), ceil(_425 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _425 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _482 = dx * info.yz;\n    float2 _487 = dy * info.yz;\n    float _491 = dot(_482, _482);\n    float _495 = dot(_487, _487);\n    float _517 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _528 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_491, _495), fast::max(_491, _495) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _517);\n    float _531 = floor(_528);\n    weight = _528 - _531;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_531);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_531 + 1.0, _517));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _558 = dx * tap.zw;\n    float2 _563 = dy * tap.zw;\n    float _571 = fast::max(length(_558), length(_563)) * side;\n    float _575;\n    if (_571 > 4.0)\n    {\n        _575 = 4.0 / _571;\n    }\n    else\n    {\n        _575 = 1.0;\n    }\n    return float4(_558 * _575, _563 * _575);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _617 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _623 = fast::min(_617, float2(128.0) - _617);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_623.x, _623.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _719 = fa_linear_to_srgb(param);\n        c = _719;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _727 = fa_srgb_to_linear(param_1);\n            c = _727;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _111;\n    if (bool(i.front_facing))\n    {\n        _111 = i.world_normal;\n    }\n    else\n    {\n        _111 = -i.world_normal;\n    }\n    float3 _135 = fast::normalize(i.world_tangent.xyz - (_111 * dot(_111, i.world_tangent.xyz)));\n    float3 _163 = fast::normalize(((_135 * m.x) + ((cross(_111, _135) * i.world_tangent.w) * m.y)) + (_111 * m.z));\n    float3 _166;\n    if (bool(i.front_facing))\n    {\n        _166 = _163;\n    }\n    else\n    {\n        _166 = -_163;\n    }\n    return _166;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _191, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _759 = dfdx(i.uv);\n    float2 _763 = dfdy(i.uv);\n    float4 base_t;\n    if (_191.fa_vt[0].z > 0.5)\n    {\n        float4 param = _191.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _759;\n        float2 param_3 = _763;\n        float param_4 = _191.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _759;\n        float2 param_9 = _763;\n        float4 param_10 = param_5;\n        float param_11 = _191.fa_vt[0].w;\n        float4 _805 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _759;\n        float2 param_13 = _763;\n        float4 param_14 = param_6;\n        float param_15 = _191.fa_vt[0].w;\n        float4 _816 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_805.xy, _805.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_816.xy, _816.zw)), float4(param_7));\n        if (_191.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _191.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_191.fa_env_horizon.w));\n    }\n    float param_19 = _191.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _875 = fa_tex_fix(param_21, param_22);\n    float4 _1982 = base_t;\n    _1982.x = _875.x;\n    _1982.y = _875.y;\n    _1982.z = _875.z;\n    base_t = _1982;\n    float4 _890 = (_1982 * _191.fa_base_color) * i.vertex_color;\n    float3 _1914 = i.world_normal;\n    float2 _1937 = float2(0.0);\n    if (_191.fa_maps.z > 0.5)\n    {\n        float2 _912 = dfdx(i.uv);\n        float2 _916 = dfdy(i.uv);\n        float4 normal_t;\n        if (_191.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _191.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _912;\n            float2 param_26 = _916;\n            float param_27 = _191.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _912;\n            float2 param_32 = _916;\n            float4 param_33 = param_28;\n            float param_34 = _191.fa_vt[1].w;\n            float4 _955 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _912;\n            float2 param_36 = _916;\n            float4 param_37 = param_29;\n            float param_38 = _191.fa_vt[1].w;\n            float4 _966 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_955.xy, _955.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_966.xy, _966.zw)), float4(param_30));\n            if (_191.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _191.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_191.fa_env_horizon.w));\n        }\n        float param_42 = _191.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1025 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1025 * 2.0) - float3(1.0);\n        bool _1032 = _191.fa_layers_f.w > 0.5;\n        bool _1039;\n        if (_1032)\n        {\n            _1039 = _191.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1039 = _1032;\n        }\n        if (_1039)\n        {\n            _1937 = m.xy;\n        }\n        else\n        {\n            float3 _1048 = m;\n            float2 _1050 = _1048.xy * _191.fa_maps.x;\n            float3 _1991 = _1048;\n            _1991.x = _1050.x;\n            _1991.y = _1050.y;\n            m = _1991;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1991;\n            _1914 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1064 = dfdx(i.uv);\n    float2 _1068 = dfdy(i.uv);\n    float4 mrt;\n    if (_191.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _191.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1064;\n        float2 param_51 = _1068;\n        float param_52 = _191.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1064;\n        float2 param_57 = _1068;\n        float4 param_58 = param_53;\n        float param_59 = _191.fa_vt[2].w;\n        float4 _1107 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1064;\n        float2 param_61 = _1068;\n        float4 param_62 = param_54;\n        float param_63 = _191.fa_vt[2].w;\n        float4 _1118 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1107.xy, _1107.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1118.xy, _1118.zw)), float4(param_55));\n        if (_191.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _191.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_191.fa_env_horizon.w));\n    }\n    float param_67 = _191.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1176 = fa_tex_fix(param_69, param_70);\n    float4 _1995 = mrt;\n    _1995.x = _1176.x;\n    _1995.y = _1176.y;\n    _1995.z = _1176.z;\n    mrt = _1995;\n    float2 _1202 = dfdx(i.uv);\n    float2 _1206 = dfdy(i.uv);\n    float4 occ_t;\n    if (_191.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _191.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1202;\n        float2 param_74 = _1206;\n        float param_75 = _191.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1202;\n        float2 param_80 = _1206;\n        float4 param_81 = param_76;\n        float param_82 = _191.fa_vt[3].w;\n        float4 _1245 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1202;\n        float2 param_84 = _1206;\n        float4 param_85 = param_77;\n        float param_86 = _191.fa_vt[3].w;\n        float4 _1256 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1245.xy, _1245.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1256.xy, _1256.zw)), float4(param_78));\n        if (_191.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _191.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_191.fa_env_horizon.w));\n    }\n    float param_90 = _191.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1316 = fa_tex_fix(param_92, param_93);\n    float2 _1328 = dfdx(i.uv);\n    float2 _1332 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_191.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _191.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1328;\n        float2 param_97 = _1332;\n        float param_98 = _191.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1328;\n        float2 param_103 = _1332;\n        float4 param_104 = param_99;\n        float param_105 = _191.fa_vt[4].w;\n        float4 _1371 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1328;\n        float2 param_107 = _1332;\n        float4 param_108 = param_100;\n        float param_109 = _191.fa_vt[4].w;\n        float4 _1382 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1371.xy, _1371.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1382.xy, _1382.zw)), float4(param_101));\n        if (_191.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _191.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_191.fa_env_horizon.w));\n    }\n    float param_113 = _191.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1446 = fa_tex_fix(param_115, param_116);\n    float _1919 = _191.fa_layers_a.x;\n    float _1920 = _191.fa_layers_a.y;\n    float _1923 = _191.fa_layers_a.z;\n    float _1922 = _191.fa_layers_b.w;\n    float _1925 = _191.fa_layers_c.x;\n    if (_191.fa_layers_c.z > 0.5)\n    {\n        if (mod(_191.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1919 *= _1316.y;\n            _1920 *= _1316.z;\n            _1922 *= occ_t.w;\n        }\n        if (_191.fa_layers_c.z > 1.5)\n        {\n            _1923 *= mrt.x;\n            _1925 *= mrt.w;\n        }\n    }\n    return Surface{ _890.xyz, _890.w, _1914, fast::clamp(_191.fa_pbr.x * _1176.z, 0.0, 1.0), fast::clamp(_191.fa_pbr.y * _1176.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_191.fa_maps.y * (_1316.x - 1.0)), _191.fa_emissive.xyz + (_191.fa_model_emissive.xyz * _1446), _1919, _1920, _191.fa_layers_b.xyz, _1922, _1923, _191.fa_layers_a.w, _1925, _191.fa_layers_c.y, _191.fa_layers_d.xyz, _191.fa_tr_a.x, _191.fa_tr_a.y, _191.fa_tr_b.xyz, _191.fa_tr_a.z, _191.fa_layers_e.x, _191.fa_layers_e.y, _191.fa_layers_e.z, _191.fa_layers_f.xyz, _191.fa_layers_e.w, _1937 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _661)\n{\n    if (alpha < _661.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _191)\n{\n    float _197;\n    if (gl_FragCoord.x >= _191.fa_stereo_px.x)\n    {\n        _197 = _191.fa_stereo_px.x;\n    }\n    else\n    {\n        _197 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_197, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _191)\n{\n    if (_191.fa_gi.w != 0.0)\n    {\n        float _225 = fa_dither_noise(gl_FragCoord, _191);\n        bool _228;\n        if (_191.fa_gi.w > 0.0)\n        {\n            _228 = _225 >= _191.fa_gi.w;\n        }\n        else\n        {\n            _228 = _225 < (-_191.fa_gi.w);\n        }\n        if (_228)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _191 [[buffer(1)]], constant fa_material& _661 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1785 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1785 = -_1785;\n    }\n    float2 param = in.fa_uv;\n    float2 _1614 = fa_retro_uv(param, gl_FragCoord, _191);\n    bool _1621 = _191.fa_stereo_px.x > 0.0;\n    bool _1629;\n    if (_1621)\n    {\n        _1629 = gl_FragCoord.x >= _191.fa_stereo_px.x;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    float4 _1630;\n    if (_1629)\n    {\n        _1630 = _191.fa_camera_pos_r;\n    }\n    else\n    {\n        _1630 = _191.fa_camera_pos;\n    }\n    float3 _1643 = fast::normalize(_1630.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1785, in.fa_world_tangent, _1614, in.fa_vertex_color, _1643, short(gl_FrontFacing) };\n    Surface _1648 = fa_standard_surface(param_1, _191, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _1809 = _1648.normal;\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1785, in.fa_world_tangent, _1614, in.fa_vertex_color, _1643, short(gl_FrontFacing) };\n    Surface param_3 = _1648;\n    surface(param_2, param_3);\n    _1809 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1658 = fa_alpha_clip(param_4, _661);\n    fa_lod_dither(gl_FragCoord, _191);\n    float3 _1664 = fast::normalize(_1809);\n    float3 _1679 = fast::normalize(float3(dot(in.fa_pre_r0, _1664), dot(in.fa_pre_r1, _1664), dot(in.fa_pre_r2, _1664)));\n    float _1691 = _1679.z;\n    float2 e = _1679.xy / float2((abs(_1679.x) + abs(_1679.y)) + abs(_1691));\n    if (_1691 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1734 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1741;\n    if (_1734)\n    {\n        _1741 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1741 = _1734;\n    }\n    if (_1741)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int _392 = int(_389.fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _402 = fa_morph_header(fa_anim_header, _389);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(fast::max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _115.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _151 = _115.fa_retro.x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / float2(_175)) * _171) + float2(0.5)) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _199;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _631)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + int(gl_VertexIndex)) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _679.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _715 = int(_389.fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _389);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, constant fa_vel_params& _824, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1116 = _843.world_pos;\n    float4 _853 = float4(_1116, 1.0);\n    fa_world_pos = _1116;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = fa_view_proj_eye(_115, gl_InstanceIndex) * _853;\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6, _115);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _115);\n    fa_pre_depth = -(_115.fa_light_vp * _853).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0);\n        fa_vel_cur = float3((_824.fa_vel_vp * _853).xyw);\n        fa_vel_prev = float3((_824.fa_vel_prev_vp * float4((_1116 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _940).xyz) - (model * _940).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _824 [[buffer(2)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _115, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, _824, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_112",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_361",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_797",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _434)\n{\n    int _875 = int(_434.fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _885 = fa_morph_header(fa_anim_header, _434);\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _904)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + int(gl_VertexIndex)) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(fast::max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _446 = int(_434.fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = as_type<float>(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0))\n        {\n            float4 _579 = float4(total);\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _139)\n{\n    return _139.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _139)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex)\n{\n    bool _146 = _139.fa_stereo.x > 0.5;\n    bool _156;\n    if (_146)\n    {\n        _156 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139.fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139.fa_view_proj;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _139)\n{\n    bool _174 = _139.fa_retro.x > 0.0;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139.fa_retro.x * _139.fa_retro.y, _139.fa_retro.x) * 0.5;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / float2(_198)) * _194) + float2(0.5)) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _139)\n{\n    float2 _222;\n    if (_139.fa_retro.z > 0.5)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _664 = int(_434.fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = as_type<float>(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0))\n        {\n            float4 _796 = float4(total);\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1114)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + int(gl_VertexIndex)) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1162.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1198 = int(_434.fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _434);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _434, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1489) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1302, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now(_139);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _139);\n    float3 _1615 = _1321.world_pos;\n    float4 _1331 = float4(_1615, 1.0);\n    fa_world_pos = _1615;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = fa_view_proj_eye(_139, gl_InstanceIndex) * _1331;\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6, _139);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _139);\n    fa_pre_depth = -(_139.fa_light_vp * _1331).z;\n    fa_pre_r0 = float3(_139.fa_light_vp[0].x, _139.fa_light_vp[1].x, _139.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139.fa_light_vp[0].y, _139.fa_light_vp[1].y, _139.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139.fa_light_vp[0].z, _139.fa_light_vp[1].z, _139.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0);\n        fa_vel_cur = float3((_1302.fa_vel_vp * _1331).xyw);\n        fa_vel_prev = float3((_1302.fa_vel_prev_vp * float4((_1615 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1418).xyz) - (model * _1418).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _139 [[buffer(0)]], constant fa_vel_params& _1302 [[buffer(2)]], constant fa_skin& _434 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _434);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1571;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _139, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1302, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_136",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_406",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1275",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_191",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_661",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _162)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _162 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _162);\n    float3 _307 = _264.world_pos;\n    out.fa_world_pos = _307;\n    out.fa_world_normal = _264.world_normal;\n    out.fa_world_tangent = _264.world_tangent;\n    out.fa_uv = _264.uv;\n    out.fa_vertex_color = _264.color;\n    out.gl_Position = _162.fa_light_vp * float4(_307, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _188;\n    if (info.x < 0.0)\n    {\n        _188 = (-1.0) - info.x;\n    }\n    else\n    {\n        _188 = info.x;\n    }\n    int _200 = int(_188);\n    int param = _200 + (level0 >> 1);\n    float4 _207 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _212;\n    if ((level0 & 1) == 0)\n    {\n        _212 = _207.xy;\n    }\n    else\n    {\n        _212 = _207.zw;\n    }\n    float2 _231 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _234 = fract(uv);\n    float2 _249 = fast::min(floor((_234 * _231) * float2(0.0078125)), ceil(_231 * float2(0.0078125)) - float2(1.0));\n    int _265 = (int(_212.x) + (int(_249.y) * int(_212.y))) + int(_249.x);\n    int param_1 = (_200 + 8) + (_265 >> 2);\n    float4 _274 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _278 = _265 & 3;\n    float _282;\n    if (_278 == 0)\n    {\n        _282 = _274.x;\n    }\n    else\n    {\n        float _290;\n        if (_278 == 1)\n        {\n            _290 = _274.y;\n        }\n        else\n        {\n            float _298;\n            if (_278 == 2)\n            {\n                _298 = _274.z;\n            }\n            else\n            {\n                _298 = _274.w;\n            }\n            _290 = _298;\n        }\n        _282 = _290;\n    }\n    float _312 = fast::max(_282 - 1.0, 0.0);\n    float _317 = floor(_312 * 0.000244140625);\n    float _322 = _312 - (_317 * 4096.0);\n    float _327 = floor(_322 * 0.015625);\n    float2 _343 = fast::max(floor(info.yz * exp2(-_317)), float2(1.0));\n    return float4((((float2(_322 - (_327 * 64.0), _327) * 136.0) + float2(4.0)) + fast::clamp((_234 * _343) - (fast::min(floor(_249 * exp2(float(level0) - _317)), ceil(_343 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _343 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _400 = dx * info.yz;\n    float2 _405 = dy * info.yz;\n    float _409 = dot(_400, _400);\n    float _413 = dot(_405, _405);\n    float _435 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _446 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_409, _413), fast::max(_409, _413) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _435);\n    float _449 = floor(_446);\n    weight = _446 - _449;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_449);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_449 + 1.0, _435));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _476 = dx * tap.zw;\n    float2 _481 = dy * tap.zw;\n    float _489 = fast::max(length(_476), length(_481)) * side;\n    float _493;\n    if (_489 > 4.0)\n    {\n        _493 = 4.0 / _489;\n    }\n    else\n    {\n        _493 = 1.0;\n    }\n    return float4(_476 * _493, _481 * _493);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _535 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _541 = fast::min(_535, float2(128.0) - _535);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_541.x, _541.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _624 = fa_linear_to_srgb(param);\n        c = _624;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _632 = fa_srgb_to_linear(param_1);\n            c = _632;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _96;\n    if (bool(i.front_facing))\n    {\n        _96 = i.world_normal;\n    }\n    else\n    {\n        _96 = -i.world_normal;\n    }\n    float3 _120 = fast::normalize(i.world_tangent.xyz - (_96 * dot(_96, i.world_tangent.xyz)));\n    float3 _148 = fast::normalize(((_120 * m.x) + ((cross(_96, _120) * i.world_tangent.w) * m.y)) + (_96 * m.z));\n    float3 _151;\n    if (bool(i.front_facing))\n    {\n        _151 = _148;\n    }\n    else\n    {\n        _151 = -_148;\n    }\n    return _151;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _659, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _648 = dfdx(i.uv);\n    float2 _652 = dfdy(i.uv);\n    float4 base_t;\n    if (_659.fa_vt[0].z > 0.5)\n    {\n        float4 param = _659.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _648;\n        float2 param_3 = _652;\n        float param_4 = _659.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _648;\n        float2 param_9 = _652;\n        float4 param_10 = param_5;\n        float param_11 = _659.fa_vt[0].w;\n        float4 _702 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _648;\n        float2 param_13 = _652;\n        float4 param_14 = param_6;\n        float param_15 = _659.fa_vt[0].w;\n        float4 _713 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_702.xy, _702.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_713.xy, _713.zw)), float4(param_7));\n        if (_659.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _659.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_659.fa_env_horizon.w));\n    }\n    float param_19 = _659.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _772 = fa_tex_fix(param_21, param_22);\n    float4 _1758 = base_t;\n    _1758.x = _772.x;\n    _1758.y = _772.y;\n    _1758.z = _772.z;\n    base_t = _1758;\n    float4 _787 = (_1758 * _659.fa_base_color) * i.vertex_color;\n    float3 _1696 = i.world_normal;\n    float2 _1719 = float2(0.0);\n    if (_659.fa_maps.z > 0.5)\n    {\n        float2 _809 = dfdx(i.uv);\n        float2 _813 = dfdy(i.uv);\n        float4 normal_t;\n        if (_659.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _659.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _809;\n            float2 param_26 = _813;\n            float param_27 = _659.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _809;\n            float2 param_32 = _813;\n            float4 param_33 = param_28;\n            float param_34 = _659.fa_vt[1].w;\n            float4 _852 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _809;\n            float2 param_36 = _813;\n            float4 param_37 = param_29;\n            float param_38 = _659.fa_vt[1].w;\n            float4 _863 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_852.xy, _852.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_863.xy, _863.zw)), float4(param_30));\n            if (_659.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _659.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_659.fa_env_horizon.w));\n        }\n        float param_42 = _659.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _922 = fa_tex_fix(param_44, param_45);\n        float3 m = (_922 * 2.0) - float3(1.0);\n        bool _929 = _659.fa_layers_f.w > 0.5;\n        bool _936;\n        if (_929)\n        {\n            _936 = _659.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _936 = _929;\n        }\n        if (_936)\n        {\n            _1719 = m.xy;\n        }\n        else\n        {\n            float3 _945 = m;\n            float2 _947 = _945.xy * _659.fa_maps.x;\n            float3 _1767 = _945;\n            _1767.x = _947.x;\n            _1767.y = _947.y;\n            m = _1767;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1767;\n            _1696 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _961 = dfdx(i.uv);\n    float2 _965 = dfdy(i.uv);\n    float4 mrt;\n    if (_659.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _659.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _961;\n        float2 param_51 = _965;\n        float param_52 = _659.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _961;\n        float2 param_57 = _965;\n        float4 param_58 = param_53;\n        float param_59 = _659.fa_vt[2].w;\n        float4 _1004 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _961;\n        float2 param_61 = _965;\n        float4 param_62 = param_54;\n        float param_63 = _659.fa_vt[2].w;\n        float4 _1015 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1004.xy, _1004.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1015.xy, _1015.zw)), float4(param_55));\n        if (_659.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _659.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_659.fa_env_horizon.w));\n    }\n    float param_67 = _659.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1073 = fa_tex_fix(param_69, param_70);\n    float4 _1771 = mrt;\n    _1771.x = _1073.x;\n    _1771.y = _1073.y;\n    _1771.z = _1073.z;\n    mrt = _1771;\n    float2 _1099 = dfdx(i.uv);\n    float2 _1103 = dfdy(i.uv);\n    float4 occ_t;\n    if (_659.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _659.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1099;\n        float2 param_74 = _1103;\n        float param_75 = _659.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1099;\n        float2 param_80 = _1103;\n        float4 param_81 = param_76;\n        float param_82 = _659.fa_vt[3].w;\n        float4 _1142 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1099;\n        float2 param_84 = _1103;\n        float4 param_85 = param_77;\n        float param_86 = _659.fa_vt[3].w;\n        float4 _1153 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1142.xy, _1142.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1153.xy, _1153.zw)), float4(param_78));\n        if (_659.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _659.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_659.fa_env_horizon.w));\n    }\n    float param_90 = _659.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1213 = fa_tex_fix(param_92, param_93);\n    float2 _1225 = dfdx(i.uv);\n    float2 _1229 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_659.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _659.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1225;\n        float2 param_97 = _1229;\n        float param_98 = _659.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1225;\n        float2 param_103 = _1229;\n        float4 param_104 = param_99;\n        float param_105 = _659.fa_vt[4].w;\n        float4 _1268 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1225;\n        float2 param_107 = _1229;\n        float4 param_108 = param_100;\n        float param_109 = _659.fa_vt[4].w;\n        float4 _1279 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1268.xy, _1268.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1279.xy, _1279.zw)), float4(param_101));\n        if (_659.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _659.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_659.fa_env_horizon.w));\n    }\n    float param_113 = _659.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1343 = fa_tex_fix(param_115, param_116);\n    float _1701 = _659.fa_layers_a.x;\n    float _1702 = _659.fa_layers_a.y;\n    float _1705 = _659.fa_layers_a.z;\n    float _1704 = _659.fa_layers_b.w;\n    float _1707 = _659.fa_layers_c.x;\n    if (_659.fa_layers_c.z > 0.5)\n    {\n        if (mod(_659.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1701 *= _1213.y;\n            _1702 *= _1213.z;\n            _1704 *= occ_t.w;\n        }\n        if (_659.fa_layers_c.z > 1.5)\n        {\n            _1705 *= mrt.x;\n            _1707 *= mrt.w;\n        }\n    }\n    return Surface{ _787.xyz, _787.w, _1696, fast::clamp(_659.fa_pbr.x * _1073.z, 0.0, 1.0), fast::clamp(_659.fa_pbr.y * _1073.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_659.fa_maps.y * (_1213.x - 1.0)), _659.fa_emissive.xyz + (_659.fa_model_emissive.xyz * _1343), _1701, _1702, _659.fa_layers_b.xyz, _1704, _1705, _659.fa_layers_a.w, _1707, _659.fa_layers_c.y, _659.fa_layers_d.xyz, _659.fa_tr_a.x, _659.fa_tr_a.y, _659.fa_tr_b.xyz, _659.fa_tr_a.z, _659.fa_layers_e.x, _659.fa_layers_e.y, _659.fa_layers_e.z, _659.fa_layers_f.xyz, _659.fa_layers_e.w, _1719 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _659 [[buffer(1)]], constant fa_material& _1548 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    float3 _1567 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1567 = -_1567;\n    }\n    bool _1508 = _659.fa_stereo_px.x > 0.0;\n    bool _1518;\n    if (_1508)\n    {\n        _1518 = gl_FragCoord.x >= _659.fa_stereo_px.x;\n    }\n    else\n    {\n        _1518 = _1508;\n    }\n    float4 _1519;\n    if (_1518)\n    {\n        _1519 = _659.fa_camera_pos_r;\n    }\n    else\n    {\n        _1519 = _659.fa_camera_pos;\n    }\n    float3 _1532 = fast::normalize(_1519.xyz - in.fa_world_pos);\n    SurfaceInput param = SurfaceInput{ in.fa_world_pos, _1567, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _1532, short(gl_FrontFacing) };\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1567, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _1532, short(gl_FrontFacing) };\n    Surface param_2 = fa_standard_surface(param, fa_light_tex, fa_shadow_smp, _659, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_1, param_2);\n    if (param_2.alpha < _1548.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _257)\n{\n    int _261 = int(_257.fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    int _271 = fa_morph_header(fa_anim_header, _257);\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _290)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + int(gl_VertexIndex)) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(fast::max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _192)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _192 [[buffer(0)]], constant fa_skin& _257 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _192);\n    float3 _623 = _580.world_pos;\n    out.fa_world_pos = _623;\n    out.fa_world_normal = _580.world_normal;\n    out.fa_world_tangent = _580.world_tangent;\n    out.fa_uv = _580.uv;\n    out.fa_vertex_color = _580.color;\n    out.gl_Position = _192.fa_light_vp * float4(_623, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_192",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _268)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_268.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _282 = int(_268.fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = as_type<float>(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            float4 _415 = float4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _181)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _181 [[buffer(0)]], constant fa_skin& _268 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _268);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _543;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _181);\n    float3 _609 = _566.world_pos;\n    out.fa_world_pos = _609;\n    out.fa_world_normal = _566.world_normal;\n    out.fa_world_tangent = _566.world_tangent;\n    out.fa_uv = _566.uv;\n    out.fa_vertex_color = _566.color;\n    out.gl_Position = _181.fa_light_vp * float4(_609, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_181",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_268",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_294.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _308 = int(_294.fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = as_type<float>(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            float4 _441 = float4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _294)\n{\n    int _520 = int(_294.fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _530 = fa_morph_header(fa_anim_header, _294);\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _549)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + int(gl_VertexIndex)) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(fast::max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _207)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _207 [[buffer(0)]], constant fa_skin& _294 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _294);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _810;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _207);\n    float3 _892 = _849.world_pos;\n    out.fa_world_pos = _892;\n    out.fa_world_normal = _849.world_normal;\n    out.fa_world_tangent = _849.world_tangent;\n    out.fa_uv = _849.uv;\n    out.fa_vertex_color = _849.color;\n    out.gl_Position = _207.fa_light_vp * float4(_892, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_207",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_294",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_659",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1548",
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
      "fsFrom": "shadow"
    }
  }
}
