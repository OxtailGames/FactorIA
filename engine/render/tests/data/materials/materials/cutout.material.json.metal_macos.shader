{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "0f567010bf1eee8f2b26a8cc121ea7781e4cc99581d4f792f4e3a0a3ddcd7bc1",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _6938 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763)\n{\n    float2 _10229;\n    if (_763.fa_retro_b.z > 0.5)\n    {\n        _10229 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10229 = uv;\n    }\n    return _10229;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1892 = _763.fa_cl_info.x < 0.0;\n    bool _1899;\n    if (!_1892)\n    {\n        _1899 = _763.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1899 = _1892;\n    }\n    bool _1907;\n    if (!_1899)\n    {\n        _1907 = _763.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1907 = _1899;\n    }\n    bool _1914;\n    if (!_1907)\n    {\n        _1914 = _763.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1914 = _1907;\n    }\n    bool _1921;\n    if (!_1914)\n    {\n        _1921 = _763.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1921 = _1914;\n    }\n    if (_1921)\n    {\n        return float4(0.0);\n    }\n    float4 _1931 = float4(world_pos, 1.0);\n    float _1937 = dot(_763.fa_cl_vpw, _1931);\n    if (!(_1937 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1959 = float2(dot(_763.fa_cl_vpx, _1931), dot(_763.fa_cl_vpy, _1931)) / float2(_1937);\n    int _1963 = int(_763.fa_cl_grid.x);\n    int _1967 = int(_763.fa_cl_grid.y);\n    int param = (int(_763.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_763.fa_cl_fwd.xyz, world_pos) + _763.fa_cl_fwd.w, _763.fa_cl_grid.w) / _763.fa_cl_grid.w) * _763.fa_cl_grid.z)), 0, int(_763.fa_cl_info.y) - 1) * _1967) + clamp(int(floor(((_1959.y * 0.5) + 0.5) * _763.fa_cl_grid.y)), 0, _1967 - 1)) * _1963)) + clamp(int(floor(((_1959.x * 0.5) + 0.5) * _763.fa_cl_grid.x)), 0, _1963 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2043 = fa_cluster_texel(param, _763, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2043.x), int(_2043.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8917 = dot(_763.fa_ct_fwd.xyz, world_pos) + _763.fa_ct_fwd.w;\n    float _8920 = fwidth(_8917);\n    bool _8923 = _763.fa_ct_b.y > 0.5;\n    bool _8930;\n    if (!_8923)\n    {\n        _8930 = _763.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8930 = _8923;\n    }\n    if (_8930)\n    {\n        fa_rt_slope = fast::min(1.5 * _8920, 0.100000001490116119384765625 * _8917);\n    }\n    fa_cl_ndir = int(_763.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8945 = fa_cluster_lookup(param, _763, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8945.x;\n    fa_cl_local = _8945.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _10213 = fa_linear_to_srgb(param);\n        c = _10213;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _10221 = fa_srgb_to_linear(param_1);\n            c = _10221;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _687;\n    if (bool(i.front_facing))\n    {\n        _687 = i.world_normal;\n    }\n    else\n    {\n        _687 = -i.world_normal;\n    }\n    float3 _711 = fast::normalize(i.world_tangent.xyz - (_687 * dot(_687, i.world_tangent.xyz)));\n    float3 _738 = fast::normalize(((_711 * m.x) + ((cross(_687, _711) * i.world_tangent.w) * m.y)) + (_687 * m.z));\n    float3 _741;\n    if (bool(i.front_facing))\n    {\n        _741 = _738;\n    }\n    else\n    {\n        _741 = -_738;\n    }\n    return _741;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _763, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_763.fa_env_horizon.w));\n    float param = _763.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10375 = fa_tex_fix(param_2, param_3);\n    float4 _13932 = base_t;\n    _13932.x = _10375.x;\n    _13932.y = _10375.y;\n    _13932.z = _10375.z;\n    base_t = _13932;\n    float4 _10389 = (_13932 * _763.fa_base_color) * i.vertex_color;\n    float3 _13596 = i.world_normal;\n    float2 _13619 = float2(0.0);\n    if (_763.fa_maps.z > 0.5)\n    {\n        float param_4 = _763.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_763.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10424 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10424 * 2.0) - float3(1.0);\n        bool _10431 = _763.fa_layers_f.w > 0.5;\n        bool _10438;\n        if (_10431)\n        {\n            _10438 = _763.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10438 = _10431;\n        }\n        if (_10438)\n        {\n            _13619 = m.xy;\n        }\n        else\n        {\n            float3 _10447 = m;\n            float2 _10449 = _10447.xy * _763.fa_maps.x;\n            float3 _13940 = _10447;\n            _13940.x = _10449.x;\n            _13940.y = _10449.y;\n            m = _13940;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13940;\n            _13596 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_763.fa_env_horizon.w));\n    float param_10 = _763.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10479 = fa_tex_fix(param_12, param_13);\n    float4 _13943 = mrt;\n    _13943.x = _10479.x;\n    _13943.y = _10479.y;\n    _13943.z = _10479.z;\n    mrt = _13943;\n    float4 _10509 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_763.fa_env_horizon.w));\n    float param_14 = _763.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10509.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10520 = fa_tex_fix(param_16, param_17);\n    float param_18 = _763.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_763.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10552 = fa_tex_fix(param_20, param_21);\n    float _13601 = _763.fa_layers_a.x;\n    float _13602 = _763.fa_layers_a.y;\n    float _13605 = _763.fa_layers_a.z;\n    float _13604 = _763.fa_layers_b.w;\n    float _13607 = _763.fa_layers_c.x;\n    if (_763.fa_layers_c.z > 0.5)\n    {\n        if (mod(_763.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13601 *= _10520.y;\n            _13602 *= _10520.z;\n            _13604 *= _10509.w;\n        }\n        if (_763.fa_layers_c.z > 1.5)\n        {\n            _13605 *= mrt.x;\n            _13607 *= mrt.w;\n        }\n    }\n    return Surface{ _10389.xyz, _10389.w, _13596, fast::clamp(_763.fa_pbr.x * _10479.z, 0.0, 1.0), fast::clamp(_763.fa_pbr.y * _10479.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_763.fa_maps.y * (_10520.x - 1.0)), _763.fa_emissive.xyz + (_763.fa_model_emissive.xyz * _10552), _13601, _13602, _763.fa_layers_b.xyz, _13604, _13605, _763.fa_layers_a.w, _13607, _763.fa_layers_c.y, _763.fa_layers_d.xyz, _763.fa_tr_a.x, _763.fa_tr_a.y, _763.fa_tr_b.xyz, _763.fa_tr_a.z, _763.fa_layers_e.x, _763.fa_layers_e.y, _763.fa_layers_e.z, _763.fa_layers_f.xyz, _763.fa_layers_e.w, _13619 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2123 = rect.zw - rect.xy;\n    float2 _2127 = _2123 * atlas;\n    float2 _2131 = ddx * _2127;\n    float2 _2135 = ddy * _2127;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2123)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2131, _2131), dot(_2135, _2135)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2168 = _763.fa_counts.y < 0.5;\n    bool _2175;\n    if (!_2168)\n    {\n        _2175 = _763.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2175 = _2168;\n    }\n    if (_2175)\n    {\n        return;\n    }\n    float3 _2181 = dfdx(world_pos);\n    float3 _2184 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2188 = fa_cluster_texel(param, _763, fa_light_tex, fa_shadow_smp);\n    int _2192 = int(_2188.w);\n    if (_2192 < 1)\n    {\n        return;\n    }\n    int _2202 = int(_763.fa_counts.y + 0.5);\n    int param_1 = _2202;\n    float4 _2206 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2209 = _2206.yz;\n    int _2213 = int(_2206.w);\n    int param_2 = _2202 + 1;\n    float4 _2218 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2219 = _2218.x;\n    int _2225 = int(_763.fa_counts.w + 0.5) - 1;\n    int _2229 = int(_2188.z);\n    float3 _2494;\n    for (int k = 0; k < _2192; k++)\n    {\n        int _2242 = _2229 + k;\n        int param_3 = _2213 + (_2242 >> 2);\n        int _2259 = (_2202 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2242 & 3]) * 7);\n        int param_4 = _2259 + 6;\n        float4 _2264 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2264.w + 0.5) >> _2225) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2259;\n        float4 _2279 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2259 + 1;\n        float4 _2284 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2259 + 2;\n        float4 _2289 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2292 = _2279.xyz;\n        float _2297 = dot(_2292, world_pos) + _2279.w;\n        float3 _2299 = _2284.xyz;\n        float _2304 = dot(_2299, world_pos) + _2284.w;\n        float3 _2306 = _2289.xyz;\n        float _2311 = dot(_2306, world_pos) + _2289.w;\n        bool _2316 = abs(_2297) > 0.5;\n        bool _2324;\n        if (!_2316)\n        {\n            _2324 = abs(_2304) > 0.5;\n        }\n        else\n        {\n            _2324 = _2316;\n        }\n        bool _2332;\n        if (!_2324)\n        {\n            _2332 = abs(_2311) > 0.5;\n        }\n        else\n        {\n            _2332 = _2324;\n        }\n        if (_2332)\n        {\n            continue;\n        }\n        float _2347 = fast::clamp(dot(geo_normal, fast::normalize(_2306)) * _2264.z, 0.0, 1.0);\n        if (_2347 <= 0.0)\n        {\n            continue;\n        }\n        float _2367 = (fast::clamp((0.5 - abs(_2311)) * 10.0, 0.0, 1.0) * _2347) * _2264.x;\n        float2 _2375 = float2(_2297 + 0.5, 0.5 - _2304);\n        float2 _2385 = float2(dot(_2292, _2181), dot(_2299, _2181));\n        float2 _2395 = float2(dot(_2292, _2184), dot(_2299, _2184));\n        int param_8 = _2259 + 5;\n        float4 _2400 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2259 + 3;\n        float4 _2405 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2259 + 4;\n        float4 _2410 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2400.xyz;\n        bool _2420 = _2405.z > _2405.x;\n        if (_2420)\n        {\n            float4 param_11 = _2405;\n            float2 param_12 = _2375;\n            float2 param_13 = _2209;\n            float2 param_14 = _2385;\n            float2 param_15 = _2395;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2219 > 0.5) && (_2219 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2446 = fa_dc_to_linear(param_16);\n                float4 _13697 = tx;\n                _13697.x = _2446.x;\n                _13697.y = _2446.y;\n                _13697.z = _2446.z;\n                tx = _13697;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2367 * tex_a) * _2400.w, 0.0, 1.0)));\n        if (_2410.z > _2410.x)\n        {\n            float4 param_17 = _2410;\n            float2 param_18 = _2375;\n            float2 param_19 = _2209;\n            float2 param_20 = _2385;\n            float2 param_21 = _2395;\n            float4 _2490 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2219 > 1.5)\n            {\n                float3 param_22 = _2490.xyz;\n                float3 _2500 = fa_dc_to_srgb(param_22);\n                _2494 = _2500;\n            }\n            else\n            {\n                _2494 = _2490.xyz;\n            }\n            float3 _2509 = (_2494 * 2.0) - float3(1.0);\n            float2 _2514 = _2509.xy * _2264.y;\n            float3 _2536 = (fast::normalize(_2292) * _2514.x) + (fast::normalize(_2299) * _2514.y);\n            float3 _2539 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2539, fast::normalize((_2539 * fast::max(_2509.z, 0.0500000007450580596923828125)) + (_2536 - (_2539 * dot(_2539, _2536)))), float3(fast::clamp(_2367 * (_2420 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10881 = ix < org.x;\n    bool _10890;\n    if (!_10881)\n    {\n        _10890 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10890 = _10881;\n    }\n    bool _10898;\n    if (!_10890)\n    {\n        _10898 = iz < org.y;\n    }\n    else\n    {\n        _10898 = _10890;\n    }\n    bool _10907;\n    if (!_10898)\n    {\n        _10907 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10907 = _10898;\n    }\n    if (_10907)\n    {\n        return 0.0;\n    }\n    int _10917 = ((ix & 31) * 32) + (iz & 31);\n    int _10922 = base + (_10917 >> 2);\n    float4 _10933 = fa_light_tex.read(uint2(int2(_10922 & 1023, _10922 >> 10)), 0);\n    int _10936 = _10917 & 3;\n    float _10940;\n    if (_10936 == 0)\n    {\n        _10940 = _10933.x;\n    }\n    else\n    {\n        float _10948;\n        if (_10936 == 1)\n        {\n            _10948 = _10933.y;\n        }\n        else\n        {\n            float _10956;\n            if (_10936 == 2)\n            {\n                _10956 = _10933.z;\n            }\n            else\n            {\n                _10956 = _10933.w;\n            }\n            _10948 = _10956;\n        }\n        _10940 = _10948;\n    }\n    return float(y < (_10940 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_763.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10986 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10991 = _10986.xz - float2(0.5);\n    float2 _10994 = floor(_10991);\n    float2 _10998 = _10991 - _10994;\n    int _11002 = int(_10994.x);\n    int _11006 = int(_10994.y);\n    int _11010 = int(_763.fa_weather3.x);\n    int2 _11018 = int2(int(_763.fa_weather3.y), int(_763.fa_weather3.z));\n    int param = _11002;\n    int param_1 = _11006;\n    float _11026 = _10986.y;\n    float param_2 = _11026;\n    int param_3 = _11010;\n    int2 param_4 = _11018;\n    int _11034 = _11002 + 1;\n    int param_5 = _11034;\n    int param_6 = _11006;\n    float param_7 = _11026;\n    int param_8 = _11010;\n    int2 param_9 = _11018;\n    int _11048 = _11006 + 1;\n    int param_10 = _11002;\n    int param_11 = _11048;\n    float param_12 = _11026;\n    int param_13 = _11010;\n    int2 param_14 = _11018;\n    int param_15 = _11034;\n    int param_16 = _11048;\n    float param_17 = _11026;\n    int param_18 = _11010;\n    int2 param_19 = _11018;\n    float _11078 = _10998.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _11078), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _11078), _10998.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _763)\n{\n    return _763.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10668 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10678 = _10668 + float3(dot(_10668, _10668.yzx + float3(33.3300018310546875)));\n    return fract((_10678.x + _10678.y) * _10678.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10692 = floor(p);\n    float2 _10695 = fract(p);\n    float2 _10703 = (_10695 * _10695) * (float2(3.0) - (_10695 * 2.0));\n    float2 _10708 = mod(_10692, float2(period));\n    float2 _10715 = mod(_10692 + float2(1.0), float2(period));\n    float2 param = _10708;\n    float2 param_1 = float2(_10715.x, _10708.y);\n    float _10727 = _10703.x;\n    float2 param_2 = float2(_10708.x, _10715.y);\n    float2 param_3 = _10715;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10727), mix(fa_hash21(param_2), fa_hash21(param_3), _10727), _10703.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _763)\n{\n    float _10770 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10770 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10778 = xz * 3.0;\n    float2 _10784 = mod(floor(_10778), float2(3840.0));\n    float2 param = _10784 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10802 = fract(_10778) - float2(0.5);\n    float2 param_1 = _10784 + float2(3.0);\n    float2 param_2 = _10784 + float2(29.0);\n    float2 _10820 = _10802 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10784 + float2(17.0);\n    float _10832 = fract((_763.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10835 = length(_10820);\n    float _10840 = _10835 - (_10832 * 0.3499999940395355224609375);\n    return (_10820 / float2(fast::max(_10835, 9.9999997473787516355514526367188e-05))) * ((sin(_10840 * 70.0) * (((1.0 - _10832) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10840)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10802.x), abs(_10802.y))))) * _10770);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _11094 = fast::clamp(_763.fa_weather.x, 0.0, 1.0);\n    float wet = _11094;\n    float _11098 = fast::clamp(_763.fa_weather.y, 0.0, 1.0);\n    float snow = _11098;\n    float _11102 = fast::clamp(_763.fa_weather.w, 0.0, 1.0);\n    float pud = _11102;\n    if (((_11094 <= 0.0) && (_11098 <= 0.0)) && (_11102 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11120 = 1.0 - fa_shelter(param, _763, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _11122 = wet;\n    float _11123 = _11122 * _11120;\n    wet = _11123;\n    float _11125 = snow;\n    float _11126 = _11125 * _11120;\n    snow = _11126;\n    float _11128 = pud;\n    float _11129 = _11128 * _11120;\n    pud = _11129;\n    if (((_11123 <= 0.0) && (_11126 <= 0.0)) && (_11129 <= 0.0))\n    {\n        return;\n    }\n    float3 _11144 = s.normal;\n    float _11148 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_11144).y);\n    float _11151 = s.metallic;\n    float _11153 = 1.0 - fast::clamp(_11151, 0.0, 1.0);\n    float _11157 = 1.0 - _11148;\n    float _11158 = wet * _11157;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11158) * _11153));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _11158);\n    float _11181 = (0.300000011920928955078125 * _11158) * _11153;\n    if (_11181 > s.clearcoat)\n    {\n        s.clearcoat = _11181;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11194;\n    if (pud > 0.0)\n    {\n        _11194 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11194 = 0.0;\n    }\n    if (_11194 > 0.0)\n    {\n        float2 _11212 = fa_world_pos.xz + fa_weather_origin(_763);\n        float2 param_1 = _11212 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_11212 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11245 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11194) * _11157;\n        if (_11245 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_11245));\n            float _11260 = fast::clamp(_763.fa_weather2.x, 0.0, 1.0);\n            if (_11260 > 0.0)\n            {\n                float2 param_5 = _11212;\n                float param_6 = _11260;\n                float param_7 = fa_footprint;\n                float2 _11272 = fa_ripples(param_5, param_6, param_7, _763);\n                n += (float3(_11272.x, 0.0, _11272.y) * _11245);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11245));\n            s.metallic *= (1.0 - _11245);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11245);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11245);\n            s.clearcoat = fast::max(s.clearcoat, _11245);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_763.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_11148 * 0.949999988079071044921875));\n    s.metallic *= _11157;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11148);\n    s.clearcoat *= _11157;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _10167)\n{\n    if (alpha < _10167.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763)\n{\n    float _769;\n    if (gl_FragCoord.x >= _763.fa_stereo_px.x)\n    {\n        _769 = _763.fa_stereo_px.x;\n    }\n    else\n    {\n        _769 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_769, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763)\n{\n    if (_763.fa_gi.w != 0.0)\n    {\n        float _797 = fa_dither_noise(gl_FragCoord, _763);\n        bool _800;\n        if (_763.fa_gi.w > 0.0)\n        {\n            _800 = _797 >= _763.fa_gi.w;\n        }\n        else\n        {\n            _800 = _797 < (-_763.fa_gi.w);\n        }\n        if (_800)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6864 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6872 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6875 = int(_6864);\n    int _6878 = int(_6872);\n    float _6888 = _6872 - float(_6878);\n    int _6942 = (_6875 * 9) + _6878;\n    int _6962 = ((_6875 + 1) * 9) + _6878;\n    return mix(mix(_6938[_6942], _6938[_6942 + 1], _6888), mix(_6938[_6962], _6938[_6962 + 1], _6888), _6864 - float(_6875));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13505 = false;\n    float _13506 = 1.0;\n    float _13507 = 1.0;\n    float _13508 = 1.0;\n    float _13509 = 0.0;\n    float _13510 = 0.0;\n    float _13511 = 0.0;\n    float _13512 = 0.0;\n    float _13514 = 1.0;\n    bool _13515 = false;\n    float3 _13516 = float3(0.0);\n    float _13517 = 1.0;\n    float _13518 = 1.0;\n    float _13519 = 1.0;\n    float _13520 = 0.0;\n    float _13521 = 0.0;\n    float3 _13522 = float3(1.0, 0.0, 0.0);\n    float3 _13523 = float3(0.0, 0.0, 1.0);\n    float _13524 = 1.0;\n    float _13525 = 1.0;\n    bool _13526 = false;\n    float _13527 = 0.0;\n    float3 _13528 = float3(1.0, 0.0, 0.0);\n    float _13529 = 0.0;\n    float _13530 = 0.0;\n    float3 _13531 = float3(1.0);\n    float _13532 = 0.0;\n    float _7021 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7025 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7030 = (_7021 != 1.0) || (_7025 != 1.5);\n    bool _7038;\n    if (!_7030)\n    {\n        _7038 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7038 = _7030;\n    }\n    if (_7038)\n    {\n        float _7046 = (_7025 - 1.0) / (_7025 + 1.0);\n        f0 = mix(fast::min(float3(_7046 * _7046) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7021, s.albedo, float3(metallic));\n        _13506 = mix(_7021, 1.0, metallic);\n        _13505 = true;\n    }\n    float _7073 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7073 > 0.0)\n    {\n        float _7081 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13509 = _7073;\n        _13510 = _7081;\n        float _7088 = _7081 * _7081;\n        _13511 = _7088;\n        _13512 = _7088 * _7088;\n        float _7100 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13514 = _7100;\n        _13507 = 1.0 - (_7073 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7100, 0.0, 1.0), 5.0))));\n        _13505 = true;\n    }\n    float3 _7119 = fast::max(s.sheen_color, float3(0.0));\n    float _7128 = fast::max(_7119.x, fast::max(_7119.y, _7119.z));\n    if (_7128 > 0.0)\n    {\n        float _7136 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13515 = true;\n        _13516 = _7119;\n        _13517 = _7136;\n        _13518 = _7136 * _7136;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7136;\n        float _7153 = fa_sheen_albedo(param, param_1);\n        _13520 = _7153;\n        _13519 = 1.0 - fast::min(_7128 * _7153, 1.0);\n        _13505 = true;\n    }\n    _13508 = _13507 * _13519;\n    float _7172 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7172 != 0.0)\n    {\n        float3 _7187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7187;\n        if (dot(_7187, _7187) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7203 = t;\n        float3 _7204 = fast::normalize(_7203);\n        t = _7204;\n        float3 _7229 = fast::normalize((_7204 * cos(s.anisotropy_rotation)) + ((cross(n, _7204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13522 = _7229;\n        _13523 = cross(n, _7229);\n        float _7239 = roughness * roughness;\n        float _7245 = mix(_7239, 1.0, _7172 * _7172);\n        bool _7247 = _7172 > 0.0;\n        _13524 = _7247 ? _7245 : _7239;\n        _13525 = _7247 ? _7239 : _7245;\n        _13521 = _7172;\n        _13505 = true;\n    }\n    float _7264 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7264 > 0.0)\n    {\n        float3 _7279 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7279;\n        if (dot(_7279, _7279) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7294 = t_1;\n        float3 _7295 = fast::normalize(_7294);\n        t_1 = _7295;\n        float3 _7304 = cross(n, _7295) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13528 = fast::normalize((t_1 * s.hair_flow.x) + (_7304 * s.hair_flow.y));\n        }\n        else\n        {\n            _13528 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7304 * sin(s.anisotropy_rotation)));\n        }\n        _13526 = true;\n        _13527 = _7264;\n        _13529 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13530 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13531 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13532 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7264;\n        _13505 = true;\n    }\n    return FaLayers{ short(_13505), _13506, _13507, _13508, _13509, _13510, _13511, _13512, i.world_normal, _13514, short(_13515), _13516, _13517, _13518, _13519, _13520, _13521, _13522, _13523, _13524, _13525, short(_13526), _13527, _13528, _13529, _13530, _13531, _13532 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _763, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_763.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6024 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6024;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _763)\n{\n    return 1.0 + (3.0 * fast::clamp(_763.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _763, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6676 = (1.0 - _763.fa_rpa_tile.w) - _763.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6681 = _763.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6676 > 0.0005000000237487256526947021484375)\n    {\n        if (_6681)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _763.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _763, fa_env_smp, fa_probe_atlas) * _6676;\n            }\n        }\n        else\n        {\n            amb = _763.fa_ambient.xyz * _6676;\n        }\n    }\n    bool _6731 = _763.fa_rpa_tile.w > 0.0;\n    if (_6731)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _763.fa_rpa_tile.xy;\n            float param_4 = _763.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _763, fa_env_smp, fa_probe_atlas) * _763.fa_rpa_tile.w);\n        }\n    }\n    bool _6762 = _763.fa_rpb_tile.w > 0.0;\n    if (_6762)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _763.fa_rpb_tile.xy;\n            float param_7 = _763.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _763, fa_env_smp, fa_probe_atlas) * _763.fa_rpb_tile.w);\n        }\n    }\n    if ((_6681 || _6731) || _6762)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_763);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6044 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6047 = _6044.x;\n    float _6049 = _6044.z;\n    float2 e = float2(_6047, _6049);\n    if (_6044.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6049)) * ((_6047 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6047)) * ((_6049 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _11360 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _11365 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _11370 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _11375 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _11378 = _11375.z < 0.5;\n    bool _11386;\n    if (!_11378)\n    {\n        _11386 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _11386 = _11378;\n    }\n    if (_11386)\n    {\n        return float3(0.0);\n    }\n    float _11393 = fast::max(_11360.w, 9.9999997473787516355514526367188e-05);\n    float3 _11396 = _11365.xyz;\n    float3 _11400 = _11360.xyz;\n    float3 _11404 = (fa_world_pos - _11400) / float3(_11393);\n    float3 _11413 = fast::min(_11404 + float3(0.5), (_11396 - float3(0.5)) - _11404);\n    float _11422 = fast::min(_11413.x, fast::min(_11413.y, _11413.z));\n    if (!(_11422 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11437 = _11396 - float3(1.0);\n    float3 _11438 = fast::clamp(_11404, float3(0.0), _11437);\n    float3 _11446 = fast::min(floor(_11438), fast::max(_11396 - float3(2.0), float3(0.0)));\n    float3 _11450 = _11438 - _11446;\n    float3 _11461 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11393));\n    int _11466 = int(_11370.y + 0.5);\n    float _11471 = 0.3257350027561187744140625 * n.y;\n    float _11475 = 0.3257350027561187744140625 * n.z;\n    float _11479 = 0.3257350027561187744140625 * n.x;\n    float _11486 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11493 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11502 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11509 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11522 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11529 = 8 + int(_11375.w);\n    float _11556;\n    float _11569;\n    float _11583;\n    for (int k = 0; k < _11529; k++)\n    {\n        float _11542 = float(k & 1);\n        float _11546 = float((k >> 1) & 1);\n        float _11550 = float((k >> 2) & 1);\n        if (_11542 > 0.5)\n        {\n            _11556 = _11450.x;\n        }\n        else\n        {\n            _11556 = 1.0 - _11450.x;\n        }\n        if (_11546 > 0.5)\n        {\n            _11569 = _11450.y;\n        }\n        else\n        {\n            _11569 = 1.0 - _11450.y;\n        }\n        if (_11550 > 0.5)\n        {\n            _11583 = _11450.z;\n        }\n        else\n        {\n            _11583 = 1.0 - _11450.z;\n        }\n        float _11593 = (_11556 * _11569) * _11583;\n        if (!(_11593 > 0.0))\n        {\n            continue;\n        }\n        float3 _11606 = fast::min(_11446 + float3(_11542, _11546, _11550), _11437);\n        int _11626 = int(((_11370.x + _11606.x) + (_11365.x * (_11606.y + (_11365.y * _11606.z)))) + 0.5);\n        float2 _11640 = float2(float(_11626 % _11466) * 10.0, 1024.0 + (float(_11626 / _11466) * 11.0));\n        float2 param_4 = _11640 + float2(9.5, 10.5);\n        float4 _11648 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11651 = _11648.y < 0.5;\n        bool _11660;\n        if (!_11651)\n        {\n            _11660 = _11648.x > _11375.y;\n        }\n        else\n        {\n            _11660 = _11651;\n        }\n        if (_11660)\n        {\n            continue;\n        }\n        float3 _11672 = _11461 - (_11400 + (_11606 * _11393));\n        float _11675 = length(_11672);\n        float3 _11681 = _11672 / float3(fast::max(_11675, 9.9999997473787516355514526367188e-05));\n        float _11691 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11681, n) + 1.0) * 0.5);\n        float w = _11593 * (_11691 * _11691);\n        float3 param_5 = _11681;\n        float2 param_6 = (_11640 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11710 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11717 = _11675 / fast::max(_11370.z, 9.9999997473787516355514526367188e-05);\n        float _11720 = _11710.x;\n        if (_11717 > _11720)\n        {\n            float _11733 = fast::max(_11710.y - (_11720 * _11720), 0.0);\n            float _11738 = _11717 - _11720;\n            float _11747 = _11733 / fast::max(_11733 + (_11738 * _11738), 9.9999999600419720025001879548654e-13);\n            w *= ((_11747 * _11747) * _11747);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11640 + float2(0.5, 10.5);\n        float2 param_8 = _11640 + float2(1.5, 10.5);\n        float2 param_9 = _11640 + float2(2.5, 10.5);\n        float2 param_10 = _11640 + float2(3.5, 10.5);\n        float2 param_11 = _11640 + float2(4.5, 10.5);\n        float2 param_12 = _11640 + float2(5.5, 10.5);\n        float2 param_13 = _11640 + float2(6.5, 10.5);\n        float2 param_14 = _11640 + float2(7.5, 10.5);\n        float2 param_15 = _11640 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11471)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11475)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11479)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11486)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11493)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11502)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11509)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11522)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11422 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11870;\n    if (_763.fa_gi.z > 0.5)\n    {\n        _11870 = _11375.x;\n    }\n    else\n    {\n        _11870 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_11370.w * _11870);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _11891 = _763.fa_stereo_px.x > 0.0;\n    bool _11899;\n    if (_11891)\n    {\n        _11899 = gl_FragCoord.x >= _763.fa_stereo_px.x;\n    }\n    else\n    {\n        _11899 = _11891;\n    }\n    float4 _11900;\n    if (_11899)\n    {\n        _11900 = _763.fa_camera_pos_r;\n    }\n    else\n    {\n        _11900 = _763.fa_camera_pos;\n    }\n    float3 _11912 = fast::normalize(_11900.xyz - fa_world_pos);\n    int _11917 = int(_763.fa_gi.x + 0.5);\n    int _11922 = int(_763.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11922) && (k < 8); k++)\n    {\n        int param = _11917 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11912;\n        float3 _11947 = fa_gi_grid(param, param_1, param_2, param_3, _763, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11952 = param_3 * left;\n        acc += (_11947 * _11952);\n        left -= _11952;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_763.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11981 = fa_gi_light(param, param_1, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _11981;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _763, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_763.fa_gi_px.x > 0.5)\n    {\n        float4 _12022 = float4(fa_world_pos, 1.0);\n        float2 _12041 = float2(dot(_763.fa_ct_vpx, _12022), dot(_763.fa_ct_vpy, _12022)) / float2(fast::max(dot(_763.fa_ct_vpw, _12022), 9.9999997473787516355514526367188e-05));\n        float _12050;\n        if (_763.fa_ct_a.y > 0.5)\n        {\n            _12050 = (_12041.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12050 = 0.5 - (_12041.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_12041.x * 0.5) + 0.5, _12050) * _763.fa_ct_a.zw), int2(0), int2(_763.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_763.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _763.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _763, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_763.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_763.fa_cl_info.x) + int(_763.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _763, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _763)\n{\n    return li * ((_763.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8850;\n    if (fa_lm.z > 0.5)\n    {\n        _8850 = 0.0;\n    }\n    else\n    {\n        _8850 = 1.0 - fast::clamp(_763.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8863 = _763.fa_gi_px.y > 0.5;\n    if ((_8850 >= 1.0) && (!_8863))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _763) + 3;\n    float4 _8878 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8893;\n    if (_8863)\n    {\n        _8893 = (int(_8878.y + 0.5) & (int(_763.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8893 = _8863;\n    }\n    if (_8893)\n    {\n        return 0.0;\n    }\n    bool _8898 = _8850 < 1.0;\n    bool _8904;\n    if (_8898)\n    {\n        _8904 = _8878.w > 0.5;\n    }\n    else\n    {\n        _8904 = _8898;\n    }\n    return _8904 ? _8850 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _763) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _763) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _763);\n    float3 _9166 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _9172;\n    if (fa_light_type(param_2, _763, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _9172 = fast::normalize(_9166);\n    }\n    else\n    {\n        _9172 = fast::normalize(_9166 - world_pos);\n    }\n    float3 _9187;\n    if (dot(gn, _9172) < 0.0)\n    {\n        _9187 = -gn;\n    }\n    else\n    {\n        _9187 = gn;\n    }\n    return _9187;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1124 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1137 = (c - (ru * hx)) - p;\n        float3 _1143 = ru * (2.0 * hx);\n        float _1149 = fast::max(dot(_1143, _1143), 9.9999999392252902907785028219223e-09);\n        float _1153 = dot(_1137, _1143);\n        float t = fast::clamp((-_1153) / _1149, 0.0, 1.0);\n        if (_1124)\n        {\n            float _1168 = dot(r, _1143);\n            float _1174 = _1149 - (_1168 * _1168);\n            if (abs(_1174) > (9.9999997473787516355514526367188e-06 * _1149))\n            {\n                t = fast::clamp(((dot(r, _1137) * _1168) - _1153) / _1174, 0.0, 1.0);\n            }\n        }\n        return (p + _1137) + (_1143 * t);\n    }\n    float3 q = p;\n    float _1206 = dot(r, axis);\n    bool _1214;\n    if (_1124)\n    {\n        _1214 = abs(_1206) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1214 = _1124;\n    }\n    if (_1214)\n    {\n        float _1224 = dot(c - p, axis) / _1206;\n        if (_1224 > 0.0)\n        {\n            q = p + (r * _1224);\n        }\n    }\n    float3 _1237 = q - c;\n    float2 xy = float2(dot(_1237, ru), dot(_1237, uu));\n    if (shape > 0.5)\n    {\n        float _1252 = length(xy);\n        if (_1252 > hx)\n        {\n            xy *= (hx / _1252);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _817 = abs(d);\n    float _819 = _817.x;\n    float _821 = _817.y;\n    bool _822 = _819 >= _821;\n    bool _830;\n    if (_822)\n    {\n        _830 = _819 >= _817.z;\n    }\n    else\n    {\n        _830 = _822;\n    }\n    int _831;\n    if (_830)\n    {\n        _831 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _844;\n        if (_821 >= _817.z)\n        {\n            _844 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _844 = (d.z > 0.0) ? 4 : 5;\n        }\n        _831 = _844;\n    }\n    return _831;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1043 = dot(d, right);\n    float _1047 = dot(d, up);\n    float _1058;\n    if (((_1043 * _1043) + (_1047 * _1047)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1058 = precise::atan2(_1047, _1043) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1058 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1058 - floor(_1058)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1290 = fa_light_base(param, _763);\n    bool _1294 = _763.fa_ambient.w > 4.5;\n    int param_1 = _1290;\n    float4 _1298 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1290 + 1;\n    float4 _1303 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1306 = _1303.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1316 = _1294 && (_1306 > 2.5);\n    fa_light_is_area = _1316;\n    bool _1318 = _1306 < 0.5;\n    float3 l;\n    if (_1318)\n    {\n        l = fast::normalize(_1298.xyz);\n        if (_1294)\n        {\n            int param_3 = _1290 + 6;\n            float4 _1332 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1332.z > 0.5)\n            {\n                int param_4 = _1290 + 4;\n                float4 _1342 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1290 + 5;\n                float4 _1347 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1332.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1342.xyz) * _1342.w, (-dot(world_pos, _1347.xyz)) * _1347.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1377 = _1298.xyz;\n        float3 _1379 = _1377 - world_pos;\n        float3 to_light = _1379;\n        float _1382 = length(_1379);\n        float reach = _1382;\n        bool front = true;\n        if (_1316)\n        {\n            int param_8 = _1290 + 7;\n            reach = fast::max(_1382 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1290 + 4;\n            float4 _1406 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1290 + 5;\n            float4 _1411 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1290 + 6;\n            float4 _1416 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1417 = _1416.w;\n            int param_12 = _1290 + 2;\n            float3 _1424 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1426 = _1417 > 1.5;\n            bool _1434;\n            if (!_1426)\n            {\n                _1434 = dot(_1424, to_light) < 0.0;\n            }\n            else\n            {\n                _1434 = _1426;\n            }\n            front = _1434;\n            float3 r = float3(0.0);\n            bool _1440 = _763.fa_stereo_px.x > 0.0;\n            bool _1448;\n            if (_1440)\n            {\n                _1448 = gl_FragCoord.x >= _763.fa_stereo_px.x;\n            }\n            else\n            {\n                _1448 = _1440;\n            }\n            float4 _1449;\n            if (_1448)\n            {\n                _1449 = _763.fa_camera_pos_r;\n            }\n            else\n            {\n                _1449 = _763.fa_camera_pos;\n            }\n            float3 _1462 = _1449.xyz - world_pos;\n            bool _1466 = dot(n, n) > 0.5;\n            bool _1474;\n            if (_1466)\n            {\n                _1474 = dot(_1462, _1462) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1474 = _1466;\n            }\n            if (_1474)\n            {\n                r = reflect(-fast::normalize(_1462), fast::normalize(n));\n            }\n            float3 param_13 = _1377;\n            float3 param_14 = _1424;\n            float3 param_15 = _1406.xyz;\n            float3 param_16 = _1411.xyz;\n            float param_17 = _1406.w;\n            float param_18 = _1411.w;\n            float param_19 = _1417;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1510 = length(to_light);\n        dist = _1510;\n        l = to_light / float3(fast::max(_1510, 9.9999997473787516355514526367188e-05));\n        float _1524 = reach / fast::max(_1298.w, 0.001000000047497451305389404296875);\n        float _1530 = fast::clamp(1.0 - (_1524 * _1524), 0.0, 1.0);\n        float _1532;\n        if (front)\n        {\n            _1532 = _1530 * _1530;\n        }\n        else\n        {\n            _1532 = 0.0;\n        }\n        atten = _1532;\n        bool _1543 = _1306 < 2.5;\n        if ((_1306 > 1.5) && _1543)\n        {\n            int param_22 = _1290 + 2;\n            float4 _1551 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1561 = _1551.w;\n            int param_23 = _1290 + 3;\n            float4 _1566 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1567 = _1566.x;\n            float cos_inner = _1567;\n            if (_1567 > 1.5)\n            {\n                cos_inner = mix(_1561, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1561, cos_inner, dot(-l, fast::normalize(_1551.xyz)));\n        }\n        if (_1294 && (_1306 < 1.5))\n        {\n            int param_24 = _1290 + 6;\n            float4 _1591 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1591.z > 0.5)\n            {\n                float3 _1599 = -to_light;\n                int param_25 = _1290 + 4;\n                int param_26 = _1290 + 5;\n                float3 _1613 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1617 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1626 = float3(dot(_1599, _1613), dot(_1599, _1617), dot(_1599, cross(_1613, _1617)));\n                float3 param_27 = _1626;\n                int _1630 = fa_cube_face(param_27);\n                int param_28 = _1630;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1657 = float2(dot(_1626, cross(param_29, param_30)), dot(_1626, param_30)) / float2(fast::max(dot(_1626, param_29), 9.9999997473787516355514526367188e-05));\n                int _1661 = _1630 / 3;\n                float2 param_31 = _1591.xy + (float2(float(_1630 - (_1661 * 3)), float(_1661)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1657.x), 0.5 - (0.5 * _1657.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1290 + 7;\n            float4 _1691 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1691.z > 0.5)\n            {\n                int param_34 = _1290 + 2;\n                int param_35 = _1290 + 4;\n                int param_36 = _1290 + 5;\n                float2 param_37 = _1691.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1294 && _1543)\n            {\n                int param_42 = _1290 + 6;\n                float4 _1738 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1290 + 7;\n                float4 _1743 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1746 = _1738.z > 0.5;\n                bool _1753;\n                if (!_1746)\n                {\n                    _1753 = _1743.z > 0.5;\n                }\n                else\n                {\n                    _1753 = _1746;\n                }\n                if (_1753)\n                {\n                    int param_44 = _1290 + 2;\n                    float4 _1760 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1764 = fast::normalize(_1760.xyz);\n                    int param_45 = _1290 + 4;\n                    float4 _1769 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1290 + 5;\n                    float4 _1774 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1746)\n                    {\n                        float3 _1782 = -to_light;\n                        float _1789 = _1760.w;\n                        float _1805 = 0.5 / fast::max(dot(_1782, _1764) * (sqrt(fast::max(1.0 - (_1789 * _1789), 0.0)) / fast::max(_1789, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1738.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1782, _1769.xyz) * _1805), 0.5 - (dot(_1782, _1774.xyz) * _1805));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1743.z > 0.5)\n                    {\n                        float2 param_49 = _1743.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1764;\n                        float3 param_52 = _1769.xyz;\n                        float3 param_53 = _1774.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13493 = _1303.xyz * atten;\n    if (_1294)\n    {\n        _13493 *= fa_light_tint;\n    }\n    int _1874;\n    if (_1318)\n    {\n        _1874 = 0;\n    }\n    else\n    {\n        _1874 = ((_1306 > 1.5) && (_1306 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13493, atten, 1.0, dist, _1874 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2626)\n{\n    float _2614;\n    if (i == 0)\n    {\n        _2614 = _2626.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2632;\n        if (i == 1)\n        {\n            _2632 = _2626.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2640;\n            if (i == 2)\n            {\n                _2640 = _2626.fa_shadow_split.z;\n            }\n            else\n            {\n                _2640 = _2626.fa_shadow_split.w;\n            }\n            _2632 = _2640;\n        }\n        _2614 = _2632;\n    }\n    return _2614;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626)\n{\n    int param = (int(_2626.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3082 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2626);\n    int _3085 = entry & 3;\n    float _3088;\n    if (_3085 == 0)\n    {\n        _3088 = _3082.x;\n    }\n    else\n    {\n        float _3096;\n        if (_3085 == 1)\n        {\n            _3096 = _3082.y;\n        }\n        else\n        {\n            float _3104;\n            if (_3085 == 2)\n            {\n                _3104 = _3082.z;\n            }\n            else\n            {\n                _3104 = _3082.w;\n            }\n            _3096 = _3104;\n        }\n        _3088 = _3096;\n    }\n    return _3088;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2626)\n{\n    float _3131 = 0.125 * exp2(float(level0));\n    float _3137 = exp2(float(got - level0));\n    float _3160 = _3131 * _3137;\n    return float4(_2626.fa_vsm_win[got].xy + (floor((page + floor(((_2626.fa_vsm_win[level0].xy - _2626.fa_vsm_win[got].xy) / float2(_3131)) + float2(0.5))) / float2(_3137)) * _3160), _3160, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626)\n{\n    float _3179 = 0.125 * exp2(float(level0));\n    float2 _3188 = floor((at - _2626.fa_vsm_win[level0].xy) / float2(_3179));\n    float _3190 = _3188.x;\n    bool _3191 = _3190 < 0.0;\n    bool _3198;\n    if (!_3191)\n    {\n        _3198 = _3188.y < 0.0;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    bool _3205;\n    if (!_3198)\n    {\n        _3205 = _3190 >= 64.0;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    bool _3212;\n    if (!_3205)\n    {\n        _3212 = _3188.y >= 64.0;\n    }\n    else\n    {\n        _3212 = _3205;\n    }\n    if (_3212)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3228 = (int2(_2626.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3188)) & int2(63);\n    int param = level0;\n    int param_1 = (_3228.y * 64) + _3228.x;\n    float _3240 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2626);\n    if (_3240 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3252 = (int(_3240 + 0.5) >> 14) & 15;\n    if (_3252 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3252;\n        float2 param_4 = _3188;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2626).xyz, _3240);\n    }\n    return float4(_2626.fa_vsm_win[level0].xy + (_3188 * _3179), _3179, _3240);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2626)\n{\n    int _3289 = int(found.w + 0.5);\n    int _3297 = (_3289 & 16383) - 1;\n    int _3303 = int(_2626.fa_vsm_az.w + 0.5);\n    float _3307 = found.z * 0.0078125;\n    float _3312;\n    if (_2626.fa_shadow_bias.y > 0.0)\n    {\n        _3312 = _2626.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3312 = found.z * 0.01171875;\n    }\n    float _3325 = _3312 * b.z;\n    int _3351 = _3297 / _3303;\n    float2 _3362 = float2(float(_3297 - (_3351 * _3303)), float(_3351)) * 136.0;\n    uv = ((_3362 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3325)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2626.fa_vsm_atlas.xy;\n    rect = float4((_3362 + float2(0.5)) / _2626.fa_vsm_atlas.xy, (_3362 + float2(135.5)) / _2626.fa_vsm_atlas.xy);\n    float _3396 = fast::max(_2626.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3401;\n    if (_2626.fa_shadow_bias.x > 0.0)\n    {\n        _3401 = _2626.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3401 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3325)) - _2626.fa_vsm_ax.w) * _2626.fa_vsm_ay.w, 0.0, 1.0) - ((_3401 * (1.0 + (0.5 * b.w))) / _3396), _3307, _3396, ((_3307 * fast::min(b.w, 3.0)) * 0.5) / _3396);\n    fa_vsm_fresh = float(_3289 >> 18);\n    return (_3289 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2626)\n{\n    float _2929 = fast::max(_2626.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2934 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2940 = sqrt(1.0 - (_2934 * _2934));\n    float _2948 = fast::min(_2940 / fast::max(_2934, 0.20000000298023223876953125), 4.0);\n    float _2953;\n    if (_2626.fa_shadow_bias.y > 0.0)\n    {\n        _2953 = _2626.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2953 = 1.5 * _2626.fa_shadow_info[ci].x;\n    }\n    float4 _2978 = _2626.fa_shadow_mat[ci] * float4(world + (n * (_2953 * _2940)), 1.0);\n    rect = _2626.fa_shadow_rect[ci];\n    uv = _2978.xy;\n    z = float4(0.0);\n    float _2986 = _2978.x;\n    bool _2989 = _2986 < rect.x;\n    bool _2998;\n    if (!_2989)\n    {\n        _2998 = _2986 > rect.z;\n    }\n    else\n    {\n        _2998 = _2989;\n    }\n    bool _3007;\n    if (!_2998)\n    {\n        _3007 = _2978.y < rect.y;\n    }\n    else\n    {\n        _3007 = _2998;\n    }\n    bool _3016;\n    if (!_3007)\n    {\n        _3016 = _2978.y > rect.w;\n    }\n    else\n    {\n        _3016 = _3007;\n    }\n    bool _3023;\n    if (!_3016)\n    {\n        _3023 = _2978.z > 1.0;\n    }\n    else\n    {\n        _3023 = _3016;\n    }\n    if (_3023)\n    {\n        return false;\n    }\n    float _3032;\n    if (_2626.fa_shadow_bias.x > 0.0)\n    {\n        _3032 = _2626.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3032 = 1.5 * _2626.fa_shadow_info[ci].x;\n    }\n    z = float4(_2978.z - ((_3032 * (1.0 + (0.5 * _2948))) / _2929), _2626.fa_shadow_info[ci].x, _2929, ((_2626.fa_shadow_info[ci].x * fast::min(_2948, 3.0)) * 0.5) / _2929);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2673 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2677;\n    if (conv.x < 0.5)\n    {\n        _2677 = _2673;\n    }\n    else\n    {\n        _2677 = (conv.y * conv.z) / (conv.z - (_2673 * (conv.z - conv.y)));\n    }\n    return _2677;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763)\n{\n    float _2578;\n    if (gl_FragCoord.x >= _763.fa_stereo_px.x)\n    {\n        _2578 = _763.fa_stereo_px.x;\n    }\n    else\n    {\n        _2578 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2578, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, sampler fa_shadow_smp, constant fa_shadows& _2626, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2723 = fa_shadow_noise(gl_FragCoord, _763) * 6.283185482025146484375;\n    float2 _2729 = float2(cos(_2723), sin(_2723));\n    float2 dir = _2729;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2738;\n        if (k < 0.0)\n        {\n            _2738 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2738 = k;\n        }\n        float _2760 = fast::clamp((_2738 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2778 = sqrt((float(i) + 0.5) * 0.0625) * _2760;\n            float2 param_3 = uv + (dir * (_2626.fa_shadow_bias.zw * _2778));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2792 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2792 < (zr - (_2778 * plane)))\n            {\n                sum += _2792;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2820 = sum / cnt;\n        float _2830;\n        if (k < 0.0)\n        {\n            _2830 = (-k) / fast::max(_2820, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2830 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2820, 0.0) * unit) * _2830) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2729;\n    }\n    float lit = 0.0;\n    int _2864 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2864; i_1++)\n    {\n        float _2883 = sqrt((float(i_1) + 0.5) / float(_2864)) * radius;\n        float2 param_7 = uv + (dir * (_2626.fa_shadow_bias.zw * _2883));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2883 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2864);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626, texture2d<float> fa_shadow_tex)\n{\n    if (_763.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4385 = int(_2626.fa_shadow_cfg.x + 0.5);\n    if (_4385 < 1)\n    {\n        return 1.0;\n    }\n    bool _4394 = _2626.fa_shadow_lcfg.y > 0.5;\n    float _4404 = dot(world - _2626.fa_shadow_eye.xyz, _2626.fa_shadow_fwd.xyz);\n    float _4407;\n    if (_4394)\n    {\n        _4407 = _2626.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4385 - 1;\n        _4407 = fa_shadow_split_at(param, _2626);\n    }\n    if (_4404 > _4407)\n    {\n        return 1.0;\n    }\n    int _4429 = int(_2626.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4394)\n    {\n        int _4446 = int(_2626.fa_vsm_sel.w + 0.5);\n        float _4461 = log2(fast::max(((_2626.fa_vsm_sel.x * _4404) + _2626.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2626.fa_vsm_sel.z;\n        int _4466 = clamp(int(floor(_4461)), 0, _4446);\n        own = _4466;\n        if (((_2626.fa_shadow_cfg.y > 0.0) && (_4461 > 0.0)) && (_4466 < _4446))\n        {\n            t = fast::clamp((fract(_4461) - (1.0 - _2626.fa_shadow_cfg.y)) / _2626.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4491 = (_4429 == 2) && (own < _4446);\n        wide = _4491;\n        int _4493;\n        if (_4491)\n        {\n            _4493 = min((own + 2), _4446);\n        }\n        else\n        {\n            _4493 = own;\n        }\n        m = _4493;\n        end = _4446 + 1;\n        tries = _4446 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4509 = _4385 > 1;\n        bool _4516;\n        if (_4509)\n        {\n            _4516 = _4404 > _2626.fa_shadow_split.x;\n        }\n        else\n        {\n            _4516 = _4509;\n        }\n        if (_4516)\n        {\n            m = 1;\n        }\n        bool _4520 = _4385 > 2;\n        bool _4527;\n        if (_4520)\n        {\n            _4527 = _4404 > _2626.fa_shadow_split.y;\n        }\n        else\n        {\n            _4527 = _4520;\n        }\n        if (_4527)\n        {\n            m = 2;\n        }\n        bool _4531 = _4385 > 3;\n        bool _4538;\n        if (_4531)\n        {\n            _4538 = _4404 > _2626.fa_shadow_split.z;\n        }\n        else\n        {\n            _4538 = _4531;\n        }\n        if (_4538)\n        {\n            m = 3;\n        }\n        int _4542 = min(_4385, 4);\n        end = _4542;\n        tries = _4542;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4394)\n    {\n        pa = float4(dot(world, _2626.fa_vsm_ax.xyz), dot(world, _2626.fa_vsm_ay.xyz), dot(n, _2626.fa_vsm_ax.xyz), dot(n, _2626.fa_vsm_ay.xyz));\n        float _4578 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4584 = sqrt(1.0 - (_4578 * _4578));\n        pb = float4(dot(world, _2626.fa_vsm_az.xyz), dot(n, _2626.fa_vsm_az.xyz), _4584, fast::min(_4584 / fast::max(_4578, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4677;\n    int _4748;\n    float _4776;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4394)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4631 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2626);\n            float _4633 = _4631.w;\n            bool _4634 = _4633 >= 0.0;\n            has = _4634;\n            none = (_4633 > (-1.5)) && (!_4634);\n            if (_4634)\n            {\n                float4 param_3 = _4631;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4654 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2626);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4654;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4670 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2626);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4670;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4677 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4677 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4429;\n            float param_25 = _2626.fa_shadow_cfg.w;\n            float param_26 = _4677;\n            float _4719 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _763, fa_shadow_smp, _2626, fa_shadow_tex);\n            v = _4719;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4748 = end;\n            }\n            else\n            {\n                _4748 = m + 1;\n            }\n            m = _4748;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4394)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2626.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4776 = fa_shadow_split_at(param_27, _2626);\n                }\n                else\n                {\n                    _4776 = _2626.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4795 = _2626.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2626) - _4776, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4404 - (fa_shadow_split_at(param_29, _2626) - _4795)) / _4795, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4394)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4394)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4844 = fast::max(_2626.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2626.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4404 - (_2626.fa_shadow_split.x - _4844)) / _4844, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4865;\n        if ((found + 1) < _4385)\n        {\n            _4865 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4865 = 1.0;\n        }\n        s = mix(s, _4865, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5039 = _763.fa_ct_b.y > 0.5;\n    bool _5045;\n    if (_5039)\n    {\n        _5045 = _763.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5045 = _5039;\n    }\n    if (_5045)\n    {\n        float _5059 = dot(_763.fa_ct_fwd.xyz, fa_world_pos) + _763.fa_ct_fwd.w;\n        float4 _5067 = float4(fa_world_pos, 1.0);\n        float _5073 = dot(_763.fa_ct_vpw, _5067);\n        if (_5073 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5092 = float2(dot(_763.fa_ct_vpx, _5067), dot(_763.fa_ct_vpy, _5067)) / float2(_5073);\n            float _5097 = (_5092.x * 0.5) + 0.5;\n            float _5101;\n            if (_763.fa_ct_a.y > 0.5)\n            {\n                _5101 = (_5092.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5101 = 0.5 - (_5092.y * 0.5);\n            }\n            bool _5117 = _5097 >= 0.0;\n            bool _5123;\n            if (_5117)\n            {\n                _5123 = _5097 < 1.0;\n            }\n            else\n            {\n                _5123 = _5117;\n            }\n            bool _5129;\n            if (_5123)\n            {\n                _5129 = _5101 >= 0.0;\n            }\n            else\n            {\n                _5129 = _5123;\n            }\n            bool _5135;\n            if (_5129)\n            {\n                _5135 = _5101 < 1.0;\n            }\n            else\n            {\n                _5135 = _5129;\n            }\n            if (_5135)\n            {\n                float4 _5159 = fa_screen_tex.read(uint2(clamp(int2(float2(_5097, _5101) * _763.fa_ct_a.zw), int2(0), int2(_763.fa_ct_a.zw) - int2(1))), 0);\n                bool _5162 = _5159.w > 0.5;\n                bool _5178;\n                if (_5162)\n                {\n                    _5178 = abs(_5059 - _5159.x) <= (((0.00200000009499490261077880859375 * _5059) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5178 = _5162;\n                }\n                if (_5178)\n                {\n                    rt_hit = true;\n                    rt_vis = _5159.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5187 = _763.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5187)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5200 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, _2626, fa_shadow_tex);\n        sun = _5200;\n    }\n    if (rt_hit)\n    {\n        float _5205;\n        if (_5187)\n        {\n            _5205 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5205 = rt_vis;\n        }\n        return _5205;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5223 = clamp(p, int2(0), size - int2(1));\n    float4 _5230 = fa_screen_tex.read(uint2(_5223), 0);\n    bool _5233 = _5230.w > 0.5;\n    bool _5243;\n    if (_5233)\n    {\n        _5243 = abs(d - _5230.x) <= tol;\n    }\n    else\n    {\n        _5243 = _5233;\n    }\n    if (_5243)\n    {\n        best = fast::min(best, mod(floor(_5230.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5223;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3460 = int(face.y + 0.5);\n    int _3471 = 32 >> _3460;\n    int _3474 = 32 >> ((want < _3460) ? _3460 : want);\n    int n = _3474;\n    float2 _3486 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3498 = int2(fast::clamp(floor(_3486 * float(_3474)), float2(0.0), float2(float(_3474 - 1))));\n    int2 page = _3498;\n    int _3516 = (((((_3471 * _3471) - (_3474 * _3474)) * 4) / 3) + (_3498.y * _3474)) + _3498.x;\n    int param = int(face.x + 0.5) + (_3516 >> 2);\n    float4 _3526 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3529 = _3516 & 3;\n    float _3533;\n    if (_3529 == 0)\n    {\n        _3533 = _3526.x;\n    }\n    else\n    {\n        float _3541;\n        if (_3529 == 1)\n        {\n            _3541 = _3526.y;\n        }\n        else\n        {\n            float _3549;\n            if (_3529 == 2)\n            {\n                _3549 = _3526.z;\n            }\n            else\n            {\n                _3549 = _3526.w;\n            }\n            _3541 = _3549;\n        }\n        _3533 = _3541;\n    }\n    if (_3533 < 0.5)\n    {\n        return -1;\n    }\n    int _3568 = int(_3533 + 0.5);\n    int _3572 = (_3568 >> 14) & 15;\n    int _3574 = 32 >> _3572;\n    n = _3574;\n    float _3577 = float(_3574);\n    page = int2(fast::clamp(floor(_3486 * _3577), float2(0.0), float2(float(_3574 - 1))));\n    int _3589 = (_3568 & 16383) - 1;\n    int _3594 = int(_2626.fa_vsm_az.w + 0.5);\n    float _3605 = ((2.0 * face.z) * q.z) / (_3577 * 128.0);\n    float _3610;\n    if (biases.y > 0.0)\n    {\n        _3610 = biases.y;\n    }\n    else\n    {\n        _3610 = 1.5 * _3605;\n    }\n    float3 _3624 = q + (dq * _3610);\n    float _3632 = _3624.z;\n    int _3652 = _3589 / _3594;\n    float2 _3662 = float2(float(_3589 - (_3652 * _3594)), float(_3652)) * 136.0;\n    uv = ((_3662 + float2(4.0)) + fast::clamp(((((_3624.xy / float2((2.0 * face.z) * fast::max(_3632, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2626.fa_vsm_atlas.xy;\n    rect = float4((_3662 + float2(0.5)) / _2626.fa_vsm_atlas.xy, (_3662 + float2(135.5)) / _2626.fa_vsm_atlas.xy);\n    float _3692;\n    if (biases.x > 0.0)\n    {\n        _3692 = biases.x;\n    }\n    else\n    {\n        _3692 = 1.5 * _3605;\n    }\n    z = float4(_3632 - (_3692 * (1.0 + (0.5 * biases.z))), _3605, (_3605 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3568 >> 18);\n    return _3572;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626, texture2d<float> fa_shadow_tex)\n{\n    bool _3726 = _763.fa_pbr.z < 0.5;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = _2626.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        return 1.0;\n    }\n    int param = (int(_2626.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3746 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3747 = _3746.x;\n    if (_3747 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3756 = int(_3747 + 0.5);\n    int param_1 = _3756;\n    float4 _3760 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3756 + 1;\n    float4 _3765 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3768 = _3760.y;\n    if (_3768 > 0.0)\n    {\n        float _3785 = 1.0 - smoothstep(0.75 * _3768, _3768, length(world - _2626.fa_shadow_eye.xyz));\n        fade = _3785;\n        if (_3785 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3793 = _3760.x;\n    bool _3794 = _3793 > 2.5;\n    int face = 0;\n    bool _3798 = _3793 > 3.5;\n    bool _3810;\n    if (!_3798)\n    {\n        bool _3803 = !_3794;\n        bool _3809;\n        if (_3803)\n        {\n            _3809 = _3793 > 1.5;\n        }\n        else\n        {\n            _3809 = _3803;\n        }\n        _3810 = _3809;\n    }\n    else\n    {\n        _3810 = _3798;\n    }\n    if (_3810)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3824 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3830 = sqrt(1.0 - (_3824 * _3824));\n    int _3835 = int(_3760.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3794)\n    {\n        int param_4 = _3756 + 2;\n        float4 _3854 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3756 + 3) + face;\n        float4 _3861 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3861.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3872 = world - lpos;\n        float3 axis;\n        if (_3798)\n        {\n            int param_6 = face;\n            float3 param_7 = _3872;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3830;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3756 + 4;\n            float3 _3902 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3756 + 5;\n            float3 _3908 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3756 + 6;\n            float3 _3914 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3872, _3902), dot(_3872, _3908), dot(_3872, _3914));\n            float3 _3934 = float3(dot(n, _3902), dot(n, _3908), dot(n, _3914));\n            axis = _3934;\n            dq = _3934 * _3830;\n        }\n        planes = _3854.xy;\n        bool _3944 = q.z < _3854.x;\n        bool _3953;\n        if (!_3944)\n        {\n            _3953 = q.z > planes.y;\n        }\n        else\n        {\n            _3953 = _3944;\n        }\n        bool _3966;\n        if (!_3953)\n        {\n            _3966 = abs(q.x) > (_3854.w * q.z);\n        }\n        else\n        {\n            _3966 = _3953;\n        }\n        bool _3979;\n        if (!_3966)\n        {\n            _3979 = abs(q.y) > (_3854.w * q.z);\n        }\n        else\n        {\n            _3979 = _3966;\n        }\n        if (_3979)\n        {\n            return 1.0;\n        }\n        float _3986 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3765.xy, fast::min(sqrt(1.0 - (_3986 * _3986)) / fast::max(abs(dot(n, _3872)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3861.xy, _3854.w, 0.0);\n        int _4059 = clamp(int(floor(log2(fast::max(fast::max((_2626.fa_vsm_sel.x * dot(world - _2626.fa_shadow_eye.xyz, _2626.fa_shadow_fwd.xyz)) + _2626.fa_vsm_sel.y, 0.0) / fast::max(_3854.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3765.z)), int(_3861.z + 0.5), 5);\n        own = _4059;\n        bool _4064 = (_3835 == 2) && (_4059 < 5);\n        wide = _4064;\n        tries = _4064 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4073 = (_3756 + 2) + (face * 6);\n        int param_15 = _4073;\n        int param_16 = _4073 + 1;\n        int param_17 = _4073 + 3;\n        float4 _4087 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4073 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4073 + 5;\n        float4 _4096 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4108 = _4096.x * fast::max(dot(_4087, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4125 = fast::clamp(dot(n, _4087.xyz), -1.0, 1.0);\n        float _4144 = fast::min(sqrt(1.0 - (_4125 * _4125)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4087, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4147 = _3765.y;\n        float _4149;\n        if (_4147 > 0.0)\n        {\n            _4149 = _4147;\n        }\n        else\n        {\n            _4149 = 1.5 * _4108;\n        }\n        float4 _4169 = float4(world + (n * (_4149 * _3830)), 1.0);\n        float _4173 = dot(_4087, _4169);\n        if (_4173 < _4096.y)\n        {\n            return 1.0;\n        }\n        float2 _4190 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4169), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4169)) / float2(_4173);\n        uv = _4190;\n        bool _4195 = _4190.x < rect.x;\n        bool _4204;\n        if (!_4195)\n        {\n            _4204 = uv.x > rect.z;\n        }\n        else\n        {\n            _4204 = _4195;\n        }\n        bool _4213;\n        if (!_4204)\n        {\n            _4213 = uv.y < rect.y;\n        }\n        else\n        {\n            _4213 = _4204;\n        }\n        bool _4222;\n        if (!_4213)\n        {\n            _4222 = uv.y > rect.w;\n        }\n        else\n        {\n            _4222 = _4213;\n        }\n        if (_4222)\n        {\n            return 1.0;\n        }\n        float _4228 = _3765.x;\n        float _4230;\n        if (_4228 > 0.0)\n        {\n            _4230 = _4228;\n        }\n        else\n        {\n            _4230 = 1.5 * _4108;\n        }\n        z = float4(_4173 - (_4230 * (1.0 + (0.5 * _4144))), _4108, (_4108 * fast::min(_4144, 3.0)) * 0.5, 0.0);\n        planes = _4096.yz;\n    }\n    float s = -1.0;\n    int _4270;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4302;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3794)\n        {\n            if (wide)\n            {\n                _4270 = min((own + 2), 5);\n            }\n            else\n            {\n                _4270 = own;\n            }\n            int param_20 = _4270;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4291 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2626);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4291;\n            if (_4291 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4302 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4302 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3835;\n        float param_37 = _3760.w;\n        float param_38 = _4302;\n        float _4345 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _763, fa_shadow_smp, _2626, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4345 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4345;\n        if (_3794)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4365;\n    if (s < 0.0)\n    {\n        _4365 = 1.0;\n    }\n    else\n    {\n        _4365 = mix(1.0, s, fade);\n    }\n    return _4365;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5607 = _763.fa_ct_b.w > 0.5;\n    bool _5613;\n    if (_5607)\n    {\n        _5613 = _763.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5613 = _5607;\n    }\n    bool _5619;\n    if (_5613)\n    {\n        _5619 = _2626.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5619 = _5613;\n    }\n    if (_5619)\n    {\n        int param = (int(_2626.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5631 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5632 = _5631.z;\n        if (_5632 > 0.5)\n        {\n            traced = true;\n            float _5645 = dot(_763.fa_ct_fwd.xyz, world) + _763.fa_ct_fwd.w;\n            float _5651 = ((0.00200000009499490261077880859375 * _5645) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5657 = float4(world, 1.0);\n            float _5662 = dot(_763.fa_ct_vpw, _5657);\n            if (_5662 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5679 = float2(dot(_763.fa_ct_vpx, _5657), dot(_763.fa_ct_vpy, _5657)) / float2(_5662);\n                float _5684 = (_5679.x * 0.5) + 0.5;\n                float _5688;\n                if (_763.fa_ct_a.y > 0.5)\n                {\n                    _5688 = (_5679.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5688 = 0.5 - (_5679.y * 0.5);\n                }\n                bool _5704 = _5684 >= 0.0;\n                bool _5710;\n                if (_5704)\n                {\n                    _5710 = _5684 < 1.0;\n                }\n                else\n                {\n                    _5710 = _5704;\n                }\n                bool _5716;\n                if (_5710)\n                {\n                    _5716 = _5688 >= 0.0;\n                }\n                else\n                {\n                    _5716 = _5710;\n                }\n                bool _5722;\n                if (_5716)\n                {\n                    _5722 = _5688 < 1.0;\n                }\n                else\n                {\n                    _5722 = _5716;\n                }\n                if (_5722)\n                {\n                    int2 _5729 = int2(_763.fa_ct_a.zw);\n                    int2 _5740 = clamp(int2(float2(_5684, _5688) * _763.fa_ct_a.zw), int2(0), _5729 - int2(1));\n                    float _5744;\n                    if (_5632 < 1.5)\n                    {\n                        _5744 = 1.0;\n                    }\n                    else\n                    {\n                        _5744 = (_5632 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5759 = fa_screen_tex.read(uint2(_5740), 0);\n                    bool _5762 = _5759.w > 0.5;\n                    bool _5772;\n                    if (_5762)\n                    {\n                        _5772 = abs(_5645 - _5759.x) <= _5651;\n                    }\n                    else\n                    {\n                        _5772 = _5762;\n                    }\n                    if (_5772)\n                    {\n                        best = mod(floor(_5759.z / _5744), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5740;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5740 + int2(-1);\n                        int2 param_2 = _5729;\n                        float param_3 = _5645;\n                        float param_4 = _5651;\n                        float param_5 = _5744;\n                        float param_6 = best;\n                        float _5797 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5797;\n                        int2 param_7 = _5740 + int2(0, -1);\n                        int2 param_8 = _5729;\n                        float param_9 = _5645;\n                        float param_10 = _5651;\n                        float param_11 = _5744;\n                        float param_12 = _5797;\n                        float _5811 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5811;\n                        int2 param_13 = _5740 + int2(1, -1);\n                        int2 param_14 = _5729;\n                        float param_15 = _5645;\n                        float param_16 = _5651;\n                        float param_17 = _5744;\n                        float param_18 = _5811;\n                        float _5825 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5825;\n                        int2 param_19 = _5740 + int2(-1, 0);\n                        int2 param_20 = _5729;\n                        float param_21 = _5645;\n                        float param_22 = _5651;\n                        float param_23 = _5744;\n                        float param_24 = _5825;\n                        float _5839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5839;\n                        int2 param_25 = _5740 + int2(1, 0);\n                        int2 param_26 = _5729;\n                        float param_27 = _5645;\n                        float param_28 = _5651;\n                        float param_29 = _5744;\n                        float param_30 = _5839;\n                        float _5853 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5853;\n                        int2 param_31 = _5740 + int2(-1, 1);\n                        int2 param_32 = _5729;\n                        float param_33 = _5645;\n                        float param_34 = _5651;\n                        float param_35 = _5744;\n                        float param_36 = _5853;\n                        float _5867 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5867;\n                        int2 param_37 = _5740 + int2(0, 1);\n                        int2 param_38 = _5729;\n                        float param_39 = _5645;\n                        float param_40 = _5651;\n                        float param_41 = _5744;\n                        float param_42 = _5867;\n                        float _5881 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5881;\n                        int2 param_43 = _5740 + int2(1);\n                        int2 param_44 = _5729;\n                        float param_45 = _5645;\n                        float param_46 = _5651;\n                        float param_47 = _5744;\n                        float param_48 = _5881;\n                        float _5895 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5895;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5898 = !traced;\n    bool _5905;\n    if (!_5898)\n    {\n        _5905 = _763.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5905 = _5898;\n    }\n    if (_5905)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5918 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, _2626, fa_shadow_tex);\n        m = _5918;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2626, texture2d<float> fa_screen_tex)\n{\n    bool _8049 = _763.fa_ct_a.x < 0.5;\n    bool _8056;\n    if (!_8049)\n    {\n        _8056 = _2626.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8056 = _8049;\n    }\n    if (_8056)\n    {\n        return 1.0;\n    }\n    int param = (int(_2626.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8069 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _8070 = _8069.y;\n    float len = _8070;\n    if (_8070 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8080 = _763.fa_stereo_px.x > 0.0;\n    bool _8088;\n    if (_8080)\n    {\n        _8088 = gl_FragCoord.x >= _763.fa_stereo_px.x;\n    }\n    else\n    {\n        _8088 = _8080;\n    }\n    float4 _8089;\n    if (_8088)\n    {\n        _8089 = _763.fa_camera_pos_r;\n    }\n    else\n    {\n        _8089 = _763.fa_camera_pos;\n    }\n    float _8100 = length(world - _8089.xyz);\n    float _8109 = 1.0 - smoothstep(0.5 * _763.fa_ct_b.x, _763.fa_ct_b.x, _8100);\n    if (_8109 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8115 = len;\n    float _8118 = fast::min(_8115, 0.89999997615814208984375 * dist);\n    len = _8118;\n    float _8123 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8100);\n    float _8128 = _8123 + (0.5 * _8118);\n    float3 _8134 = world + (gn * _8123);\n    float _8136 = fa_shadow_noise(gl_FragCoord, _763);\n    float occ = 0.0;\n    float _8197;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8151 = (float(k) + _8136) * 0.083333335816860198974609375;\n        float3 _8159 = _8134 + (l * (_8151 * len));\n        float4 _8165 = float4(_8159, 1.0);\n        float _8170 = dot(_763.fa_ct_vpw, _8165);\n        if (_8170 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8188 = float2(dot(_763.fa_ct_vpx, _8165), dot(_763.fa_ct_vpy, _8165)) / float2(_8170);\n        float _8192 = _8188.x * 0.5;\n        float _8193 = _8192 + 0.5;\n        if (_763.fa_ct_a.y > 0.5)\n        {\n            _8197 = (_8188.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8197 = 0.5 - (_8188.y * 0.5);\n        }\n        bool _8213 = _8193 < 0.0;\n        bool _8220;\n        if (!_8213)\n        {\n            _8220 = _8193 >= 1.0;\n        }\n        else\n        {\n            _8220 = _8213;\n        }\n        bool _8227;\n        if (!_8220)\n        {\n            _8227 = _8197 < 0.0;\n        }\n        else\n        {\n            _8227 = _8220;\n        }\n        bool _8234;\n        if (!_8227)\n        {\n            _8234 = _8197 >= 1.0;\n        }\n        else\n        {\n            _8234 = _8227;\n        }\n        if (_8234)\n        {\n            break;\n        }\n        float4 _8258 = fa_screen_tex.read(uint2(clamp(int2(float2(_8193, _8197) * _763.fa_ct_a.zw), int2(0), int2(_763.fa_ct_a.zw) - int2(1))), 0);\n        if (_8258.w < 0.5)\n        {\n            continue;\n        }\n        float _8276 = (dot(_763.fa_ct_fwd.xyz, _8159) + _763.fa_ct_fwd.w) - _8258.x;\n        if ((_8276 > _8123) && (_8276 < _8128))\n        {\n            occ = fast::max(occ, (1.0 - (_8151 * _8151)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8193, 0.5 - _8192), fast::min(_8197, 1.0 - _8197))));\n        }\n    }\n    return 1.0 - (occ * _8109);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _2626, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8971 = fa_baked_keep(param, _763, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8971 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _763, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8997 = fa_light_sample_n(param_2, param_3, param_4, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _13576 = _8997.color;\n    float _13577 = _8997.attenuation;\n    float _13578 = _8997.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9001 = shadow_always || fa_light_is_area;\n    bool _9008;\n    if (!_9001)\n    {\n        _9008 = _2626.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9008 = _9001;\n    }\n    bool _9017;\n    if (!_9008)\n    {\n        _9017 = dot(seen, _8997.direction) > 0.0;\n    }\n    else\n    {\n        _9017 = _9008;\n    }\n    bool _9026;\n    if (!_9017)\n    {\n        _9026 = dot(coat, _8997.direction) > 0.0;\n    }\n    else\n    {\n        _9026 = _9017;\n    }\n    bool _9033;\n    if (_9026)\n    {\n        _9033 = _8997.type == 0;\n    }\n    else\n    {\n        _9033 = _9026;\n    }\n    if (_9033 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8997.direction;\n        float _9044 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, _2626, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13578 = _9044;\n        _13576 = (_13576 * _9044) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9061;\n        if (_9026)\n        {\n            _9061 = _8997.type != 0;\n        }\n        else\n        {\n            _9061 = _9026;\n        }\n        bool _9067;\n        if (_9061)\n        {\n            _9067 = _13577 > 0.0;\n        }\n        else\n        {\n            _9067 = _9061;\n        }\n        if (_9067)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _763);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8997.direction;\n            float _9086 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, _2626, fa_shadow_tex, fa_screen_tex);\n            _13578 = _9086;\n            _13576 = (_13576 * _9086) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9105;\n    if (_9026)\n    {\n        _9105 = _763.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9105 = _9026;\n    }\n    bool _9111;\n    if (_9105)\n    {\n        _9111 = _13577 > 0.0;\n    }\n    else\n    {\n        _9111 = _9105;\n    }\n    if (_9111)\n    {\n        float _9118;\n        if (_8997.type == 0)\n        {\n            _9118 = 1000000000.0;\n        }\n        else\n        {\n            _9118 = _8997._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8997.direction;\n        float param_18 = _9118;\n        float _9136 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, _2626, fa_screen_tex);\n        _13578 *= _9136;\n        _13576 *= _9136;\n    }\n    float _9149 = _13577;\n    float _9150 = _9149 * _8971;\n    _13577 = _9150;\n    float3 _9154 = _13576;\n    float3 _9155 = _9154 * _8971;\n    _13576 = _9155;\n    return LightSample{ _8997.direction, _9155, _9150, _13578, _8997._distance, _8997.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9226 = v - (n * dot(v, n));\n    float3 t = _9226;\n    float _9230 = dot(_9226, _9226);\n    float l2 = _9230;\n    if (_9230 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9240;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9240 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9240 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9240;\n        l2 = dot(_9240, _9240);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9627;\n    if ((j == 0) || (j == 7))\n    {\n        _9627 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9637;\n        if ((j == 3) || (j == 4))\n        {\n            _9637 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9637 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9627 = _9637;\n    }\n    float _9658;\n    if ((j == 1) || (j == 2))\n    {\n        _9658 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9667;\n        if ((j == 5) || (j == 6))\n        {\n            _9667 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9667 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9658 = _9667;\n    }\n    return (pc + (ex * _9627)) + (ey * _9658);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9275 = dot(a, a);\n    float _9279 = dot(b, b);\n    if ((_9275 < 1.0000000195414813782625560981111e-24) || (_9279 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9293 = a * rsqrt(_9275);\n    float3 _9298 = b * rsqrt(_9279);\n    float _9302 = dot(_9293, _9298);\n    float _9305 = abs(_9302);\n    float g = (((((((((((0.0416471660137176513671875 * _9305) - 0.1924748718738555908203125) * _9305) + 0.4179156124591827392578125) * _9305) - 0.616057217121124267578125) * _9305) + 0.777722418308258056640625) * _9305) - 0.999542415142059326171875) * _9305) + 1.570791721343994140625;\n    if (_9302 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9302 * _9302), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9293, _9298) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9362 = a.z > 0.0;\n    bool _9366 = b.z > 0.0;\n    if (_9362 && _9366)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9362 != _9366)\n        {\n            float3 _9401 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9401.z = 0.0;\n            if (_9362)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9401;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9401;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9401;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9401;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9450 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9476 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9502 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9528 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9450;\n    float3 param_1 = _9476;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9476;\n    float3 param_7 = _9502;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9502;\n    float3 param_13 = _9528;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9528;\n    float3 param_19 = _9450;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9696 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9714;\n    for (int k = 0; k < (2 * _9696); k++)\n    {\n        bool _9711 = k >= _9696;\n        if (_9711)\n        {\n            _9714 = k - _9696;\n        }\n        else\n        {\n            _9714 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9696 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9760 = 2 * _9714;\n            int param_4 = _9760 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9760 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9760 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9711));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9808 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9711)\n        {\n            float2 _13909 = sum;\n            _13909.y = _13909.y + _9808;\n            sum = _13909;\n        }\n        else\n        {\n            float2 _13912 = sum;\n            _13912.x = _13912.x + _9808;\n            sum = _13912;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9832 = fa_light_base(param, _763);\n    int param_1 = _9832;\n    int param_2 = _9832 + 1;\n    int param_3 = _9832 + 2;\n    int param_4 = _9832 + 4;\n    float4 _9854 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9832 + 5;\n    float4 _9859 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9832 + 6;\n    float4 _9864 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9865 = _9864.w;\n    float3 _9870 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9872 = _9865 < 1.5;\n    bool _9879;\n    if (_9872)\n    {\n        _9879 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9870) >= 0.0;\n    }\n    else\n    {\n        _9879 = _9872;\n    }\n    if (_9879)\n    {\n        return float3(0.0);\n    }\n    bool _9888 = (_9865 > 0.5) && _9872;\n    float _9892 = _9888 ? 1.0539000034332275390625 : 1.0;\n    float3 _9895 = _9854.xyz;\n    float _9897 = _9854.w;\n    float3 _9903 = _9859.xyz;\n    float _9905 = _9859.w;\n    float3 up = _9903 * (_9905 * _9892);\n    float _9911;\n    if (_9888)\n    {\n        _9911 = (3.1415927410125732421875 * _9897) * _9897;\n    }\n    else\n    {\n        _9911 = (4.0 * _9897) * _9905;\n    }\n    if (_9865 > 1.5)\n    {\n        float3 _9937 = cross(_9895, -_9870);\n        float3 perp = _9937;\n        float _9941 = dot(_9937, _9937);\n        float3 _9944;\n        if (_9941 > 1.0000000133514319600180897396058e-10)\n        {\n            _9944 = perp * rsqrt(_9941);\n        }\n        else\n        {\n            _9944 = _9903;\n        }\n        perp = _9944;\n        up = _9944 * _9905;\n    }\n    float _9965 = fast::max(_9911, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9975 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9975;\n    float3 param_10 = n;\n    float3 param_11 = _9870;\n    float3 param_12 = _9975;\n    float3 param_13 = n;\n    float3 param_14 = _9895 * (_9897 * _9892);\n    float3 param_15 = _9975;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10006 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10006;\n    float2 param_21 = _10006 + float2(64.0, 0.0);\n    float4 _10016 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9865;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10028 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10028.x) + (((f0 * _10016.x) + ((float3(f90) - f0) * _10016.y)) * _10028.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9870, _9870)) + _9965) / _9965) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _763) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7660 = 1.0 / alpha;\n    return ((2.0 + _7660) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7660)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7695 = fast::max(dot(L.nc, l), 0.0);\n    float _7701 = fast::max(dot(L.nc, h), 0.0);\n    float _7710 = ((_7701 * _7701) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7710) * _7710)) * (0.5 / fast::max(mix((2.0 * _7695) * L.coat_ndv, _7695 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7695)) * _7695;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _763, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _10065;\n    if (bool(L.sheen_on))\n    {\n        _10065 = L.sheen_scale;\n    }\n    else\n    {\n        _10065 = 1.0;\n    }\n    float3 result = base * (L.keep * _10065);\n    float3 _10078 = fast::normalize(l + v);\n    int param = li;\n    float3 _10089 = fa_light_rgb(param, _763, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10098 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10078), 0.0);\n        float param_3 = _10098;\n        float param_4 = ndv;\n        result += ((L.sheen * _10089) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10098)) * _10098) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10078;\n        float param_8 = fast::max(dot(v, _10078), 0.0);\n        result += (_10089 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7563 = tdh / at;\n    float _7567 = bdh / ab;\n    float _7579 = ((_7563 * _7563) + (_7567 * _7567)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7579) * _7579);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7763 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7767 = fast::max(_7763 * 0.25, 1.0);\n    float _7789 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7793 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7789) * powr(sqrt(fast::max(1.0 - (_7789 * _7789), 0.0)), _7763)) * (_7763 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7793) * powr(sqrt(fast::max(1.0 - (_7793 * _7793), 0.0)), _7767)) * (_7767 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7840 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7853 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7919 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7919) * _7919);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7840);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7853;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7853 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7840, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7840));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5265 = clamp(p, int2(0), size - int2(1));\n    float4 _5272 = fa_screen_tex.read(uint2(_5265), 0);\n    float _5278 = abs(d - _5272.x);\n    if ((_5272.w > 0.5) && (_5278 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5278;\n        fa_rt_many_px = _5265;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _763, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5295 = float4(world, 1.0);\n    float2 _5314 = float2(dot(_763.fa_ct_vpx, _5295), dot(_763.fa_ct_vpy, _5295)) / float2(fast::max(dot(_763.fa_ct_vpw, _5295), 9.9999997473787516355514526367188e-05));\n    float _5323;\n    if (_763.fa_ct_a.y > 0.5)\n    {\n        _5323 = (_5314.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5323 = 0.5 - (_5314.y * 0.5);\n    }\n    int2 _5341 = int2(_763.fa_ct_a.zw);\n    int2 _5352 = clamp(int2(float2((_5314.x * 0.5) + 0.5, _5323) * _763.fa_ct_a.zw), int2(0), _5341 - int2(1));\n    float _5361 = dot(_763.fa_ct_fwd.xyz, world) + _763.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5352;\n    int2 param_1 = _5341;\n    float param_2 = _5361;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5361)))\n    {\n        int2 param_3 = _5352 + int2(-1, 0);\n        int2 param_4 = _5341;\n        float param_5 = _5361;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _5352 + int2(1, 0);\n        int2 param_7 = _5341;\n        float param_8 = _5361;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _5352 + int2(0, -1);\n        int2 param_10 = _5341;\n        float param_11 = _5361;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _5352 + int2(0, 1);\n        int2 param_13 = _5341;\n        float param_14 = _5361;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _5352 + int2(-1);\n        int2 param_16 = _5341;\n        float param_17 = _5361;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _5352 + int2(1, -1);\n        int2 param_19 = _5341;\n        float param_20 = _5361;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _5352 + int2(-1, 1);\n        int2 param_22 = _5341;\n        float param_23 = _5361;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _5352 + int2(1);\n        int2 param_25 = _5341;\n        float param_26 = _5361;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5352 + int2(-2, 0);\n        int2 param_28 = _5341;\n        float param_29 = _5361;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _5352 + int2(2, 0);\n        int2 param_31 = _5341;\n        float param_32 = _5361;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _5352 + int2(0, -2);\n        int2 param_34 = _5341;\n        float param_35 = _5361;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _5352 + int2(0, 2);\n        int2 param_37 = _5341;\n        float param_38 = _5361;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _5352 + int2(-2);\n        int2 param_40 = _5341;\n        float param_41 = _5361;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _5352 + int2(2, -2);\n        int2 param_43 = _5341;\n        float param_44 = _5361;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _5352 + int2(-2, 2);\n        int2 param_46 = _5341;\n        float param_47 = _5361;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _5352 + int2(2);\n        int2 param_49 = _5341;\n        float param_50 = _5361;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _5352 + int2(-3, 0);\n        int2 param_52 = _5341;\n        float param_53 = _5361;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _5352 + int2(3, 0);\n        int2 param_55 = _5341;\n        float param_56 = _5361;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _5352 + int2(0, -3);\n        int2 param_58 = _5341;\n        float param_59 = _5361;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _5352 + int2(0, 3);\n        int2 param_61 = _5341;\n        float param_62 = _5361;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _5575 = _5341.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _5575, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_5575, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6828 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6831 = _6828.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6831 * _6831, exp2((-9.27999973297119140625) * ndv)) * _6831) + _6828.y)) + _6828.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6263 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6270 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6277 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6283 = dot(bx.xyz, d);\n    float _6287 = dot(by.xyz, d);\n    float _6291 = dot(bz.xyz, d);\n    float _6297;\n    if (_6283 > 9.9999999747524270787835121154785e-07)\n    {\n        _6297 = (1.0 - _6263) / _6283;\n    }\n    else\n    {\n        float _6311;\n        if (_6283 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6311 = ((-1.0) - _6263) / _6283;\n        }\n        else\n        {\n            _6311 = 1000000015047466219876688855040.0;\n        }\n        _6297 = _6311;\n    }\n    float tx = _6297;\n    float _6328;\n    if (_6287 > 9.9999999747524270787835121154785e-07)\n    {\n        _6328 = (1.0 - _6270) / _6287;\n    }\n    else\n    {\n        float _6341;\n        if (_6287 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6341 = ((-1.0) - _6270) / _6287;\n        }\n        else\n        {\n            _6341 = 1000000015047466219876688855040.0;\n        }\n        _6328 = _6341;\n    }\n    float ty = _6328;\n    float _6357;\n    if (_6291 > 9.9999999747524270787835121154785e-07)\n    {\n        _6357 = (1.0 - _6277) / _6291;\n    }\n    else\n    {\n        float _6370;\n        if (_6291 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6370 = ((-1.0) - _6277) / _6291;\n        }\n        else\n        {\n            _6370 = 1000000015047466219876688855040.0;\n        }\n        _6357 = _6370;\n    }\n    float _6382 = tx;\n    float _6385 = (_6382 > 0.0) ? _6382 : 1000000015047466219876688855040.0;\n    tx = _6385;\n    float _6386 = ty;\n    float _6389 = (_6386 > 0.0) ? _6386 : 1000000015047466219876688855040.0;\n    ty = _6389;\n    float _6399 = fast::min(_6385, fast::min(_6389, (_6357 > 0.0) ? _6357 : 1000000015047466219876688855040.0));\n    if (_6399 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6415 = (fa_world_pos + (d * _6399)) - posw.xyz;\n    float3 _6420;\n    if (dot(_6415, _6415) > 1.0000000133514319600180897396058e-10)\n    {\n        _6420 = fast::normalize(_6415);\n    }\n    else\n    {\n        _6420 = d;\n    }\n    return _6420;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6096;\n    if (lv == 0)\n    {\n        _6096 = 0.0;\n    }\n    else\n    {\n        _6096 = res + 2.0;\n    }\n    float _6106;\n    if (lv == 0)\n    {\n        _6106 = 0.0;\n    }\n    else\n    {\n        _6106 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6096, _6106)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6152;\n    if (res > 64.5)\n    {\n        _6152 = 5.0;\n    }\n    else\n    {\n        _6152 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6167 = fast::clamp(rough, 0.0, 1.0) * (_6152 - 1.0);\n    int _6174 = int(fast::min(floor(_6167), _6152 - 2.0));\n    float _6179 = _6167 - float(_6174);\n    float3 param = d;\n    float2 _6183 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6174;\n    float2 param_4 = _6183;\n    float3 _6193 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6179 < 0.00200000009499490261077880859375)\n    {\n        return _6193;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6174 + 1;\n    float2 param_8 = _6183;\n    return mix(_6193, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6179));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _763, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6446 = (1.0 - _763.fa_rpa_tile.w) - _763.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6450 = _6446 > 0.0005000000237487256526947021484375;\n    bool _6456;\n    if (_6450)\n    {\n        _6456 = _763.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6456 = _6450;\n    }\n    if (_6456)\n    {\n        float _6462 = rough * rough;\n        float _6491 = 0.60000002384185791015625 * _6462;\n        outc = mix(mix(_763.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_763.fa_env_horizon.xyz, _763.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6462)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6491, 0.0500000007450580596923828125 + _6491, d.y))), ((_763.fa_env_sky.xyz + _763.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6462 * 0.60000002384185791015625)) * _6446;\n    }\n    float4 _6555;\n    float4 _6576;\n    float4 _6590;\n    float4 _6604;\n    float4 _6618;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _763.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6446;\n        bool _6545;\n        if (_6450)\n        {\n            _6545 = _763.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6545 = _6450;\n        }\n        bool run = _6545;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6555 = _763.fa_rpa_tile;\n            }\n            else\n            {\n                _6555 = _763.fa_rpb_tile;\n            }\n            origin = _6555.xy;\n            res = _6555.z;\n            wgt = _6555.w;\n            run = _6555.w > 0.0;\n            if (t == 1)\n            {\n                _6576 = _763.fa_rpa_pos;\n            }\n            else\n            {\n                _6576 = _763.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6590 = _763.fa_rpa_bx;\n            }\n            else\n            {\n                _6590 = _763.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6604 = _763.fa_rpa_by;\n            }\n            else\n            {\n                _6604 = _763.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6618 = _763.fa_rpa_bz;\n            }\n            else\n            {\n                _6618 = _763.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6576;\n                float4 param_2 = _6590;\n                float4 param_3 = _6604;\n                float4 param_4 = _6618;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_763);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _763, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7383 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7383, _7383) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7383), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7411;\n            if (L.aniso >= 0.0)\n            {\n                _7411 = L.b;\n            }\n            else\n            {\n                _7411 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7411, v), _7411), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7442 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7442.x) + (float3(L.f90) * _7442.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7512 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7512.x) + _7512.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _763, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _763)\n{\n    return fast::max(floor(_763.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _763)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _763).y;\n    }\n    return float2(_763.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _763, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8379 = fa_xm_size(param, _763);\n    int param_1 = k;\n    float2 _8383 = fa_xm_origin(param_1, _763);\n    float2 _8389 = (uv * _8379) - float2(0.5);\n    float2 _8392 = fract(_8389);\n    float2 _8395 = floor(_8389);\n    float2 param_2 = _8379;\n    float2 param_3 = _8383;\n    float2 param_4 = _8395;\n    float2 param_5 = _8379;\n    float2 param_6 = _8383;\n    float2 param_7 = _8395 + float2(1.0, 0.0);\n    float2 param_8 = _8379;\n    float2 param_9 = _8383;\n    float2 param_10 = _8395 + float2(0.0, 1.0);\n    float2 param_11 = _8379;\n    float2 param_12 = _8383;\n    float2 param_13 = _8395 + float2(1.0);\n    float3 _8437 = float3(_8392.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8437), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8437), float3(_8392.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _763, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8456 = fast::max(_763.fa_tr_b.w - 1.0, 0.0);\n    float _8460 = fast::clamp(lod, 0.0, _8456);\n    int _8464 = int(floor(_8460));\n    int param = _8464;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _763, fa_shadow_smp, fa_screen_tex);\n    float _8474 = float(_8464);\n    float _8475 = _8460 - _8474;\n    bool _8477 = _8475 > 0.001000000047497451305389404296875;\n    bool _8484;\n    if (_8477)\n    {\n        _8484 = _8474 < _8456;\n    }\n    else\n    {\n        _8484 = _8477;\n    }\n    if (_8484)\n    {\n        int param_2 = _8464 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _763, fa_shadow_smp, fa_screen_tex), float3(_8475));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _763, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8510 = fa_env_brdf(param, param_1);\n    float3 _8534 = ((float3(1.0) - fast::clamp((f0 * _8510.x) + (float3(f90) * _8510.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8534;\n    float _8540 = fast::max(s.thickness, 0.0);\n    bool _8545 = _8540 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8545)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8540);\n    }\n    bool _8570 = _763.fa_tr_a.w > 1.5;\n    bool _8576;\n    if (_8570)\n    {\n        _8576 = _763.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8576 = _8570;\n    }\n    bool _8583;\n    if (!_8576)\n    {\n        _8583 = _763.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8583 = _8576;\n    }\n    if (_8583)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8598 = float4(fa_world_pos, 1.0);\n    float _8603 = dot(_763.fa_ct_vpw, _8598);\n    float2 uv0 = float2(0.5);\n    if (_8603 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8621 = float2(dot(_763.fa_ct_vpx, _8598), dot(_763.fa_ct_vpy, _8598)) / float2(_8603);\n        float _8629;\n        if (_763.fa_ct_a.y > 0.5)\n        {\n            _8629 = (_8621.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8629 = 0.5 - (_8621.y * 0.5);\n        }\n        uv0 = float2((_8621.x * 0.5) + 0.5, _8629);\n    }\n    if (_763.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8650 = fa_xm_size(param_2, _763);\n        float2 _8658 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8650);\n        if (fa_screen_tex.read(uint2(int2(_8658)), 0).w > 0.5)\n        {\n            int _8678 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8700 = abs(dx) > _8678;\n                    bool _8708;\n                    if (!_8700)\n                    {\n                        _8708 = abs(dy) > _8678;\n                    }\n                    else\n                    {\n                        _8708 = _8700;\n                    }\n                    if (_8708)\n                    {\n                        continue;\n                    }\n                    float4 _8729 = fa_screen_tex.read(uint2(int2(fast::clamp(_8658 + float2(float(dx), float(dy)), float2(0.0), _8650 - float2(1.0)))), 0);\n                    if (_8729.w > 0.5)\n                    {\n                        acc += _8729.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8534 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8545)\n    {\n        float4 _8777 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8540), 1.0);\n        float _8782 = dot(_763.fa_ct_vpw, _8777);\n        uv = float2(0.5);\n        if (_8782 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8799 = float2(dot(_763.fa_ct_vpx, _8777), dot(_763.fa_ct_vpy, _8777)) / float2(_8782);\n            float _8807;\n            if (_763.fa_ct_a.y > 0.5)\n            {\n                _8807 = (_8799.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8807 = 0.5 - (_8799.y * 0.5);\n            }\n            uv = float2((_8799.x * 0.5) + 0.5, _8807);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_763.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _763, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2626)\n{\n    if (_2626.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2626.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4909 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4912;\n            if (_4909 == 0)\n            {\n                _4912 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4920;\n                if (_4909 == 1)\n                {\n                    _4920 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4928;\n                    if (_4909 == 2)\n                    {\n                        _4928 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4936;\n                        if (_4909 == 3)\n                        {\n                            _4936 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4936 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4909 == 4));\n                        }\n                        _4928 = _4936;\n                    }\n                    _4920 = _4928;\n                }\n                _4912 = _4920;\n            }\n            paint = mix(_4912, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4968 = int(_2626.fa_shadow_cfg.x + 0.5);\n    float _4978 = dot(world - _2626.fa_shadow_eye.xyz, _2626.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4981 = _4968 > 0;\n    bool _4990;\n    if (_4981)\n    {\n        int param = _4968 - 1;\n        _4990 = _4978 <= fa_shadow_split_at(param, _2626);\n    }\n    else\n    {\n        _4990 = _4981;\n    }\n    if (_4990)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4994 = _4968 > 1;\n        bool _5001;\n        if (_4994)\n        {\n            _5001 = _4978 > _2626.fa_shadow_split.x;\n        }\n        else\n        {\n            _5001 = _4994;\n        }\n        if (_5001)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5005 = _4968 > 2;\n        bool _5012;\n        if (_5005)\n        {\n            _5012 = _4978 > _2626.fa_shadow_split.y;\n        }\n        else\n        {\n            _5012 = _5005;\n        }\n        if (_5012)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5016 = _4968 > 3;\n        bool _5023;\n        if (_5016)\n        {\n            _5023 = _4978 > _2626.fa_shadow_split.z;\n        }\n        else\n        {\n            _5023 = _5016;\n        }\n        if (_5023)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _10245 = int2(frag) & int2(3);\n    int _10248 = _10245.x;\n    int _10251 = _10245.y;\n    int _10252 = _10251 & 1;\n    int _10265 = _10251 >> 1;\n    return (float((4 * ((2 * ((_10248 & 1) ^ _10252)) + _10252)) + ((2 * ((_10248 >> 1) ^ _10265)) + _10265)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _763)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _10288 = _763.fa_retro.z > 0.5;\n    if (_10288)\n    {\n        float3 param = c;\n        float3 _10293 = fa_linear_to_srgb(param);\n        c = _10293;\n    }\n    float _10298 = exp2(_763.fa_retro.x) - 1.0;\n    float _10303;\n    if (_763.fa_retro.y > 0.5)\n    {\n        float _10313;\n        if (gl_FragCoord.x >= _763.fa_stereo_px.x)\n        {\n            _10313 = _763.fa_stereo_px.x;\n        }\n        else\n        {\n            _10313 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10313, 0.0);\n        _10303 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10303 = 0.5;\n    }\n    c = floor((c * _10298) + float3(_10303)) / float3(_10298);\n    if (_10288)\n    {\n        float3 param_2 = c;\n        float3 _10343 = fa_srgb_to_linear(param_2);\n        c = _10343;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _763 [[buffer(1)]], constant fa_material& _10167 [[buffer(5)]], constant fa_shadows& _2626 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> mask [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _13097 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _13097 = -_13097;\n    }\n    float2 param = in.fa_uv;\n    float2 _12156 = fa_retro_uv(param, gl_FragCoord, _763);\n    bool _12163 = _763.fa_stereo_px.x > 0.0;\n    bool _12171;\n    if (_12163)\n    {\n        _12171 = gl_FragCoord.x >= _763.fa_stereo_px.x;\n    }\n    else\n    {\n        _12171 = _12163;\n    }\n    float4 _12172;\n    if (_12171)\n    {\n        _12172 = _763.fa_camera_pos_r;\n    }\n    else\n    {\n        _12172 = _763.fa_camera_pos;\n    }\n    float3 _12184 = fast::normalize(_12172.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _763, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _13097, in.fa_world_tangent, _12156, in.fa_vertex_color, _12184, short(gl_FrontFacing) };\n    Surface _12192 = fa_standard_surface(param_2, _763, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _13128 = _12192.albedo;\n    float _13129 = _12192.alpha;\n    float3 _13130 = _12192.normal;\n    float _13131 = _12192.metallic;\n    float _13132 = _12192.roughness;\n    float _13133 = _12192.occlusion;\n    float3 _13134 = _12192.emission;\n    float _13135 = _12192.clearcoat;\n    float _13136 = _12192.clearcoat_roughness;\n    float3 _13137 = _12192.sheen_color;\n    float _13138 = _12192.sheen_roughness;\n    float _13139 = _12192.anisotropy;\n    float _13140 = _12192.anisotropy_rotation;\n    float _13141 = _12192.specular;\n    float _13142 = _12192.ior;\n    float3 _13143 = _12192.specular_color;\n    float _13144 = _12192.transmission;\n    float _13145 = _12192.thickness;\n    float3 _13146 = _12192.attenuation_color;\n    float _13147 = _12192.attenuation_distance;\n    float _13148 = _12192.hair;\n    float _13149 = _12192.hair_shift;\n    float _13150 = _12192.hair_secondary_shift;\n    float3 _13151 = _12192.hair_secondary_color;\n    float _13152 = _12192.hair_wrap;\n    float2 _13153 = _12192.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _13097, in.fa_world_tangent, _12156, in.fa_vertex_color, _12184, short(gl_FrontFacing) };\n    Surface param_4 = _12192;\n    surface(param_3, param_4, mask, mask_smp);\n    _13128 = param_4.albedo;\n    _13129 = param_4.alpha;\n    _13130 = param_4.normal;\n    _13131 = param_4.metallic;\n    _13132 = param_4.roughness;\n    _13133 = param_4.occlusion;\n    _13134 = param_4.emission;\n    _13135 = param_4.clearcoat;\n    _13136 = param_4.clearcoat_roughness;\n    _13137 = param_4.sheen_color;\n    _13138 = param_4.sheen_roughness;\n    _13139 = param_4.anisotropy;\n    _13140 = param_4.anisotropy_rotation;\n    _13141 = param_4.specular;\n    _13142 = param_4.ior;\n    _13143 = param_4.specular_color;\n    _13144 = param_4.transmission;\n    _13145 = param_4.thickness;\n    _13146 = param_4.attenuation_color;\n    _13147 = param_4.attenuation_distance;\n    _13148 = param_4.hair;\n    _13149 = param_4.hair_shift;\n    _13150 = param_4.hair_secondary_shift;\n    _13151 = param_4.hair_secondary_color;\n    _13152 = param_4.hair_wrap;\n    _13153 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _13097;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _763, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _13128 = param_7;\n    _13130 = param_8;\n    if (_763.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _13128, _13129, _13130, _13131, _13132, _13133, _13134, _13135, _13136, _13137, _13138, _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153 };\n        float3 param_10 = _13097;\n        fa_apply_weather(param_9, param_10, fa_footprint, _763, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _13128 = param_9.albedo;\n        _13129 = param_9.alpha;\n        _13130 = param_9.normal;\n        _13131 = param_9.metallic;\n        _13132 = param_9.roughness;\n        _13133 = param_9.occlusion;\n        _13134 = param_9.emission;\n        _13135 = param_9.clearcoat;\n        _13136 = param_9.clearcoat_roughness;\n        _13137 = param_9.sheen_color;\n        _13138 = param_9.sheen_roughness;\n        _13139 = param_9.anisotropy;\n        _13140 = param_9.anisotropy_rotation;\n        _13141 = param_9.specular;\n        _13142 = param_9.ior;\n        _13143 = param_9.specular_color;\n        _13144 = param_9.transmission;\n        _13145 = param_9.thickness;\n        _13146 = param_9.attenuation_color;\n        _13147 = param_9.attenuation_distance;\n        _13148 = param_9.hair;\n        _13149 = param_9.hair_shift;\n        _13150 = param_9.hair_secondary_shift;\n        _13151 = param_9.hair_secondary_color;\n        _13152 = param_9.hair_wrap;\n        _13153 = param_9.hair_flow;\n    }\n    float param_11 = _13129;\n    float _12231 = fa_alpha_clip(param_11, _10167);\n    _13129 = _12231;\n    fa_lod_dither(gl_FragCoord, _763);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_763.fa_emissive.w > 0.5)\n    {\n        result = _13128;\n    }\n    else\n    {\n        float3 _12250 = fast::normalize(_13130);\n        float _12257 = fast::clamp(_13131, 0.0, 1.0);\n        float _12261 = fast::clamp(_13132, 0.0500000007450580596923828125, 1.0);\n        float _12265 = _12261 * _12261;\n        float _12269 = _12265 * _12265;\n        float _12274 = fast::max(dot(_12250, _12184), 9.9999997473787516355514526367188e-05);\n        float _12280 = 1.0 - _12257;\n        float _12281 = fast::clamp(_13144, 0.0, 1.0) * _12280;\n        float3 _12290 = (_13128 * _12280) * (1.0 - _12281);\n        float3 _12297 = mix(float3(0.039999999105930328369140625), _13128, float3(_12257));\n        float3 f0 = _12297;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _13097, in.fa_world_tangent, _12156, in.fa_vertex_color, _12184, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _13128, _13129, _13130, _13131, _13132, _13133, _13134, _13135, _13136, _13137, _13138, _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153 };\n        float3 param_14 = _12250;\n        float3 param_15 = _12184;\n        float param_16 = _12257;\n        float param_17 = _12261;\n        float3 param_18 = _12297;\n        FaLayers _12313 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _12250;\n        float3 lit = (fa_indirect_diffuse(param_19, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12290) * _13133;\n        if (_12313.on)\n        {\n            lit *= _12313.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_763.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _12411;\n        float _12482;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_20 = ln;\n            int _12354 = fa_cl_light(param_20, _763, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_21 = _12354;\n            if (fa_baked_keep(param_21, _763, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _12368 = (_763.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _12375;\n            if (_12368)\n            {\n                int param_22 = _12354;\n                _12375 = !fa_light_looped(param_22, _763, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _12375 = _12368;\n            }\n            if (_12375)\n            {\n                continue;\n            }\n            float3 sgn = _13097;\n            bool _12384 = _763.fa_leaf_a.x > 0.0;\n            bool _12391;\n            if (_12384)\n            {\n                int param_23 = _12354;\n                _12391 = fa_light_type(param_23, _763, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _12391 = _12384;\n            }\n            if (_12391)\n            {\n                int param_24 = _12354;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _13097;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26, _763, fa_light_tex, fa_shadow_smp);\n            }\n            bool _12410;\n            if (_12313.on)\n            {\n                _12410 = _12313.coat > 0.0;\n            }\n            else\n            {\n                _12410 = _12313.on;\n            }\n            if (_12410)\n            {\n                _12411 = _12313.nc;\n            }\n            else\n            {\n                _12411 = _12250;\n            }\n            bool _12431;\n            if (!_12384)\n            {\n                _12431 = _12313.on && _12313.hair_on;\n            }\n            else\n            {\n                _12431 = _12384;\n            }\n            int param_27 = _12354;\n            float3 param_28 = in.fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12250;\n            float3 param_31 = _12411;\n            bool param_32 = _12431;\n            LightSample _12446 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, gl_FragCoord, _763, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _2626, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _12453 = dot(_12250, _12446.direction);\n            float _12454 = fast::max(_12453, 0.0);\n            float _12460 = _12446.attenuation * _12446.shadow;\n            float3 _12465 = fast::normalize(_12446.direction + _12184);\n            float _12470 = fast::max(dot(_12250, _12465), 0.0);\n            float _12475 = fast::max(dot(_12184, _12465), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12313.on)\n                {\n                    _12482 = _12313.f90;\n                }\n                else\n                {\n                    _12482 = 1.0;\n                }\n                int param_33 = _12354;\n                float3 param_34 = in.fa_world_pos;\n                float3 param_35 = _12250;\n                float3 param_36 = _12184;\n                float3 param_37 = _12290;\n                float3 param_38 = f0;\n                float param_39 = _12482;\n                float param_40 = _12261;\n                float param_41 = _12274;\n                float param_42 = _12460;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, _763, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_12313.on)\n                {\n                    FaLayers param_43 = _12313;\n                    float3 param_44 = area;\n                    int param_45 = _12354;\n                    float3 param_46 = _12250;\n                    float3 param_47 = _12184;\n                    float3 param_48 = _12446.direction;\n                    float param_49 = _12274;\n                    float param_50 = _12460;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, _763, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_12313.on)\n                {\n                    FaLayers param_51 = _12313;\n                    float3 param_52 = _12290;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12250;\n                    float3 param_55 = _12184;\n                    float3 param_56 = _12446.direction;\n                    float3 param_57 = _12465;\n                    float param_58 = _12454;\n                    float param_59 = _12274;\n                    float param_60 = _12470;\n                    float param_61 = _12475;\n                    float param_62 = _12265;\n                    float param_63 = _12269;\n                    int param_64 = _12354;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64, _763, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12460));\n                }\n                else\n                {\n                    float _12586 = ((_12470 * _12470) * (_12269 - 1.0)) + 1.0;\n                    int param_65 = _12354;\n                    lit += (((_12290 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12475, 5.0))) * (((_12269 / ((3.1415927410125732421875 * _12586) * _12586)) * (0.5 / fast::max(mix((2.0 * _12454) * _12274, _12454 + _12274, _12265), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12454))) * (fa_light_rgb(param_65, _763, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12454 * _12460));\n                }\n            }\n            if (_12384 && (!fa_light_is_area))\n            {\n                float _12654 = fast::clamp(-_12453, 0.0, 1.0);\n                if (_12654 > 0.0)\n                {\n                    int param_66 = _12354;\n                    lit += (((_12290 * _763.fa_leaf_b.xyz) * (fa_light_rgb(param_66, _763, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12460 * _12654) * powr(fast::clamp(dot(_12184, -_12446.direction), 9.9999997473787516355514526367188e-05, 1.0), _763.fa_leaf_a.y)) * _763.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_763.fa_gi_px.z > 0.5)\n        {\n            float3 param_67 = in.fa_world_pos;\n            float3 param_68 = _12290;\n            float3 param_69 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _12706 = fa_rt_many(param_67, param_68, param_69, fa_rt_many_px, fa_rt_many_err, _763, fa_shadow_smp, fa_screen_tex);\n            lit += _12706;\n        }\n        FaLayers param_70 = _12313;\n        float3 param_71 = _12250;\n        float3 param_72 = _12184;\n        float3 param_73 = f0;\n        float param_74 = _12261;\n        float param_75 = _13133;\n        lit += fa_layers_ibl(param_70, param_71, param_72, param_73, param_74, param_75, _763, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_12281 > 0.0)\n        {\n            float _12731;\n            if (_12313.on)\n            {\n                _12731 = _12313.f90;\n            }\n            else\n            {\n                _12731 = 1.0;\n            }\n            float _12739;\n            if (_12313.on)\n            {\n                _12739 = _12313.base_scale;\n            }\n            else\n            {\n                _12739 = 1.0;\n            }\n            Surface param_76 = Surface{ _13128, _13129, _13130, _13131, _13132, _13133, _13134, _13135, _13136, _13137, _13138, _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153 };\n            float3 param_77 = _12250;\n            float3 param_78 = _12184;\n            float param_79 = _12261;\n            float3 param_80 = f0;\n            float param_81 = _12731;\n            float param_82 = _12739;\n            float param_83 = _12281;\n            float param_84 = fa_tr_blend;\n            float3 _12763 = fa_transmitted(param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, param_84, _763, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_84;\n            lit += _12763;\n        }\n        result = lit;\n    }\n    float3 _12770 = result;\n    float3 _12771 = _12770 + _13134;\n    result = _12771;\n    float3 param_85 = _12771;\n    float3 param_86 = in.fa_world_pos;\n    result = fa_shadow_debug(param_85, param_86, fa_vsm_level, fa_vsm_fresh, _2626);\n    bool _12780 = _763.fa_fog.w > 0.0;\n    bool _12787;\n    if (!_12780)\n    {\n        _12787 = _763.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12787 = _12780;\n    }\n    if (_12787)\n    {\n        bool _12803;\n        if (_12163)\n        {\n            _12803 = gl_FragCoord.x >= _763.fa_stereo_px.x;\n        }\n        else\n        {\n            _12803 = _12163;\n        }\n        float4 _12804;\n        if (_12803)\n        {\n            _12804 = _763.fa_camera_pos_r;\n        }\n        else\n        {\n            _12804 = _763.fa_camera_pos;\n        }\n        float3 _12814 = in.fa_world_pos - _12804.xyz;\n        float _12820 = dot(_12814, _763.fa_fog_c.xyz);\n        bool _12824 = _763.fa_fog_c.w > 0.5;\n        float _12825;\n        if (_12824)\n        {\n            _12825 = _12820;\n        }\n        else\n        {\n            _12825 = length(_12814);\n        }\n        float _12837 = _12825 - _763.fa_fog_b.x;\n        if (_12837 > 0.0)\n        {\n            float _12846 = _763.fa_fog.w * _12837;\n            float tau = _12846 * _12846;\n            if (_763.fa_fog_b.y > 0.0)\n            {\n                float _12862;\n                if (_12824)\n                {\n                    _12862 = in.fa_world_pos.y - (_763.fa_fog_c.y * _12820);\n                }\n                else\n                {\n                    bool _12882;\n                    if (_12163)\n                    {\n                        _12882 = gl_FragCoord.x >= _763.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12882 = _12163;\n                    }\n                    float4 _12883;\n                    if (_12882)\n                    {\n                        _12883 = _763.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12883 = _763.fa_camera_pos;\n                    }\n                    _12862 = _12883.y;\n                }\n                float _12902 = mix(_12862, in.fa_world_pos.y, fast::clamp(_763.fa_fog_b.x / _12825, 0.0, 1.0));\n                float _12906 = in.fa_world_pos.y - _12902;\n                float _12911 = _12902 - _763.fa_fog_b.z;\n                float _12916 = in.fa_world_pos.y - _763.fa_fog_b.z;\n                bool _12919 = _12911 <= 0.0;\n                bool _12920 = !_12919;\n                bool _12926;\n                if (_12920)\n                {\n                    _12926 = _763.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12926 = _12919;\n                }\n                float _12927;\n                if (_12926)\n                {\n                    _12927 = _763.fa_fog_b.y;\n                }\n                else\n                {\n                    _12927 = _763.fa_fog_b.y * exp(-fast::min(_763.fa_fog_b.w * _12911, 80.0));\n                }\n                bool _12954;\n                if (_12920)\n                {\n                    _12954 = _763.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12954 = _12919;\n                }\n                float _12955;\n                if (_12954)\n                {\n                    _12955 = _763.fa_fog_b.y * _12911;\n                }\n                else\n                {\n                    _12955 = (_763.fa_fog_b.y * (1.0 - exp(-fast::min(_763.fa_fog_b.w * _12911, 80.0)))) / _763.fa_fog_b.w;\n                }\n                bool _12980 = _12916 <= 0.0;\n                bool _12987;\n                if (!_12980)\n                {\n                    _12987 = _763.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12987 = _12980;\n                }\n                float _12988;\n                if (_12987)\n                {\n                    _12988 = _763.fa_fog_b.y * _12916;\n                }\n                else\n                {\n                    _12988 = (_763.fa_fog_b.y * (1.0 - exp(-fast::min(_763.fa_fog_b.w * _12916, 80.0)))) / _763.fa_fog_b.w;\n                }\n                float _13015;\n                if (abs(_12906) < 0.001000000047497451305389404296875)\n                {\n                    _13015 = _12927;\n                }\n                else\n                {\n                    _13015 = (_12988 - _12955) / _12906;\n                }\n                tau += (_12837 * fast::max(_13015, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_763.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12825 - _763.fa_retro_b.x) / fast::max(_763.fa_retro_b.y - _763.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _763.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13068 = 1.0 - fa_tr_blend;\n        result /= float3(_13068);\n        _13129 *= _13068;\n    }\n    if (_763.fa_retro.x > 0.0)\n    {\n        float3 param_87 = result;\n        float3 _13085 = fa_retro_depth(param_87, gl_FragCoord, _763);\n        result = _13085;\n    }\n    out.fa_frag_color = float4(result, _13129);\n    return out;\n}\n\n",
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
            "inst_name": "_763",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10167",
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
            "inst_name": "_763",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10167",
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
            "inst_name": "_763",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10167",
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
            "inst_name": "_763",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10167",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _162)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _162 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _162);\n    float3 _315 = _264.world_pos;\n    out.fa_world_pos = _315;\n    out.fa_world_normal = _264.world_normal;\n    out.fa_world_tangent = _264.world_tangent;\n    out.fa_uv = _264.uv;\n    out.fa_vertex_color = _264.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _162.fa_light_vp * float4(_315, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _66;\n    if (bool(i.front_facing))\n    {\n        _66 = i.world_normal;\n    }\n    else\n    {\n        _66 = -i.world_normal;\n    }\n    float3 _91 = fast::normalize(i.world_tangent.xyz - (_66 * dot(_66, i.world_tangent.xyz)));\n    float3 _119 = fast::normalize(((_91 * m.x) + ((cross(_66, _91) * i.world_tangent.w) * m.y)) + (_66 * m.z));\n    float3 _122;\n    if (bool(i.front_facing))\n    {\n        _122 = _119;\n    }\n    else\n    {\n        _122 = -_119;\n    }\n    return _122;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_tex, sampler fa_smp, constant fa_mesh_fs_params& _235, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    float param = _235.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _251 = fa_tex_fix(param_2, param_3);\n    float4 _989 = base_t;\n    _989.x = _251.x;\n    _989.y = _251.y;\n    _989.z = _251.z;\n    base_t = _989;\n    float4 _267 = (_989 * _235.fa_base_color) * i.vertex_color;\n    float3 _938 = i.world_normal;\n    float2 _961 = float2(0.0);\n    if (_235.fa_maps.z > 0.5)\n    {\n        float param_4 = _235.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _306 = fa_tex_fix(param_6, param_7);\n        float3 m = (_306 * 2.0) - float3(1.0);\n        bool _313 = _235.fa_layers_f.w > 0.5;\n        bool _320;\n        if (_313)\n        {\n            _320 = _235.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _320 = _313;\n        }\n        if (_320)\n        {\n            _961 = m.xy;\n        }\n        else\n        {\n            float3 _329 = m;\n            float2 _331 = _329.xy * _235.fa_maps.x;\n            float3 _997 = _329;\n            _997.x = _331.x;\n            _997.y = _331.y;\n            m = _997;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _997;\n            _938 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    float param_10 = _235.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _362 = fa_tex_fix(param_12, param_13);\n    float4 _1000 = mrt;\n    _1000.x = _362.x;\n    _1000.y = _362.y;\n    _1000.z = _362.z;\n    mrt = _1000;\n    float4 _394 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w));\n    float param_14 = _235.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _394.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _406 = fa_tex_fix(param_16, param_17);\n    float param_18 = _235.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_235.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _438 = fa_tex_fix(param_20, param_21);\n    float _943 = _235.fa_layers_a.x;\n    float _944 = _235.fa_layers_a.y;\n    float _947 = _235.fa_layers_a.z;\n    float _946 = _235.fa_layers_b.w;\n    float _949 = _235.fa_layers_c.x;\n    if (_235.fa_layers_c.z > 0.5)\n    {\n        if (mod(_235.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _943 *= _406.y;\n            _944 *= _406.z;\n            _946 *= _394.w;\n        }\n        if (_235.fa_layers_c.z > 1.5)\n        {\n            _947 *= mrt.x;\n            _949 *= mrt.w;\n        }\n    }\n    return Surface{ _267.xyz, _267.w, _938, fast::clamp(_235.fa_pbr.x * _362.z, 0.0, 1.0), fast::clamp(_235.fa_pbr.y * _362.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_235.fa_maps.y * (_406.x - 1.0)), _235.fa_emissive.xyz + (_235.fa_model_emissive.xyz * _438), _943, _944, _235.fa_layers_b.xyz, _946, _947, _235.fa_layers_a.w, _949, _235.fa_layers_c.y, _235.fa_layers_d.xyz, _235.fa_tr_a.x, _235.fa_tr_a.y, _235.fa_tr_b.xyz, _235.fa_tr_a.z, _235.fa_layers_e.x, _235.fa_layers_e.y, _235.fa_layers_e.z, _235.fa_layers_f.xyz, _235.fa_layers_e.w, _961 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_hash3(thread float3& p)\n{\n    p = fract(p * 0.103100001811981201171875);\n    p += float3(dot(p, p.zyx + float3(31.31999969482421875)));\n    return fract((p.x + p.y) * p.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_threshold(thread float3& fa_hash_pos)\n{\n    float3 _599 = dfdx(fa_hash_pos);\n    float3 _602 = dfdy(fa_hash_pos);\n    float _607 = log2(fast::max(fast::max(length(_599), length(_602)), 9.9999999747524270787835121154785e-07));\n    float _610 = fract(_607);\n    float3 _619 = fa_hash_pos * exp2(-floor(_607));\n    float3 param = floor(_619 + float3(0.37000000476837158203125));\n    float _625 = fa_shadow_hash3(param);\n    float3 param_1 = floor((_619 * 0.5) + float3(0.37000000476837158203125));\n    float _634 = fa_shadow_hash3(param_1);\n    float _636 = mix(_625, _634, _610);\n    float _643 = fast::clamp(fast::min(_610, 1.0 - _610), 9.9999997473787516355514526367188e-05, 0.5);\n    if (_636 < _643)\n    {\n        return (_636 * _636) / ((2.0 * _643) * (1.0 - _643));\n    }\n    float _661 = 1.0 - _643;\n    if (_636 < _661)\n    {\n        return (_636 - (0.5 * _643)) / _661;\n    }\n    float _674 = 1.0 - _636;\n    return 1.0 - ((_674 * _674) / ((2.0 * _643) * _661));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _235 [[buffer(1)]], constant fa_material& _762 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler mask_smp [[sampler(2)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    float3 _809 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _809 = -_809;\n    }\n    bool _723 = _235.fa_stereo_px.x > 0.0;\n    bool _733;\n    if (_723)\n    {\n        _733 = gl_FragCoord.x >= _235.fa_stereo_px.x;\n    }\n    else\n    {\n        _733 = _723;\n    }\n    float4 _734;\n    if (_733)\n    {\n        _734 = _235.fa_camera_pos_r;\n    }\n    else\n    {\n        _734 = _235.fa_camera_pos;\n    }\n    float3 _747 = fast::normalize(_734.xyz - in.fa_world_pos);\n    SurfaceInput param = SurfaceInput{ in.fa_world_pos, _809, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _747, short(gl_FrontFacing) };\n    Surface _752 = fa_standard_surface(param, fa_tex, fa_smp, _235, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float _832 = _752.alpha;\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _809, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _747, short(gl_FrontFacing) };\n    Surface param_2 = _752;\n    surface(param_1, param_2, mask, mask_smp);\n    _832 = param_2.alpha;\n    float threshold = _762.alphaCutoff;\n    float _766 = fa_shadow_threshold(in.fa_hash_pos);\n    if (_235.fa_layers_c.w > 1.5)\n    {\n        threshold += ((((_766 * 0.99800002574920654296875) + (-0.499000012874603271484375)) * 2.0) * fast::min(_762.alphaCutoff, 1.0 - _762.alphaCutoff));\n    }\n    if (_832 < threshold)\n    {\n        discard_fragment();\n    }\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_235",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_762",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _257)\n{\n    int _261 = int(_257.fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    int _271 = fa_morph_header(fa_anim_header, _257);\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _290)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + int(gl_VertexIndex)) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(fast::max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _257, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _192)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _192 [[buffer(0)]], constant fa_skin& _257 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _257, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _192);\n    float3 _627 = _580.world_pos;\n    out.fa_world_pos = _627;\n    out.fa_world_normal = _580.world_normal;\n    out.fa_world_tangent = _580.world_tangent;\n    out.fa_uv = _580.uv;\n    out.fa_vertex_color = _580.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _192.fa_light_vp * float4(_627, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_235",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_762",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _268)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_268.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _282 = int(_268.fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = as_type<float>(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            float4 _415 = float4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _181)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _181 [[buffer(0)]], constant fa_skin& _268 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _268);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _543;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _181);\n    float3 _613 = _566.world_pos;\n    out.fa_world_pos = _613;\n    out.fa_world_normal = _566.world_normal;\n    out.fa_world_tangent = _566.world_tangent;\n    out.fa_uv = _566.uv;\n    out.fa_vertex_color = _566.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _181.fa_light_vp * float4(_613, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_235",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_762",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_hash_pos [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_294.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _308 = int(_294.fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = as_type<float>(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            float4 _441 = float4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _294)\n{\n    int _520 = int(_294.fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _530 = fa_morph_header(fa_anim_header, _294);\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _549)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + int(gl_VertexIndex)) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(fast::max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _294, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _207)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _207 [[buffer(0)]], constant fa_skin& _294 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _294);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _294, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _810;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _207);\n    float3 _896 = _849.world_pos;\n    out.fa_world_pos = _896;\n    out.fa_world_normal = _849.world_normal;\n    out.fa_world_tangent = _849.world_tangent;\n    out.fa_uv = _849.uv;\n    out.fa_vertex_color = _849.color;\n    out.fa_hash_pos = in.fa_position;\n    out.gl_Position = _207.fa_light_vp * float4(_896, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_235",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_762",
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
