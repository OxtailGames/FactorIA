{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "2d01da40cd2c9fc7f3dc66668b994ec1dac2aee589e74b3bc8c809f65e18e567",
  "slang": "metal_macos",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _488 = _309.world_pos;\n    fa_world_pos = _488;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_488, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _493 = clip;\n        inside = _493.w + (_356 * _493.x);\n        _493.x = (0.5 * _493.x) + ((0.5 * _356) * _493.w);\n        clip = _493;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _6569 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736)\n{\n    float2 _9854;\n    if (_736.fa_retro_b.z > 0.5)\n    {\n        _9854 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9854 = uv;\n    }\n    return _9854;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1858 = _736.fa_cl_info.x < 0.0;\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _736.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    bool _1873;\n    if (!_1865)\n    {\n        _1873 = _736.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1873 = _1865;\n    }\n    bool _1880;\n    if (!_1873)\n    {\n        _1880 = _736.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1880 = _1873;\n    }\n    bool _1887;\n    if (!_1880)\n    {\n        _1887 = _736.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1887 = _1880;\n    }\n    if (_1887)\n    {\n        return float4(0.0);\n    }\n    float4 _1897 = float4(world_pos, 1.0);\n    float _1903 = dot(_736.fa_cl_vpw, _1897);\n    if (!(_1903 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1925 = float2(dot(_736.fa_cl_vpx, _1897), dot(_736.fa_cl_vpy, _1897)) / float2(_1903);\n    int _1929 = int(_736.fa_cl_grid.x);\n    int _1933 = int(_736.fa_cl_grid.y);\n    int param = (int(_736.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_736.fa_cl_fwd.xyz, world_pos) + _736.fa_cl_fwd.w, _736.fa_cl_grid.w) / _736.fa_cl_grid.w) * _736.fa_cl_grid.z)), 0, int(_736.fa_cl_info.y) - 1) * _1933) + clamp(int(floor(((_1925.y * 0.5) + 0.5) * _736.fa_cl_grid.y)), 0, _1933 - 1)) * _1929)) + clamp(int(floor(((_1925.x * 0.5) + 0.5) * _736.fa_cl_grid.x)), 0, _1929 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2009 = fa_cluster_texel(param, _736, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2009.x), int(_2009.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8549 = dot(_736.fa_ct_fwd.xyz, world_pos) + _736.fa_ct_fwd.w;\n    float _8552 = fwidth(_8549);\n    bool _8555 = _736.fa_ct_b.y > 0.5;\n    bool _8562;\n    if (!_8555)\n    {\n        _8562 = _736.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8562 = _8555;\n    }\n    if (_8562)\n    {\n        fa_rt_slope = fast::min(1.5 * _8552, 0.100000001490116119384765625 * _8549);\n    }\n    fa_cl_ndir = int(_736.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8577 = fa_cluster_lookup(param, _736, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8577.x;\n    fa_cl_local = _8577.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9838 = fa_linear_to_srgb(param);\n        c = _9838;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9846 = fa_srgb_to_linear(param_1);\n            c = _9846;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _660;\n    if (bool(i.front_facing))\n    {\n        _660 = i.world_normal;\n    }\n    else\n    {\n        _660 = -i.world_normal;\n    }\n    float3 _684 = fast::normalize(i.world_tangent.xyz - (_660 * dot(_660, i.world_tangent.xyz)));\n    float3 _711 = fast::normalize(((_684 * m.x) + ((cross(_660, _684) * i.world_tangent.w) * m.y)) + (_660 * m.z));\n    float3 _714;\n    if (bool(i.front_facing))\n    {\n        _714 = _711;\n    }\n    else\n    {\n        _714 = -_711;\n    }\n    return _714;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _736, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w));\n    float param = _736.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10000 = fa_tex_fix(param_2, param_3);\n    float4 _13509 = base_t;\n    _13509.x = _10000.x;\n    _13509.y = _10000.y;\n    _13509.z = _10000.z;\n    base_t = _13509;\n    float4 _10014 = (_13509 * _736.fa_base_color) * i.vertex_color;\n    float3 _13180 = i.world_normal;\n    float2 _13203 = float2(0.0);\n    if (_736.fa_maps.z > 0.5)\n    {\n        float param_4 = _736.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10049 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10049 * 2.0) - float3(1.0);\n        bool _10056 = _736.fa_layers_f.w > 0.5;\n        bool _10063;\n        if (_10056)\n        {\n            _10063 = _736.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10063 = _10056;\n        }\n        if (_10063)\n        {\n            _13203 = m.xy;\n        }\n        else\n        {\n            float3 _10072 = m;\n            float2 _10074 = _10072.xy * _736.fa_maps.x;\n            float3 _13517 = _10072;\n            _13517.x = _10074.x;\n            _13517.y = _10074.y;\n            m = _13517;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13517;\n            _13180 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w));\n    float param_10 = _736.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10104 = fa_tex_fix(param_12, param_13);\n    float4 _13520 = mrt;\n    _13520.x = _10104.x;\n    _13520.y = _10104.y;\n    _13520.z = _10104.z;\n    mrt = _13520;\n    float4 _10134 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w));\n    float param_14 = _736.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10134.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10145 = fa_tex_fix(param_16, param_17);\n    float param_18 = _736.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_736.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10177 = fa_tex_fix(param_20, param_21);\n    float _13185 = _736.fa_layers_a.x;\n    float _13186 = _736.fa_layers_a.y;\n    float _13189 = _736.fa_layers_a.z;\n    float _13188 = _736.fa_layers_b.w;\n    float _13191 = _736.fa_layers_c.x;\n    if (_736.fa_layers_c.z > 0.5)\n    {\n        if (mod(_736.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13185 *= _10145.y;\n            _13186 *= _10145.z;\n            _13188 *= _10134.w;\n        }\n        if (_736.fa_layers_c.z > 1.5)\n        {\n            _13189 *= mrt.x;\n            _13191 *= mrt.w;\n        }\n    }\n    return Surface{ _10014.xyz, _10014.w, _13180, fast::clamp(_736.fa_pbr.x * _10104.z, 0.0, 1.0), fast::clamp(_736.fa_pbr.y * _10104.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_736.fa_maps.y * (_10145.x - 1.0)), _736.fa_emissive.xyz + (_736.fa_model_emissive.xyz * _10177), _13185, _13186, _736.fa_layers_b.xyz, _13188, _13189, _736.fa_layers_a.w, _13191, _736.fa_layers_c.y, _736.fa_layers_d.xyz, _736.fa_tr_a.x, _736.fa_tr_a.y, _736.fa_tr_b.xyz, _736.fa_tr_a.z, _736.fa_layers_e.x, _736.fa_layers_e.y, _736.fa_layers_e.z, _736.fa_layers_f.xyz, _736.fa_layers_e.w, _13203 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2089 = rect.zw - rect.xy;\n    float2 _2093 = _2089 * atlas;\n    float2 _2097 = ddx * _2093;\n    float2 _2101 = ddy * _2093;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2089)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2097, _2097), dot(_2101, _2101)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2134 = _736.fa_counts.y < 0.5;\n    bool _2141;\n    if (!_2134)\n    {\n        _2141 = _736.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2141 = _2134;\n    }\n    if (_2141)\n    {\n        return;\n    }\n    float3 _2147 = dfdx(world_pos);\n    float3 _2150 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2154 = fa_cluster_texel(param, _736, fa_light_tex, fa_shadow_smp);\n    int _2158 = int(_2154.w);\n    if (_2158 < 1)\n    {\n        return;\n    }\n    int _2168 = int(_736.fa_counts.y + 0.5);\n    int param_1 = _2168;\n    float4 _2172 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2175 = _2172.yz;\n    int _2179 = int(_2172.w);\n    int param_2 = _2168 + 1;\n    float4 _2184 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2185 = _2184.x;\n    int _2191 = int(_736.fa_counts.w + 0.5) - 1;\n    int _2195 = int(_2154.z);\n    float3 _2460;\n    for (int k = 0; k < _2158; k++)\n    {\n        int _2208 = _2195 + k;\n        int param_3 = _2179 + (_2208 >> 2);\n        int _2225 = (_2168 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2208 & 3]) * 7);\n        int param_4 = _2225 + 6;\n        float4 _2230 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2230.w + 0.5) >> _2191) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2225;\n        float4 _2245 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2225 + 1;\n        float4 _2250 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2225 + 2;\n        float4 _2255 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2258 = _2245.xyz;\n        float _2263 = dot(_2258, world_pos) + _2245.w;\n        float3 _2265 = _2250.xyz;\n        float _2270 = dot(_2265, world_pos) + _2250.w;\n        float3 _2272 = _2255.xyz;\n        float _2277 = dot(_2272, world_pos) + _2255.w;\n        bool _2282 = abs(_2263) > 0.5;\n        bool _2290;\n        if (!_2282)\n        {\n            _2290 = abs(_2270) > 0.5;\n        }\n        else\n        {\n            _2290 = _2282;\n        }\n        bool _2298;\n        if (!_2290)\n        {\n            _2298 = abs(_2277) > 0.5;\n        }\n        else\n        {\n            _2298 = _2290;\n        }\n        if (_2298)\n        {\n            continue;\n        }\n        float _2313 = fast::clamp(dot(geo_normal, fast::normalize(_2272)) * _2230.z, 0.0, 1.0);\n        if (_2313 <= 0.0)\n        {\n            continue;\n        }\n        float _2333 = (fast::clamp((0.5 - abs(_2277)) * 10.0, 0.0, 1.0) * _2313) * _2230.x;\n        float2 _2341 = float2(_2263 + 0.5, 0.5 - _2270);\n        float2 _2351 = float2(dot(_2258, _2147), dot(_2265, _2147));\n        float2 _2361 = float2(dot(_2258, _2150), dot(_2265, _2150));\n        int param_8 = _2225 + 5;\n        float4 _2366 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2225 + 3;\n        float4 _2371 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2225 + 4;\n        float4 _2376 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2366.xyz;\n        bool _2386 = _2371.z > _2371.x;\n        if (_2386)\n        {\n            float4 param_11 = _2371;\n            float2 param_12 = _2341;\n            float2 param_13 = _2175;\n            float2 param_14 = _2351;\n            float2 param_15 = _2361;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2185 > 0.5) && (_2185 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2412 = fa_dc_to_linear(param_16);\n                float4 _13281 = tx;\n                _13281.x = _2412.x;\n                _13281.y = _2412.y;\n                _13281.z = _2412.z;\n                tx = _13281;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2333 * tex_a) * _2366.w, 0.0, 1.0)));\n        if (_2376.z > _2376.x)\n        {\n            float4 param_17 = _2376;\n            float2 param_18 = _2341;\n            float2 param_19 = _2175;\n            float2 param_20 = _2351;\n            float2 param_21 = _2361;\n            float4 _2456 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2185 > 1.5)\n            {\n                float3 param_22 = _2456.xyz;\n                float3 _2466 = fa_dc_to_srgb(param_22);\n                _2460 = _2466;\n            }\n            else\n            {\n                _2460 = _2456.xyz;\n            }\n            float3 _2475 = (_2460 * 2.0) - float3(1.0);\n            float2 _2480 = _2475.xy * _2230.y;\n            float3 _2502 = (fast::normalize(_2258) * _2480.x) + (fast::normalize(_2265) * _2480.y);\n            float3 _2505 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2505, fast::normalize((_2505 * fast::max(_2475.z, 0.0500000007450580596923828125)) + (_2502 - (_2505 * dot(_2505, _2502)))), float3(fast::clamp(_2333 * (_2386 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10506 = ix < org.x;\n    bool _10515;\n    if (!_10506)\n    {\n        _10515 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10515 = _10506;\n    }\n    bool _10523;\n    if (!_10515)\n    {\n        _10523 = iz < org.y;\n    }\n    else\n    {\n        _10523 = _10515;\n    }\n    bool _10532;\n    if (!_10523)\n    {\n        _10532 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10532 = _10523;\n    }\n    if (_10532)\n    {\n        return 0.0;\n    }\n    int _10542 = ((ix & 31) * 32) + (iz & 31);\n    int _10547 = base + (_10542 >> 2);\n    float4 _10558 = fa_light_tex.read(uint2(int2(_10547 & 1023, _10547 >> 10)), 0);\n    int _10561 = _10542 & 3;\n    float _10565;\n    if (_10561 == 0)\n    {\n        _10565 = _10558.x;\n    }\n    else\n    {\n        float _10573;\n        if (_10561 == 1)\n        {\n            _10573 = _10558.y;\n        }\n        else\n        {\n            float _10581;\n            if (_10561 == 2)\n            {\n                _10581 = _10558.z;\n            }\n            else\n            {\n                _10581 = _10558.w;\n            }\n            _10573 = _10581;\n        }\n        _10565 = _10573;\n    }\n    return float(y < (_10565 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_736.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10611 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10616 = _10611.xz - float2(0.5);\n    float2 _10619 = floor(_10616);\n    float2 _10623 = _10616 - _10619;\n    int _10627 = int(_10619.x);\n    int _10631 = int(_10619.y);\n    int _10635 = int(_736.fa_weather3.x);\n    int2 _10643 = int2(int(_736.fa_weather3.y), int(_736.fa_weather3.z));\n    int param = _10627;\n    int param_1 = _10631;\n    float _10651 = _10611.y;\n    float param_2 = _10651;\n    int param_3 = _10635;\n    int2 param_4 = _10643;\n    int _10659 = _10627 + 1;\n    int param_5 = _10659;\n    int param_6 = _10631;\n    float param_7 = _10651;\n    int param_8 = _10635;\n    int2 param_9 = _10643;\n    int _10673 = _10631 + 1;\n    int param_10 = _10627;\n    int param_11 = _10673;\n    float param_12 = _10651;\n    int param_13 = _10635;\n    int2 param_14 = _10643;\n    int param_15 = _10659;\n    int param_16 = _10673;\n    float param_17 = _10651;\n    int param_18 = _10635;\n    int2 param_19 = _10643;\n    float _10703 = _10623.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10703), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10703), _10623.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _736)\n{\n    return _736.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10293 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10303 = _10293 + float3(dot(_10293, _10293.yzx + float3(33.3300018310546875)));\n    return fract((_10303.x + _10303.y) * _10303.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10317 = floor(p);\n    float2 _10320 = fract(p);\n    float2 _10328 = (_10320 * _10320) * (float2(3.0) - (_10320 * 2.0));\n    float2 _10333 = mod(_10317, float2(period));\n    float2 _10340 = mod(_10317 + float2(1.0), float2(period));\n    float2 param = _10333;\n    float2 param_1 = float2(_10340.x, _10333.y);\n    float _10352 = _10328.x;\n    float2 param_2 = float2(_10333.x, _10340.y);\n    float2 param_3 = _10340;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10352), mix(fa_hash21(param_2), fa_hash21(param_3), _10352), _10328.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _736)\n{\n    float _10395 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10395 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10403 = xz * 3.0;\n    float2 _10409 = mod(floor(_10403), float2(3840.0));\n    float2 param = _10409 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10427 = fract(_10403) - float2(0.5);\n    float2 param_1 = _10409 + float2(3.0);\n    float2 param_2 = _10409 + float2(29.0);\n    float2 _10445 = _10427 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10409 + float2(17.0);\n    float _10457 = fract((_736.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10460 = length(_10445);\n    float _10465 = _10460 - (_10457 * 0.3499999940395355224609375);\n    return (_10445 / float2(fast::max(_10460, 9.9999997473787516355514526367188e-05))) * ((sin(_10465 * 70.0) * (((1.0 - _10457) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10465)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10427.x), abs(_10427.y))))) * _10395);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10719 = fast::clamp(_736.fa_weather.x, 0.0, 1.0);\n    float wet = _10719;\n    float _10723 = fast::clamp(_736.fa_weather.y, 0.0, 1.0);\n    float snow = _10723;\n    float _10727 = fast::clamp(_736.fa_weather.w, 0.0, 1.0);\n    float pud = _10727;\n    if (((_10719 <= 0.0) && (_10723 <= 0.0)) && (_10727 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10745 = 1.0 - fa_shelter(param, _736, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10747 = wet;\n    float _10748 = _10747 * _10745;\n    wet = _10748;\n    float _10750 = snow;\n    float _10751 = _10750 * _10745;\n    snow = _10751;\n    float _10753 = pud;\n    float _10754 = _10753 * _10745;\n    pud = _10754;\n    if (((_10748 <= 0.0) && (_10751 <= 0.0)) && (_10754 <= 0.0))\n    {\n        return;\n    }\n    float3 _10769 = s.normal;\n    float _10773 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10769).y);\n    float _10776 = s.metallic;\n    float _10778 = 1.0 - fast::clamp(_10776, 0.0, 1.0);\n    float _10782 = 1.0 - _10773;\n    float _10783 = wet * _10782;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10783) * _10778));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10783);\n    float _10806 = (0.300000011920928955078125 * _10783) * _10778;\n    if (_10806 > s.clearcoat)\n    {\n        s.clearcoat = _10806;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10819;\n    if (pud > 0.0)\n    {\n        _10819 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10819 = 0.0;\n    }\n    if (_10819 > 0.0)\n    {\n        float2 _10837 = fa_world_pos.xz + fa_weather_origin(_736);\n        float2 param_1 = _10837 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10837 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10870 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10819) * _10782;\n        if (_10870 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10870));\n            float _10885 = fast::clamp(_736.fa_weather2.x, 0.0, 1.0);\n            if (_10885 > 0.0)\n            {\n                float2 param_5 = _10837;\n                float param_6 = _10885;\n                float param_7 = fa_footprint;\n                float2 _10897 = fa_ripples(param_5, param_6, param_7, _736);\n                n += (float3(_10897.x, 0.0, _10897.y) * _10870);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10870));\n            s.metallic *= (1.0 - _10870);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10870);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10870);\n            s.clearcoat = fast::max(s.clearcoat, _10870);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_736.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10773 * 0.949999988079071044921875));\n    s.metallic *= _10782;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10773);\n    s.clearcoat *= _10782;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _9792)\n{\n    if (alpha < _9792.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736)\n{\n    float _742;\n    if (gl_FragCoord.x >= _736.fa_stereo_px.x)\n    {\n        _742 = _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _742 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_742, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736)\n{\n    if (_736.fa_gi.w != 0.0)\n    {\n        float _770 = fa_dither_noise(gl_FragCoord, _736);\n        bool _773;\n        if (_736.fa_gi.w > 0.0)\n        {\n            _773 = _770 >= _736.fa_gi.w;\n        }\n        else\n        {\n            _773 = _770 < (-_736.fa_gi.w);\n        }\n        if (_773)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6494 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6502 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6505 = int(_6494);\n    int _6508 = int(_6502);\n    float _6518 = _6502 - float(_6508);\n    int _6573 = (_6505 * 9) + _6508;\n    int _6593 = ((_6505 + 1) * 9) + _6508;\n    return mix(mix(_6569[_6573], _6569[_6573 + 1], _6518), mix(_6569[_6593], _6569[_6593 + 1], _6518), _6494 - float(_6505));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13089 = false;\n    float _13090 = 1.0;\n    float _13091 = 1.0;\n    float _13092 = 1.0;\n    float _13093 = 0.0;\n    float _13094 = 0.0;\n    float _13095 = 0.0;\n    float _13096 = 0.0;\n    float _13098 = 1.0;\n    bool _13099 = false;\n    float3 _13100 = float3(0.0);\n    float _13101 = 1.0;\n    float _13102 = 1.0;\n    float _13103 = 1.0;\n    float _13104 = 0.0;\n    float _13105 = 0.0;\n    float3 _13106 = float3(1.0, 0.0, 0.0);\n    float3 _13107 = float3(0.0, 0.0, 1.0);\n    float _13108 = 1.0;\n    float _13109 = 1.0;\n    bool _13110 = false;\n    float _13111 = 0.0;\n    float3 _13112 = float3(1.0, 0.0, 0.0);\n    float _13113 = 0.0;\n    float _13114 = 0.0;\n    float3 _13115 = float3(1.0);\n    float _13116 = 0.0;\n    float _6652 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6656 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6661 = (_6652 != 1.0) || (_6656 != 1.5);\n    bool _6669;\n    if (!_6661)\n    {\n        _6669 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6669 = _6661;\n    }\n    if (_6669)\n    {\n        float _6677 = (_6656 - 1.0) / (_6656 + 1.0);\n        f0 = mix(fast::min(float3(_6677 * _6677) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6652, s.albedo, float3(metallic));\n        _13090 = mix(_6652, 1.0, metallic);\n        _13089 = true;\n    }\n    float _6704 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6704 > 0.0)\n    {\n        float _6712 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13093 = _6704;\n        _13094 = _6712;\n        float _6719 = _6712 * _6712;\n        _13095 = _6719;\n        _13096 = _6719 * _6719;\n        float _6731 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13098 = _6731;\n        _13091 = 1.0 - (_6704 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6731, 0.0, 1.0), 5.0))));\n        _13089 = true;\n    }\n    float3 _6750 = fast::max(s.sheen_color, float3(0.0));\n    float _6759 = fast::max(_6750.x, fast::max(_6750.y, _6750.z));\n    if (_6759 > 0.0)\n    {\n        float _6767 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13099 = true;\n        _13100 = _6750;\n        _13101 = _6767;\n        _13102 = _6767 * _6767;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6767;\n        float _6784 = fa_sheen_albedo(param, param_1);\n        _13104 = _6784;\n        _13103 = 1.0 - fast::min(_6759 * _6784, 1.0);\n        _13089 = true;\n    }\n    _13092 = _13091 * _13103;\n    float _6803 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6803 != 0.0)\n    {\n        float3 _6818 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6818;\n        if (dot(_6818, _6818) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6834 = t;\n        float3 _6835 = fast::normalize(_6834);\n        t = _6835;\n        float3 _6860 = fast::normalize((_6835 * cos(s.anisotropy_rotation)) + ((cross(n, _6835) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13106 = _6860;\n        _13107 = cross(n, _6860);\n        float _6870 = roughness * roughness;\n        float _6876 = mix(_6870, 1.0, _6803 * _6803);\n        bool _6878 = _6803 > 0.0;\n        _13108 = _6878 ? _6876 : _6870;\n        _13109 = _6878 ? _6870 : _6876;\n        _13105 = _6803;\n        _13089 = true;\n    }\n    float _6895 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6895 > 0.0)\n    {\n        float3 _6910 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6910;\n        if (dot(_6910, _6910) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6925 = t_1;\n        float3 _6926 = fast::normalize(_6925);\n        t_1 = _6926;\n        float3 _6935 = cross(n, _6926) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13112 = fast::normalize((t_1 * s.hair_flow.x) + (_6935 * s.hair_flow.y));\n        }\n        else\n        {\n            _13112 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6935 * sin(s.anisotropy_rotation)));\n        }\n        _13110 = true;\n        _13111 = _6895;\n        _13113 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13114 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13115 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13116 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6895;\n        _13089 = true;\n    }\n    return FaLayers{ short(_13089), _13090, _13091, _13092, _13093, _13094, _13095, _13096, i.world_normal, _13098, short(_13099), _13100, _13101, _13102, _13103, _13104, _13105, _13106, _13107, _13108, _13109, short(_13110), _13111, _13112, _13113, _13114, _13115, _13116 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _736, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_736.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5654 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5654;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _736)\n{\n    return 1.0 + (3.0 * fast::clamp(_736.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _736, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6306 = (1.0 - _736.fa_rpa_tile.w) - _736.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6311 = _736.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6306 > 0.0005000000237487256526947021484375)\n    {\n        if (_6311)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _736.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _736, fa_env_smp, fa_probe_atlas) * _6306;\n            }\n        }\n        else\n        {\n            amb = _736.fa_ambient.xyz * _6306;\n        }\n    }\n    bool _6361 = _736.fa_rpa_tile.w > 0.0;\n    if (_6361)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _736.fa_rpa_tile.xy;\n            float param_4 = _736.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _736, fa_env_smp, fa_probe_atlas) * _736.fa_rpa_tile.w);\n        }\n    }\n    bool _6392 = _736.fa_rpb_tile.w > 0.0;\n    if (_6392)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _736.fa_rpb_tile.xy;\n            float param_7 = _736.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _736, fa_env_smp, fa_probe_atlas) * _736.fa_rpb_tile.w);\n        }\n    }\n    if ((_6311 || _6361) || _6392)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_736);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5674 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5677 = _5674.x;\n    float _5679 = _5674.z;\n    float2 e = float2(_5677, _5679);\n    if (_5674.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5679)) * ((_5677 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5677)) * ((_5679 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10985 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10990 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10995 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11000 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11003 = _11000.z < 0.5;\n    bool _11011;\n    if (!_11003)\n    {\n        _11011 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11011 = _11003;\n    }\n    if (_11011)\n    {\n        return float3(0.0);\n    }\n    float _11018 = fast::max(_10985.w, 9.9999997473787516355514526367188e-05);\n    float3 _11021 = _10990.xyz;\n    float3 _11025 = _10985.xyz;\n    float3 _11029 = (fa_world_pos - _11025) / float3(_11018);\n    float3 _11038 = fast::min(_11029 + float3(0.5), (_11021 - float3(0.5)) - _11029);\n    float _11047 = fast::min(_11038.x, fast::min(_11038.y, _11038.z));\n    if (!(_11047 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11062 = _11021 - float3(1.0);\n    float3 _11063 = fast::clamp(_11029, float3(0.0), _11062);\n    float3 _11071 = fast::min(floor(_11063), fast::max(_11021 - float3(2.0), float3(0.0)));\n    float3 _11075 = _11063 - _11071;\n    float3 _11086 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11018));\n    int _11091 = int(_10995.y + 0.5);\n    float _11096 = 0.3257350027561187744140625 * n.y;\n    float _11100 = 0.3257350027561187744140625 * n.z;\n    float _11104 = 0.3257350027561187744140625 * n.x;\n    float _11111 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11118 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11127 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11134 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11147 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11154 = 8 + int(_11000.w);\n    float _11181;\n    float _11194;\n    float _11208;\n    for (int k = 0; k < _11154; k++)\n    {\n        float _11167 = float(k & 1);\n        float _11171 = float((k >> 1) & 1);\n        float _11175 = float((k >> 2) & 1);\n        if (_11167 > 0.5)\n        {\n            _11181 = _11075.x;\n        }\n        else\n        {\n            _11181 = 1.0 - _11075.x;\n        }\n        if (_11171 > 0.5)\n        {\n            _11194 = _11075.y;\n        }\n        else\n        {\n            _11194 = 1.0 - _11075.y;\n        }\n        if (_11175 > 0.5)\n        {\n            _11208 = _11075.z;\n        }\n        else\n        {\n            _11208 = 1.0 - _11075.z;\n        }\n        float _11218 = (_11181 * _11194) * _11208;\n        if (!(_11218 > 0.0))\n        {\n            continue;\n        }\n        float3 _11231 = fast::min(_11071 + float3(_11167, _11171, _11175), _11062);\n        int _11251 = int(((_10995.x + _11231.x) + (_10990.x * (_11231.y + (_10990.y * _11231.z)))) + 0.5);\n        float2 _11265 = float2(float(_11251 % _11091) * 10.0, 1024.0 + (float(_11251 / _11091) * 11.0));\n        float2 param_4 = _11265 + float2(9.5, 10.5);\n        float4 _11273 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11276 = _11273.y < 0.5;\n        bool _11285;\n        if (!_11276)\n        {\n            _11285 = _11273.x > _11000.y;\n        }\n        else\n        {\n            _11285 = _11276;\n        }\n        if (_11285)\n        {\n            continue;\n        }\n        float3 _11297 = _11086 - (_11025 + (_11231 * _11018));\n        float _11300 = length(_11297);\n        float3 _11306 = _11297 / float3(fast::max(_11300, 9.9999997473787516355514526367188e-05));\n        float _11316 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11306, n) + 1.0) * 0.5);\n        float w = _11218 * (_11316 * _11316);\n        float3 param_5 = _11306;\n        float2 param_6 = (_11265 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11335 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11342 = _11300 / fast::max(_10995.z, 9.9999997473787516355514526367188e-05);\n        float _11345 = _11335.x;\n        if (_11342 > _11345)\n        {\n            float _11358 = fast::max(_11335.y - (_11345 * _11345), 0.0);\n            float _11363 = _11342 - _11345;\n            float _11372 = _11358 / fast::max(_11358 + (_11363 * _11363), 9.9999999600419720025001879548654e-13);\n            w *= ((_11372 * _11372) * _11372);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11265 + float2(0.5, 10.5);\n        float2 param_8 = _11265 + float2(1.5, 10.5);\n        float2 param_9 = _11265 + float2(2.5, 10.5);\n        float2 param_10 = _11265 + float2(3.5, 10.5);\n        float2 param_11 = _11265 + float2(4.5, 10.5);\n        float2 param_12 = _11265 + float2(5.5, 10.5);\n        float2 param_13 = _11265 + float2(6.5, 10.5);\n        float2 param_14 = _11265 + float2(7.5, 10.5);\n        float2 param_15 = _11265 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11096)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11100)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11104)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11111)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11118)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11127)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11134)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11147)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11047 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11495;\n    if (_736.fa_gi.z > 0.5)\n    {\n        _11495 = _11000.x;\n    }\n    else\n    {\n        _11495 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10995.w * _11495);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _11516 = _736.fa_stereo_px.x > 0.0;\n    bool _11524;\n    if (_11516)\n    {\n        _11524 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _11524 = _11516;\n    }\n    float4 _11525;\n    if (_11524)\n    {\n        _11525 = _736.fa_camera_pos_r;\n    }\n    else\n    {\n        _11525 = _736.fa_camera_pos;\n    }\n    float3 _11537 = fast::normalize(_11525.xyz - fa_world_pos);\n    int _11542 = int(_736.fa_gi.x + 0.5);\n    int _11547 = int(_736.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11547) && (k < 8); k++)\n    {\n        int param = _11542 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11537;\n        float3 _11572 = fa_gi_grid(param, param_1, param_2, param_3, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11577 = param_3 * left;\n        acc += (_11572 * _11577);\n        left -= _11577;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_736.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11606 = fa_gi_light(param, param_1, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _11606;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _736, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_736.fa_gi_px.x > 0.5)\n    {\n        float4 _11647 = float4(fa_world_pos, 1.0);\n        float2 _11666 = float2(dot(_736.fa_ct_vpx, _11647), dot(_736.fa_ct_vpy, _11647)) / float2(fast::max(dot(_736.fa_ct_vpw, _11647), 9.9999997473787516355514526367188e-05));\n        float _11675;\n        if (_736.fa_ct_a.y > 0.5)\n        {\n            _11675 = (_11666.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11675 = 0.5 - (_11666.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_11666.x * 0.5) + 0.5, _11675) * _736.fa_ct_a.zw), int2(0), int2(_736.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_736.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _736.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _736, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_736.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_736.fa_cl_info.x) + int(_736.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _736, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _736)\n{\n    return li * ((_736.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8482;\n    if (fa_lm.z > 0.5)\n    {\n        _8482 = 0.0;\n    }\n    else\n    {\n        _8482 = 1.0 - fast::clamp(_736.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8495 = _736.fa_gi_px.y > 0.5;\n    if ((_8482 >= 1.0) && (!_8495))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _736) + 3;\n    float4 _8510 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8525;\n    if (_8495)\n    {\n        _8525 = (int(_8510.y + 0.5) & (int(_736.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8525 = _8495;\n    }\n    if (_8525)\n    {\n        return 0.0;\n    }\n    bool _8530 = _8482 < 1.0;\n    bool _8536;\n    if (_8530)\n    {\n        _8536 = _8510.w > 0.5;\n    }\n    else\n    {\n        _8536 = _8530;\n    }\n    return _8536 ? _8482 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736);\n    float3 _8791 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8797;\n    if (fa_light_type(param_2, _736, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8797 = fast::normalize(_8791);\n    }\n    else\n    {\n        _8797 = fast::normalize(_8791 - world_pos);\n    }\n    float3 _8812;\n    if (dot(gn, _8797) < 0.0)\n    {\n        _8812 = -gn;\n    }\n    else\n    {\n        _8812 = gn;\n    }\n    return _8812;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1088 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1101 = (c - (ru * hx)) - p;\n        float3 _1107 = ru * (2.0 * hx);\n        float _1113 = fast::max(dot(_1107, _1107), 9.9999999392252902907785028219223e-09);\n        float _1117 = dot(_1101, _1107);\n        float t = fast::clamp((-_1117) / _1113, 0.0, 1.0);\n        if (_1088)\n        {\n            float _1132 = dot(r, _1107);\n            float _1138 = _1113 - (_1132 * _1132);\n            if (abs(_1138) > (9.9999997473787516355514526367188e-06 * _1113))\n            {\n                t = fast::clamp(((dot(r, _1101) * _1132) - _1117) / _1138, 0.0, 1.0);\n            }\n        }\n        return (p + _1101) + (_1107 * t);\n    }\n    float3 q = p;\n    float _1170 = dot(r, axis);\n    bool _1178;\n    if (_1088)\n    {\n        _1178 = abs(_1170) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1178 = _1088;\n    }\n    if (_1178)\n    {\n        float _1188 = dot(c - p, axis) / _1170;\n        if (_1188 > 0.0)\n        {\n            q = p + (r * _1188);\n        }\n    }\n    float3 _1201 = q - c;\n    float2 xy = float2(dot(_1201, ru), dot(_1201, uu));\n    if (shape > 0.5)\n    {\n        float _1216 = length(xy);\n        if (_1216 > hx)\n        {\n            xy *= (hx / _1216);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _790 = abs(d);\n    float _792 = _790.x;\n    float _794 = _790.y;\n    bool _795 = _792 >= _794;\n    bool _803;\n    if (_795)\n    {\n        _803 = _792 >= _790.z;\n    }\n    else\n    {\n        _803 = _795;\n    }\n    int _804;\n    if (_803)\n    {\n        _804 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _818;\n        if (_794 >= _790.z)\n        {\n            _818 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _818 = (d.z > 0.0) ? 4 : 5;\n        }\n        _804 = _818;\n    }\n    return _804;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1007 = dot(d, right);\n    float _1011 = dot(d, up);\n    float _1022;\n    if (((_1007 * _1007) + (_1011 * _1011)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1022 = precise::atan2(_1011, _1007) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1022 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1022 - floor(_1022)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1254 = fa_light_base(param, _736);\n    bool _1258 = _736.fa_ambient.w > 4.5;\n    int param_1 = _1254;\n    float4 _1262 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1254 + 1;\n    float4 _1267 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1270 = _1267.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1282 = _1258 && (_1270 > 2.5);\n    fa_light_is_area = _1282;\n    bool _1284 = _1270 < 0.5;\n    float3 l;\n    if (_1284)\n    {\n        l = fast::normalize(_1262.xyz);\n        if (_1258)\n        {\n            int param_3 = _1254 + 6;\n            float4 _1298 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1298.z > 0.5)\n            {\n                int param_4 = _1254 + 4;\n                float4 _1308 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1254 + 5;\n                float4 _1313 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1298.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1308.xyz) * _1308.w, (-dot(world_pos, _1313.xyz)) * _1313.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1343 = _1262.xyz;\n        float3 _1345 = _1343 - world_pos;\n        float3 to_light = _1345;\n        float _1348 = length(_1345);\n        float reach = _1348;\n        bool front = true;\n        if (_1282)\n        {\n            int param_8 = _1254 + 7;\n            reach = fast::max(_1348 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1254 + 4;\n            float4 _1372 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1254 + 5;\n            float4 _1377 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1254 + 6;\n            float4 _1382 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1383 = _1382.w;\n            int param_12 = _1254 + 2;\n            float3 _1390 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1392 = _1383 > 1.5;\n            bool _1400;\n            if (!_1392)\n            {\n                _1400 = dot(_1390, to_light) < 0.0;\n            }\n            else\n            {\n                _1400 = _1392;\n            }\n            front = _1400;\n            float3 r = float3(0.0);\n            bool _1406 = _736.fa_stereo_px.x > 0.0;\n            bool _1414;\n            if (_1406)\n            {\n                _1414 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n            }\n            else\n            {\n                _1414 = _1406;\n            }\n            float4 _1415;\n            if (_1414)\n            {\n                _1415 = _736.fa_camera_pos_r;\n            }\n            else\n            {\n                _1415 = _736.fa_camera_pos;\n            }\n            float3 _1428 = _1415.xyz - world_pos;\n            bool _1432 = dot(n, n) > 0.5;\n            bool _1440;\n            if (_1432)\n            {\n                _1440 = dot(_1428, _1428) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1440 = _1432;\n            }\n            if (_1440)\n            {\n                r = reflect(-fast::normalize(_1428), fast::normalize(n));\n            }\n            float3 param_13 = _1343;\n            float3 param_14 = _1390;\n            float3 param_15 = _1372.xyz;\n            float3 param_16 = _1377.xyz;\n            float param_17 = _1372.w;\n            float param_18 = _1377.w;\n            float param_19 = _1383;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1476 = length(to_light);\n        dist = _1476;\n        l = to_light / float3(fast::max(_1476, 9.9999997473787516355514526367188e-05));\n        float _1490 = reach / fast::max(_1262.w, 0.001000000047497451305389404296875);\n        float _1496 = fast::clamp(1.0 - (_1490 * _1490), 0.0, 1.0);\n        float _1498;\n        if (front)\n        {\n            _1498 = _1496 * _1496;\n        }\n        else\n        {\n            _1498 = 0.0;\n        }\n        atten = _1498;\n        bool _1509 = _1270 < 2.5;\n        if ((_1270 > 1.5) && _1509)\n        {\n            int param_22 = _1254 + 2;\n            float4 _1517 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1527 = _1517.w;\n            int param_23 = _1254 + 3;\n            float4 _1532 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1533 = _1532.x;\n            float cos_inner = _1533;\n            if (_1533 > 1.5)\n            {\n                cos_inner = mix(_1527, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1527, cos_inner, dot(-l, fast::normalize(_1517.xyz)));\n        }\n        if (_1258 && (_1270 < 1.5))\n        {\n            int param_24 = _1254 + 6;\n            float4 _1557 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1557.z > 0.5)\n            {\n                float3 _1565 = -to_light;\n                int param_25 = _1254 + 4;\n                int param_26 = _1254 + 5;\n                float3 _1579 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1583 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1592 = float3(dot(_1565, _1579), dot(_1565, _1583), dot(_1565, cross(_1579, _1583)));\n                float3 param_27 = _1592;\n                int _1596 = fa_cube_face(param_27);\n                int param_28 = _1596;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1623 = float2(dot(_1592, cross(param_29, param_30)), dot(_1592, param_30)) / float2(fast::max(dot(_1592, param_29), 9.9999997473787516355514526367188e-05));\n                int _1627 = _1596 / 3;\n                float2 param_31 = _1557.xy + (float2(float(_1596 - (_1627 * 3)), float(_1627)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1623.x), 0.5 - (0.5 * _1623.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1254 + 7;\n            float4 _1657 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1657.z > 0.5)\n            {\n                int param_34 = _1254 + 2;\n                int param_35 = _1254 + 4;\n                int param_36 = _1254 + 5;\n                float2 param_37 = _1657.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1258 && _1509)\n            {\n                int param_42 = _1254 + 6;\n                float4 _1704 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1254 + 7;\n                float4 _1709 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1712 = _1704.z > 0.5;\n                bool _1719;\n                if (!_1712)\n                {\n                    _1719 = _1709.z > 0.5;\n                }\n                else\n                {\n                    _1719 = _1712;\n                }\n                if (_1719)\n                {\n                    int param_44 = _1254 + 2;\n                    float4 _1726 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1730 = fast::normalize(_1726.xyz);\n                    int param_45 = _1254 + 4;\n                    float4 _1735 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1254 + 5;\n                    float4 _1740 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1712)\n                    {\n                        float3 _1748 = -to_light;\n                        float _1755 = _1726.w;\n                        float _1771 = 0.5 / fast::max(dot(_1748, _1730) * (sqrt(fast::max(1.0 - (_1755 * _1755), 0.0)) / fast::max(_1755, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1704.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1748, _1735.xyz) * _1771), 0.5 - (dot(_1748, _1740.xyz) * _1771));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1709.z > 0.5)\n                    {\n                        float2 param_49 = _1709.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1730;\n                        float3 param_52 = _1735.xyz;\n                        float3 param_53 = _1740.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13077 = _1267.xyz * atten;\n    if (_1258)\n    {\n        _13077 *= fa_light_tint;\n    }\n    int _1840;\n    if (_1284)\n    {\n        _1840 = 0;\n    }\n    else\n    {\n        _1840 = ((_1270 > 1.5) && (_1270 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13077, atten, 1.0, dist, _1840 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2592)\n{\n    float _2580;\n    if (i == 0)\n    {\n        _2580 = _2592.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2598;\n        if (i == 1)\n        {\n            _2598 = _2592.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2606;\n            if (i == 2)\n            {\n                _2606 = _2592.fa_shadow_split.z;\n            }\n            else\n            {\n                _2606 = _2592.fa_shadow_split.w;\n            }\n            _2598 = _2606;\n        }\n        _2580 = _2598;\n    }\n    return _2580;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592)\n{\n    int param = (int(_2592.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3049 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2592);\n    int _3052 = entry & 3;\n    float _3055;\n    if (_3052 == 0)\n    {\n        _3055 = _3049.x;\n    }\n    else\n    {\n        float _3063;\n        if (_3052 == 1)\n        {\n            _3063 = _3049.y;\n        }\n        else\n        {\n            float _3071;\n            if (_3052 == 2)\n            {\n                _3071 = _3049.z;\n            }\n            else\n            {\n                _3071 = _3049.w;\n            }\n            _3063 = _3071;\n        }\n        _3055 = _3063;\n    }\n    return _3055;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2592)\n{\n    float _3098 = 0.125 * exp2(float(level0));\n    float _3104 = exp2(float(got - level0));\n    float _3127 = _3098 * _3104;\n    return float4(_2592.fa_vsm_win[got].xy + (floor((page + floor(((_2592.fa_vsm_win[level0].xy - _2592.fa_vsm_win[got].xy) / float2(_3098)) + float2(0.5))) / float2(_3104)) * _3127), _3127, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592)\n{\n    float _3146 = 0.125 * exp2(float(level0));\n    float2 _3155 = floor((at - _2592.fa_vsm_win[level0].xy) / float2(_3146));\n    float _3157 = _3155.x;\n    bool _3158 = _3157 < 0.0;\n    bool _3165;\n    if (!_3158)\n    {\n        _3165 = _3155.y < 0.0;\n    }\n    else\n    {\n        _3165 = _3158;\n    }\n    bool _3172;\n    if (!_3165)\n    {\n        _3172 = _3157 >= 64.0;\n    }\n    else\n    {\n        _3172 = _3165;\n    }\n    bool _3179;\n    if (!_3172)\n    {\n        _3179 = _3155.y >= 64.0;\n    }\n    else\n    {\n        _3179 = _3172;\n    }\n    if (_3179)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3195 = (int2(_2592.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3155)) & int2(63);\n    int param = level0;\n    int param_1 = (_3195.y * 64) + _3195.x;\n    float _3207 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2592);\n    if (_3207 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3219 = (int(_3207 + 0.5) >> 14) & 15;\n    if (_3219 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3219;\n        float2 param_4 = _3155;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2592).xyz, _3207);\n    }\n    return float4(_2592.fa_vsm_win[level0].xy + (_3155 * _3146), _3146, _3207);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2592)\n{\n    int _3256 = int(found.w + 0.5);\n    int _3264 = (_3256 & 16383) - 1;\n    int _3270 = int(_2592.fa_vsm_az.w + 0.5);\n    float _3274 = found.z * 0.0078125;\n    float _3279;\n    if (_2592.fa_shadow_bias.y > 0.0)\n    {\n        _3279 = _2592.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3279 = found.z * 0.01171875;\n    }\n    float _3292 = _3279 * b.z;\n    int _3318 = _3264 / _3270;\n    float2 _3329 = float2(float(_3264 - (_3318 * _3270)), float(_3318)) * 136.0;\n    uv = ((_3329 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3292)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2592.fa_vsm_atlas.xy;\n    rect = float4((_3329 + float2(0.5)) / _2592.fa_vsm_atlas.xy, (_3329 + float2(135.5)) / _2592.fa_vsm_atlas.xy);\n    float _3363 = fast::max(_2592.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3368;\n    if (_2592.fa_shadow_bias.x > 0.0)\n    {\n        _3368 = _2592.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3368 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3292)) - _2592.fa_vsm_ax.w) * _2592.fa_vsm_ay.w, 0.0, 1.0) - ((_3368 * (1.0 + (0.5 * b.w))) / _3363), _3274, _3363, ((_3274 * fast::min(b.w, 3.0)) * 0.5) / _3363);\n    fa_vsm_fresh = float(_3256 >> 18);\n    return (_3256 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2592)\n{\n    float _2896 = fast::max(_2592.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2901 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2907 = sqrt(1.0 - (_2901 * _2901));\n    float _2915 = fast::min(_2907 / fast::max(_2901, 0.20000000298023223876953125), 4.0);\n    float _2920;\n    if (_2592.fa_shadow_bias.y > 0.0)\n    {\n        _2920 = _2592.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2920 = 1.5 * _2592.fa_shadow_info[ci].x;\n    }\n    float4 _2945 = _2592.fa_shadow_mat[ci] * float4(world + (n * (_2920 * _2907)), 1.0);\n    rect = _2592.fa_shadow_rect[ci];\n    uv = _2945.xy;\n    z = float4(0.0);\n    float _2953 = _2945.x;\n    bool _2956 = _2953 < rect.x;\n    bool _2965;\n    if (!_2956)\n    {\n        _2965 = _2953 > rect.z;\n    }\n    else\n    {\n        _2965 = _2956;\n    }\n    bool _2974;\n    if (!_2965)\n    {\n        _2974 = _2945.y < rect.y;\n    }\n    else\n    {\n        _2974 = _2965;\n    }\n    bool _2983;\n    if (!_2974)\n    {\n        _2983 = _2945.y > rect.w;\n    }\n    else\n    {\n        _2983 = _2974;\n    }\n    bool _2990;\n    if (!_2983)\n    {\n        _2990 = _2945.z > 1.0;\n    }\n    else\n    {\n        _2990 = _2983;\n    }\n    if (_2990)\n    {\n        return false;\n    }\n    float _2999;\n    if (_2592.fa_shadow_bias.x > 0.0)\n    {\n        _2999 = _2592.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2999 = 1.5 * _2592.fa_shadow_info[ci].x;\n    }\n    z = float4(_2945.z - ((_2999 * (1.0 + (0.5 * _2915))) / _2896), _2592.fa_shadow_info[ci].x, _2896, ((_2592.fa_shadow_info[ci].x * fast::min(_2915, 3.0)) * 0.5) / _2896);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2639 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2643;\n    if (conv.x < 0.5)\n    {\n        _2643 = _2639;\n    }\n    else\n    {\n        _2643 = (conv.y * conv.z) / (conv.z - (_2639 * (conv.z - conv.y)));\n    }\n    return _2643;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736)\n{\n    float _2544;\n    if (gl_FragCoord.x >= _736.fa_stereo_px.x)\n    {\n        _2544 = _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _2544 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2544, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, constant fa_shadows& _2592, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2689 = fa_shadow_noise(gl_FragCoord, _736) * 6.283185482025146484375;\n    float2 _2695 = float2(cos(_2689), sin(_2689));\n    float2 dir = _2695;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2704;\n        if (k < 0.0)\n        {\n            _2704 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2704 = k;\n        }\n        float _2727 = fast::clamp((_2704 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2745 = sqrt((float(i) + 0.5) * 0.0625) * _2727;\n            float2 param_3 = uv + (dir * (_2592.fa_shadow_bias.zw * _2745));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2759 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2759 < (zr - (_2745 * plane)))\n            {\n                sum += _2759;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2787 = sum / cnt;\n        float _2797;\n        if (k < 0.0)\n        {\n            _2797 = (-k) / fast::max(_2787, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2797 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2787, 0.0) * unit) * _2797) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2695;\n    }\n    float lit = 0.0;\n    int _2831 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2831; i_1++)\n    {\n        float _2850 = sqrt((float(i_1) + 0.5) / float(_2831)) * radius;\n        float2 param_7 = uv + (dir * (_2592.fa_shadow_bias.zw * _2850));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2850 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2831);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592, texture2d<float> fa_shadow_tex)\n{\n    if (_736.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4352 = int(_2592.fa_shadow_cfg.x + 0.5);\n    if (_4352 < 1)\n    {\n        return 1.0;\n    }\n    bool _4361 = _2592.fa_shadow_lcfg.y > 0.5;\n    float _4371 = dot(world - _2592.fa_shadow_eye.xyz, _2592.fa_shadow_fwd.xyz);\n    float _4374;\n    if (_4361)\n    {\n        _4374 = _2592.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4352 - 1;\n        _4374 = fa_shadow_split_at(param, _2592);\n    }\n    if (_4371 > _4374)\n    {\n        return 1.0;\n    }\n    int _4396 = int(_2592.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4361)\n    {\n        int _4413 = int(_2592.fa_vsm_sel.w + 0.5);\n        float _4428 = log2(fast::max(((_2592.fa_vsm_sel.x * _4371) + _2592.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2592.fa_vsm_sel.z;\n        int _4433 = clamp(int(floor(_4428)), 0, _4413);\n        own = _4433;\n        if (((_2592.fa_shadow_cfg.y > 0.0) && (_4428 > 0.0)) && (_4433 < _4413))\n        {\n            t = fast::clamp((fract(_4428) - (1.0 - _2592.fa_shadow_cfg.y)) / _2592.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4458 = (_4396 == 2) && (own < _4413);\n        wide = _4458;\n        int _4460;\n        if (_4458)\n        {\n            _4460 = min((own + 2), _4413);\n        }\n        else\n        {\n            _4460 = own;\n        }\n        m = _4460;\n        end = _4413 + 1;\n        tries = _4413 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4476 = _4352 > 1;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4371 > _2592.fa_shadow_split.x;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 1;\n        }\n        bool _4487 = _4352 > 2;\n        bool _4494;\n        if (_4487)\n        {\n            _4494 = _4371 > _2592.fa_shadow_split.y;\n        }\n        else\n        {\n            _4494 = _4487;\n        }\n        if (_4494)\n        {\n            m = 2;\n        }\n        bool _4498 = _4352 > 3;\n        bool _4505;\n        if (_4498)\n        {\n            _4505 = _4371 > _2592.fa_shadow_split.z;\n        }\n        else\n        {\n            _4505 = _4498;\n        }\n        if (_4505)\n        {\n            m = 3;\n        }\n        int _4509 = min(_4352, 4);\n        end = _4509;\n        tries = _4509;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4361)\n    {\n        pa = float4(dot(world, _2592.fa_vsm_ax.xyz), dot(world, _2592.fa_vsm_ay.xyz), dot(n, _2592.fa_vsm_ax.xyz), dot(n, _2592.fa_vsm_ay.xyz));\n        float _4545 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4551 = sqrt(1.0 - (_4545 * _4545));\n        pb = float4(dot(world, _2592.fa_vsm_az.xyz), dot(n, _2592.fa_vsm_az.xyz), _4551, fast::min(_4551 / fast::max(_4545, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4644;\n    int _4715;\n    float _4743;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4361)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4598 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2592);\n            float _4600 = _4598.w;\n            bool _4601 = _4600 >= 0.0;\n            has = _4601;\n            none = (_4600 > (-1.5)) && (!_4601);\n            if (_4601)\n            {\n                float4 param_3 = _4598;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4621 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2592);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4621;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4637 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2592);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4637;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4644 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4644 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4396;\n            float param_25 = _2592.fa_shadow_cfg.w;\n            float param_26 = _4644;\n            float _4686 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _736, fa_shadow_smp, _2592, fa_shadow_tex);\n            v = _4686;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4715 = end;\n            }\n            else\n            {\n                _4715 = m + 1;\n            }\n            m = _4715;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4361)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2592.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4743 = fa_shadow_split_at(param_27, _2592);\n                }\n                else\n                {\n                    _4743 = _2592.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4762 = _2592.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2592) - _4743, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4371 - (fa_shadow_split_at(param_29, _2592) - _4762)) / _4762, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4361)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4361)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4811 = fast::max(_2592.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2592.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4371 - (_2592.fa_shadow_split.x - _4811)) / _4811, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4832;\n        if ((found + 1) < _4352)\n        {\n            _4832 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4832 = 1.0;\n        }\n        s = mix(s, _4832, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5004 = _736.fa_ct_b.y > 0.5;\n    bool _5010;\n    if (_5004)\n    {\n        _5010 = _736.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5010 = _5004;\n    }\n    if (_5010)\n    {\n        float _5024 = dot(_736.fa_ct_fwd.xyz, fa_world_pos) + _736.fa_ct_fwd.w;\n        float4 _5032 = float4(fa_world_pos, 1.0);\n        float _5038 = dot(_736.fa_ct_vpw, _5032);\n        if (_5038 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5057 = float2(dot(_736.fa_ct_vpx, _5032), dot(_736.fa_ct_vpy, _5032)) / float2(_5038);\n            float _5062 = (_5057.x * 0.5) + 0.5;\n            float _5066;\n            if (_736.fa_ct_a.y > 0.5)\n            {\n                _5066 = (_5057.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5066 = 0.5 - (_5057.y * 0.5);\n            }\n            bool _5082 = _5062 >= 0.0;\n            bool _5088;\n            if (_5082)\n            {\n                _5088 = _5062 < 1.0;\n            }\n            else\n            {\n                _5088 = _5082;\n            }\n            bool _5094;\n            if (_5088)\n            {\n                _5094 = _5066 >= 0.0;\n            }\n            else\n            {\n                _5094 = _5088;\n            }\n            bool _5100;\n            if (_5094)\n            {\n                _5100 = _5066 < 1.0;\n            }\n            else\n            {\n                _5100 = _5094;\n            }\n            if (_5100)\n            {\n                float4 _5125 = fa_screen_tex.read(uint2(clamp(int2(float2(_5062, _5066) * _736.fa_ct_a.zw), int2(0), int2(_736.fa_ct_a.zw) - int2(1))), 0);\n                bool _5128 = _5125.w > 0.5;\n                bool _5144;\n                if (_5128)\n                {\n                    _5144 = abs(_5024 - _5125.x) <= (((0.00200000009499490261077880859375 * _5024) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5144 = _5128;\n                }\n                if (_5144)\n                {\n                    rt_hit = true;\n                    rt_vis = _5125.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5151 = !rt_hit;\n    bool _5158;\n    if (!_5151)\n    {\n        _5158 = _736.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5158 = _5151;\n    }\n    if (_5158)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5167 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, _2592, fa_shadow_tex);\n        sun = _5167;\n    }\n    if (rt_hit)\n    {\n        float _5174;\n        if (_736.fa_ct_b.z > 0.5)\n        {\n            _5174 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5174 = rt_vis;\n        }\n        return _5174;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5197 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5200 = _5197.w > 0.5;\n    bool _5210;\n    if (_5200)\n    {\n        _5210 = abs(d - _5197.x) <= tol;\n    }\n    else\n    {\n        _5210 = _5200;\n    }\n    if (_5210)\n    {\n        best = fast::min(best, mod(floor(_5197.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3427 = int(face.y + 0.5);\n    int _3438 = 32 >> _3427;\n    int _3441 = 32 >> ((want < _3427) ? _3427 : want);\n    int n = _3441;\n    float2 _3453 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3465 = int2(fast::clamp(floor(_3453 * float(_3441)), float2(0.0), float2(float(_3441 - 1))));\n    int2 page = _3465;\n    int _3483 = (((((_3438 * _3438) - (_3441 * _3441)) * 4) / 3) + (_3465.y * _3441)) + _3465.x;\n    int param = int(face.x + 0.5) + (_3483 >> 2);\n    float4 _3493 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3496 = _3483 & 3;\n    float _3500;\n    if (_3496 == 0)\n    {\n        _3500 = _3493.x;\n    }\n    else\n    {\n        float _3508;\n        if (_3496 == 1)\n        {\n            _3508 = _3493.y;\n        }\n        else\n        {\n            float _3516;\n            if (_3496 == 2)\n            {\n                _3516 = _3493.z;\n            }\n            else\n            {\n                _3516 = _3493.w;\n            }\n            _3508 = _3516;\n        }\n        _3500 = _3508;\n    }\n    if (_3500 < 0.5)\n    {\n        return -1;\n    }\n    int _3535 = int(_3500 + 0.5);\n    int _3539 = (_3535 >> 14) & 15;\n    int _3541 = 32 >> _3539;\n    n = _3541;\n    float _3544 = float(_3541);\n    page = int2(fast::clamp(floor(_3453 * _3544), float2(0.0), float2(float(_3541 - 1))));\n    int _3556 = (_3535 & 16383) - 1;\n    int _3561 = int(_2592.fa_vsm_az.w + 0.5);\n    float _3572 = ((2.0 * face.z) * q.z) / (_3544 * 128.0);\n    float _3577;\n    if (biases.y > 0.0)\n    {\n        _3577 = biases.y;\n    }\n    else\n    {\n        _3577 = 1.5 * _3572;\n    }\n    float3 _3591 = q + (dq * _3577);\n    float _3599 = _3591.z;\n    int _3619 = _3556 / _3561;\n    float2 _3629 = float2(float(_3556 - (_3619 * _3561)), float(_3619)) * 136.0;\n    uv = ((_3629 + float2(4.0)) + fast::clamp(((((_3591.xy / float2((2.0 * face.z) * fast::max(_3599, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2592.fa_vsm_atlas.xy;\n    rect = float4((_3629 + float2(0.5)) / _2592.fa_vsm_atlas.xy, (_3629 + float2(135.5)) / _2592.fa_vsm_atlas.xy);\n    float _3659;\n    if (biases.x > 0.0)\n    {\n        _3659 = biases.x;\n    }\n    else\n    {\n        _3659 = 1.5 * _3572;\n    }\n    z = float4(_3599 - (_3659 * (1.0 + (0.5 * biases.z))), _3572, (_3572 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3535 >> 18);\n    return _3539;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592, texture2d<float> fa_shadow_tex)\n{\n    bool _3693 = _736.fa_pbr.z < 0.5;\n    bool _3700;\n    if (!_3693)\n    {\n        _3700 = _2592.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3700 = _3693;\n    }\n    if (_3700)\n    {\n        return 1.0;\n    }\n    int param = (int(_2592.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3713 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3714 = _3713.x;\n    if (_3714 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3723 = int(_3714 + 0.5);\n    int param_1 = _3723;\n    float4 _3727 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3723 + 1;\n    float4 _3732 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3735 = _3727.y;\n    if (_3735 > 0.0)\n    {\n        float _3752 = 1.0 - smoothstep(0.75 * _3735, _3735, length(world - _2592.fa_shadow_eye.xyz));\n        fade = _3752;\n        if (_3752 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3760 = _3727.x;\n    bool _3761 = _3760 > 2.5;\n    int face = 0;\n    bool _3765 = _3760 > 3.5;\n    bool _3777;\n    if (!_3765)\n    {\n        bool _3770 = !_3761;\n        bool _3776;\n        if (_3770)\n        {\n            _3776 = _3760 > 1.5;\n        }\n        else\n        {\n            _3776 = _3770;\n        }\n        _3777 = _3776;\n    }\n    else\n    {\n        _3777 = _3765;\n    }\n    if (_3777)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3791 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3797 = sqrt(1.0 - (_3791 * _3791));\n    int _3802 = int(_3727.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3761)\n    {\n        int param_4 = _3723 + 2;\n        float4 _3821 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3723 + 3) + face;\n        float4 _3828 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3828.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3839 = world - lpos;\n        float3 axis;\n        if (_3765)\n        {\n            int param_6 = face;\n            float3 param_7 = _3839;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3797;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3723 + 4;\n            float3 _3869 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3723 + 5;\n            float3 _3875 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3723 + 6;\n            float3 _3881 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3839, _3869), dot(_3839, _3875), dot(_3839, _3881));\n            float3 _3901 = float3(dot(n, _3869), dot(n, _3875), dot(n, _3881));\n            axis = _3901;\n            dq = _3901 * _3797;\n        }\n        planes = _3821.xy;\n        bool _3911 = q.z < _3821.x;\n        bool _3920;\n        if (!_3911)\n        {\n            _3920 = q.z > planes.y;\n        }\n        else\n        {\n            _3920 = _3911;\n        }\n        bool _3933;\n        if (!_3920)\n        {\n            _3933 = abs(q.x) > (_3821.w * q.z);\n        }\n        else\n        {\n            _3933 = _3920;\n        }\n        bool _3946;\n        if (!_3933)\n        {\n            _3946 = abs(q.y) > (_3821.w * q.z);\n        }\n        else\n        {\n            _3946 = _3933;\n        }\n        if (_3946)\n        {\n            return 1.0;\n        }\n        float _3953 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3732.xy, fast::min(sqrt(1.0 - (_3953 * _3953)) / fast::max(abs(dot(n, _3839)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3828.xy, _3821.w, 0.0);\n        int _4026 = clamp(int(floor(log2(fast::max(fast::max((_2592.fa_vsm_sel.x * dot(world - _2592.fa_shadow_eye.xyz, _2592.fa_shadow_fwd.xyz)) + _2592.fa_vsm_sel.y, 0.0) / fast::max(_3821.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3732.z)), int(_3828.z + 0.5), 5);\n        own = _4026;\n        bool _4031 = (_3802 == 2) && (_4026 < 5);\n        wide = _4031;\n        tries = _4031 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4040 = (_3723 + 2) + (face * 6);\n        int param_15 = _4040;\n        int param_16 = _4040 + 1;\n        int param_17 = _4040 + 3;\n        float4 _4054 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4040 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4040 + 5;\n        float4 _4063 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4075 = _4063.x * fast::max(dot(_4054, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4092 = fast::clamp(dot(n, _4054.xyz), -1.0, 1.0);\n        float _4111 = fast::min(sqrt(1.0 - (_4092 * _4092)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4054, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4114 = _3732.y;\n        float _4116;\n        if (_4114 > 0.0)\n        {\n            _4116 = _4114;\n        }\n        else\n        {\n            _4116 = 1.5 * _4075;\n        }\n        float4 _4136 = float4(world + (n * (_4116 * _3797)), 1.0);\n        float _4140 = dot(_4054, _4136);\n        if (_4140 < _4063.y)\n        {\n            return 1.0;\n        }\n        float2 _4157 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4136), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4136)) / float2(_4140);\n        uv = _4157;\n        bool _4162 = _4157.x < rect.x;\n        bool _4171;\n        if (!_4162)\n        {\n            _4171 = uv.x > rect.z;\n        }\n        else\n        {\n            _4171 = _4162;\n        }\n        bool _4180;\n        if (!_4171)\n        {\n            _4180 = uv.y < rect.y;\n        }\n        else\n        {\n            _4180 = _4171;\n        }\n        bool _4189;\n        if (!_4180)\n        {\n            _4189 = uv.y > rect.w;\n        }\n        else\n        {\n            _4189 = _4180;\n        }\n        if (_4189)\n        {\n            return 1.0;\n        }\n        float _4195 = _3732.x;\n        float _4197;\n        if (_4195 > 0.0)\n        {\n            _4197 = _4195;\n        }\n        else\n        {\n            _4197 = 1.5 * _4075;\n        }\n        z = float4(_4140 - (_4197 * (1.0 + (0.5 * _4111))), _4075, (_4075 * fast::min(_4111, 3.0)) * 0.5, 0.0);\n        planes = _4063.yz;\n    }\n    float s = -1.0;\n    int _4237;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4269;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3761)\n        {\n            if (wide)\n            {\n                _4237 = min((own + 2), 5);\n            }\n            else\n            {\n                _4237 = own;\n            }\n            int param_20 = _4237;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4258 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2592);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4258;\n            if (_4258 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4269 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4269 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3802;\n        float param_37 = _3727.w;\n        float param_38 = _4269;\n        float _4312 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _736, fa_shadow_smp, _2592, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4312 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4312;\n        if (_3761)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4332;\n    if (s < 0.0)\n    {\n        _4332 = 1.0;\n    }\n    else\n    {\n        _4332 = mix(1.0, s, fade);\n    }\n    return _4332;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5230 = _736.fa_ct_b.w > 0.5;\n    bool _5236;\n    if (_5230)\n    {\n        _5236 = _736.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5236 = _5230;\n    }\n    bool _5242;\n    if (_5236)\n    {\n        _5242 = _2592.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5242 = _5236;\n    }\n    if (_5242)\n    {\n        int param = (int(_2592.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5254 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5255 = _5254.z;\n        if (_5255 > 0.5)\n        {\n            traced = true;\n            float _5268 = dot(_736.fa_ct_fwd.xyz, world) + _736.fa_ct_fwd.w;\n            float _5274 = ((0.00200000009499490261077880859375 * _5268) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5280 = float4(world, 1.0);\n            float _5285 = dot(_736.fa_ct_vpw, _5280);\n            if (_5285 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5302 = float2(dot(_736.fa_ct_vpx, _5280), dot(_736.fa_ct_vpy, _5280)) / float2(_5285);\n                float _5307 = (_5302.x * 0.5) + 0.5;\n                float _5311;\n                if (_736.fa_ct_a.y > 0.5)\n                {\n                    _5311 = (_5302.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5311 = 0.5 - (_5302.y * 0.5);\n                }\n                bool _5327 = _5307 >= 0.0;\n                bool _5333;\n                if (_5327)\n                {\n                    _5333 = _5307 < 1.0;\n                }\n                else\n                {\n                    _5333 = _5327;\n                }\n                bool _5339;\n                if (_5333)\n                {\n                    _5339 = _5311 >= 0.0;\n                }\n                else\n                {\n                    _5339 = _5333;\n                }\n                bool _5345;\n                if (_5339)\n                {\n                    _5345 = _5311 < 1.0;\n                }\n                else\n                {\n                    _5345 = _5339;\n                }\n                if (_5345)\n                {\n                    int2 _5352 = int2(_736.fa_ct_a.zw);\n                    int2 _5363 = clamp(int2(float2(_5307, _5311) * _736.fa_ct_a.zw), int2(0), _5352 - int2(1));\n                    float _5367;\n                    if (_5255 < 1.5)\n                    {\n                        _5367 = 1.0;\n                    }\n                    else\n                    {\n                        _5367 = (_5255 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5382 = fa_screen_tex.read(uint2(_5363), 0);\n                    bool _5385 = _5382.w > 0.5;\n                    bool _5395;\n                    if (_5385)\n                    {\n                        _5395 = abs(_5268 - _5382.x) <= _5274;\n                    }\n                    else\n                    {\n                        _5395 = _5385;\n                    }\n                    if (_5395)\n                    {\n                        best = mod(floor(_5382.z / _5367), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5363 + int2(-1);\n                        int2 param_2 = _5352;\n                        float param_3 = _5268;\n                        float param_4 = _5274;\n                        float param_5 = _5367;\n                        float param_6 = best;\n                        float _5420 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5420;\n                        int2 param_7 = _5363 + int2(0, -1);\n                        int2 param_8 = _5352;\n                        float param_9 = _5268;\n                        float param_10 = _5274;\n                        float param_11 = _5367;\n                        float param_12 = _5420;\n                        float _5435 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5435;\n                        int2 param_13 = _5363 + int2(1, -1);\n                        int2 param_14 = _5352;\n                        float param_15 = _5268;\n                        float param_16 = _5274;\n                        float param_17 = _5367;\n                        float param_18 = _5435;\n                        float _5450 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5450;\n                        int2 param_19 = _5363 + int2(-1, 0);\n                        int2 param_20 = _5352;\n                        float param_21 = _5268;\n                        float param_22 = _5274;\n                        float param_23 = _5367;\n                        float param_24 = _5450;\n                        float _5465 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5465;\n                        int2 param_25 = _5363 + int2(1, 0);\n                        int2 param_26 = _5352;\n                        float param_27 = _5268;\n                        float param_28 = _5274;\n                        float param_29 = _5367;\n                        float param_30 = _5465;\n                        float _5480 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5480;\n                        int2 param_31 = _5363 + int2(-1, 1);\n                        int2 param_32 = _5352;\n                        float param_33 = _5268;\n                        float param_34 = _5274;\n                        float param_35 = _5367;\n                        float param_36 = _5480;\n                        float _5495 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5495;\n                        int2 param_37 = _5363 + int2(0, 1);\n                        int2 param_38 = _5352;\n                        float param_39 = _5268;\n                        float param_40 = _5274;\n                        float param_41 = _5367;\n                        float param_42 = _5495;\n                        float _5510 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5510;\n                        int2 param_43 = _5363 + int2(1);\n                        int2 param_44 = _5352;\n                        float param_45 = _5268;\n                        float param_46 = _5274;\n                        float param_47 = _5367;\n                        float param_48 = _5510;\n                        float _5525 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5525;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5528 = !traced;\n    bool _5535;\n    if (!_5528)\n    {\n        _5535 = _736.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5535 = _5528;\n    }\n    if (_5535)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5548 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, _2592, fa_shadow_tex);\n        m = _5548;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2592, texture2d<float> fa_screen_tex)\n{\n    bool _7680 = _736.fa_ct_a.x < 0.5;\n    bool _7687;\n    if (!_7680)\n    {\n        _7687 = _2592.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7687 = _7680;\n    }\n    if (_7687)\n    {\n        return 1.0;\n    }\n    int param = (int(_2592.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7700 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7701 = _7700.y;\n    float len = _7701;\n    if (_7701 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7711 = _736.fa_stereo_px.x > 0.0;\n    bool _7719;\n    if (_7711)\n    {\n        _7719 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _7719 = _7711;\n    }\n    float4 _7720;\n    if (_7719)\n    {\n        _7720 = _736.fa_camera_pos_r;\n    }\n    else\n    {\n        _7720 = _736.fa_camera_pos;\n    }\n    float _7731 = length(world - _7720.xyz);\n    float _7740 = 1.0 - smoothstep(0.5 * _736.fa_ct_b.x, _736.fa_ct_b.x, _7731);\n    if (_7740 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7746 = len;\n    float _7749 = fast::min(_7746, 0.89999997615814208984375 * dist);\n    len = _7749;\n    float _7754 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7731);\n    float _7759 = _7754 + (0.5 * _7749);\n    float3 _7765 = world + (gn * _7754);\n    float _7767 = fa_shadow_noise(gl_FragCoord, _736);\n    float occ = 0.0;\n    float _7828;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7782 = (float(k) + _7767) * 0.083333335816860198974609375;\n        float3 _7790 = _7765 + (l * (_7782 * len));\n        float4 _7796 = float4(_7790, 1.0);\n        float _7801 = dot(_736.fa_ct_vpw, _7796);\n        if (_7801 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7819 = float2(dot(_736.fa_ct_vpx, _7796), dot(_736.fa_ct_vpy, _7796)) / float2(_7801);\n        float _7823 = _7819.x * 0.5;\n        float _7824 = _7823 + 0.5;\n        if (_736.fa_ct_a.y > 0.5)\n        {\n            _7828 = (_7819.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7828 = 0.5 - (_7819.y * 0.5);\n        }\n        bool _7844 = _7824 < 0.0;\n        bool _7851;\n        if (!_7844)\n        {\n            _7851 = _7824 >= 1.0;\n        }\n        else\n        {\n            _7851 = _7844;\n        }\n        bool _7858;\n        if (!_7851)\n        {\n            _7858 = _7828 < 0.0;\n        }\n        else\n        {\n            _7858 = _7851;\n        }\n        bool _7865;\n        if (!_7858)\n        {\n            _7865 = _7828 >= 1.0;\n        }\n        else\n        {\n            _7865 = _7858;\n        }\n        if (_7865)\n        {\n            break;\n        }\n        float4 _7889 = fa_screen_tex.read(uint2(clamp(int2(float2(_7824, _7828) * _736.fa_ct_a.zw), int2(0), int2(_736.fa_ct_a.zw) - int2(1))), 0);\n        if (_7889.w < 0.5)\n        {\n            continue;\n        }\n        float _7907 = (dot(_736.fa_ct_fwd.xyz, _7790) + _736.fa_ct_fwd.w) - _7889.x;\n        if ((_7907 > _7754) && (_7907 < _7759))\n        {\n            occ = fast::max(occ, (1.0 - (_7782 * _7782)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7824, 0.5 - _7823), fast::min(_7828, 1.0 - _7828))));\n        }\n    }\n    return 1.0 - (occ * _7740);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _2592, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8603 = fa_baked_keep(param, _736, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8603 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _736, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8629 = fa_light_sample_n(param_2, param_3, param_4, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _13160 = _8629.color;\n    float _13161 = _8629.attenuation;\n    float _13162 = _8629.shadow;\n    bool _8633 = shadow_always || fa_light_is_area;\n    bool _8640;\n    if (!_8633)\n    {\n        _8640 = _2592.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8640 = _8633;\n    }\n    bool _8649;\n    if (!_8640)\n    {\n        _8649 = dot(seen, _8629.direction) > 0.0;\n    }\n    else\n    {\n        _8649 = _8640;\n    }\n    bool _8658;\n    if (!_8649)\n    {\n        _8658 = dot(coat, _8629.direction) > 0.0;\n    }\n    else\n    {\n        _8658 = _8649;\n    }\n    bool _8665;\n    if (_8658)\n    {\n        _8665 = _8629.type == 0;\n    }\n    else\n    {\n        _8665 = _8658;\n    }\n    if (_8665 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8629.direction;\n        float _8676 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, _2592, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13162 = _8676;\n        _13160 *= _8676;\n    }\n    else\n    {\n        bool _8691;\n        if (_8658)\n        {\n            _8691 = _8629.type != 0;\n        }\n        else\n        {\n            _8691 = _8658;\n        }\n        bool _8697;\n        if (_8691)\n        {\n            _8697 = _13161 > 0.0;\n        }\n        else\n        {\n            _8697 = _8691;\n        }\n        if (_8697)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _736);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8629.direction;\n            float _8716 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, _2592, fa_shadow_tex, fa_screen_tex);\n            _13162 = _8716;\n            _13160 *= _8716;\n        }\n    }\n    bool _8730;\n    if (_8658)\n    {\n        _8730 = _736.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8730 = _8658;\n    }\n    bool _8736;\n    if (_8730)\n    {\n        _8736 = _13161 > 0.0;\n    }\n    else\n    {\n        _8736 = _8730;\n    }\n    if (_8736)\n    {\n        float _8743;\n        if (_8629.type == 0)\n        {\n            _8743 = 1000000000.0;\n        }\n        else\n        {\n            _8743 = _8629._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8629.direction;\n        float param_18 = _8743;\n        float _8761 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, _2592, fa_screen_tex);\n        _13162 *= _8761;\n        _13160 *= _8761;\n    }\n    float _8774 = _13161;\n    float _8775 = _8774 * _8603;\n    _13161 = _8775;\n    float3 _8779 = _13160;\n    float3 _8780 = _8779 * _8603;\n    _13160 = _8780;\n    return LightSample{ _8629.direction, _8780, _8775, _13162, _8629._distance, _8629.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8851 = v - (n * dot(v, n));\n    float3 t = _8851;\n    float _8855 = dot(_8851, _8851);\n    float l2 = _8855;\n    if (_8855 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8865;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8865 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8865 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8865;\n        l2 = dot(_8865, _8865);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9252;\n    if ((j == 0) || (j == 7))\n    {\n        _9252 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9262;\n        if ((j == 3) || (j == 4))\n        {\n            _9262 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9262 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9252 = _9262;\n    }\n    float _9283;\n    if ((j == 1) || (j == 2))\n    {\n        _9283 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9292;\n        if ((j == 5) || (j == 6))\n        {\n            _9292 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9292 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9283 = _9292;\n    }\n    return (pc + (ex * _9252)) + (ey * _9283);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8900 = dot(a, a);\n    float _8904 = dot(b, b);\n    if ((_8900 < 1.0000000195414813782625560981111e-24) || (_8904 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8918 = a * rsqrt(_8900);\n    float3 _8923 = b * rsqrt(_8904);\n    float _8927 = dot(_8918, _8923);\n    float _8930 = abs(_8927);\n    float g = (((((((((((0.0416471660137176513671875 * _8930) - 0.1924748718738555908203125) * _8930) + 0.4179156124591827392578125) * _8930) - 0.616057217121124267578125) * _8930) + 0.777722418308258056640625) * _8930) - 0.999542415142059326171875) * _8930) + 1.570791721343994140625;\n    if (_8927 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8927 * _8927), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8918, _8923) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8987 = a.z > 0.0;\n    bool _8991 = b.z > 0.0;\n    if (_8987 && _8991)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8987 != _8991)\n        {\n            float3 _9026 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9026.z = 0.0;\n            if (_8987)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9026;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9026;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9026;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9026;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9075 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9101 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9127 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9153 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9075;\n    float3 param_1 = _9101;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9101;\n    float3 param_7 = _9127;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9127;\n    float3 param_13 = _9153;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9153;\n    float3 param_19 = _9075;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9321 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9339;\n    for (int k = 0; k < (2 * _9321); k++)\n    {\n        bool _9336 = k >= _9321;\n        if (_9336)\n        {\n            _9339 = k - _9321;\n        }\n        else\n        {\n            _9339 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9321 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9385 = 2 * _9339;\n            int param_4 = _9385 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9385 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9385 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9336));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9433 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9336)\n        {\n            float2 _13486 = sum;\n            _13486.y = _13486.y + _9433;\n            sum = _13486;\n        }\n        else\n        {\n            float2 _13489 = sum;\n            _13489.x = _13489.x + _9433;\n            sum = _13489;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9457 = fa_light_base(param, _736);\n    int param_1 = _9457;\n    int param_2 = _9457 + 1;\n    int param_3 = _9457 + 2;\n    int param_4 = _9457 + 4;\n    float4 _9479 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9457 + 5;\n    float4 _9484 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9457 + 6;\n    float4 _9489 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9490 = _9489.w;\n    float3 _9495 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9497 = _9490 < 1.5;\n    bool _9504;\n    if (_9497)\n    {\n        _9504 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9495) >= 0.0;\n    }\n    else\n    {\n        _9504 = _9497;\n    }\n    if (_9504)\n    {\n        return float3(0.0);\n    }\n    bool _9513 = (_9490 > 0.5) && _9497;\n    float _9517 = _9513 ? 1.0539000034332275390625 : 1.0;\n    float3 _9520 = _9479.xyz;\n    float _9522 = _9479.w;\n    float3 _9528 = _9484.xyz;\n    float _9530 = _9484.w;\n    float3 up = _9528 * (_9530 * _9517);\n    float _9536;\n    if (_9513)\n    {\n        _9536 = (3.1415927410125732421875 * _9522) * _9522;\n    }\n    else\n    {\n        _9536 = (4.0 * _9522) * _9530;\n    }\n    if (_9490 > 1.5)\n    {\n        float3 _9562 = cross(_9520, -_9495);\n        float3 perp = _9562;\n        float _9566 = dot(_9562, _9562);\n        float3 _9569;\n        if (_9566 > 1.0000000133514319600180897396058e-10)\n        {\n            _9569 = perp * rsqrt(_9566);\n        }\n        else\n        {\n            _9569 = _9528;\n        }\n        perp = _9569;\n        up = _9569 * _9530;\n    }\n    float _9590 = fast::max(_9536, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9600 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9600;\n    float3 param_10 = n;\n    float3 param_11 = _9495;\n    float3 param_12 = _9600;\n    float3 param_13 = n;\n    float3 param_14 = _9520 * (_9522 * _9517);\n    float3 param_15 = _9600;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9631 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9631;\n    float2 param_21 = _9631 + float2(64.0, 0.0);\n    float4 _9641 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9490;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9653 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9653.x) + (((f0 * _9641.x) + ((float3(f90) - f0) * _9641.y)) * _9653.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9495, _9495)) + _9590) / _9590) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _736) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7291 = 1.0 / alpha;\n    return ((2.0 + _7291) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7291)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7326 = fast::max(dot(L.nc, l), 0.0);\n    float _7332 = fast::max(dot(L.nc, h), 0.0);\n    float _7341 = ((_7332 * _7332) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7341) * _7341)) * (0.5 / fast::max(mix((2.0 * _7326) * L.coat_ndv, _7326 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7326)) * _7326;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _736, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9690;\n    if (bool(L.sheen_on))\n    {\n        _9690 = L.sheen_scale;\n    }\n    else\n    {\n        _9690 = 1.0;\n    }\n    float3 result = base * (L.keep * _9690);\n    float3 _9703 = fast::normalize(l + v);\n    int param = li;\n    float3 _9714 = fa_light_rgb(param, _736, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9723 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9703), 0.0);\n        float param_3 = _9723;\n        float param_4 = ndv;\n        result += ((L.sheen * _9714) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9723)) * _9723) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9703;\n        float param_8 = fast::max(dot(v, _9703), 0.0);\n        result += (_9714 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7194 = tdh / at;\n    float _7198 = bdh / ab;\n    float _7210 = ((_7194 * _7194) + (_7198 * _7198)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7210) * _7210);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7394 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7398 = fast::max(_7394 * 0.25, 1.0);\n    float _7420 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7424 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7420) * powr(sqrt(fast::max(1.0 - (_7420 * _7420), 0.0)), _7394)) * (_7394 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7424) * powr(sqrt(fast::max(1.0 - (_7424 * _7424), 0.0)), _7398)) * (_7398 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7471 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7484 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7550 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7550) * _7550);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7484 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7471);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7484;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7484 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7471, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7471));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6458 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6461 = _6458.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6461 * _6461, exp2((-9.27999973297119140625) * ndv)) * _6461) + _6458.y)) + _6458.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5893 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5900 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5907 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5913 = dot(bx.xyz, d);\n    float _5917 = dot(by.xyz, d);\n    float _5921 = dot(bz.xyz, d);\n    float _5927;\n    if (_5913 > 9.9999999747524270787835121154785e-07)\n    {\n        _5927 = (1.0 - _5893) / _5913;\n    }\n    else\n    {\n        float _5941;\n        if (_5913 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5941 = ((-1.0) - _5893) / _5913;\n        }\n        else\n        {\n            _5941 = 1000000015047466219876688855040.0;\n        }\n        _5927 = _5941;\n    }\n    float tx = _5927;\n    float _5958;\n    if (_5917 > 9.9999999747524270787835121154785e-07)\n    {\n        _5958 = (1.0 - _5900) / _5917;\n    }\n    else\n    {\n        float _5971;\n        if (_5917 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5971 = ((-1.0) - _5900) / _5917;\n        }\n        else\n        {\n            _5971 = 1000000015047466219876688855040.0;\n        }\n        _5958 = _5971;\n    }\n    float ty = _5958;\n    float _5987;\n    if (_5921 > 9.9999999747524270787835121154785e-07)\n    {\n        _5987 = (1.0 - _5907) / _5921;\n    }\n    else\n    {\n        float _6000;\n        if (_5921 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6000 = ((-1.0) - _5907) / _5921;\n        }\n        else\n        {\n            _6000 = 1000000015047466219876688855040.0;\n        }\n        _5987 = _6000;\n    }\n    float _6012 = tx;\n    float _6015 = (_6012 > 0.0) ? _6012 : 1000000015047466219876688855040.0;\n    tx = _6015;\n    float _6016 = ty;\n    float _6019 = (_6016 > 0.0) ? _6016 : 1000000015047466219876688855040.0;\n    ty = _6019;\n    float _6029 = fast::min(_6015, fast::min(_6019, (_5987 > 0.0) ? _5987 : 1000000015047466219876688855040.0));\n    if (_6029 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6045 = (fa_world_pos + (d * _6029)) - posw.xyz;\n    float3 _6050;\n    if (dot(_6045, _6045) > 1.0000000133514319600180897396058e-10)\n    {\n        _6050 = fast::normalize(_6045);\n    }\n    else\n    {\n        _6050 = d;\n    }\n    return _6050;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5726;\n    if (lv == 0)\n    {\n        _5726 = 0.0;\n    }\n    else\n    {\n        _5726 = res + 2.0;\n    }\n    float _5736;\n    if (lv == 0)\n    {\n        _5736 = 0.0;\n    }\n    else\n    {\n        _5736 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5726, _5736)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5782;\n    if (res > 64.5)\n    {\n        _5782 = 5.0;\n    }\n    else\n    {\n        _5782 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5797 = fast::clamp(rough, 0.0, 1.0) * (_5782 - 1.0);\n    int _5804 = int(fast::min(floor(_5797), _5782 - 2.0));\n    float _5809 = _5797 - float(_5804);\n    float3 param = d;\n    float2 _5813 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5804;\n    float2 param_4 = _5813;\n    float3 _5823 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5809 < 0.00200000009499490261077880859375)\n    {\n        return _5823;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5804 + 1;\n    float2 param_8 = _5813;\n    return mix(_5823, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5809));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _736, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6076 = (1.0 - _736.fa_rpa_tile.w) - _736.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6080 = _6076 > 0.0005000000237487256526947021484375;\n    bool _6086;\n    if (_6080)\n    {\n        _6086 = _736.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6086 = _6080;\n    }\n    if (_6086)\n    {\n        float _6092 = rough * rough;\n        float _6121 = 0.60000002384185791015625 * _6092;\n        outc = mix(mix(_736.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_736.fa_env_horizon.xyz, _736.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6092)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6121, 0.0500000007450580596923828125 + _6121, d.y))), ((_736.fa_env_sky.xyz + _736.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6092 * 0.60000002384185791015625)) * _6076;\n    }\n    float4 _6185;\n    float4 _6206;\n    float4 _6220;\n    float4 _6234;\n    float4 _6248;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _736.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6076;\n        bool _6175;\n        if (_6080)\n        {\n            _6175 = _736.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6175 = _6080;\n        }\n        bool run = _6175;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6185 = _736.fa_rpa_tile;\n            }\n            else\n            {\n                _6185 = _736.fa_rpb_tile;\n            }\n            origin = _6185.xy;\n            res = _6185.z;\n            wgt = _6185.w;\n            run = _6185.w > 0.0;\n            if (t == 1)\n            {\n                _6206 = _736.fa_rpa_pos;\n            }\n            else\n            {\n                _6206 = _736.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6220 = _736.fa_rpa_bx;\n            }\n            else\n            {\n                _6220 = _736.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6234 = _736.fa_rpa_by;\n            }\n            else\n            {\n                _6234 = _736.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6248 = _736.fa_rpa_bz;\n            }\n            else\n            {\n                _6248 = _736.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6206;\n                float4 param_2 = _6220;\n                float4 param_3 = _6234;\n                float4 param_4 = _6248;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_736);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _736, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7014 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7014, _7014) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7014), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7042;\n            if (L.aniso >= 0.0)\n            {\n                _7042 = L.b;\n            }\n            else\n            {\n                _7042 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7042, v), _7042), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7073 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7073.x) + (float3(L.f90) * _7073.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7143 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7143.x) + _7143.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _736, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _736)\n{\n    return fast::max(floor(_736.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _736)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _736).y;\n    }\n    return float2(_736.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8010 = fa_xm_size(param, _736);\n    int param_1 = k;\n    float2 _8014 = fa_xm_origin(param_1, _736);\n    float2 _8020 = (uv * _8010) - float2(0.5);\n    float2 _8023 = fract(_8020);\n    float2 _8026 = floor(_8020);\n    float2 param_2 = _8010;\n    float2 param_3 = _8014;\n    float2 param_4 = _8026;\n    float2 param_5 = _8010;\n    float2 param_6 = _8014;\n    float2 param_7 = _8026 + float2(1.0, 0.0);\n    float2 param_8 = _8010;\n    float2 param_9 = _8014;\n    float2 param_10 = _8026 + float2(0.0, 1.0);\n    float2 param_11 = _8010;\n    float2 param_12 = _8014;\n    float2 param_13 = _8026 + float2(1.0);\n    float3 _8068 = float3(_8023.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8068), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8068), float3(_8023.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8087 = fast::max(_736.fa_tr_b.w - 1.0, 0.0);\n    float _8091 = fast::clamp(lod, 0.0, _8087);\n    int _8095 = int(floor(_8091));\n    int param = _8095;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _736, fa_shadow_smp, fa_screen_tex);\n    float _8105 = float(_8095);\n    float _8106 = _8091 - _8105;\n    bool _8108 = _8106 > 0.001000000047497451305389404296875;\n    bool _8115;\n    if (_8108)\n    {\n        _8115 = _8105 < _8087;\n    }\n    else\n    {\n        _8115 = _8108;\n    }\n    if (_8115)\n    {\n        int param_2 = _8095 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _736, fa_shadow_smp, fa_screen_tex), float3(_8106));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _736, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8141 = fa_env_brdf(param, param_1);\n    float3 _8165 = ((float3(1.0) - fast::clamp((f0 * _8141.x) + (float3(f90) * _8141.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8165;\n    float _8171 = fast::max(s.thickness, 0.0);\n    bool _8176 = _8171 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8176)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8171);\n    }\n    bool _8201 = _736.fa_tr_a.w > 1.5;\n    bool _8207;\n    if (_8201)\n    {\n        _8207 = _736.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8207 = _8201;\n    }\n    bool _8214;\n    if (!_8207)\n    {\n        _8214 = _736.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8214 = _8207;\n    }\n    if (_8214)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8229 = float4(fa_world_pos, 1.0);\n    float _8234 = dot(_736.fa_ct_vpw, _8229);\n    float2 uv0 = float2(0.5);\n    if (_8234 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8252 = float2(dot(_736.fa_ct_vpx, _8229), dot(_736.fa_ct_vpy, _8229)) / float2(_8234);\n        float _8260;\n        if (_736.fa_ct_a.y > 0.5)\n        {\n            _8260 = (_8252.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8260 = 0.5 - (_8252.y * 0.5);\n        }\n        uv0 = float2((_8252.x * 0.5) + 0.5, _8260);\n    }\n    if (_736.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8281 = fa_xm_size(param_2, _736);\n        float2 _8289 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8281);\n        if (fa_screen_tex.read(uint2(int2(_8289)), 0).w > 0.5)\n        {\n            int _8309 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8332 = abs(dx) > _8309;\n                    bool _8340;\n                    if (!_8332)\n                    {\n                        _8340 = abs(dy) > _8309;\n                    }\n                    else\n                    {\n                        _8340 = _8332;\n                    }\n                    if (_8340)\n                    {\n                        continue;\n                    }\n                    float4 _8361 = fa_screen_tex.read(uint2(int2(fast::clamp(_8289 + float2(float(dx), float(dy)), float2(0.0), _8281 - float2(1.0)))), 0);\n                    if (_8361.w > 0.5)\n                    {\n                        acc += _8361.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8165 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8176)\n    {\n        float4 _8409 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8171), 1.0);\n        float _8414 = dot(_736.fa_ct_vpw, _8409);\n        uv = float2(0.5);\n        if (_8414 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8431 = float2(dot(_736.fa_ct_vpx, _8409), dot(_736.fa_ct_vpy, _8409)) / float2(_8414);\n            float _8439;\n            if (_736.fa_ct_a.y > 0.5)\n            {\n                _8439 = (_8431.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8439 = 0.5 - (_8431.y * 0.5);\n            }\n            uv = float2((_8431.x * 0.5) + 0.5, _8439);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_736.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _736, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2592)\n{\n    if (_2592.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2592.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4876 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4879;\n            if (_4876 == 0)\n            {\n                _4879 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4887;\n                if (_4876 == 1)\n                {\n                    _4887 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4895;\n                    if (_4876 == 2)\n                    {\n                        _4895 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4903;\n                        if (_4876 == 3)\n                        {\n                            _4903 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4903 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4876 == 4));\n                        }\n                        _4895 = _4903;\n                    }\n                    _4887 = _4895;\n                }\n                _4879 = _4887;\n            }\n            paint = mix(_4879, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4935 = int(_2592.fa_shadow_cfg.x + 0.5);\n    float _4945 = dot(world - _2592.fa_shadow_eye.xyz, _2592.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4948 = _4935 > 0;\n    bool _4957;\n    if (_4948)\n    {\n        int param = _4935 - 1;\n        _4957 = _4945 <= fa_shadow_split_at(param, _2592);\n    }\n    else\n    {\n        _4957 = _4948;\n    }\n    if (_4957)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4961 = _4935 > 1;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4945 > _2592.fa_shadow_split.x;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4972 = _4935 > 2;\n        bool _4979;\n        if (_4972)\n        {\n            _4979 = _4945 > _2592.fa_shadow_split.y;\n        }\n        else\n        {\n            _4979 = _4972;\n        }\n        if (_4979)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4983 = _4935 > 3;\n        bool _4990;\n        if (_4983)\n        {\n            _4990 = _4945 > _2592.fa_shadow_split.z;\n        }\n        else\n        {\n            _4990 = _4983;\n        }\n        if (_4990)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9870 = int2(frag) & int2(3);\n    int _9873 = _9870.x;\n    int _9876 = _9870.y;\n    int _9877 = _9876 & 1;\n    int _9890 = _9876 >> 1;\n    return (float((4 * ((2 * ((_9873 & 1) ^ _9877)) + _9877)) + ((2 * ((_9873 >> 1) ^ _9890)) + _9890)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _736)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9913 = _736.fa_retro.z > 0.5;\n    if (_9913)\n    {\n        float3 param = c;\n        float3 _9918 = fa_linear_to_srgb(param);\n        c = _9918;\n    }\n    float _9923 = exp2(_736.fa_retro.x) - 1.0;\n    float _9928;\n    if (_736.fa_retro.y > 0.5)\n    {\n        float _9938;\n        if (gl_FragCoord.x >= _736.fa_stereo_px.x)\n        {\n            _9938 = _736.fa_stereo_px.x;\n        }\n        else\n        {\n            _9938 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9938, 0.0);\n        _9928 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9928 = 0.5;\n    }\n    c = floor((c * _9923) + float3(_9928)) / float3(_9923);\n    if (_9913)\n    {\n        float3 param_2 = c;\n        float3 _9968 = fa_srgb_to_linear(param_2);\n        c = _9968;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _736 [[buffer(1)]], constant fa_material& _9792 [[buffer(5)]], constant fa_shadows& _2592 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> mask [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12681 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12681 = -_12681;\n    }\n    float2 param = in.fa_uv;\n    float2 _11781 = fa_retro_uv(param, gl_FragCoord, _736);\n    bool _11788 = _736.fa_stereo_px.x > 0.0;\n    bool _11796;\n    if (_11788)\n    {\n        _11796 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n    }\n    else\n    {\n        _11796 = _11788;\n    }\n    float4 _11797;\n    if (_11796)\n    {\n        _11797 = _736.fa_camera_pos_r;\n    }\n    else\n    {\n        _11797 = _736.fa_camera_pos;\n    }\n    float3 _11809 = fast::normalize(_11797.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _736, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12681, in.fa_world_tangent, _11781, in.fa_vertex_color, _11809, short(gl_FrontFacing) };\n    Surface _11817 = fa_standard_surface(param_2, _736, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12712 = _11817.albedo;\n    float _12713 = _11817.alpha;\n    float3 _12714 = _11817.normal;\n    float _12715 = _11817.metallic;\n    float _12716 = _11817.roughness;\n    float _12717 = _11817.occlusion;\n    float3 _12718 = _11817.emission;\n    float _12719 = _11817.clearcoat;\n    float _12720 = _11817.clearcoat_roughness;\n    float3 _12721 = _11817.sheen_color;\n    float _12722 = _11817.sheen_roughness;\n    float _12723 = _11817.anisotropy;\n    float _12724 = _11817.anisotropy_rotation;\n    float _12725 = _11817.specular;\n    float _12726 = _11817.ior;\n    float3 _12727 = _11817.specular_color;\n    float _12728 = _11817.transmission;\n    float _12729 = _11817.thickness;\n    float3 _12730 = _11817.attenuation_color;\n    float _12731 = _11817.attenuation_distance;\n    float _12732 = _11817.hair;\n    float _12733 = _11817.hair_shift;\n    float _12734 = _11817.hair_secondary_shift;\n    float3 _12735 = _11817.hair_secondary_color;\n    float _12736 = _11817.hair_wrap;\n    float2 _12737 = _11817.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12681, in.fa_world_tangent, _11781, in.fa_vertex_color, _11809, short(gl_FrontFacing) };\n    Surface param_4 = _11817;\n    surface(param_3, param_4, mask, mask_smp);\n    _12712 = param_4.albedo;\n    _12713 = param_4.alpha;\n    _12714 = param_4.normal;\n    _12715 = param_4.metallic;\n    _12716 = param_4.roughness;\n    _12717 = param_4.occlusion;\n    _12718 = param_4.emission;\n    _12719 = param_4.clearcoat;\n    _12720 = param_4.clearcoat_roughness;\n    _12721 = param_4.sheen_color;\n    _12722 = param_4.sheen_roughness;\n    _12723 = param_4.anisotropy;\n    _12724 = param_4.anisotropy_rotation;\n    _12725 = param_4.specular;\n    _12726 = param_4.ior;\n    _12727 = param_4.specular_color;\n    _12728 = param_4.transmission;\n    _12729 = param_4.thickness;\n    _12730 = param_4.attenuation_color;\n    _12731 = param_4.attenuation_distance;\n    _12732 = param_4.hair;\n    _12733 = param_4.hair_shift;\n    _12734 = param_4.hair_secondary_shift;\n    _12735 = param_4.hair_secondary_color;\n    _12736 = param_4.hair_wrap;\n    _12737 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _12681;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _12712 = param_7;\n    _12714 = param_8;\n    if (_736.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _12712, _12713, _12714, _12715, _12716, _12717, _12718, _12719, _12720, _12721, _12722, _12723, _12724, _12725, _12726, _12727, _12728, _12729, _12730, _12731, _12732, _12733, _12734, _12735, _12736, _12737 };\n        float3 param_10 = _12681;\n        fa_apply_weather(param_9, param_10, fa_footprint, _736, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _12712 = param_9.albedo;\n        _12713 = param_9.alpha;\n        _12714 = param_9.normal;\n        _12715 = param_9.metallic;\n        _12716 = param_9.roughness;\n        _12717 = param_9.occlusion;\n        _12718 = param_9.emission;\n        _12719 = param_9.clearcoat;\n        _12720 = param_9.clearcoat_roughness;\n        _12721 = param_9.sheen_color;\n        _12722 = param_9.sheen_roughness;\n        _12723 = param_9.anisotropy;\n        _12724 = param_9.anisotropy_rotation;\n        _12725 = param_9.specular;\n        _12726 = param_9.ior;\n        _12727 = param_9.specular_color;\n        _12728 = param_9.transmission;\n        _12729 = param_9.thickness;\n        _12730 = param_9.attenuation_color;\n        _12731 = param_9.attenuation_distance;\n        _12732 = param_9.hair;\n        _12733 = param_9.hair_shift;\n        _12734 = param_9.hair_secondary_shift;\n        _12735 = param_9.hair_secondary_color;\n        _12736 = param_9.hair_wrap;\n        _12737 = param_9.hair_flow;\n    }\n    float param_11 = _12713;\n    float _11856 = fa_alpha_clip(param_11, _9792);\n    _12713 = _11856;\n    fa_lod_dither(gl_FragCoord, _736);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_736.fa_emissive.w > 0.5)\n    {\n        result = _12712;\n    }\n    else\n    {\n        float3 _11875 = fast::normalize(_12714);\n        float _11882 = fast::clamp(_12715, 0.0, 1.0);\n        float _11886 = fast::clamp(_12716, 0.0500000007450580596923828125, 1.0);\n        float _11890 = _11886 * _11886;\n        float _11894 = _11890 * _11890;\n        float _11899 = fast::max(dot(_11875, _11809), 9.9999997473787516355514526367188e-05);\n        float _11905 = 1.0 - _11882;\n        float _11906 = fast::clamp(_12728, 0.0, 1.0) * _11905;\n        float3 _11915 = (_12712 * _11905) * (1.0 - _11906);\n        float3 _11922 = mix(float3(0.039999999105930328369140625), _12712, float3(_11882));\n        float3 f0 = _11922;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _12681, in.fa_world_tangent, _11781, in.fa_vertex_color, _11809, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _12712, _12713, _12714, _12715, _12716, _12717, _12718, _12719, _12720, _12721, _12722, _12723, _12724, _12725, _12726, _12727, _12728, _12729, _12730, _12731, _12732, _12733, _12734, _12735, _12736, _12737 };\n        float3 param_14 = _11875;\n        float3 param_15 = _11809;\n        float param_16 = _11882;\n        float param_17 = _11886;\n        float3 param_18 = _11922;\n        FaLayers _11938 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _11875;\n        float3 lit = (fa_indirect_diffuse(param_19, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _11915) * _12717;\n        if (_11938.on)\n        {\n            lit *= _11938.base_scale;\n        }\n        int _11960 = fa_cl_ndir + fa_cl_local;\n        float3 _12013;\n        float _12084;\n        for (int ln = 0; ln < _11960; ln++)\n        {\n            int param_20 = ln;\n            int _11973 = fa_cl_light(param_20, _736, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_21 = _11973;\n            if (fa_baked_keep(param_21, _736, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _12681;\n            bool _11986 = _736.fa_leaf_a.x > 0.0;\n            bool _11993;\n            if (_11986)\n            {\n                int param_22 = _11973;\n                _11993 = fa_light_type(param_22, _736, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _11993 = _11986;\n            }\n            if (_11993)\n            {\n                int param_23 = _11973;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _12681;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _736, fa_light_tex, fa_shadow_smp);\n            }\n            bool _12012;\n            if (_11938.on)\n            {\n                _12012 = _11938.coat > 0.0;\n            }\n            else\n            {\n                _12012 = _11938.on;\n            }\n            if (_12012)\n            {\n                _12013 = _11938.nc;\n            }\n            else\n            {\n                _12013 = _11875;\n            }\n            bool _12033;\n            if (!_11986)\n            {\n                _12033 = _11938.on && _11938.hair_on;\n            }\n            else\n            {\n                _12033 = _11986;\n            }\n            int param_26 = _11973;\n            float3 param_27 = in.fa_world_pos;\n            float3 param_28 = sgn;\n            float3 param_29 = _11875;\n            float3 param_30 = _12013;\n            bool param_31 = _12033;\n            LightSample _12048 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _736, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _2592, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _12055 = dot(_11875, _12048.direction);\n            float _12056 = fast::max(_12055, 0.0);\n            float _12062 = _12048.attenuation * _12048.shadow;\n            float3 _12067 = fast::normalize(_12048.direction + _11809);\n            float _12072 = fast::max(dot(_11875, _12067), 0.0);\n            float _12077 = fast::max(dot(_11809, _12067), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11938.on)\n                {\n                    _12084 = _11938.f90;\n                }\n                else\n                {\n                    _12084 = 1.0;\n                }\n                int param_32 = _11973;\n                float3 param_33 = in.fa_world_pos;\n                float3 param_34 = _11875;\n                float3 param_35 = _11809;\n                float3 param_36 = _11915;\n                float3 param_37 = f0;\n                float param_38 = _12084;\n                float param_39 = _11886;\n                float param_40 = _11899;\n                float param_41 = _12062;\n                float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _736, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_11938.on)\n                {\n                    FaLayers param_42 = _11938;\n                    float3 param_43 = area;\n                    int param_44 = _11973;\n                    float3 param_45 = _11875;\n                    float3 param_46 = _11809;\n                    float3 param_47 = _12048.direction;\n                    float param_48 = _11899;\n                    float param_49 = _12062;\n                    area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, _736, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11938.on)\n                {\n                    FaLayers param_50 = _11938;\n                    float3 param_51 = _11915;\n                    float3 param_52 = f0;\n                    float3 param_53 = _11875;\n                    float3 param_54 = _11809;\n                    float3 param_55 = _12048.direction;\n                    float3 param_56 = _12067;\n                    float param_57 = _12056;\n                    float param_58 = _11899;\n                    float param_59 = _12072;\n                    float param_60 = _12077;\n                    float param_61 = _11890;\n                    float param_62 = _11894;\n                    int param_63 = _11973;\n                    lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63, _736, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12062));\n                }\n                else\n                {\n                    float _12186 = ((_12072 * _12072) * (_11894 - 1.0)) + 1.0;\n                    int param_64 = _11973;\n                    lit += (((_11915 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12077, 5.0))) * (((_11894 / ((3.1415927410125732421875 * _12186) * _12186)) * (0.5 / fast::max(mix((2.0 * _12056) * _11899, _12056 + _11899, _11890), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12056))) * (fa_light_rgb(param_64, _736, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12056 * _12062));\n                }\n            }\n            if (_11986 && (!fa_light_is_area))\n            {\n                float _12254 = fast::clamp(-_12055, 0.0, 1.0);\n                if (_12254 > 0.0)\n                {\n                    int param_65 = _11973;\n                    lit += (((_11915 * _736.fa_leaf_b.xyz) * (fa_light_rgb(param_65, _736, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12062 * _12254) * powr(fast::clamp(dot(_11809, -_12048.direction), 9.9999997473787516355514526367188e-05, 1.0), _736.fa_leaf_a.y)) * _736.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_66 = _11938;\n        float3 param_67 = _11875;\n        float3 param_68 = _11809;\n        float3 param_69 = f0;\n        float param_70 = _11886;\n        float param_71 = _12717;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _736, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_11906 > 0.0)\n        {\n            float _12315;\n            if (_11938.on)\n            {\n                _12315 = _11938.f90;\n            }\n            else\n            {\n                _12315 = 1.0;\n            }\n            float _12323;\n            if (_11938.on)\n            {\n                _12323 = _11938.base_scale;\n            }\n            else\n            {\n                _12323 = 1.0;\n            }\n            Surface param_72 = Surface{ _12712, _12713, _12714, _12715, _12716, _12717, _12718, _12719, _12720, _12721, _12722, _12723, _12724, _12725, _12726, _12727, _12728, _12729, _12730, _12731, _12732, _12733, _12734, _12735, _12736, _12737 };\n            float3 param_73 = _11875;\n            float3 param_74 = _11809;\n            float param_75 = _11886;\n            float3 param_76 = f0;\n            float param_77 = _12315;\n            float param_78 = _12323;\n            float param_79 = _11906;\n            float param_80 = fa_tr_blend;\n            float3 _12347 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _736, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_80;\n            lit += _12347;\n        }\n        result = lit;\n    }\n    float3 _12354 = result;\n    float3 _12355 = _12354 + _12718;\n    result = _12355;\n    float3 param_81 = _12355;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, fa_vsm_level, fa_vsm_fresh, _2592);\n    bool _12364 = _736.fa_fog.w > 0.0;\n    bool _12371;\n    if (!_12364)\n    {\n        _12371 = _736.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12371 = _12364;\n    }\n    if (_12371)\n    {\n        bool _12387;\n        if (_11788)\n        {\n            _12387 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n        }\n        else\n        {\n            _12387 = _11788;\n        }\n        float4 _12388;\n        if (_12387)\n        {\n            _12388 = _736.fa_camera_pos_r;\n        }\n        else\n        {\n            _12388 = _736.fa_camera_pos;\n        }\n        float3 _12398 = in.fa_world_pos - _12388.xyz;\n        float _12404 = dot(_12398, _736.fa_fog_c.xyz);\n        bool _12408 = _736.fa_fog_c.w > 0.5;\n        float _12409;\n        if (_12408)\n        {\n            _12409 = _12404;\n        }\n        else\n        {\n            _12409 = length(_12398);\n        }\n        float _12421 = _12409 - _736.fa_fog_b.x;\n        if (_12421 > 0.0)\n        {\n            float _12430 = _736.fa_fog.w * _12421;\n            float tau = _12430 * _12430;\n            if (_736.fa_fog_b.y > 0.0)\n            {\n                float _12446;\n                if (_12408)\n                {\n                    _12446 = in.fa_world_pos.y - (_736.fa_fog_c.y * _12404);\n                }\n                else\n                {\n                    bool _12466;\n                    if (_11788)\n                    {\n                        _12466 = gl_FragCoord.x >= _736.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12466 = _11788;\n                    }\n                    float4 _12467;\n                    if (_12466)\n                    {\n                        _12467 = _736.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12467 = _736.fa_camera_pos;\n                    }\n                    _12446 = _12467.y;\n                }\n                float _12486 = mix(_12446, in.fa_world_pos.y, fast::clamp(_736.fa_fog_b.x / _12409, 0.0, 1.0));\n                float _12490 = in.fa_world_pos.y - _12486;\n                float _12495 = _12486 - _736.fa_fog_b.z;\n                float _12500 = in.fa_world_pos.y - _736.fa_fog_b.z;\n                bool _12503 = _12495 <= 0.0;\n                bool _12504 = !_12503;\n                bool _12510;\n                if (_12504)\n                {\n                    _12510 = _736.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12510 = _12503;\n                }\n                float _12511;\n                if (_12510)\n                {\n                    _12511 = _736.fa_fog_b.y;\n                }\n                else\n                {\n                    _12511 = _736.fa_fog_b.y * exp(-fast::min(_736.fa_fog_b.w * _12495, 80.0));\n                }\n                bool _12538;\n                if (_12504)\n                {\n                    _12538 = _736.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12538 = _12503;\n                }\n                float _12539;\n                if (_12538)\n                {\n                    _12539 = _736.fa_fog_b.y * _12495;\n                }\n                else\n                {\n                    _12539 = (_736.fa_fog_b.y * (1.0 - exp(-fast::min(_736.fa_fog_b.w * _12495, 80.0)))) / _736.fa_fog_b.w;\n                }\n                bool _12564 = _12500 <= 0.0;\n                bool _12571;\n                if (!_12564)\n                {\n                    _12571 = _736.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12571 = _12564;\n                }\n                float _12572;\n                if (_12571)\n                {\n                    _12572 = _736.fa_fog_b.y * _12500;\n                }\n                else\n                {\n                    _12572 = (_736.fa_fog_b.y * (1.0 - exp(-fast::min(_736.fa_fog_b.w * _12500, 80.0)))) / _736.fa_fog_b.w;\n                }\n                float _12599;\n                if (abs(_12490) < 0.001000000047497451305389404296875)\n                {\n                    _12599 = _12511;\n                }\n                else\n                {\n                    _12599 = (_12572 - _12539) / _12490;\n                }\n                tau += (_12421 * fast::max(_12599, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_736.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12409 - _736.fa_retro_b.x) / fast::max(_736.fa_retro_b.y - _736.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _736.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12652 = 1.0 - fa_tr_blend;\n        result /= float3(_12652);\n        _12713 *= _12652;\n    }\n    if (_736.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _12669 = fa_retro_depth(param_83, gl_FragCoord, _736);\n        result = _12669;\n    }\n    out.fa_frag_color = float4(result, _12713);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2592",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9792",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _364)\n{\n    int _367 = int(_364.fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    int _377 = fa_morph_header(fa_anim_header, _364);\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _396)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + int(gl_VertexIndex)) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(fast::max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _178;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float3 _795 = _602.world_pos;\n    fa_world_pos = _795;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(_795, 1.0);\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6, _93);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _649 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _808 = clip;\n        inside = _808.w + (_649 * _808.x);\n        _808.x = (0.5 * _808.x) + ((0.5 * _649) * _808.w);\n        clip = _808;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _364 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2592",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9792",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _784 = _596.world_pos;\n    fa_world_pos = _784;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_784, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _801 = clip;\n        inside = _801.w + (_643 * _801.x);\n        _801.x = (0.5 * _801.x) + ((0.5 * _643) * _801.w);\n        clip = _801;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2592",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9792",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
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
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _401)\n{\n    int _626 = int(_401.fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _636 = fa_morph_header(fa_anim_header, _401);\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _655)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + int(gl_VertexIndex)) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(fast::max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_401.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _414 = int(_401.fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = as_type<float>(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0))\n        {\n            float4 _547 = float4(total);\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _193;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float3 _1064 = _861.world_pos;\n    fa_world_pos = _1064;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(_1064, 1.0);\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6, _109);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _908 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1089 = clip;\n        inside = _1089.w + (_908 * _1089.x);\n        _1089.x = (0.5 * _1089.x) + ((0.5 * _908) * _1089.w);\n        clip = _1089;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _401 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _401);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1022;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_736",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2592",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9792",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _648 = _391.world_pos;\n    float4 _401 = float4(_648, 1.0);\n    fa_world_pos = _648;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_648 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _154)\n{\n    float2 _304;\n    if (_154.fa_retro_b.z > 0.5)\n    {\n        _304 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _304 = uv;\n    }\n    return _304;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _287 = fa_linear_to_srgb(param);\n        c = _287;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _296 = fa_srgb_to_linear(param_1);\n            c = _296;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _75;\n    if (bool(i.front_facing))\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    float3 _100 = fast::normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    float3 _128 = fast::normalize(((_100 * m.x) + ((cross(_75, _100) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    float3 _131;\n    if (bool(i.front_facing))\n    {\n        _131 = _128;\n    }\n    else\n    {\n        _131 = -_128;\n    }\n    return _131;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _154, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_154.fa_env_horizon.w));\n    float param = _154.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _348 = fa_tex_fix(param_2, param_3);\n    float4 _1063 = base_t;\n    _1063.x = _348.x;\n    _1063.y = _348.y;\n    _1063.z = _348.z;\n    base_t = _1063;\n    float4 _364 = (_1063 * _154.fa_base_color) * i.vertex_color;\n    float3 _1006 = i.world_normal;\n    float2 _1029 = float2(0.0);\n    if (_154.fa_maps.z > 0.5)\n    {\n        float param_4 = _154.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_154.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _402 = fa_tex_fix(param_6, param_7);\n        float3 m = (_402 * 2.0) - float3(1.0);\n        bool _409 = _154.fa_layers_f.w > 0.5;\n        bool _416;\n        if (_409)\n        {\n            _416 = _154.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _416 = _409;\n        }\n        if (_416)\n        {\n            _1029 = m.xy;\n        }\n        else\n        {\n            float3 _425 = m;\n            float2 _427 = _425.xy * _154.fa_maps.x;\n            float3 _1071 = _425;\n            _1071.x = _427.x;\n            _1071.y = _427.y;\n            m = _1071;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1071;\n            _1006 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_154.fa_env_horizon.w));\n    float param_10 = _154.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _458 = fa_tex_fix(param_12, param_13);\n    float4 _1074 = mrt;\n    _1074.x = _458.x;\n    _1074.y = _458.y;\n    _1074.z = _458.z;\n    mrt = _1074;\n    float4 _490 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_154.fa_env_horizon.w));\n    float param_14 = _154.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _490.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _502 = fa_tex_fix(param_16, param_17);\n    float param_18 = _154.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_154.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _534 = fa_tex_fix(param_20, param_21);\n    float _1011 = _154.fa_layers_a.x;\n    float _1012 = _154.fa_layers_a.y;\n    float _1015 = _154.fa_layers_a.z;\n    float _1014 = _154.fa_layers_b.w;\n    float _1017 = _154.fa_layers_c.x;\n    if (_154.fa_layers_c.z > 0.5)\n    {\n        if (mod(_154.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1011 *= _502.y;\n            _1012 *= _502.z;\n            _1014 *= _490.w;\n        }\n        if (_154.fa_layers_c.z > 1.5)\n        {\n            _1015 *= mrt.x;\n            _1017 *= mrt.w;\n        }\n    }\n    return Surface{ _364.xyz, _364.w, _1006, fast::clamp(_154.fa_pbr.x * _458.z, 0.0, 1.0), fast::clamp(_154.fa_pbr.y * _458.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_154.fa_maps.y * (_502.x - 1.0)), _154.fa_emissive.xyz + (_154.fa_model_emissive.xyz * _534), _1011, _1012, _154.fa_layers_b.xyz, _1014, _1015, _154.fa_layers_a.w, _1017, _154.fa_layers_c.y, _154.fa_layers_d.xyz, _154.fa_tr_a.x, _154.fa_tr_a.y, _154.fa_tr_b.xyz, _154.fa_tr_a.z, _154.fa_layers_e.x, _154.fa_layers_e.y, _154.fa_layers_e.z, _154.fa_layers_f.xyz, _154.fa_layers_e.w, _1029 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _227)\n{\n    if (alpha < _227.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _154)\n{\n    float _160;\n    if (gl_FragCoord.x >= _154.fa_stereo_px.x)\n    {\n        _160 = _154.fa_stereo_px.x;\n    }\n    else\n    {\n        _160 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_160, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _154)\n{\n    if (_154.fa_gi.w != 0.0)\n    {\n        float _188 = fa_dither_noise(gl_FragCoord, _154);\n        bool _191;\n        if (_154.fa_gi.w > 0.0)\n        {\n            _191 = _188 >= _154.fa_gi.w;\n        }\n        else\n        {\n            _191 = _188 < (-_154.fa_gi.w);\n        }\n        if (_191)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _154 [[buffer(1)]], constant fa_material& _227 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler mask_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _877 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _877 = -_877;\n    }\n    float2 param = in.fa_uv;\n    float2 _704 = fa_retro_uv(param, gl_FragCoord, _154);\n    bool _711 = _154.fa_stereo_px.x > 0.0;\n    bool _719;\n    if (_711)\n    {\n        _719 = gl_FragCoord.x >= _154.fa_stereo_px.x;\n    }\n    else\n    {\n        _719 = _711;\n    }\n    float4 _720;\n    if (_719)\n    {\n        _720 = _154.fa_camera_pos_r;\n    }\n    else\n    {\n        _720 = _154.fa_camera_pos;\n    }\n    float3 _733 = fast::normalize(_720.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _877, in.fa_world_tangent, _704, in.fa_vertex_color, _733, short(gl_FrontFacing) };\n    Surface _738 = fa_standard_surface(param_1, _154, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _901 = _738.normal;\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _877, in.fa_world_tangent, _704, in.fa_vertex_color, _733, short(gl_FrontFacing) };\n    Surface param_3 = _738;\n    surface(param_2, param_3, mask, mask_smp);\n    _901 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _748 = fa_alpha_clip(param_4, _227);\n    fa_lod_dither(gl_FragCoord, _154);\n    float3 _754 = fast::normalize(_901);\n    float3 _769 = fast::normalize(float3(dot(in.fa_pre_r0, _754), dot(in.fa_pre_r1, _754), dot(in.fa_pre_r2, _754)));\n    float _781 = _769.z;\n    float2 e = _769.xy / float2((abs(_769.x) + abs(_769.y)) + abs(_781));\n    if (_781 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _824 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _831;\n    if (_824)\n    {\n        _831 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _831 = _824;\n    }\n    if (_831)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int _392 = int(_389.fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _402 = fa_morph_header(fa_anim_header, _389);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(fast::max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _115.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _151 = _115.fa_retro.x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / float2(_175)) * _171) + float2(0.5)) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _199;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _631)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + int(gl_VertexIndex)) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _679.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _715 = int(_389.fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _389);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, constant fa_vel_params& _824, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1118 = _843.world_pos;\n    float4 _853 = float4(_1118, 1.0);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = fa_view_proj_eye(_115, gl_InstanceIndex) * _853;\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6, _115);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _115);\n    fa_pre_depth = -(_115.fa_light_vp * _853).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0);\n        fa_vel_cur = float3((_824.fa_vel_vp * _853).xyw);\n        fa_vel_prev = float3((_824.fa_vel_prev_vp * float4((_1118 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _940).xyz) - (model * _940).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _824 [[buffer(2)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _115, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, _824, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1181 = _902.world_pos;\n    float4 _912 = float4(_1181, 1.0);\n    fa_world_pos = _1181;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1181 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _434)\n{\n    int _875 = int(_434.fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _885 = fa_morph_header(fa_anim_header, _434);\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _904)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + int(gl_VertexIndex)) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(fast::max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _446 = int(_434.fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = as_type<float>(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0))\n        {\n            float4 _579 = float4(total);\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _139)\n{\n    return _139.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _139)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex)\n{\n    bool _146 = _139.fa_stereo.x > 0.5;\n    bool _156;\n    if (_146)\n    {\n        _156 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139.fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139.fa_view_proj;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _139)\n{\n    bool _174 = _139.fa_retro.x > 0.0;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139.fa_retro.x * _139.fa_retro.y, _139.fa_retro.x) * 0.5;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / float2(_198)) * _194) + float2(0.5)) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _139)\n{\n    float2 _222;\n    if (_139.fa_retro.z > 0.5)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _664 = int(_434.fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = as_type<float>(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0))\n        {\n            float4 _796 = float4(total);\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1114)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + int(gl_VertexIndex)) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1162.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1198 = int(_434.fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _434);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _434, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1489) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1302, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now(_139);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _139);\n    float3 _1617 = _1321.world_pos;\n    float4 _1331 = float4(_1617, 1.0);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = fa_view_proj_eye(_139, gl_InstanceIndex) * _1331;\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6, _139);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _139);\n    fa_pre_depth = -(_139.fa_light_vp * _1331).z;\n    fa_pre_r0 = float3(_139.fa_light_vp[0].x, _139.fa_light_vp[1].x, _139.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139.fa_light_vp[0].y, _139.fa_light_vp[1].y, _139.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139.fa_light_vp[0].z, _139.fa_light_vp[1].z, _139.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0);\n        fa_vel_cur = float3((_1302.fa_vel_vp * _1331).xyw);\n        fa_vel_prev = float3((_1302.fa_vel_prev_vp * float4((_1617 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1418).xyz) - (model * _1418).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _139 [[buffer(0)]], constant fa_vel_params& _1302 [[buffer(2)]], constant fa_skin& _434 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _434);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1571;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _139, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1302, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _162)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _162 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _162);\n    float3 _313 = _264.world_pos;\n    out.fa_world_pos = _313;\n    out.fa_world_normal = _264.world_normal;\n    out.fa_world_tangent = _264.world_tangent;\n    out.fa_uv = _264.uv;\n    out.fa_vertex_color = _264.color;\n    out.gl_Position = _162.fa_light_vp * float4(_313, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _193 = fa_linear_to_srgb(param);\n        c = _193;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _202 = fa_srgb_to_linear(param_1);\n            c = _202;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _59;\n    if (bool(i.front_facing))\n    {\n        _59 = i.world_normal;\n    }\n    else\n    {\n        _59 = -i.world_normal;\n    }\n    float3 _84 = fast::normalize(i.world_tangent.xyz - (_59 * dot(_59, i.world_tangent.xyz)));\n    float3 _112 = fast::normalize(((_84 * m.x) + ((cross(_59, _84) * i.world_tangent.w) * m.y)) + (_59 * m.z));\n    float3 _115;\n    if (bool(i.front_facing))\n    {\n        _115 = _112;\n    }\n    else\n    {\n        _115 = -_112;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_tex, sampler fa_smp, constant fa_mesh_fs_params& _228, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_228.fa_env_horizon.w));\n    float param = _228.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _244 = fa_tex_fix(param_2, param_3);\n    float4 _839 = base_t;\n    _839.x = _244.x;\n    _839.y = _244.y;\n    _839.z = _244.z;\n    base_t = _839;\n    float4 _260 = (_839 * _228.fa_base_color) * i.vertex_color;\n    float3 _788 = i.world_normal;\n    float2 _811 = float2(0.0);\n    if (_228.fa_maps.z > 0.5)\n    {\n        float param_4 = _228.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_228.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _299 = fa_tex_fix(param_6, param_7);\n        float3 m = (_299 * 2.0) - float3(1.0);\n        bool _306 = _228.fa_layers_f.w > 0.5;\n        bool _313;\n        if (_306)\n        {\n            _313 = _228.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _313 = _306;\n        }\n        if (_313)\n        {\n            _811 = m.xy;\n        }\n        else\n        {\n            float3 _322 = m;\n            float2 _324 = _322.xy * _228.fa_maps.x;\n            float3 _847 = _322;\n            _847.x = _324.x;\n            _847.y = _324.y;\n            m = _847;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _847;\n            _788 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_228.fa_env_horizon.w));\n    float param_10 = _228.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _355 = fa_tex_fix(param_12, param_13);\n    float4 _850 = mrt;\n    _850.x = _355.x;\n    _850.y = _355.y;\n    _850.z = _355.z;\n    mrt = _850;\n    float4 _387 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_228.fa_env_horizon.w));\n    float param_14 = _228.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _387.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _399 = fa_tex_fix(param_16, param_17);\n    float param_18 = _228.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_228.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _431 = fa_tex_fix(param_20, param_21);\n    float _793 = _228.fa_layers_a.x;\n    float _794 = _228.fa_layers_a.y;\n    float _797 = _228.fa_layers_a.z;\n    float _796 = _228.fa_layers_b.w;\n    float _799 = _228.fa_layers_c.x;\n    if (_228.fa_layers_c.z > 0.5)\n    {\n        if (mod(_228.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _793 *= _399.y;\n            _794 *= _399.z;\n            _796 *= _387.w;\n        }\n        if (_228.fa_layers_c.z > 1.5)\n        {\n            _797 *= mrt.x;\n            _799 *= mrt.w;\n        }\n    }\n    return Surface{ _260.xyz, _260.w, _788, fast::clamp(_228.fa_pbr.x * _355.z, 0.0, 1.0), fast::clamp(_228.fa_pbr.y * _355.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_228.fa_maps.y * (_399.x - 1.0)), _228.fa_emissive.xyz + (_228.fa_model_emissive.xyz * _431), _793, _794, _228.fa_layers_b.xyz, _796, _797, _228.fa_layers_a.w, _799, _228.fa_layers_c.y, _228.fa_layers_d.xyz, _228.fa_tr_a.x, _228.fa_tr_a.y, _228.fa_tr_b.xyz, _228.fa_tr_a.z, _228.fa_layers_e.x, _228.fa_layers_e.y, _228.fa_layers_e.z, _228.fa_layers_f.xyz, _228.fa_layers_e.w, _811 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _228 [[buffer(1)]], constant fa_material& _638 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler mask_smp [[sampler(2)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    float3 _659 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _659 = -_659;\n    }\n    bool _598 = _228.fa_stereo_px.x > 0.0;\n    bool _608;\n    if (_598)\n    {\n        _608 = gl_FragCoord.x >= _228.fa_stereo_px.x;\n    }\n    else\n    {\n        _608 = _598;\n    }\n    float4 _609;\n    if (_608)\n    {\n        _609 = _228.fa_camera_pos_r;\n    }\n    else\n    {\n        _609 = _228.fa_camera_pos;\n    }\n    float3 _622 = fast::normalize(_609.xyz - in.fa_world_pos);\n    SurfaceInput param = SurfaceInput{ in.fa_world_pos, _659, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _622, short(gl_FrontFacing) };\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _659, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _622, short(gl_FrontFacing) };\n    Surface param_2 = fa_standard_surface(param, fa_tex, fa_smp, _228, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_1, param_2, mask, mask_smp);\n    if (param_2.alpha < _638.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _257)\n{\n    int _261 = int(_257.fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    int _271 = fa_morph_header(fa_anim_header, _257);\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _290)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + int(gl_VertexIndex)) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(fast::max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _192)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _192 [[buffer(0)]], constant fa_skin& _257 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _192);\n    float3 _625 = _580.world_pos;\n    out.fa_world_pos = _625;\n    out.fa_world_normal = _580.world_normal;\n    out.fa_world_tangent = _580.world_tangent;\n    out.fa_uv = _580.uv;\n    out.fa_vertex_color = _580.color;\n    out.gl_Position = _192.fa_light_vp * float4(_625, 1.0);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _268)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_268.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _282 = int(_268.fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = as_type<float>(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            float4 _415 = float4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _181)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _181 [[buffer(0)]], constant fa_skin& _268 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _268);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _543;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _181);\n    float3 _611 = _566.world_pos;\n    out.fa_world_pos = _611;\n    out.fa_world_normal = _566.world_normal;\n    out.fa_world_tangent = _566.world_tangent;\n    out.fa_uv = _566.uv;\n    out.fa_vertex_color = _566.color;\n    out.gl_Position = _181.fa_light_vp * float4(_611, 1.0);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_294.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _308 = int(_294.fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = as_type<float>(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            float4 _441 = float4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _294)\n{\n    int _520 = int(_294.fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _530 = fa_morph_header(fa_anim_header, _294);\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _549)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + int(gl_VertexIndex)) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(fast::max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _207)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _207 [[buffer(0)]], constant fa_skin& _294 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _294);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _810;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _207);\n    float3 _894 = _849.world_pos;\n    out.fa_world_pos = _894;\n    out.fa_world_normal = _849.world_normal;\n    out.fa_world_tangent = _849.world_tangent;\n    out.fa_uv = _849.uv;\n    out.fa_vertex_color = _849.color;\n    out.gl_Position = _207.fa_light_vp * float4(_894, 1.0);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
