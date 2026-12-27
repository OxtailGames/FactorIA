{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _6583 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740)\n{\n    float2 _9830;\n    if (_740.fa_retro_b.z > 0.5)\n    {\n        _9830 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9830 = uv;\n    }\n    return _9830;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1872 = _740.fa_cl_info.x < 0.0;\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = _740.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    bool _1887;\n    if (!_1879)\n    {\n        _1887 = _740.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1887 = _1879;\n    }\n    bool _1894;\n    if (!_1887)\n    {\n        _1894 = _740.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1894 = _1887;\n    }\n    bool _1901;\n    if (!_1894)\n    {\n        _1901 = _740.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1901 = _1894;\n    }\n    if (_1901)\n    {\n        return float4(0.0);\n    }\n    float4 _1911 = float4(world_pos, 1.0);\n    float _1917 = dot(_740.fa_cl_vpw, _1911);\n    if (!(_1917 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1939 = float2(dot(_740.fa_cl_vpx, _1911), dot(_740.fa_cl_vpy, _1911)) / float2(_1917);\n    int _1943 = int(_740.fa_cl_grid.x);\n    int _1947 = int(_740.fa_cl_grid.y);\n    int param = (int(_740.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_740.fa_cl_fwd.xyz, world_pos) + _740.fa_cl_fwd.w, _740.fa_cl_grid.w) / _740.fa_cl_grid.w) * _740.fa_cl_grid.z)), 0, int(_740.fa_cl_info.y) - 1) * _1947) + clamp(int(floor(((_1939.y * 0.5) + 0.5) * _740.fa_cl_grid.y)), 0, _1947 - 1)) * _1943)) + clamp(int(floor(((_1939.x * 0.5) + 0.5) * _740.fa_cl_grid.x)), 0, _1943 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _2023 = fa_cluster_texel(param, _740, fa_light_tex, fa_shadow_smp);\n    return int2(int(_2023.x), int(_2023.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8525 = dot(_740.fa_ct_fwd.xyz, world_pos) + _740.fa_ct_fwd.w;\n    float _8528 = fwidth(_8525);\n    bool _8531 = _740.fa_ct_b.y > 0.5;\n    bool _8538;\n    if (!_8531)\n    {\n        _8538 = _740.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8538 = _8531;\n    }\n    if (_8538)\n    {\n        fa_rt_slope = fast::min(1.5 * _8528, 0.100000001490116119384765625 * _8525);\n    }\n    fa_cl_ndir = int(_740.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8553 = fa_cluster_lookup(param, _740, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8553.x;\n    fa_cl_local = _8553.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9814 = fa_linear_to_srgb(param);\n        c = _9814;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9822 = fa_srgb_to_linear(param_1);\n            c = _9822;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _664;\n    if (bool(i.front_facing))\n    {\n        _664 = i.world_normal;\n    }\n    else\n    {\n        _664 = -i.world_normal;\n    }\n    float3 _688 = fast::normalize(i.world_tangent.xyz - (_664 * dot(_664, i.world_tangent.xyz)));\n    float3 _715 = fast::normalize(((_688 * m.x) + ((cross(_664, _688) * i.world_tangent.w) * m.y)) + (_664 * m.z));\n    float3 _718;\n    if (bool(i.front_facing))\n    {\n        _718 = _715;\n    }\n    else\n    {\n        _718 = -_715;\n    }\n    return _718;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _740, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_740.fa_env_horizon.w));\n    float param = _740.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9976 = fa_tex_fix(param_2, param_3);\n    float4 _13484 = base_t;\n    _13484.x = _9976.x;\n    _13484.y = _9976.y;\n    _13484.z = _9976.z;\n    base_t = _13484;\n    float4 _9990 = (_13484 * _740.fa_base_color) * i.vertex_color;\n    float3 _13157 = i.world_normal;\n    float2 _13180 = float2(0.0);\n    if (_740.fa_maps.z > 0.5)\n    {\n        float param_4 = _740.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_740.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10025 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10025 * 2.0) - float3(1.0);\n        bool _10032 = _740.fa_layers_f.w > 0.5;\n        bool _10039;\n        if (_10032)\n        {\n            _10039 = _740.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _10039 = _10032;\n        }\n        if (_10039)\n        {\n            _13180 = m.xy;\n        }\n        else\n        {\n            float3 _10048 = m;\n            float2 _10050 = _10048.xy * _740.fa_maps.x;\n            float3 _13492 = _10048;\n            _13492.x = _10050.x;\n            _13492.y = _10050.y;\n            m = _13492;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13492;\n            _13157 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_740.fa_env_horizon.w));\n    float param_10 = _740.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10080 = fa_tex_fix(param_12, param_13);\n    float4 _13495 = mrt;\n    _13495.x = _10080.x;\n    _13495.y = _10080.y;\n    _13495.z = _10080.z;\n    mrt = _13495;\n    float4 _10110 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_740.fa_env_horizon.w));\n    float param_14 = _740.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10110.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10121 = fa_tex_fix(param_16, param_17);\n    float param_18 = _740.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_740.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10153 = fa_tex_fix(param_20, param_21);\n    float _13162 = _740.fa_layers_a.x;\n    float _13163 = _740.fa_layers_a.y;\n    float _13166 = _740.fa_layers_a.z;\n    float _13165 = _740.fa_layers_b.w;\n    float _13168 = _740.fa_layers_c.x;\n    if (_740.fa_layers_c.z > 0.5)\n    {\n        if (mod(_740.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13162 *= _10121.y;\n            _13163 *= _10121.z;\n            _13165 *= _10110.w;\n        }\n        if (_740.fa_layers_c.z > 1.5)\n        {\n            _13166 *= mrt.x;\n            _13168 *= mrt.w;\n        }\n    }\n    return Surface{ _9990.xyz, _9990.w, _13157, fast::clamp(_740.fa_pbr.x * _10080.z, 0.0, 1.0), fast::clamp(_740.fa_pbr.y * _10080.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_740.fa_maps.y * (_10121.x - 1.0)), _740.fa_emissive.xyz + (_740.fa_model_emissive.xyz * _10153), _13162, _13163, _740.fa_layers_b.xyz, _13165, _13166, _740.fa_layers_a.w, _13168, _740.fa_layers_c.y, _740.fa_layers_d.xyz, _740.fa_tr_a.x, _740.fa_tr_a.y, _740.fa_tr_b.xyz, _740.fa_tr_a.z, _740.fa_layers_e.x, _740.fa_layers_e.y, _740.fa_layers_e.z, _740.fa_layers_f.xyz, _740.fa_layers_e.w, _13180 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2103 = rect.zw - rect.xy;\n    float2 _2107 = _2103 * atlas;\n    float2 _2111 = ddx * _2107;\n    float2 _2115 = ddy * _2107;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2103)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2111, _2111), dot(_2115, _2115)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2148 = _740.fa_counts.y < 0.5;\n    bool _2155;\n    if (!_2148)\n    {\n        _2155 = _740.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2155 = _2148;\n    }\n    if (_2155)\n    {\n        return;\n    }\n    float3 _2161 = dfdx(world_pos);\n    float3 _2164 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2168 = fa_cluster_texel(param, _740, fa_light_tex, fa_shadow_smp);\n    int _2172 = int(_2168.w);\n    if (_2172 < 1)\n    {\n        return;\n    }\n    int _2182 = int(_740.fa_counts.y + 0.5);\n    int param_1 = _2182;\n    float4 _2186 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2189 = _2186.yz;\n    int _2193 = int(_2186.w);\n    int param_2 = _2182 + 1;\n    float4 _2198 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2199 = _2198.x;\n    int _2205 = int(_740.fa_counts.w + 0.5) - 1;\n    int _2209 = int(_2168.z);\n    float3 _2474;\n    for (int k = 0; k < _2172; k++)\n    {\n        int _2222 = _2209 + k;\n        int param_3 = _2193 + (_2222 >> 2);\n        int _2239 = (_2182 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2222 & 3]) * 7);\n        int param_4 = _2239 + 6;\n        float4 _2244 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2244.w + 0.5) >> _2205) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2239;\n        float4 _2259 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2239 + 1;\n        float4 _2264 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2239 + 2;\n        float4 _2269 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2272 = _2259.xyz;\n        float _2277 = dot(_2272, world_pos) + _2259.w;\n        float3 _2279 = _2264.xyz;\n        float _2284 = dot(_2279, world_pos) + _2264.w;\n        float3 _2286 = _2269.xyz;\n        float _2291 = dot(_2286, world_pos) + _2269.w;\n        bool _2296 = abs(_2277) > 0.5;\n        bool _2304;\n        if (!_2296)\n        {\n            _2304 = abs(_2284) > 0.5;\n        }\n        else\n        {\n            _2304 = _2296;\n        }\n        bool _2312;\n        if (!_2304)\n        {\n            _2312 = abs(_2291) > 0.5;\n        }\n        else\n        {\n            _2312 = _2304;\n        }\n        if (_2312)\n        {\n            continue;\n        }\n        float _2327 = fast::clamp(dot(geo_normal, fast::normalize(_2286)) * _2244.z, 0.0, 1.0);\n        if (_2327 <= 0.0)\n        {\n            continue;\n        }\n        float _2347 = (fast::clamp((0.5 - abs(_2291)) * 10.0, 0.0, 1.0) * _2327) * _2244.x;\n        float2 _2355 = float2(_2277 + 0.5, 0.5 - _2284);\n        float2 _2365 = float2(dot(_2272, _2161), dot(_2279, _2161));\n        float2 _2375 = float2(dot(_2272, _2164), dot(_2279, _2164));\n        int param_8 = _2239 + 5;\n        float4 _2380 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2239 + 3;\n        float4 _2385 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2239 + 4;\n        float4 _2390 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2380.xyz;\n        bool _2400 = _2385.z > _2385.x;\n        if (_2400)\n        {\n            float4 param_11 = _2385;\n            float2 param_12 = _2355;\n            float2 param_13 = _2189;\n            float2 param_14 = _2365;\n            float2 param_15 = _2375;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2199 > 0.5) && (_2199 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2426 = fa_dc_to_linear(param_16);\n                float4 _13258 = tx;\n                _13258.x = _2426.x;\n                _13258.y = _2426.y;\n                _13258.z = _2426.z;\n                tx = _13258;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2347 * tex_a) * _2380.w, 0.0, 1.0)));\n        if (_2390.z > _2390.x)\n        {\n            float4 param_17 = _2390;\n            float2 param_18 = _2355;\n            float2 param_19 = _2189;\n            float2 param_20 = _2365;\n            float2 param_21 = _2375;\n            float4 _2470 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2199 > 1.5)\n            {\n                float3 param_22 = _2470.xyz;\n                float3 _2480 = fa_dc_to_srgb(param_22);\n                _2474 = _2480;\n            }\n            else\n            {\n                _2474 = _2470.xyz;\n            }\n            float3 _2489 = (_2474 * 2.0) - float3(1.0);\n            float2 _2494 = _2489.xy * _2244.y;\n            float3 _2516 = (fast::normalize(_2272) * _2494.x) + (fast::normalize(_2279) * _2494.y);\n            float3 _2519 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2519, fast::normalize((_2519 * fast::max(_2489.z, 0.0500000007450580596923828125)) + (_2516 - (_2519 * dot(_2519, _2516)))), float3(fast::clamp(_2347 * (_2400 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10482 = ix < org.x;\n    bool _10491;\n    if (!_10482)\n    {\n        _10491 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10491 = _10482;\n    }\n    bool _10499;\n    if (!_10491)\n    {\n        _10499 = iz < org.y;\n    }\n    else\n    {\n        _10499 = _10491;\n    }\n    bool _10508;\n    if (!_10499)\n    {\n        _10508 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10508 = _10499;\n    }\n    if (_10508)\n    {\n        return 0.0;\n    }\n    int _10518 = ((ix & 31) * 32) + (iz & 31);\n    int _10523 = base + (_10518 >> 2);\n    float4 _10534 = fa_light_tex.read(uint2(int2(_10523 & 1023, _10523 >> 10)), 0);\n    int _10537 = _10518 & 3;\n    float _10541;\n    if (_10537 == 0)\n    {\n        _10541 = _10534.x;\n    }\n    else\n    {\n        float _10549;\n        if (_10537 == 1)\n        {\n            _10549 = _10534.y;\n        }\n        else\n        {\n            float _10557;\n            if (_10537 == 2)\n            {\n                _10557 = _10534.z;\n            }\n            else\n            {\n                _10557 = _10534.w;\n            }\n            _10549 = _10557;\n        }\n        _10541 = _10549;\n    }\n    return float(y < (_10541 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_740.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10587 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10592 = _10587.xz - float2(0.5);\n    float2 _10595 = floor(_10592);\n    float2 _10599 = _10592 - _10595;\n    int _10603 = int(_10595.x);\n    int _10607 = int(_10595.y);\n    int _10611 = int(_740.fa_weather3.x);\n    int2 _10619 = int2(int(_740.fa_weather3.y), int(_740.fa_weather3.z));\n    int param = _10603;\n    int param_1 = _10607;\n    float _10627 = _10587.y;\n    float param_2 = _10627;\n    int param_3 = _10611;\n    int2 param_4 = _10619;\n    int _10635 = _10603 + 1;\n    int param_5 = _10635;\n    int param_6 = _10607;\n    float param_7 = _10627;\n    int param_8 = _10611;\n    int2 param_9 = _10619;\n    int _10649 = _10607 + 1;\n    int param_10 = _10603;\n    int param_11 = _10649;\n    float param_12 = _10627;\n    int param_13 = _10611;\n    int2 param_14 = _10619;\n    int param_15 = _10635;\n    int param_16 = _10649;\n    float param_17 = _10627;\n    int param_18 = _10611;\n    int2 param_19 = _10619;\n    float _10679 = _10599.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10679), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10679), _10599.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _740)\n{\n    return _740.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10269 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10279 = _10269 + float3(dot(_10269, _10269.yzx + float3(33.3300018310546875)));\n    return fract((_10279.x + _10279.y) * _10279.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10293 = floor(p);\n    float2 _10296 = fract(p);\n    float2 _10304 = (_10296 * _10296) * (float2(3.0) - (_10296 * 2.0));\n    float2 _10309 = mod(_10293, float2(period));\n    float2 _10316 = mod(_10293 + float2(1.0), float2(period));\n    float2 param = _10309;\n    float2 param_1 = float2(_10316.x, _10309.y);\n    float _10328 = _10304.x;\n    float2 param_2 = float2(_10309.x, _10316.y);\n    float2 param_3 = _10316;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10328), mix(fa_hash21(param_2), fa_hash21(param_3), _10328), _10304.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _740)\n{\n    float _10371 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10371 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10379 = xz * 3.0;\n    float2 _10385 = mod(floor(_10379), float2(3840.0));\n    float2 param = _10385 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10403 = fract(_10379) - float2(0.5);\n    float2 param_1 = _10385 + float2(3.0);\n    float2 param_2 = _10385 + float2(29.0);\n    float2 _10421 = _10403 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10385 + float2(17.0);\n    float _10433 = fract((_740.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10436 = length(_10421);\n    float _10441 = _10436 - (_10433 * 0.3499999940395355224609375);\n    return (_10421 / float2(fast::max(_10436, 9.9999997473787516355514526367188e-05))) * ((sin(_10441 * 70.0) * (((1.0 - _10433) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10441)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10403.x), abs(_10403.y))))) * _10371);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10695 = fast::clamp(_740.fa_weather.x, 0.0, 1.0);\n    float wet = _10695;\n    float _10699 = fast::clamp(_740.fa_weather.y, 0.0, 1.0);\n    float snow = _10699;\n    float _10703 = fast::clamp(_740.fa_weather.w, 0.0, 1.0);\n    float pud = _10703;\n    if (((_10695 <= 0.0) && (_10699 <= 0.0)) && (_10703 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10721 = 1.0 - fa_shelter(param, _740, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10723 = wet;\n    float _10724 = _10723 * _10721;\n    wet = _10724;\n    float _10726 = snow;\n    float _10727 = _10726 * _10721;\n    snow = _10727;\n    float _10729 = pud;\n    float _10730 = _10729 * _10721;\n    pud = _10730;\n    if (((_10724 <= 0.0) && (_10727 <= 0.0)) && (_10730 <= 0.0))\n    {\n        return;\n    }\n    float3 _10745 = s.normal;\n    float _10749 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10745).y);\n    float _10752 = s.metallic;\n    float _10754 = 1.0 - fast::clamp(_10752, 0.0, 1.0);\n    float _10758 = 1.0 - _10749;\n    float _10759 = wet * _10758;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10759) * _10754));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10759);\n    float _10782 = (0.300000011920928955078125 * _10759) * _10754;\n    if (_10782 > s.clearcoat)\n    {\n        s.clearcoat = _10782;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10795;\n    if (pud > 0.0)\n    {\n        _10795 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10795 = 0.0;\n    }\n    if (_10795 > 0.0)\n    {\n        float2 _10813 = fa_world_pos.xz + fa_weather_origin(_740);\n        float2 param_1 = _10813 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10813 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10846 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10795) * _10758;\n        if (_10846 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10846));\n            float _10861 = fast::clamp(_740.fa_weather2.x, 0.0, 1.0);\n            if (_10861 > 0.0)\n            {\n                float2 param_5 = _10813;\n                float param_6 = _10861;\n                float param_7 = fa_footprint;\n                float2 _10873 = fa_ripples(param_5, param_6, param_7, _740);\n                n += (float3(_10873.x, 0.0, _10873.y) * _10846);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10846));\n            s.metallic *= (1.0 - _10846);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10846);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10846);\n            s.clearcoat = fast::max(s.clearcoat, _10846);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_740.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10749 * 0.949999988079071044921875));\n    s.metallic *= _10758;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10749);\n    s.clearcoat *= _10758;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _9768)\n{\n    if (alpha < _9768.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740)\n{\n    float _746;\n    if (gl_FragCoord.x >= _740.fa_stereo_px.x)\n    {\n        _746 = _740.fa_stereo_px.x;\n    }\n    else\n    {\n        _746 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_746, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740)\n{\n    if (_740.fa_gi.w != 0.0)\n    {\n        float _774 = fa_dither_noise(gl_FragCoord, _740);\n        bool _777;\n        if (_740.fa_gi.w > 0.0)\n        {\n            _777 = _774 >= _740.fa_gi.w;\n        }\n        else\n        {\n            _777 = _774 < (-_740.fa_gi.w);\n        }\n        if (_777)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6508 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6516 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6519 = int(_6508);\n    int _6522 = int(_6516);\n    float _6532 = _6516 - float(_6522);\n    int _6587 = (_6519 * 9) + _6522;\n    int _6607 = ((_6519 + 1) * 9) + _6522;\n    return mix(mix(_6583[_6587], _6583[_6587 + 1], _6532), mix(_6583[_6607], _6583[_6607 + 1], _6532), _6508 - float(_6519));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13066 = false;\n    float _13067 = 1.0;\n    float _13068 = 1.0;\n    float _13069 = 1.0;\n    float _13070 = 0.0;\n    float _13071 = 0.0;\n    float _13072 = 0.0;\n    float _13073 = 0.0;\n    float _13075 = 1.0;\n    bool _13076 = false;\n    float3 _13077 = float3(0.0);\n    float _13078 = 1.0;\n    float _13079 = 1.0;\n    float _13080 = 1.0;\n    float _13081 = 0.0;\n    float _13082 = 0.0;\n    float3 _13083 = float3(1.0, 0.0, 0.0);\n    float3 _13084 = float3(0.0, 0.0, 1.0);\n    float _13085 = 1.0;\n    float _13086 = 1.0;\n    bool _13087 = false;\n    float _13088 = 0.0;\n    float3 _13089 = float3(1.0, 0.0, 0.0);\n    float _13090 = 0.0;\n    float _13091 = 0.0;\n    float3 _13092 = float3(1.0);\n    float _13093 = 0.0;\n    float _6666 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6670 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6675 = (_6666 != 1.0) || (_6670 != 1.5);\n    bool _6683;\n    if (!_6675)\n    {\n        _6683 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6683 = _6675;\n    }\n    if (_6683)\n    {\n        float _6691 = (_6670 - 1.0) / (_6670 + 1.0);\n        f0 = mix(fast::min(float3(_6691 * _6691) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6666, s.albedo, float3(metallic));\n        _13067 = mix(_6666, 1.0, metallic);\n        _13066 = true;\n    }\n    float _6718 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6718 > 0.0)\n    {\n        float _6726 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13070 = _6718;\n        _13071 = _6726;\n        float _6733 = _6726 * _6726;\n        _13072 = _6733;\n        _13073 = _6733 * _6733;\n        float _6745 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13075 = _6745;\n        _13068 = 1.0 - (_6718 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6745, 0.0, 1.0), 5.0))));\n        _13066 = true;\n    }\n    float3 _6764 = fast::max(s.sheen_color, float3(0.0));\n    float _6773 = fast::max(_6764.x, fast::max(_6764.y, _6764.z));\n    if (_6773 > 0.0)\n    {\n        float _6781 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13076 = true;\n        _13077 = _6764;\n        _13078 = _6781;\n        _13079 = _6781 * _6781;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6781;\n        float _6798 = fa_sheen_albedo(param, param_1);\n        _13081 = _6798;\n        _13080 = 1.0 - fast::min(_6773 * _6798, 1.0);\n        _13066 = true;\n    }\n    _13069 = _13068 * _13080;\n    float _6817 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6817 != 0.0)\n    {\n        float3 _6832 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6832;\n        if (dot(_6832, _6832) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6848 = t;\n        float3 _6849 = fast::normalize(_6848);\n        t = _6849;\n        float3 _6874 = fast::normalize((_6849 * cos(s.anisotropy_rotation)) + ((cross(n, _6849) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13083 = _6874;\n        _13084 = cross(n, _6874);\n        float _6884 = roughness * roughness;\n        float _6890 = mix(_6884, 1.0, _6817 * _6817);\n        bool _6892 = _6817 > 0.0;\n        _13085 = _6892 ? _6890 : _6884;\n        _13086 = _6892 ? _6884 : _6890;\n        _13082 = _6817;\n        _13066 = true;\n    }\n    float _6909 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6909 > 0.0)\n    {\n        float3 _6924 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6924;\n        if (dot(_6924, _6924) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6939 = t_1;\n        float3 _6940 = fast::normalize(_6939);\n        t_1 = _6940;\n        float3 _6949 = cross(n, _6940) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13089 = fast::normalize((t_1 * s.hair_flow.x) + (_6949 * s.hair_flow.y));\n        }\n        else\n        {\n            _13089 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6949 * sin(s.anisotropy_rotation)));\n        }\n        _13087 = true;\n        _13088 = _6909;\n        _13090 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13091 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13092 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13093 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6909;\n        _13066 = true;\n    }\n    return FaLayers{ short(_13066), _13067, _13068, _13069, _13070, _13071, _13072, _13073, i.world_normal, _13075, short(_13076), _13077, _13078, _13079, _13080, _13081, _13082, _13083, _13084, _13085, _13086, short(_13087), _13088, _13089, _13090, _13091, _13092, _13093 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _740, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_740.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5668 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5668;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _740)\n{\n    return 1.0 + (3.0 * fast::clamp(_740.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _740, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6320 = (1.0 - _740.fa_rpa_tile.w) - _740.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6325 = _740.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6320 > 0.0005000000237487256526947021484375)\n    {\n        if (_6325)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _740.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _740, fa_env_smp, fa_probe_atlas) * _6320;\n            }\n        }\n        else\n        {\n            amb = _740.fa_ambient.xyz * _6320;\n        }\n    }\n    bool _6375 = _740.fa_rpa_tile.w > 0.0;\n    if (_6375)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _740.fa_rpa_tile.xy;\n            float param_4 = _740.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _740, fa_env_smp, fa_probe_atlas) * _740.fa_rpa_tile.w);\n        }\n    }\n    bool _6406 = _740.fa_rpb_tile.w > 0.0;\n    if (_6406)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _740.fa_rpb_tile.xy;\n            float param_7 = _740.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _740, fa_env_smp, fa_probe_atlas) * _740.fa_rpb_tile.w);\n        }\n    }\n    if ((_6325 || _6375) || _6406)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_740);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5688 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5691 = _5688.x;\n    float _5693 = _5688.z;\n    float2 e = float2(_5691, _5693);\n    if (_5688.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5693)) * ((_5691 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5691)) * ((_5693 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10961 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10966 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10971 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10976 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10979 = _10976.z < 0.5;\n    bool _10987;\n    if (!_10979)\n    {\n        _10987 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10987 = _10979;\n    }\n    if (_10987)\n    {\n        return float3(0.0);\n    }\n    float _10994 = fast::max(_10961.w, 9.9999997473787516355514526367188e-05);\n    float3 _10997 = _10966.xyz;\n    float3 _11001 = _10961.xyz;\n    float3 _11005 = (fa_world_pos - _11001) / float3(_10994);\n    float3 _11014 = fast::min(_11005 + float3(0.5), (_10997 - float3(0.5)) - _11005);\n    float _11023 = fast::min(_11014.x, fast::min(_11014.y, _11014.z));\n    if (!(_11023 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _11038 = _10997 - float3(1.0);\n    float3 _11039 = fast::clamp(_11005, float3(0.0), _11038);\n    float3 _11047 = fast::min(floor(_11039), fast::max(_10997 - float3(2.0), float3(0.0)));\n    float3 _11051 = _11039 - _11047;\n    float3 _11062 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10994));\n    int _11067 = int(_10971.y + 0.5);\n    float _11072 = 0.3257350027561187744140625 * n.y;\n    float _11076 = 0.3257350027561187744140625 * n.z;\n    float _11080 = 0.3257350027561187744140625 * n.x;\n    float _11087 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11094 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11103 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11110 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11123 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11130 = 8 + int(_10976.w);\n    float _11157;\n    float _11170;\n    float _11184;\n    for (int k = 0; k < _11130; k++)\n    {\n        float _11143 = float(k & 1);\n        float _11147 = float((k >> 1) & 1);\n        float _11151 = float((k >> 2) & 1);\n        if (_11143 > 0.5)\n        {\n            _11157 = _11051.x;\n        }\n        else\n        {\n            _11157 = 1.0 - _11051.x;\n        }\n        if (_11147 > 0.5)\n        {\n            _11170 = _11051.y;\n        }\n        else\n        {\n            _11170 = 1.0 - _11051.y;\n        }\n        if (_11151 > 0.5)\n        {\n            _11184 = _11051.z;\n        }\n        else\n        {\n            _11184 = 1.0 - _11051.z;\n        }\n        float _11194 = (_11157 * _11170) * _11184;\n        if (!(_11194 > 0.0))\n        {\n            continue;\n        }\n        float3 _11207 = fast::min(_11047 + float3(_11143, _11147, _11151), _11038);\n        int _11227 = int(((_10971.x + _11207.x) + (_10966.x * (_11207.y + (_10966.y * _11207.z)))) + 0.5);\n        float2 _11241 = float2(float(_11227 % _11067) * 10.0, 1024.0 + (float(_11227 / _11067) * 11.0));\n        float2 param_4 = _11241 + float2(9.5, 10.5);\n        float4 _11249 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11252 = _11249.y < 0.5;\n        bool _11261;\n        if (!_11252)\n        {\n            _11261 = _11249.x > _10976.y;\n        }\n        else\n        {\n            _11261 = _11252;\n        }\n        if (_11261)\n        {\n            continue;\n        }\n        float3 _11273 = _11062 - (_11001 + (_11207 * _10994));\n        float _11276 = length(_11273);\n        float3 _11282 = _11273 / float3(fast::max(_11276, 9.9999997473787516355514526367188e-05));\n        float _11292 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11282, n) + 1.0) * 0.5);\n        float w = _11194 * (_11292 * _11292);\n        float3 param_5 = _11282;\n        float2 param_6 = (_11241 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11311 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11318 = _11276 / fast::max(_10971.z, 9.9999997473787516355514526367188e-05);\n        float _11321 = _11311.x;\n        if (_11318 > _11321)\n        {\n            float _11334 = fast::max(_11311.y - (_11321 * _11321), 0.0);\n            float _11339 = _11318 - _11321;\n            float _11348 = _11334 / fast::max(_11334 + (_11339 * _11339), 9.9999999600419720025001879548654e-13);\n            w *= ((_11348 * _11348) * _11348);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11241 + float2(0.5, 10.5);\n        float2 param_8 = _11241 + float2(1.5, 10.5);\n        float2 param_9 = _11241 + float2(2.5, 10.5);\n        float2 param_10 = _11241 + float2(3.5, 10.5);\n        float2 param_11 = _11241 + float2(4.5, 10.5);\n        float2 param_12 = _11241 + float2(5.5, 10.5);\n        float2 param_13 = _11241 + float2(6.5, 10.5);\n        float2 param_14 = _11241 + float2(7.5, 10.5);\n        float2 param_15 = _11241 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11072)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11076)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11080)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11087)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11094)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11103)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11110)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11123)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_11023 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11471;\n    if (_740.fa_gi.z > 0.5)\n    {\n        _11471 = _10976.x;\n    }\n    else\n    {\n        _11471 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10971.w * _11471);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _11492 = _740.fa_stereo_px.x > 0.0;\n    bool _11500;\n    if (_11492)\n    {\n        _11500 = gl_FragCoord.x >= _740.fa_stereo_px.x;\n    }\n    else\n    {\n        _11500 = _11492;\n    }\n    float4 _11501;\n    if (_11500)\n    {\n        _11501 = _740.fa_camera_pos_r;\n    }\n    else\n    {\n        _11501 = _740.fa_camera_pos;\n    }\n    float3 _11513 = fast::normalize(_11501.xyz - fa_world_pos);\n    int _11518 = int(_740.fa_gi.x + 0.5);\n    int _11523 = int(_740.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11523) && (k < 8); k++)\n    {\n        int param = _11518 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11513;\n        float3 _11548 = fa_gi_grid(param, param_1, param_2, param_3, _740, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11553 = param_3 * left;\n        acc += (_11548 * _11553);\n        left -= _11553;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_740.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11582 = fa_gi_light(param, param_1, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _11582;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _740, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_740.fa_gi_px.x > 0.5)\n    {\n        float4 _11624 = float4(fa_world_pos, 1.0);\n        float2 _11643 = float2(dot(_740.fa_ct_vpx, _11624), dot(_740.fa_ct_vpy, _11624)) / float2(fast::max(dot(_740.fa_ct_vpw, _11624), 9.9999997473787516355514526367188e-05));\n        float _11652;\n        if (_740.fa_ct_a.y > 0.5)\n        {\n            _11652 = (_11643.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11652 = 0.5 - (_11643.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_11643.x * 0.5) + 0.5, _11652) * _740.fa_ct_a.zw), int2(0), int2(_740.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_740.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _740.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _740, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_740.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_740.fa_cl_info.x) + int(_740.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _740, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _740)\n{\n    return li * ((_740.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _740) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8496;\n    if (fa_lm.z > 0.5)\n    {\n        _8496 = 0.0;\n    }\n    else\n    {\n        _8496 = 1.0 - fast::clamp(_740.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8506 = _8496 < 1.0;\n    bool _8512;\n    if (_8506)\n    {\n        int param = li;\n        _8512 = fa_light_baked(param, _740, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _8512 = _8506;\n    }\n    return _8512 ? _8496 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _740) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _740);\n    float3 _8767 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8773;\n    if (fa_light_type(param_2, _740, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8773 = fast::normalize(_8767);\n    }\n    else\n    {\n        _8773 = fast::normalize(_8767 - world_pos);\n    }\n    float3 _8788;\n    if (dot(gn, _8773) < 0.0)\n    {\n        _8788 = -gn;\n    }\n    else\n    {\n        _8788 = gn;\n    }\n    return _8788;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1102 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1115 = (c - (ru * hx)) - p;\n        float3 _1121 = ru * (2.0 * hx);\n        float _1127 = fast::max(dot(_1121, _1121), 9.9999999392252902907785028219223e-09);\n        float _1131 = dot(_1115, _1121);\n        float t = fast::clamp((-_1131) / _1127, 0.0, 1.0);\n        if (_1102)\n        {\n            float _1146 = dot(r, _1121);\n            float _1152 = _1127 - (_1146 * _1146);\n            if (abs(_1152) > (9.9999997473787516355514526367188e-06 * _1127))\n            {\n                t = fast::clamp(((dot(r, _1115) * _1146) - _1131) / _1152, 0.0, 1.0);\n            }\n        }\n        return (p + _1115) + (_1121 * t);\n    }\n    float3 q = p;\n    float _1184 = dot(r, axis);\n    bool _1192;\n    if (_1102)\n    {\n        _1192 = abs(_1184) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1192 = _1102;\n    }\n    if (_1192)\n    {\n        float _1202 = dot(c - p, axis) / _1184;\n        if (_1202 > 0.0)\n        {\n            q = p + (r * _1202);\n        }\n    }\n    float3 _1215 = q - c;\n    float2 xy = float2(dot(_1215, ru), dot(_1215, uu));\n    if (shape > 0.5)\n    {\n        float _1230 = length(xy);\n        if (_1230 > hx)\n        {\n            xy *= (hx / _1230);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _794 = abs(d);\n    float _796 = _794.x;\n    float _798 = _794.y;\n    bool _799 = _796 >= _798;\n    bool _807;\n    if (_799)\n    {\n        _807 = _796 >= _794.z;\n    }\n    else\n    {\n        _807 = _799;\n    }\n    int _808;\n    if (_807)\n    {\n        _808 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _822;\n        if (_798 >= _794.z)\n        {\n            _822 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _822 = (d.z > 0.0) ? 4 : 5;\n        }\n        _808 = _822;\n    }\n    return _808;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1022 = dot(d, right);\n    float _1026 = dot(d, up);\n    float _1037;\n    if (((_1022 * _1022) + (_1026 * _1026)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1037 = precise::atan2(_1026, _1022) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1037 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1037 - floor(_1037)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1268 = fa_light_base(param, _740);\n    bool _1272 = _740.fa_ambient.w > 4.5;\n    int param_1 = _1268;\n    float4 _1276 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1268 + 1;\n    float4 _1281 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1284 = _1281.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1296 = _1272 && (_1284 > 2.5);\n    fa_light_is_area = _1296;\n    bool _1298 = _1284 < 0.5;\n    float3 l;\n    if (_1298)\n    {\n        l = fast::normalize(_1276.xyz);\n        if (_1272)\n        {\n            int param_3 = _1268 + 6;\n            float4 _1312 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1312.z > 0.5)\n            {\n                int param_4 = _1268 + 4;\n                float4 _1322 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1268 + 5;\n                float4 _1327 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1312.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1322.xyz) * _1322.w, (-dot(world_pos, _1327.xyz)) * _1327.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1357 = _1276.xyz;\n        float3 _1359 = _1357 - world_pos;\n        float3 to_light = _1359;\n        float _1362 = length(_1359);\n        float reach = _1362;\n        bool front = true;\n        if (_1296)\n        {\n            int param_8 = _1268 + 7;\n            reach = fast::max(_1362 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1268 + 4;\n            float4 _1386 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1268 + 5;\n            float4 _1391 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1268 + 6;\n            float4 _1396 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1397 = _1396.w;\n            int param_12 = _1268 + 2;\n            float3 _1404 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1406 = _1397 > 1.5;\n            bool _1414;\n            if (!_1406)\n            {\n                _1414 = dot(_1404, to_light) < 0.0;\n            }\n            else\n            {\n                _1414 = _1406;\n            }\n            front = _1414;\n            float3 r = float3(0.0);\n            bool _1420 = _740.fa_stereo_px.x > 0.0;\n            bool _1428;\n            if (_1420)\n            {\n                _1428 = gl_FragCoord.x >= _740.fa_stereo_px.x;\n            }\n            else\n            {\n                _1428 = _1420;\n            }\n            float4 _1429;\n            if (_1428)\n            {\n                _1429 = _740.fa_camera_pos_r;\n            }\n            else\n            {\n                _1429 = _740.fa_camera_pos;\n            }\n            float3 _1442 = _1429.xyz - world_pos;\n            bool _1446 = dot(n, n) > 0.5;\n            bool _1454;\n            if (_1446)\n            {\n                _1454 = dot(_1442, _1442) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1454 = _1446;\n            }\n            if (_1454)\n            {\n                r = reflect(-fast::normalize(_1442), fast::normalize(n));\n            }\n            float3 param_13 = _1357;\n            float3 param_14 = _1404;\n            float3 param_15 = _1386.xyz;\n            float3 param_16 = _1391.xyz;\n            float param_17 = _1386.w;\n            float param_18 = _1391.w;\n            float param_19 = _1397;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1490 = length(to_light);\n        dist = _1490;\n        l = to_light / float3(fast::max(_1490, 9.9999997473787516355514526367188e-05));\n        float _1504 = reach / fast::max(_1276.w, 0.001000000047497451305389404296875);\n        float _1510 = fast::clamp(1.0 - (_1504 * _1504), 0.0, 1.0);\n        float _1512;\n        if (front)\n        {\n            _1512 = _1510 * _1510;\n        }\n        else\n        {\n            _1512 = 0.0;\n        }\n        atten = _1512;\n        bool _1523 = _1284 < 2.5;\n        if ((_1284 > 1.5) && _1523)\n        {\n            int param_22 = _1268 + 2;\n            float4 _1531 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1541 = _1531.w;\n            int param_23 = _1268 + 3;\n            float4 _1546 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1547 = _1546.x;\n            float cos_inner = _1547;\n            if (_1547 > 1.5)\n            {\n                cos_inner = mix(_1541, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1541, cos_inner, dot(-l, fast::normalize(_1531.xyz)));\n        }\n        if (_1272 && (_1284 < 1.5))\n        {\n            int param_24 = _1268 + 6;\n            float4 _1571 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1571.z > 0.5)\n            {\n                float3 _1579 = -to_light;\n                int param_25 = _1268 + 4;\n                int param_26 = _1268 + 5;\n                float3 _1593 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1597 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1606 = float3(dot(_1579, _1593), dot(_1579, _1597), dot(_1579, cross(_1593, _1597)));\n                float3 param_27 = _1606;\n                int _1610 = fa_cube_face(param_27);\n                int param_28 = _1610;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1637 = float2(dot(_1606, cross(param_29, param_30)), dot(_1606, param_30)) / float2(fast::max(dot(_1606, param_29), 9.9999997473787516355514526367188e-05));\n                int _1641 = _1610 / 3;\n                float2 param_31 = _1571.xy + (float2(float(_1610 - (_1641 * 3)), float(_1641)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1637.x), 0.5 - (0.5 * _1637.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1268 + 7;\n            float4 _1671 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1671.z > 0.5)\n            {\n                int param_34 = _1268 + 2;\n                int param_35 = _1268 + 4;\n                int param_36 = _1268 + 5;\n                float2 param_37 = _1671.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1272 && _1523)\n            {\n                int param_42 = _1268 + 6;\n                float4 _1718 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1268 + 7;\n                float4 _1723 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1726 = _1718.z > 0.5;\n                bool _1733;\n                if (!_1726)\n                {\n                    _1733 = _1723.z > 0.5;\n                }\n                else\n                {\n                    _1733 = _1726;\n                }\n                if (_1733)\n                {\n                    int param_44 = _1268 + 2;\n                    float4 _1740 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1744 = fast::normalize(_1740.xyz);\n                    int param_45 = _1268 + 4;\n                    float4 _1749 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1268 + 5;\n                    float4 _1754 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1726)\n                    {\n                        float3 _1762 = -to_light;\n                        float _1769 = _1740.w;\n                        float _1785 = 0.5 / fast::max(dot(_1762, _1744) * (sqrt(fast::max(1.0 - (_1769 * _1769), 0.0)) / fast::max(_1769, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1718.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1762, _1749.xyz) * _1785), 0.5 - (dot(_1762, _1754.xyz) * _1785));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1723.z > 0.5)\n                    {\n                        float2 param_49 = _1723.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1744;\n                        float3 param_52 = _1749.xyz;\n                        float3 param_53 = _1754.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13054 = _1281.xyz * atten;\n    if (_1272)\n    {\n        _13054 *= fa_light_tint;\n    }\n    int _1854;\n    if (_1298)\n    {\n        _1854 = 0;\n    }\n    else\n    {\n        _1854 = ((_1284 > 1.5) && (_1284 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13054, atten, 1.0, dist, _1854 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2606)\n{\n    float _2594;\n    if (i == 0)\n    {\n        _2594 = _2606.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2612;\n        if (i == 1)\n        {\n            _2612 = _2606.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2620;\n            if (i == 2)\n            {\n                _2620 = _2606.fa_shadow_split.z;\n            }\n            else\n            {\n                _2620 = _2606.fa_shadow_split.w;\n            }\n            _2612 = _2620;\n        }\n        _2594 = _2612;\n    }\n    return _2594;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606)\n{\n    int param = (int(_2606.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3063 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2606);\n    int _3066 = entry & 3;\n    float _3069;\n    if (_3066 == 0)\n    {\n        _3069 = _3063.x;\n    }\n    else\n    {\n        float _3077;\n        if (_3066 == 1)\n        {\n            _3077 = _3063.y;\n        }\n        else\n        {\n            float _3085;\n            if (_3066 == 2)\n            {\n                _3085 = _3063.z;\n            }\n            else\n            {\n                _3085 = _3063.w;\n            }\n            _3077 = _3085;\n        }\n        _3069 = _3077;\n    }\n    return _3069;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2606)\n{\n    float _3112 = 0.125 * exp2(float(level0));\n    float _3118 = exp2(float(got - level0));\n    float _3141 = _3112 * _3118;\n    return float4(_2606.fa_vsm_win[got].xy + (floor((page + floor(((_2606.fa_vsm_win[level0].xy - _2606.fa_vsm_win[got].xy) / float2(_3112)) + float2(0.5))) / float2(_3118)) * _3141), _3141, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606)\n{\n    float _3160 = 0.125 * exp2(float(level0));\n    float2 _3169 = floor((at - _2606.fa_vsm_win[level0].xy) / float2(_3160));\n    float _3171 = _3169.x;\n    bool _3172 = _3171 < 0.0;\n    bool _3179;\n    if (!_3172)\n    {\n        _3179 = _3169.y < 0.0;\n    }\n    else\n    {\n        _3179 = _3172;\n    }\n    bool _3186;\n    if (!_3179)\n    {\n        _3186 = _3171 >= 64.0;\n    }\n    else\n    {\n        _3186 = _3179;\n    }\n    bool _3193;\n    if (!_3186)\n    {\n        _3193 = _3169.y >= 64.0;\n    }\n    else\n    {\n        _3193 = _3186;\n    }\n    if (_3193)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3209 = (int2(_2606.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3169)) & int2(63);\n    int param = level0;\n    int param_1 = (_3209.y * 64) + _3209.x;\n    float _3221 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2606);\n    if (_3221 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3233 = (int(_3221 + 0.5) >> 14) & 15;\n    if (_3233 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3233;\n        float2 param_4 = _3169;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2606).xyz, _3221);\n    }\n    return float4(_2606.fa_vsm_win[level0].xy + (_3169 * _3160), _3160, _3221);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2606)\n{\n    int _3270 = int(found.w + 0.5);\n    int _3278 = (_3270 & 16383) - 1;\n    int _3284 = int(_2606.fa_vsm_az.w + 0.5);\n    float _3288 = found.z * 0.0078125;\n    float _3293;\n    if (_2606.fa_shadow_bias.y > 0.0)\n    {\n        _3293 = _2606.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3293 = found.z * 0.01171875;\n    }\n    float _3306 = _3293 * b.z;\n    int _3332 = _3278 / _3284;\n    float2 _3343 = float2(float(_3278 - (_3332 * _3284)), float(_3332)) * 136.0;\n    uv = ((_3343 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3306)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2606.fa_vsm_atlas.xy;\n    rect = float4((_3343 + float2(0.5)) / _2606.fa_vsm_atlas.xy, (_3343 + float2(135.5)) / _2606.fa_vsm_atlas.xy);\n    float _3377 = fast::max(_2606.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3382;\n    if (_2606.fa_shadow_bias.x > 0.0)\n    {\n        _3382 = _2606.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3382 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3306)) - _2606.fa_vsm_ax.w) * _2606.fa_vsm_ay.w, 0.0, 1.0) - ((_3382 * (1.0 + (0.5 * b.w))) / _3377), _3288, _3377, ((_3288 * fast::min(b.w, 3.0)) * 0.5) / _3377);\n    fa_vsm_fresh = float(_3270 >> 18);\n    return (_3270 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2606)\n{\n    float _2910 = fast::max(_2606.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2915 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2921 = sqrt(1.0 - (_2915 * _2915));\n    float _2929 = fast::min(_2921 / fast::max(_2915, 0.20000000298023223876953125), 4.0);\n    float _2934;\n    if (_2606.fa_shadow_bias.y > 0.0)\n    {\n        _2934 = _2606.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2934 = 1.5 * _2606.fa_shadow_info[ci].x;\n    }\n    float4 _2959 = _2606.fa_shadow_mat[ci] * float4(world + (n * (_2934 * _2921)), 1.0);\n    rect = _2606.fa_shadow_rect[ci];\n    uv = _2959.xy;\n    z = float4(0.0);\n    float _2967 = _2959.x;\n    bool _2970 = _2967 < rect.x;\n    bool _2979;\n    if (!_2970)\n    {\n        _2979 = _2967 > rect.z;\n    }\n    else\n    {\n        _2979 = _2970;\n    }\n    bool _2988;\n    if (!_2979)\n    {\n        _2988 = _2959.y < rect.y;\n    }\n    else\n    {\n        _2988 = _2979;\n    }\n    bool _2997;\n    if (!_2988)\n    {\n        _2997 = _2959.y > rect.w;\n    }\n    else\n    {\n        _2997 = _2988;\n    }\n    bool _3004;\n    if (!_2997)\n    {\n        _3004 = _2959.z > 1.0;\n    }\n    else\n    {\n        _3004 = _2997;\n    }\n    if (_3004)\n    {\n        return false;\n    }\n    float _3013;\n    if (_2606.fa_shadow_bias.x > 0.0)\n    {\n        _3013 = _2606.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3013 = 1.5 * _2606.fa_shadow_info[ci].x;\n    }\n    z = float4(_2959.z - ((_3013 * (1.0 + (0.5 * _2929))) / _2910), _2606.fa_shadow_info[ci].x, _2910, ((_2606.fa_shadow_info[ci].x * fast::min(_2929, 3.0)) * 0.5) / _2910);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2653 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2657;\n    if (conv.x < 0.5)\n    {\n        _2657 = _2653;\n    }\n    else\n    {\n        _2657 = (conv.y * conv.z) / (conv.z - (_2653 * (conv.z - conv.y)));\n    }\n    return _2657;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740)\n{\n    float _2558;\n    if (gl_FragCoord.x >= _740.fa_stereo_px.x)\n    {\n        _2558 = _740.fa_stereo_px.x;\n    }\n    else\n    {\n        _2558 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2558, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, sampler fa_shadow_smp, constant fa_shadows& _2606, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2703 = fa_shadow_noise(gl_FragCoord, _740) * 6.283185482025146484375;\n    float2 _2709 = float2(cos(_2703), sin(_2703));\n    float2 dir = _2709;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2718;\n        if (k < 0.0)\n        {\n            _2718 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2718 = k;\n        }\n        float _2741 = fast::clamp((_2718 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2759 = sqrt((float(i) + 0.5) * 0.0625) * _2741;\n            float2 param_3 = uv + (dir * (_2606.fa_shadow_bias.zw * _2759));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2773 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2773 < (zr - (_2759 * plane)))\n            {\n                sum += _2773;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2801 = sum / cnt;\n        float _2811;\n        if (k < 0.0)\n        {\n            _2811 = (-k) / fast::max(_2801, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2811 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2801, 0.0) * unit) * _2811) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2709;\n    }\n    float lit = 0.0;\n    int _2845 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2845; i_1++)\n    {\n        float _2864 = sqrt((float(i_1) + 0.5) / float(_2845)) * radius;\n        float2 param_7 = uv + (dir * (_2606.fa_shadow_bias.zw * _2864));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2864 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2845);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606, texture2d<float> fa_shadow_tex)\n{\n    if (_740.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4366 = int(_2606.fa_shadow_cfg.x + 0.5);\n    if (_4366 < 1)\n    {\n        return 1.0;\n    }\n    bool _4375 = _2606.fa_shadow_lcfg.y > 0.5;\n    float _4385 = dot(world - _2606.fa_shadow_eye.xyz, _2606.fa_shadow_fwd.xyz);\n    float _4388;\n    if (_4375)\n    {\n        _4388 = _2606.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4366 - 1;\n        _4388 = fa_shadow_split_at(param, _2606);\n    }\n    if (_4385 > _4388)\n    {\n        return 1.0;\n    }\n    int _4410 = int(_2606.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4375)\n    {\n        int _4427 = int(_2606.fa_vsm_sel.w + 0.5);\n        float _4442 = log2(fast::max(((_2606.fa_vsm_sel.x * _4385) + _2606.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2606.fa_vsm_sel.z;\n        int _4447 = clamp(int(floor(_4442)), 0, _4427);\n        own = _4447;\n        if (((_2606.fa_shadow_cfg.y > 0.0) && (_4442 > 0.0)) && (_4447 < _4427))\n        {\n            t = fast::clamp((fract(_4442) - (1.0 - _2606.fa_shadow_cfg.y)) / _2606.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4472 = (_4410 == 2) && (own < _4427);\n        wide = _4472;\n        int _4474;\n        if (_4472)\n        {\n            _4474 = min((own + 2), _4427);\n        }\n        else\n        {\n            _4474 = own;\n        }\n        m = _4474;\n        end = _4427 + 1;\n        tries = _4427 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4490 = _4366 > 1;\n        bool _4497;\n        if (_4490)\n        {\n            _4497 = _4385 > _2606.fa_shadow_split.x;\n        }\n        else\n        {\n            _4497 = _4490;\n        }\n        if (_4497)\n        {\n            m = 1;\n        }\n        bool _4501 = _4366 > 2;\n        bool _4508;\n        if (_4501)\n        {\n            _4508 = _4385 > _2606.fa_shadow_split.y;\n        }\n        else\n        {\n            _4508 = _4501;\n        }\n        if (_4508)\n        {\n            m = 2;\n        }\n        bool _4512 = _4366 > 3;\n        bool _4519;\n        if (_4512)\n        {\n            _4519 = _4385 > _2606.fa_shadow_split.z;\n        }\n        else\n        {\n            _4519 = _4512;\n        }\n        if (_4519)\n        {\n            m = 3;\n        }\n        int _4523 = min(_4366, 4);\n        end = _4523;\n        tries = _4523;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4375)\n    {\n        pa = float4(dot(world, _2606.fa_vsm_ax.xyz), dot(world, _2606.fa_vsm_ay.xyz), dot(n, _2606.fa_vsm_ax.xyz), dot(n, _2606.fa_vsm_ay.xyz));\n        float _4559 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4565 = sqrt(1.0 - (_4559 * _4559));\n        pb = float4(dot(world, _2606.fa_vsm_az.xyz), dot(n, _2606.fa_vsm_az.xyz), _4565, fast::min(_4565 / fast::max(_4559, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4658;\n    int _4729;\n    float _4757;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4375)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4612 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2606);\n            float _4614 = _4612.w;\n            bool _4615 = _4614 >= 0.0;\n            has = _4615;\n            none = (_4614 > (-1.5)) && (!_4615);\n            if (_4615)\n            {\n                float4 param_3 = _4612;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4635 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2606);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4635;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4651 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2606);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4651;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4658 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4658 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4410;\n            float param_25 = _2606.fa_shadow_cfg.w;\n            float param_26 = _4658;\n            float _4700 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _740, fa_shadow_smp, _2606, fa_shadow_tex);\n            v = _4700;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4729 = end;\n            }\n            else\n            {\n                _4729 = m + 1;\n            }\n            m = _4729;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4375)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2606.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4757 = fa_shadow_split_at(param_27, _2606);\n                }\n                else\n                {\n                    _4757 = _2606.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4776 = _2606.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2606) - _4757, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4385 - (fa_shadow_split_at(param_29, _2606) - _4776)) / _4776, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4375)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4375)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4825 = fast::max(_2606.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2606.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4385 - (_2606.fa_shadow_split.x - _4825)) / _4825, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4846;\n        if ((found + 1) < _4366)\n        {\n            _4846 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4846 = 1.0;\n        }\n        s = mix(s, _4846, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5018 = _740.fa_ct_b.y > 0.5;\n    bool _5024;\n    if (_5018)\n    {\n        _5024 = _740.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5024 = _5018;\n    }\n    if (_5024)\n    {\n        float _5038 = dot(_740.fa_ct_fwd.xyz, fa_world_pos) + _740.fa_ct_fwd.w;\n        float4 _5046 = float4(fa_world_pos, 1.0);\n        float _5052 = dot(_740.fa_ct_vpw, _5046);\n        if (_5052 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5071 = float2(dot(_740.fa_ct_vpx, _5046), dot(_740.fa_ct_vpy, _5046)) / float2(_5052);\n            float _5076 = (_5071.x * 0.5) + 0.5;\n            float _5080;\n            if (_740.fa_ct_a.y > 0.5)\n            {\n                _5080 = (_5071.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5080 = 0.5 - (_5071.y * 0.5);\n            }\n            bool _5096 = _5076 >= 0.0;\n            bool _5102;\n            if (_5096)\n            {\n                _5102 = _5076 < 1.0;\n            }\n            else\n            {\n                _5102 = _5096;\n            }\n            bool _5108;\n            if (_5102)\n            {\n                _5108 = _5080 >= 0.0;\n            }\n            else\n            {\n                _5108 = _5102;\n            }\n            bool _5114;\n            if (_5108)\n            {\n                _5114 = _5080 < 1.0;\n            }\n            else\n            {\n                _5114 = _5108;\n            }\n            if (_5114)\n            {\n                float4 _5139 = fa_screen_tex.read(uint2(clamp(int2(float2(_5076, _5080) * _740.fa_ct_a.zw), int2(0), int2(_740.fa_ct_a.zw) - int2(1))), 0);\n                bool _5142 = _5139.w > 0.5;\n                bool _5158;\n                if (_5142)\n                {\n                    _5158 = abs(_5038 - _5139.x) <= (((0.00200000009499490261077880859375 * _5038) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5158 = _5142;\n                }\n                if (_5158)\n                {\n                    rt_hit = true;\n                    rt_vis = _5139.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5165 = !rt_hit;\n    bool _5172;\n    if (!_5165)\n    {\n        _5172 = _740.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5172 = _5165;\n    }\n    if (_5172)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5181 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, _2606, fa_shadow_tex);\n        sun = _5181;\n    }\n    if (rt_hit)\n    {\n        float _5188;\n        if (_740.fa_ct_b.z > 0.5)\n        {\n            _5188 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5188 = rt_vis;\n        }\n        return _5188;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5211 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5214 = _5211.w > 0.5;\n    bool _5224;\n    if (_5214)\n    {\n        _5224 = abs(d - _5211.x) <= tol;\n    }\n    else\n    {\n        _5224 = _5214;\n    }\n    if (_5224)\n    {\n        best = fast::min(best, mod(floor(_5211.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3441 = int(face.y + 0.5);\n    int _3452 = 32 >> _3441;\n    int _3455 = 32 >> ((want < _3441) ? _3441 : want);\n    int n = _3455;\n    float2 _3467 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3479 = int2(fast::clamp(floor(_3467 * float(_3455)), float2(0.0), float2(float(_3455 - 1))));\n    int2 page = _3479;\n    int _3497 = (((((_3452 * _3452) - (_3455 * _3455)) * 4) / 3) + (_3479.y * _3455)) + _3479.x;\n    int param = int(face.x + 0.5) + (_3497 >> 2);\n    float4 _3507 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3510 = _3497 & 3;\n    float _3514;\n    if (_3510 == 0)\n    {\n        _3514 = _3507.x;\n    }\n    else\n    {\n        float _3522;\n        if (_3510 == 1)\n        {\n            _3522 = _3507.y;\n        }\n        else\n        {\n            float _3530;\n            if (_3510 == 2)\n            {\n                _3530 = _3507.z;\n            }\n            else\n            {\n                _3530 = _3507.w;\n            }\n            _3522 = _3530;\n        }\n        _3514 = _3522;\n    }\n    if (_3514 < 0.5)\n    {\n        return -1;\n    }\n    int _3549 = int(_3514 + 0.5);\n    int _3553 = (_3549 >> 14) & 15;\n    int _3555 = 32 >> _3553;\n    n = _3555;\n    float _3558 = float(_3555);\n    page = int2(fast::clamp(floor(_3467 * _3558), float2(0.0), float2(float(_3555 - 1))));\n    int _3570 = (_3549 & 16383) - 1;\n    int _3575 = int(_2606.fa_vsm_az.w + 0.5);\n    float _3586 = ((2.0 * face.z) * q.z) / (_3558 * 128.0);\n    float _3591;\n    if (biases.y > 0.0)\n    {\n        _3591 = biases.y;\n    }\n    else\n    {\n        _3591 = 1.5 * _3586;\n    }\n    float3 _3605 = q + (dq * _3591);\n    float _3613 = _3605.z;\n    int _3633 = _3570 / _3575;\n    float2 _3643 = float2(float(_3570 - (_3633 * _3575)), float(_3633)) * 136.0;\n    uv = ((_3643 + float2(4.0)) + fast::clamp(((((_3605.xy / float2((2.0 * face.z) * fast::max(_3613, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2606.fa_vsm_atlas.xy;\n    rect = float4((_3643 + float2(0.5)) / _2606.fa_vsm_atlas.xy, (_3643 + float2(135.5)) / _2606.fa_vsm_atlas.xy);\n    float _3673;\n    if (biases.x > 0.0)\n    {\n        _3673 = biases.x;\n    }\n    else\n    {\n        _3673 = 1.5 * _3586;\n    }\n    z = float4(_3613 - (_3673 * (1.0 + (0.5 * biases.z))), _3586, (_3586 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3549 >> 18);\n    return _3553;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606, texture2d<float> fa_shadow_tex)\n{\n    bool _3707 = _740.fa_pbr.z < 0.5;\n    bool _3714;\n    if (!_3707)\n    {\n        _3714 = _2606.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3714 = _3707;\n    }\n    if (_3714)\n    {\n        return 1.0;\n    }\n    int param = (int(_2606.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3727 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3728 = _3727.x;\n    if (_3728 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3737 = int(_3728 + 0.5);\n    int param_1 = _3737;\n    float4 _3741 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3737 + 1;\n    float4 _3746 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3749 = _3741.y;\n    if (_3749 > 0.0)\n    {\n        float _3766 = 1.0 - smoothstep(0.75 * _3749, _3749, length(world - _2606.fa_shadow_eye.xyz));\n        fade = _3766;\n        if (_3766 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3774 = _3741.x;\n    bool _3775 = _3774 > 2.5;\n    int face = 0;\n    bool _3779 = _3774 > 3.5;\n    bool _3791;\n    if (!_3779)\n    {\n        bool _3784 = !_3775;\n        bool _3790;\n        if (_3784)\n        {\n            _3790 = _3774 > 1.5;\n        }\n        else\n        {\n            _3790 = _3784;\n        }\n        _3791 = _3790;\n    }\n    else\n    {\n        _3791 = _3779;\n    }\n    if (_3791)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3805 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3811 = sqrt(1.0 - (_3805 * _3805));\n    int _3816 = int(_3741.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3775)\n    {\n        int param_4 = _3737 + 2;\n        float4 _3835 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3737 + 3) + face;\n        float4 _3842 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3842.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3853 = world - lpos;\n        float3 axis;\n        if (_3779)\n        {\n            int param_6 = face;\n            float3 param_7 = _3853;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3811;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3737 + 4;\n            float3 _3883 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3737 + 5;\n            float3 _3889 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3737 + 6;\n            float3 _3895 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3853, _3883), dot(_3853, _3889), dot(_3853, _3895));\n            float3 _3915 = float3(dot(n, _3883), dot(n, _3889), dot(n, _3895));\n            axis = _3915;\n            dq = _3915 * _3811;\n        }\n        planes = _3835.xy;\n        bool _3925 = q.z < _3835.x;\n        bool _3934;\n        if (!_3925)\n        {\n            _3934 = q.z > planes.y;\n        }\n        else\n        {\n            _3934 = _3925;\n        }\n        bool _3947;\n        if (!_3934)\n        {\n            _3947 = abs(q.x) > (_3835.w * q.z);\n        }\n        else\n        {\n            _3947 = _3934;\n        }\n        bool _3960;\n        if (!_3947)\n        {\n            _3960 = abs(q.y) > (_3835.w * q.z);\n        }\n        else\n        {\n            _3960 = _3947;\n        }\n        if (_3960)\n        {\n            return 1.0;\n        }\n        float _3967 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3746.xy, fast::min(sqrt(1.0 - (_3967 * _3967)) / fast::max(abs(dot(n, _3853)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3842.xy, _3835.w, 0.0);\n        int _4040 = clamp(int(floor(log2(fast::max(fast::max((_2606.fa_vsm_sel.x * dot(world - _2606.fa_shadow_eye.xyz, _2606.fa_shadow_fwd.xyz)) + _2606.fa_vsm_sel.y, 0.0) / fast::max(_3835.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3746.z)), int(_3842.z + 0.5), 5);\n        own = _4040;\n        bool _4045 = (_3816 == 2) && (_4040 < 5);\n        wide = _4045;\n        tries = _4045 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4054 = (_3737 + 2) + (face * 6);\n        int param_15 = _4054;\n        int param_16 = _4054 + 1;\n        int param_17 = _4054 + 3;\n        float4 _4068 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4054 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4054 + 5;\n        float4 _4077 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4089 = _4077.x * fast::max(dot(_4068, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4106 = fast::clamp(dot(n, _4068.xyz), -1.0, 1.0);\n        float _4125 = fast::min(sqrt(1.0 - (_4106 * _4106)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4068, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4128 = _3746.y;\n        float _4130;\n        if (_4128 > 0.0)\n        {\n            _4130 = _4128;\n        }\n        else\n        {\n            _4130 = 1.5 * _4089;\n        }\n        float4 _4150 = float4(world + (n * (_4130 * _3811)), 1.0);\n        float _4154 = dot(_4068, _4150);\n        if (_4154 < _4077.y)\n        {\n            return 1.0;\n        }\n        float2 _4171 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4150), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4150)) / float2(_4154);\n        uv = _4171;\n        bool _4176 = _4171.x < rect.x;\n        bool _4185;\n        if (!_4176)\n        {\n            _4185 = uv.x > rect.z;\n        }\n        else\n        {\n            _4185 = _4176;\n        }\n        bool _4194;\n        if (!_4185)\n        {\n            _4194 = uv.y < rect.y;\n        }\n        else\n        {\n            _4194 = _4185;\n        }\n        bool _4203;\n        if (!_4194)\n        {\n            _4203 = uv.y > rect.w;\n        }\n        else\n        {\n            _4203 = _4194;\n        }\n        if (_4203)\n        {\n            return 1.0;\n        }\n        float _4209 = _3746.x;\n        float _4211;\n        if (_4209 > 0.0)\n        {\n            _4211 = _4209;\n        }\n        else\n        {\n            _4211 = 1.5 * _4089;\n        }\n        z = float4(_4154 - (_4211 * (1.0 + (0.5 * _4125))), _4089, (_4089 * fast::min(_4125, 3.0)) * 0.5, 0.0);\n        planes = _4077.yz;\n    }\n    float s = -1.0;\n    int _4251;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4283;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3775)\n        {\n            if (wide)\n            {\n                _4251 = min((own + 2), 5);\n            }\n            else\n            {\n                _4251 = own;\n            }\n            int param_20 = _4251;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4272 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2606);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4272;\n            if (_4272 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4283 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4283 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3816;\n        float param_37 = _3741.w;\n        float param_38 = _4283;\n        float _4326 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, gl_FragCoord, _740, fa_shadow_smp, _2606, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4326 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4326;\n        if (_3775)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4346;\n    if (s < 0.0)\n    {\n        _4346 = 1.0;\n    }\n    else\n    {\n        _4346 = mix(1.0, s, fade);\n    }\n    return _4346;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5244 = _740.fa_ct_b.w > 0.5;\n    bool _5250;\n    if (_5244)\n    {\n        _5250 = _740.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5250 = _5244;\n    }\n    bool _5256;\n    if (_5250)\n    {\n        _5256 = _2606.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5256 = _5250;\n    }\n    if (_5256)\n    {\n        int param = (int(_2606.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5268 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5269 = _5268.z;\n        if (_5269 > 0.5)\n        {\n            traced = true;\n            float _5282 = dot(_740.fa_ct_fwd.xyz, world) + _740.fa_ct_fwd.w;\n            float _5288 = ((0.00200000009499490261077880859375 * _5282) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5294 = float4(world, 1.0);\n            float _5299 = dot(_740.fa_ct_vpw, _5294);\n            if (_5299 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5316 = float2(dot(_740.fa_ct_vpx, _5294), dot(_740.fa_ct_vpy, _5294)) / float2(_5299);\n                float _5321 = (_5316.x * 0.5) + 0.5;\n                float _5325;\n                if (_740.fa_ct_a.y > 0.5)\n                {\n                    _5325 = (_5316.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5325 = 0.5 - (_5316.y * 0.5);\n                }\n                bool _5341 = _5321 >= 0.0;\n                bool _5347;\n                if (_5341)\n                {\n                    _5347 = _5321 < 1.0;\n                }\n                else\n                {\n                    _5347 = _5341;\n                }\n                bool _5353;\n                if (_5347)\n                {\n                    _5353 = _5325 >= 0.0;\n                }\n                else\n                {\n                    _5353 = _5347;\n                }\n                bool _5359;\n                if (_5353)\n                {\n                    _5359 = _5325 < 1.0;\n                }\n                else\n                {\n                    _5359 = _5353;\n                }\n                if (_5359)\n                {\n                    int2 _5366 = int2(_740.fa_ct_a.zw);\n                    int2 _5377 = clamp(int2(float2(_5321, _5325) * _740.fa_ct_a.zw), int2(0), _5366 - int2(1));\n                    float _5381;\n                    if (_5269 < 1.5)\n                    {\n                        _5381 = 1.0;\n                    }\n                    else\n                    {\n                        _5381 = (_5269 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5396 = fa_screen_tex.read(uint2(_5377), 0);\n                    bool _5399 = _5396.w > 0.5;\n                    bool _5409;\n                    if (_5399)\n                    {\n                        _5409 = abs(_5282 - _5396.x) <= _5288;\n                    }\n                    else\n                    {\n                        _5409 = _5399;\n                    }\n                    if (_5409)\n                    {\n                        best = mod(floor(_5396.z / _5381), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5377 + int2(-1);\n                        int2 param_2 = _5366;\n                        float param_3 = _5282;\n                        float param_4 = _5288;\n                        float param_5 = _5381;\n                        float param_6 = best;\n                        float _5434 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5434;\n                        int2 param_7 = _5377 + int2(0, -1);\n                        int2 param_8 = _5366;\n                        float param_9 = _5282;\n                        float param_10 = _5288;\n                        float param_11 = _5381;\n                        float param_12 = _5434;\n                        float _5449 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5449;\n                        int2 param_13 = _5377 + int2(1, -1);\n                        int2 param_14 = _5366;\n                        float param_15 = _5282;\n                        float param_16 = _5288;\n                        float param_17 = _5381;\n                        float param_18 = _5449;\n                        float _5464 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5464;\n                        int2 param_19 = _5377 + int2(-1, 0);\n                        int2 param_20 = _5366;\n                        float param_21 = _5282;\n                        float param_22 = _5288;\n                        float param_23 = _5381;\n                        float param_24 = _5464;\n                        float _5479 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5479;\n                        int2 param_25 = _5377 + int2(1, 0);\n                        int2 param_26 = _5366;\n                        float param_27 = _5282;\n                        float param_28 = _5288;\n                        float param_29 = _5381;\n                        float param_30 = _5479;\n                        float _5494 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5494;\n                        int2 param_31 = _5377 + int2(-1, 1);\n                        int2 param_32 = _5366;\n                        float param_33 = _5282;\n                        float param_34 = _5288;\n                        float param_35 = _5381;\n                        float param_36 = _5494;\n                        float _5509 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5509;\n                        int2 param_37 = _5377 + int2(0, 1);\n                        int2 param_38 = _5366;\n                        float param_39 = _5282;\n                        float param_40 = _5288;\n                        float param_41 = _5381;\n                        float param_42 = _5509;\n                        float _5524 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5524;\n                        int2 param_43 = _5377 + int2(1);\n                        int2 param_44 = _5366;\n                        float param_45 = _5282;\n                        float param_46 = _5288;\n                        float param_47 = _5381;\n                        float param_48 = _5524;\n                        float _5539 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5539;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5542 = !traced;\n    bool _5549;\n    if (!_5542)\n    {\n        _5549 = _740.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5549 = _5542;\n    }\n    if (_5549)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5562 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, _2606, fa_shadow_tex);\n        m = _5562;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2606, texture2d<float> fa_screen_tex)\n{\n    bool _7694 = _740.fa_ct_a.x < 0.5;\n    bool _7701;\n    if (!_7694)\n    {\n        _7701 = _2606.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7701 = _7694;\n    }\n    if (_7701)\n    {\n        return 1.0;\n    }\n    int param = (int(_2606.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7714 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7715 = _7714.y;\n    float len = _7715;\n    if (_7715 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7725 = _740.fa_stereo_px.x > 0.0;\n    bool _7733;\n    if (_7725)\n    {\n        _7733 = gl_FragCoord.x >= _740.fa_stereo_px.x;\n    }\n    else\n    {\n        _7733 = _7725;\n    }\n    float4 _7734;\n    if (_7733)\n    {\n        _7734 = _740.fa_camera_pos_r;\n    }\n    else\n    {\n        _7734 = _740.fa_camera_pos;\n    }\n    float _7745 = length(world - _7734.xyz);\n    float _7754 = 1.0 - smoothstep(0.5 * _740.fa_ct_b.x, _740.fa_ct_b.x, _7745);\n    if (_7754 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7760 = len;\n    float _7763 = fast::min(_7760, 0.89999997615814208984375 * dist);\n    len = _7763;\n    float _7768 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7745);\n    float _7773 = _7768 + (0.5 * _7763);\n    float3 _7779 = world + (gn * _7768);\n    float _7781 = fa_shadow_noise(gl_FragCoord, _740);\n    float occ = 0.0;\n    float _7842;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7796 = (float(k) + _7781) * 0.083333335816860198974609375;\n        float3 _7804 = _7779 + (l * (_7796 * len));\n        float4 _7810 = float4(_7804, 1.0);\n        float _7815 = dot(_740.fa_ct_vpw, _7810);\n        if (_7815 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7833 = float2(dot(_740.fa_ct_vpx, _7810), dot(_740.fa_ct_vpy, _7810)) / float2(_7815);\n        float _7837 = _7833.x * 0.5;\n        float _7838 = _7837 + 0.5;\n        if (_740.fa_ct_a.y > 0.5)\n        {\n            _7842 = (_7833.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7842 = 0.5 - (_7833.y * 0.5);\n        }\n        bool _7858 = _7838 < 0.0;\n        bool _7865;\n        if (!_7858)\n        {\n            _7865 = _7838 >= 1.0;\n        }\n        else\n        {\n            _7865 = _7858;\n        }\n        bool _7872;\n        if (!_7865)\n        {\n            _7872 = _7842 < 0.0;\n        }\n        else\n        {\n            _7872 = _7865;\n        }\n        bool _7879;\n        if (!_7872)\n        {\n            _7879 = _7842 >= 1.0;\n        }\n        else\n        {\n            _7879 = _7872;\n        }\n        if (_7879)\n        {\n            break;\n        }\n        float4 _7903 = fa_screen_tex.read(uint2(clamp(int2(float2(_7838, _7842) * _740.fa_ct_a.zw), int2(0), int2(_740.fa_ct_a.zw) - int2(1))), 0);\n        if (_7903.w < 0.5)\n        {\n            continue;\n        }\n        float _7921 = (dot(_740.fa_ct_fwd.xyz, _7804) + _740.fa_ct_fwd.w) - _7903.x;\n        if ((_7921 > _7768) && (_7921 < _7773))\n        {\n            occ = fast::max(occ, (1.0 - (_7796 * _7796)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7838, 0.5 - _7837), fast::min(_7842, 1.0 - _7842))));\n        }\n    }\n    return 1.0 - (occ * _7754);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _2606, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8579 = fa_baked_keep(param, _740, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8579 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _740, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8605 = fa_light_sample_n(param_2, param_3, param_4, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _13137 = _8605.color;\n    float _13138 = _8605.attenuation;\n    float _13139 = _8605.shadow;\n    bool _8609 = shadow_always || fa_light_is_area;\n    bool _8616;\n    if (!_8609)\n    {\n        _8616 = _2606.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    bool _8625;\n    if (!_8616)\n    {\n        _8625 = dot(seen, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8625 = _8616;\n    }\n    bool _8634;\n    if (!_8625)\n    {\n        _8634 = dot(coat, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8634 = _8625;\n    }\n    bool _8641;\n    if (_8634)\n    {\n        _8641 = _8605.type == 0;\n    }\n    else\n    {\n        _8641 = _8634;\n    }\n    if (_8641 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8605.direction;\n        float _8652 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, _2606, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13139 = _8652;\n        _13137 *= _8652;\n    }\n    else\n    {\n        bool _8667;\n        if (_8634)\n        {\n            _8667 = _8605.type != 0;\n        }\n        else\n        {\n            _8667 = _8634;\n        }\n        bool _8673;\n        if (_8667)\n        {\n            _8673 = _13138 > 0.0;\n        }\n        else\n        {\n            _8673 = _8667;\n        }\n        if (_8673)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _740);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8605.direction;\n            float _8692 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, _2606, fa_shadow_tex, fa_screen_tex);\n            _13139 = _8692;\n            _13137 *= _8692;\n        }\n    }\n    bool _8706;\n    if (_8634)\n    {\n        _8706 = _740.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8706 = _8634;\n    }\n    bool _8712;\n    if (_8706)\n    {\n        _8712 = _13138 > 0.0;\n    }\n    else\n    {\n        _8712 = _8706;\n    }\n    if (_8712)\n    {\n        float _8719;\n        if (_8605.type == 0)\n        {\n            _8719 = 1000000000.0;\n        }\n        else\n        {\n            _8719 = _8605._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8605.direction;\n        float param_18 = _8719;\n        float _8737 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, _2606, fa_screen_tex);\n        _13139 *= _8737;\n        _13137 *= _8737;\n    }\n    float _8750 = _13138;\n    float _8751 = _8750 * _8579;\n    _13138 = _8751;\n    float3 _8755 = _13137;\n    float3 _8756 = _8755 * _8579;\n    _13137 = _8756;\n    return LightSample{ _8605.direction, _8756, _8751, _13139, _8605._distance, _8605.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8827 = v - (n * dot(v, n));\n    float3 t = _8827;\n    float _8831 = dot(_8827, _8827);\n    float l2 = _8831;\n    if (_8831 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8841;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8841 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8841 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8841;\n        l2 = dot(_8841, _8841);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9228;\n    if ((j == 0) || (j == 7))\n    {\n        _9228 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9238;\n        if ((j == 3) || (j == 4))\n        {\n            _9238 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9238 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9228 = _9238;\n    }\n    float _9259;\n    if ((j == 1) || (j == 2))\n    {\n        _9259 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9268;\n        if ((j == 5) || (j == 6))\n        {\n            _9268 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9268 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9259 = _9268;\n    }\n    return (pc + (ex * _9228)) + (ey * _9259);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8876 = dot(a, a);\n    float _8880 = dot(b, b);\n    if ((_8876 < 1.0000000195414813782625560981111e-24) || (_8880 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8894 = a * rsqrt(_8876);\n    float3 _8899 = b * rsqrt(_8880);\n    float _8903 = dot(_8894, _8899);\n    float _8906 = abs(_8903);\n    float g = (((((((((((0.0416471660137176513671875 * _8906) - 0.1924748718738555908203125) * _8906) + 0.4179156124591827392578125) * _8906) - 0.616057217121124267578125) * _8906) + 0.777722418308258056640625) * _8906) - 0.999542415142059326171875) * _8906) + 1.570791721343994140625;\n    if (_8903 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8903 * _8903), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8894, _8899) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8963 = a.z > 0.0;\n    bool _8967 = b.z > 0.0;\n    if (_8963 && _8967)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8963 != _8967)\n        {\n            float3 _9002 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9002.z = 0.0;\n            if (_8963)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9002;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9002;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9002;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9002;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9051 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9077 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9103 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9129 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9051;\n    float3 param_1 = _9077;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9077;\n    float3 param_7 = _9103;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9103;\n    float3 param_13 = _9129;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9129;\n    float3 param_19 = _9051;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9297 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9315;\n    for (int k = 0; k < (2 * _9297); k++)\n    {\n        bool _9312 = k >= _9297;\n        if (_9312)\n        {\n            _9315 = k - _9297;\n        }\n        else\n        {\n            _9315 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9297 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9361 = 2 * _9315;\n            int param_4 = _9361 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9361 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9361 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9312));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9409 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9312)\n        {\n            float2 _13461 = sum;\n            _13461.y = _13461.y + _9409;\n            sum = _13461;\n        }\n        else\n        {\n            float2 _13464 = sum;\n            _13464.x = _13464.x + _9409;\n            sum = _13464;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9433 = fa_light_base(param, _740);\n    int param_1 = _9433;\n    int param_2 = _9433 + 1;\n    int param_3 = _9433 + 2;\n    int param_4 = _9433 + 4;\n    float4 _9455 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9433 + 5;\n    float4 _9460 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9433 + 6;\n    float4 _9465 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9466 = _9465.w;\n    float3 _9471 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9473 = _9466 < 1.5;\n    bool _9480;\n    if (_9473)\n    {\n        _9480 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9471) >= 0.0;\n    }\n    else\n    {\n        _9480 = _9473;\n    }\n    if (_9480)\n    {\n        return float3(0.0);\n    }\n    bool _9489 = (_9466 > 0.5) && _9473;\n    float _9493 = _9489 ? 1.0539000034332275390625 : 1.0;\n    float3 _9496 = _9455.xyz;\n    float _9498 = _9455.w;\n    float3 _9504 = _9460.xyz;\n    float _9506 = _9460.w;\n    float3 up = _9504 * (_9506 * _9493);\n    float _9512;\n    if (_9489)\n    {\n        _9512 = (3.1415927410125732421875 * _9498) * _9498;\n    }\n    else\n    {\n        _9512 = (4.0 * _9498) * _9506;\n    }\n    if (_9466 > 1.5)\n    {\n        float3 _9538 = cross(_9496, -_9471);\n        float3 perp = _9538;\n        float _9542 = dot(_9538, _9538);\n        float3 _9545;\n        if (_9542 > 1.0000000133514319600180897396058e-10)\n        {\n            _9545 = perp * rsqrt(_9542);\n        }\n        else\n        {\n            _9545 = _9504;\n        }\n        perp = _9545;\n        up = _9545 * _9506;\n    }\n    float _9566 = fast::max(_9512, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9576 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9576;\n    float3 param_10 = n;\n    float3 param_11 = _9471;\n    float3 param_12 = _9576;\n    float3 param_13 = n;\n    float3 param_14 = _9496 * (_9498 * _9493);\n    float3 param_15 = _9576;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9607 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9607;\n    float2 param_21 = _9607 + float2(64.0, 0.0);\n    float4 _9617 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9466;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9629 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9629.x) + (((f0 * _9617.x) + ((float3(f90) - f0) * _9617.y)) * _9629.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9471, _9471)) + _9566) / _9566) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _740) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7305 = 1.0 / alpha;\n    return ((2.0 + _7305) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7305)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7340 = fast::max(dot(L.nc, l), 0.0);\n    float _7346 = fast::max(dot(L.nc, h), 0.0);\n    float _7355 = ((_7346 * _7346) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7355) * _7355)) * (0.5 / fast::max(mix((2.0 * _7340) * L.coat_ndv, _7340 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7340)) * _7340;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _740, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9666;\n    if (bool(L.sheen_on))\n    {\n        _9666 = L.sheen_scale;\n    }\n    else\n    {\n        _9666 = 1.0;\n    }\n    float3 result = base * (L.keep * _9666);\n    float3 _9679 = fast::normalize(l + v);\n    int param = li;\n    float3 _9690 = fa_light_rgb(param, _740, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9699 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9679), 0.0);\n        float param_3 = _9699;\n        float param_4 = ndv;\n        result += ((L.sheen * _9690) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9699)) * _9699) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9679;\n        float param_8 = fast::max(dot(v, _9679), 0.0);\n        result += (_9690 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7208 = tdh / at;\n    float _7212 = bdh / ab;\n    float _7224 = ((_7208 * _7208) + (_7212 * _7212)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7224) * _7224);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7408 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7412 = fast::max(_7408 * 0.25, 1.0);\n    float _7434 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7438 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7434) * powr(sqrt(fast::max(1.0 - (_7434 * _7434), 0.0)), _7408)) * (_7408 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7438) * powr(sqrt(fast::max(1.0 - (_7438 * _7438), 0.0)), _7412)) * (_7412 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7485 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7498 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7564 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7564) * _7564);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7498 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7485);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7498;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7498 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7485, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7485));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6472 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6475 = _6472.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6475 * _6475, exp2((-9.27999973297119140625) * ndv)) * _6475) + _6472.y)) + _6472.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5907 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5914 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5921 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5927 = dot(bx.xyz, d);\n    float _5931 = dot(by.xyz, d);\n    float _5935 = dot(bz.xyz, d);\n    float _5941;\n    if (_5927 > 9.9999999747524270787835121154785e-07)\n    {\n        _5941 = (1.0 - _5907) / _5927;\n    }\n    else\n    {\n        float _5955;\n        if (_5927 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5955 = ((-1.0) - _5907) / _5927;\n        }\n        else\n        {\n            _5955 = 1000000015047466219876688855040.0;\n        }\n        _5941 = _5955;\n    }\n    float tx = _5941;\n    float _5972;\n    if (_5931 > 9.9999999747524270787835121154785e-07)\n    {\n        _5972 = (1.0 - _5914) / _5931;\n    }\n    else\n    {\n        float _5985;\n        if (_5931 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5985 = ((-1.0) - _5914) / _5931;\n        }\n        else\n        {\n            _5985 = 1000000015047466219876688855040.0;\n        }\n        _5972 = _5985;\n    }\n    float ty = _5972;\n    float _6001;\n    if (_5935 > 9.9999999747524270787835121154785e-07)\n    {\n        _6001 = (1.0 - _5921) / _5935;\n    }\n    else\n    {\n        float _6014;\n        if (_5935 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6014 = ((-1.0) - _5921) / _5935;\n        }\n        else\n        {\n            _6014 = 1000000015047466219876688855040.0;\n        }\n        _6001 = _6014;\n    }\n    float _6026 = tx;\n    float _6029 = (_6026 > 0.0) ? _6026 : 1000000015047466219876688855040.0;\n    tx = _6029;\n    float _6030 = ty;\n    float _6033 = (_6030 > 0.0) ? _6030 : 1000000015047466219876688855040.0;\n    ty = _6033;\n    float _6043 = fast::min(_6029, fast::min(_6033, (_6001 > 0.0) ? _6001 : 1000000015047466219876688855040.0));\n    if (_6043 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6059 = (fa_world_pos + (d * _6043)) - posw.xyz;\n    float3 _6064;\n    if (dot(_6059, _6059) > 1.0000000133514319600180897396058e-10)\n    {\n        _6064 = fast::normalize(_6059);\n    }\n    else\n    {\n        _6064 = d;\n    }\n    return _6064;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5740;\n    if (lv == 0)\n    {\n        _5740 = 0.0;\n    }\n    else\n    {\n        _5740 = res + 2.0;\n    }\n    float _5750;\n    if (lv == 0)\n    {\n        _5750 = 0.0;\n    }\n    else\n    {\n        _5750 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5740, _5750)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5796;\n    if (res > 64.5)\n    {\n        _5796 = 5.0;\n    }\n    else\n    {\n        _5796 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5811 = fast::clamp(rough, 0.0, 1.0) * (_5796 - 1.0);\n    int _5818 = int(fast::min(floor(_5811), _5796 - 2.0));\n    float _5823 = _5811 - float(_5818);\n    float3 param = d;\n    float2 _5827 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5818;\n    float2 param_4 = _5827;\n    float3 _5837 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5823 < 0.00200000009499490261077880859375)\n    {\n        return _5837;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5818 + 1;\n    float2 param_8 = _5827;\n    return mix(_5837, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5823));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _740, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6090 = (1.0 - _740.fa_rpa_tile.w) - _740.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6094 = _6090 > 0.0005000000237487256526947021484375;\n    bool _6100;\n    if (_6094)\n    {\n        _6100 = _740.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6100 = _6094;\n    }\n    if (_6100)\n    {\n        float _6106 = rough * rough;\n        float _6135 = 0.60000002384185791015625 * _6106;\n        outc = mix(mix(_740.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_740.fa_env_horizon.xyz, _740.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6106)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6135, 0.0500000007450580596923828125 + _6135, d.y))), ((_740.fa_env_sky.xyz + _740.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6106 * 0.60000002384185791015625)) * _6090;\n    }\n    float4 _6199;\n    float4 _6220;\n    float4 _6234;\n    float4 _6248;\n    float4 _6262;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _740.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6090;\n        bool _6189;\n        if (_6094)\n        {\n            _6189 = _740.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6189 = _6094;\n        }\n        bool run = _6189;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6199 = _740.fa_rpa_tile;\n            }\n            else\n            {\n                _6199 = _740.fa_rpb_tile;\n            }\n            origin = _6199.xy;\n            res = _6199.z;\n            wgt = _6199.w;\n            run = _6199.w > 0.0;\n            if (t == 1)\n            {\n                _6220 = _740.fa_rpa_pos;\n            }\n            else\n            {\n                _6220 = _740.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6234 = _740.fa_rpa_bx;\n            }\n            else\n            {\n                _6234 = _740.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6248 = _740.fa_rpa_by;\n            }\n            else\n            {\n                _6248 = _740.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6262 = _740.fa_rpa_bz;\n            }\n            else\n            {\n                _6262 = _740.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6220;\n                float4 param_2 = _6234;\n                float4 param_3 = _6248;\n                float4 param_4 = _6262;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_740);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _740, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7028 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7028, _7028) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7028), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7056;\n            if (L.aniso >= 0.0)\n            {\n                _7056 = L.b;\n            }\n            else\n            {\n                _7056 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7056, v), _7056), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7087 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7087.x) + (float3(L.f90) * _7087.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7157 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7157.x) + _7157.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _740, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _740)\n{\n    return fast::max(floor(_740.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _740)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _740).y;\n    }\n    return float2(_740.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _740, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _8024 = fa_xm_size(param, _740);\n    int param_1 = k;\n    float2 _8028 = fa_xm_origin(param_1, _740);\n    float2 _8034 = (uv * _8024) - float2(0.5);\n    float2 _8037 = fract(_8034);\n    float2 _8040 = floor(_8034);\n    float2 param_2 = _8024;\n    float2 param_3 = _8028;\n    float2 param_4 = _8040;\n    float2 param_5 = _8024;\n    float2 param_6 = _8028;\n    float2 param_7 = _8040 + float2(1.0, 0.0);\n    float2 param_8 = _8024;\n    float2 param_9 = _8028;\n    float2 param_10 = _8040 + float2(0.0, 1.0);\n    float2 param_11 = _8024;\n    float2 param_12 = _8028;\n    float2 param_13 = _8040 + float2(1.0);\n    float3 _8082 = float3(_8037.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8082), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8082), float3(_8037.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _740, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8101 = fast::max(_740.fa_tr_b.w - 1.0, 0.0);\n    float _8105 = fast::clamp(lod, 0.0, _8101);\n    int _8109 = int(floor(_8105));\n    int param = _8109;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _740, fa_shadow_smp, fa_screen_tex);\n    float _8119 = float(_8109);\n    float _8120 = _8105 - _8119;\n    bool _8122 = _8120 > 0.001000000047497451305389404296875;\n    bool _8129;\n    if (_8122)\n    {\n        _8129 = _8119 < _8101;\n    }\n    else\n    {\n        _8129 = _8122;\n    }\n    if (_8129)\n    {\n        int param_2 = _8109 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _740, fa_shadow_smp, fa_screen_tex), float3(_8120));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _740, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8155 = fa_env_brdf(param, param_1);\n    float3 _8179 = ((float3(1.0) - fast::clamp((f0 * _8155.x) + (float3(f90) * _8155.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8179;\n    float _8185 = fast::max(s.thickness, 0.0);\n    bool _8190 = _8185 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8190)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8185);\n    }\n    bool _8215 = _740.fa_tr_a.w > 1.5;\n    bool _8221;\n    if (_8215)\n    {\n        _8221 = _740.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8221 = _8215;\n    }\n    bool _8228;\n    if (!_8221)\n    {\n        _8228 = _740.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8228 = _8221;\n    }\n    if (_8228)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8243 = float4(fa_world_pos, 1.0);\n    float _8248 = dot(_740.fa_ct_vpw, _8243);\n    float2 uv0 = float2(0.5);\n    if (_8248 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8266 = float2(dot(_740.fa_ct_vpx, _8243), dot(_740.fa_ct_vpy, _8243)) / float2(_8248);\n        float _8274;\n        if (_740.fa_ct_a.y > 0.5)\n        {\n            _8274 = (_8266.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8274 = 0.5 - (_8266.y * 0.5);\n        }\n        uv0 = float2((_8266.x * 0.5) + 0.5, _8274);\n    }\n    if (_740.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8295 = fa_xm_size(param_2, _740);\n        float2 _8303 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8295);\n        if (fa_screen_tex.read(uint2(int2(_8303)), 0).w > 0.5)\n        {\n            int _8323 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8346 = abs(dx) > _8323;\n                    bool _8354;\n                    if (!_8346)\n                    {\n                        _8354 = abs(dy) > _8323;\n                    }\n                    else\n                    {\n                        _8354 = _8346;\n                    }\n                    if (_8354)\n                    {\n                        continue;\n                    }\n                    float4 _8375 = fa_screen_tex.read(uint2(int2(fast::clamp(_8303 + float2(float(dx), float(dy)), float2(0.0), _8295 - float2(1.0)))), 0);\n                    if (_8375.w > 0.5)\n                    {\n                        acc += _8375.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8179 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8190)\n    {\n        float4 _8423 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8185), 1.0);\n        float _8428 = dot(_740.fa_ct_vpw, _8423);\n        uv = float2(0.5);\n        if (_8428 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8445 = float2(dot(_740.fa_ct_vpx, _8423), dot(_740.fa_ct_vpy, _8423)) / float2(_8428);\n            float _8453;\n            if (_740.fa_ct_a.y > 0.5)\n            {\n                _8453 = (_8445.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8453 = 0.5 - (_8445.y * 0.5);\n            }\n            uv = float2((_8445.x * 0.5) + 0.5, _8453);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_740.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _740, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2606)\n{\n    if (_2606.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2606.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4890 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4893;\n            if (_4890 == 0)\n            {\n                _4893 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4901;\n                if (_4890 == 1)\n                {\n                    _4901 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4909;\n                    if (_4890 == 2)\n                    {\n                        _4909 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4917;\n                        if (_4890 == 3)\n                        {\n                            _4917 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4917 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4890 == 4));\n                        }\n                        _4909 = _4917;\n                    }\n                    _4901 = _4909;\n                }\n                _4893 = _4901;\n            }\n            paint = mix(_4893, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4949 = int(_2606.fa_shadow_cfg.x + 0.5);\n    float _4959 = dot(world - _2606.fa_shadow_eye.xyz, _2606.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4962 = _4949 > 0;\n    bool _4971;\n    if (_4962)\n    {\n        int param = _4949 - 1;\n        _4971 = _4959 <= fa_shadow_split_at(param, _2606);\n    }\n    else\n    {\n        _4971 = _4962;\n    }\n    if (_4971)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4975 = _4949 > 1;\n        bool _4982;\n        if (_4975)\n        {\n            _4982 = _4959 > _2606.fa_shadow_split.x;\n        }\n        else\n        {\n            _4982 = _4975;\n        }\n        if (_4982)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4986 = _4949 > 2;\n        bool _4993;\n        if (_4986)\n        {\n            _4993 = _4959 > _2606.fa_shadow_split.y;\n        }\n        else\n        {\n            _4993 = _4986;\n        }\n        if (_4993)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4997 = _4949 > 3;\n        bool _5004;\n        if (_4997)\n        {\n            _5004 = _4959 > _2606.fa_shadow_split.z;\n        }\n        else\n        {\n            _5004 = _4997;\n        }\n        if (_5004)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9846 = int2(frag) & int2(3);\n    int _9849 = _9846.x;\n    int _9852 = _9846.y;\n    int _9853 = _9852 & 1;\n    int _9866 = _9852 >> 1;\n    return (float((4 * ((2 * ((_9849 & 1) ^ _9853)) + _9853)) + ((2 * ((_9849 >> 1) ^ _9866)) + _9866)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _740)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9889 = _740.fa_retro.z > 0.5;\n    if (_9889)\n    {\n        float3 param = c;\n        float3 _9894 = fa_linear_to_srgb(param);\n        c = _9894;\n    }\n    float _9899 = exp2(_740.fa_retro.x) - 1.0;\n    float _9904;\n    if (_740.fa_retro.y > 0.5)\n    {\n        float _9914;\n        if (gl_FragCoord.x >= _740.fa_stereo_px.x)\n        {\n            _9914 = _740.fa_stereo_px.x;\n        }\n        else\n        {\n            _9914 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9914, 0.0);\n        _9904 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9904 = 0.5;\n    }\n    c = floor((c * _9899) + float3(_9904)) / float3(_9899);\n    if (_9889)\n    {\n        float3 param_2 = c;\n        float3 _9944 = fa_srgb_to_linear(param_2);\n        c = _9944;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _740 [[buffer(1)]], constant fa_material& _9768 [[buffer(5)]], constant fa_shadows& _2606 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> mask [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12658 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12658 = -_12658;\n    }\n    float2 param = in.fa_uv;\n    float2 _11758 = fa_retro_uv(param, gl_FragCoord, _740);\n    bool _11765 = _740.fa_stereo_px.x > 0.0;\n    bool _11773;\n    if (_11765)\n    {\n        _11773 = gl_FragCoord.x >= _740.fa_stereo_px.x;\n    }\n    else\n    {\n        _11773 = _11765;\n    }\n    float4 _11774;\n    if (_11773)\n    {\n        _11774 = _740.fa_camera_pos_r;\n    }\n    else\n    {\n        _11774 = _740.fa_camera_pos;\n    }\n    float3 _11786 = fast::normalize(_11774.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _740, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12658, in.fa_world_tangent, _11758, in.fa_vertex_color, _11786, short(gl_FrontFacing) };\n    Surface _11794 = fa_standard_surface(param_2, _740, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12689 = _11794.albedo;\n    float _12690 = _11794.alpha;\n    float3 _12691 = _11794.normal;\n    float _12692 = _11794.metallic;\n    float _12693 = _11794.roughness;\n    float _12694 = _11794.occlusion;\n    float3 _12695 = _11794.emission;\n    float _12696 = _11794.clearcoat;\n    float _12697 = _11794.clearcoat_roughness;\n    float3 _12698 = _11794.sheen_color;\n    float _12699 = _11794.sheen_roughness;\n    float _12700 = _11794.anisotropy;\n    float _12701 = _11794.anisotropy_rotation;\n    float _12702 = _11794.specular;\n    float _12703 = _11794.ior;\n    float3 _12704 = _11794.specular_color;\n    float _12705 = _11794.transmission;\n    float _12706 = _11794.thickness;\n    float3 _12707 = _11794.attenuation_color;\n    float _12708 = _11794.attenuation_distance;\n    float _12709 = _11794.hair;\n    float _12710 = _11794.hair_shift;\n    float _12711 = _11794.hair_secondary_shift;\n    float3 _12712 = _11794.hair_secondary_color;\n    float _12713 = _11794.hair_wrap;\n    float2 _12714 = _11794.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12658, in.fa_world_tangent, _11758, in.fa_vertex_color, _11786, short(gl_FrontFacing) };\n    Surface param_4 = _11794;\n    surface(param_3, param_4, mask, mask_smp);\n    _12689 = param_4.albedo;\n    _12690 = param_4.alpha;\n    _12691 = param_4.normal;\n    _12692 = param_4.metallic;\n    _12693 = param_4.roughness;\n    _12694 = param_4.occlusion;\n    _12695 = param_4.emission;\n    _12696 = param_4.clearcoat;\n    _12697 = param_4.clearcoat_roughness;\n    _12698 = param_4.sheen_color;\n    _12699 = param_4.sheen_roughness;\n    _12700 = param_4.anisotropy;\n    _12701 = param_4.anisotropy_rotation;\n    _12702 = param_4.specular;\n    _12703 = param_4.ior;\n    _12704 = param_4.specular_color;\n    _12705 = param_4.transmission;\n    _12706 = param_4.thickness;\n    _12707 = param_4.attenuation_color;\n    _12708 = param_4.attenuation_distance;\n    _12709 = param_4.hair;\n    _12710 = param_4.hair_shift;\n    _12711 = param_4.hair_secondary_shift;\n    _12712 = param_4.hair_secondary_color;\n    _12713 = param_4.hair_wrap;\n    _12714 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _12658;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _740, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _12689 = param_7;\n    _12691 = param_8;\n    if (_740.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _12689, _12690, _12691, _12692, _12693, _12694, _12695, _12696, _12697, _12698, _12699, _12700, _12701, _12702, _12703, _12704, _12705, _12706, _12707, _12708, _12709, _12710, _12711, _12712, _12713, _12714 };\n        float3 param_10 = _12658;\n        fa_apply_weather(param_9, param_10, fa_footprint, _740, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _12689 = param_9.albedo;\n        _12690 = param_9.alpha;\n        _12691 = param_9.normal;\n        _12692 = param_9.metallic;\n        _12693 = param_9.roughness;\n        _12694 = param_9.occlusion;\n        _12695 = param_9.emission;\n        _12696 = param_9.clearcoat;\n        _12697 = param_9.clearcoat_roughness;\n        _12698 = param_9.sheen_color;\n        _12699 = param_9.sheen_roughness;\n        _12700 = param_9.anisotropy;\n        _12701 = param_9.anisotropy_rotation;\n        _12702 = param_9.specular;\n        _12703 = param_9.ior;\n        _12704 = param_9.specular_color;\n        _12705 = param_9.transmission;\n        _12706 = param_9.thickness;\n        _12707 = param_9.attenuation_color;\n        _12708 = param_9.attenuation_distance;\n        _12709 = param_9.hair;\n        _12710 = param_9.hair_shift;\n        _12711 = param_9.hair_secondary_shift;\n        _12712 = param_9.hair_secondary_color;\n        _12713 = param_9.hair_wrap;\n        _12714 = param_9.hair_flow;\n    }\n    float param_11 = _12690;\n    float _11833 = fa_alpha_clip(param_11, _9768);\n    _12690 = _11833;\n    fa_lod_dither(gl_FragCoord, _740);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_740.fa_emissive.w > 0.5)\n    {\n        result = _12689;\n    }\n    else\n    {\n        float3 _11852 = fast::normalize(_12691);\n        float _11859 = fast::clamp(_12692, 0.0, 1.0);\n        float _11863 = fast::clamp(_12693, 0.0500000007450580596923828125, 1.0);\n        float _11867 = _11863 * _11863;\n        float _11871 = _11867 * _11867;\n        float _11876 = fast::max(dot(_11852, _11786), 9.9999997473787516355514526367188e-05);\n        float _11882 = 1.0 - _11859;\n        float _11883 = fast::clamp(_12705, 0.0, 1.0) * _11882;\n        float3 _11892 = (_12689 * _11882) * (1.0 - _11883);\n        float3 _11899 = mix(float3(0.039999999105930328369140625), _12689, float3(_11859));\n        float3 f0 = _11899;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _12658, in.fa_world_tangent, _11758, in.fa_vertex_color, _11786, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _12689, _12690, _12691, _12692, _12693, _12694, _12695, _12696, _12697, _12698, _12699, _12700, _12701, _12702, _12703, _12704, _12705, _12706, _12707, _12708, _12709, _12710, _12711, _12712, _12713, _12714 };\n        float3 param_14 = _11852;\n        float3 param_15 = _11786;\n        float param_16 = _11859;\n        float param_17 = _11863;\n        float3 param_18 = _11899;\n        FaLayers _11915 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _11852;\n        float3 lit = (fa_indirect_diffuse(param_19, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _11892) * _12694;\n        if (_11915.on)\n        {\n            lit *= _11915.base_scale;\n        }\n        int _11937 = fa_cl_ndir + fa_cl_local;\n        float3 _11990;\n        float _12061;\n        for (int ln = 0; ln < _11937; ln++)\n        {\n            int param_20 = ln;\n            int _11950 = fa_cl_light(param_20, _740, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_21 = _11950;\n            if (fa_baked_keep(param_21, _740, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _12658;\n            bool _11963 = _740.fa_leaf_a.x > 0.0;\n            bool _11970;\n            if (_11963)\n            {\n                int param_22 = _11950;\n                _11970 = fa_light_type(param_22, _740, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _11970 = _11963;\n            }\n            if (_11970)\n            {\n                int param_23 = _11950;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _12658;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _740, fa_light_tex, fa_shadow_smp);\n            }\n            bool _11989;\n            if (_11915.on)\n            {\n                _11989 = _11915.coat > 0.0;\n            }\n            else\n            {\n                _11989 = _11915.on;\n            }\n            if (_11989)\n            {\n                _11990 = _11915.nc;\n            }\n            else\n            {\n                _11990 = _11852;\n            }\n            bool _12010;\n            if (!_11963)\n            {\n                _12010 = _11915.on && _11915.hair_on;\n            }\n            else\n            {\n                _12010 = _11963;\n            }\n            int param_26 = _11950;\n            float3 param_27 = in.fa_world_pos;\n            float3 param_28 = sgn;\n            float3 param_29 = _11852;\n            float3 param_30 = _11990;\n            bool param_31 = _12010;\n            LightSample _12025 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, gl_FragCoord, _740, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _2606, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _12032 = dot(_11852, _12025.direction);\n            float _12033 = fast::max(_12032, 0.0);\n            float _12039 = _12025.attenuation * _12025.shadow;\n            float3 _12044 = fast::normalize(_12025.direction + _11786);\n            float _12049 = fast::max(dot(_11852, _12044), 0.0);\n            float _12054 = fast::max(dot(_11786, _12044), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11915.on)\n                {\n                    _12061 = _11915.f90;\n                }\n                else\n                {\n                    _12061 = 1.0;\n                }\n                int param_32 = _11950;\n                float3 param_33 = in.fa_world_pos;\n                float3 param_34 = _11852;\n                float3 param_35 = _11786;\n                float3 param_36 = _11892;\n                float3 param_37 = f0;\n                float param_38 = _12061;\n                float param_39 = _11863;\n                float param_40 = _11876;\n                float param_41 = _12039;\n                float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _740, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_11915.on)\n                {\n                    FaLayers param_42 = _11915;\n                    float3 param_43 = area;\n                    int param_44 = _11950;\n                    float3 param_45 = _11852;\n                    float3 param_46 = _11786;\n                    float3 param_47 = _12025.direction;\n                    float param_48 = _11876;\n                    float param_49 = _12039;\n                    area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, _740, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11915.on)\n                {\n                    FaLayers param_50 = _11915;\n                    float3 param_51 = _11892;\n                    float3 param_52 = f0;\n                    float3 param_53 = _11852;\n                    float3 param_54 = _11786;\n                    float3 param_55 = _12025.direction;\n                    float3 param_56 = _12044;\n                    float param_57 = _12033;\n                    float param_58 = _11876;\n                    float param_59 = _12049;\n                    float param_60 = _12054;\n                    float param_61 = _11867;\n                    float param_62 = _11871;\n                    int param_63 = _11950;\n                    lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63, _740, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _12039));\n                }\n                else\n                {\n                    float _12163 = ((_12049 * _12049) * (_11871 - 1.0)) + 1.0;\n                    int param_64 = _11950;\n                    lit += (((_11892 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12054, 5.0))) * (((_11871 / ((3.1415927410125732421875 * _12163) * _12163)) * (0.5 / fast::max(mix((2.0 * _12033) * _11876, _12033 + _11876, _11867), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12033))) * (fa_light_rgb(param_64, _740, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_12033 * _12039));\n                }\n            }\n            if (_11963 && (!fa_light_is_area))\n            {\n                float _12231 = fast::clamp(-_12032, 0.0, 1.0);\n                if (_12231 > 0.0)\n                {\n                    int param_65 = _11950;\n                    lit += (((_11892 * _740.fa_leaf_b.xyz) * (fa_light_rgb(param_65, _740, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_12039 * _12231) * powr(fast::clamp(dot(_11786, -_12025.direction), 9.9999997473787516355514526367188e-05, 1.0), _740.fa_leaf_a.y)) * _740.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_66 = _11915;\n        float3 param_67 = _11852;\n        float3 param_68 = _11786;\n        float3 param_69 = f0;\n        float param_70 = _11863;\n        float param_71 = _12694;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _740, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_11883 > 0.0)\n        {\n            float _12292;\n            if (_11915.on)\n            {\n                _12292 = _11915.f90;\n            }\n            else\n            {\n                _12292 = 1.0;\n            }\n            float _12300;\n            if (_11915.on)\n            {\n                _12300 = _11915.base_scale;\n            }\n            else\n            {\n                _12300 = 1.0;\n            }\n            Surface param_72 = Surface{ _12689, _12690, _12691, _12692, _12693, _12694, _12695, _12696, _12697, _12698, _12699, _12700, _12701, _12702, _12703, _12704, _12705, _12706, _12707, _12708, _12709, _12710, _12711, _12712, _12713, _12714 };\n            float3 param_73 = _11852;\n            float3 param_74 = _11786;\n            float param_75 = _11863;\n            float3 param_76 = f0;\n            float param_77 = _12292;\n            float param_78 = _12300;\n            float param_79 = _11883;\n            float param_80 = fa_tr_blend;\n            float3 _12324 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _740, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_80;\n            lit += _12324;\n        }\n        result = lit;\n    }\n    float3 _12331 = result;\n    float3 _12332 = _12331 + _12695;\n    result = _12332;\n    float3 param_81 = _12332;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, fa_vsm_level, fa_vsm_fresh, _2606);\n    bool _12341 = _740.fa_fog.w > 0.0;\n    bool _12348;\n    if (!_12341)\n    {\n        _12348 = _740.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12348 = _12341;\n    }\n    if (_12348)\n    {\n        bool _12364;\n        if (_11765)\n        {\n            _12364 = gl_FragCoord.x >= _740.fa_stereo_px.x;\n        }\n        else\n        {\n            _12364 = _11765;\n        }\n        float4 _12365;\n        if (_12364)\n        {\n            _12365 = _740.fa_camera_pos_r;\n        }\n        else\n        {\n            _12365 = _740.fa_camera_pos;\n        }\n        float3 _12375 = in.fa_world_pos - _12365.xyz;\n        float _12381 = dot(_12375, _740.fa_fog_c.xyz);\n        bool _12385 = _740.fa_fog_c.w > 0.5;\n        float _12386;\n        if (_12385)\n        {\n            _12386 = _12381;\n        }\n        else\n        {\n            _12386 = length(_12375);\n        }\n        float _12398 = _12386 - _740.fa_fog_b.x;\n        if (_12398 > 0.0)\n        {\n            float _12407 = _740.fa_fog.w * _12398;\n            float tau = _12407 * _12407;\n            if (_740.fa_fog_b.y > 0.0)\n            {\n                float _12423;\n                if (_12385)\n                {\n                    _12423 = in.fa_world_pos.y - (_740.fa_fog_c.y * _12381);\n                }\n                else\n                {\n                    bool _12443;\n                    if (_11765)\n                    {\n                        _12443 = gl_FragCoord.x >= _740.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12443 = _11765;\n                    }\n                    float4 _12444;\n                    if (_12443)\n                    {\n                        _12444 = _740.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12444 = _740.fa_camera_pos;\n                    }\n                    _12423 = _12444.y;\n                }\n                float _12463 = mix(_12423, in.fa_world_pos.y, fast::clamp(_740.fa_fog_b.x / _12386, 0.0, 1.0));\n                float _12467 = in.fa_world_pos.y - _12463;\n                float _12472 = _12463 - _740.fa_fog_b.z;\n                float _12477 = in.fa_world_pos.y - _740.fa_fog_b.z;\n                bool _12480 = _12472 <= 0.0;\n                bool _12481 = !_12480;\n                bool _12487;\n                if (_12481)\n                {\n                    _12487 = _740.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12487 = _12480;\n                }\n                float _12488;\n                if (_12487)\n                {\n                    _12488 = _740.fa_fog_b.y;\n                }\n                else\n                {\n                    _12488 = _740.fa_fog_b.y * exp(-fast::min(_740.fa_fog_b.w * _12472, 80.0));\n                }\n                bool _12515;\n                if (_12481)\n                {\n                    _12515 = _740.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12515 = _12480;\n                }\n                float _12516;\n                if (_12515)\n                {\n                    _12516 = _740.fa_fog_b.y * _12472;\n                }\n                else\n                {\n                    _12516 = (_740.fa_fog_b.y * (1.0 - exp(-fast::min(_740.fa_fog_b.w * _12472, 80.0)))) / _740.fa_fog_b.w;\n                }\n                bool _12541 = _12477 <= 0.0;\n                bool _12548;\n                if (!_12541)\n                {\n                    _12548 = _740.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12548 = _12541;\n                }\n                float _12549;\n                if (_12548)\n                {\n                    _12549 = _740.fa_fog_b.y * _12477;\n                }\n                else\n                {\n                    _12549 = (_740.fa_fog_b.y * (1.0 - exp(-fast::min(_740.fa_fog_b.w * _12477, 80.0)))) / _740.fa_fog_b.w;\n                }\n                float _12576;\n                if (abs(_12467) < 0.001000000047497451305389404296875)\n                {\n                    _12576 = _12488;\n                }\n                else\n                {\n                    _12576 = (_12549 - _12516) / _12467;\n                }\n                tau += (_12398 * fast::max(_12576, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_740.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12386 - _740.fa_retro_b.x) / fast::max(_740.fa_retro_b.y - _740.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _740.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12629 = 1.0 - fa_tr_blend;\n        result /= float3(_12629);\n        _12690 *= _12629;\n    }\n    if (_740.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _12646 = fa_retro_depth(param_83, gl_FragCoord, _740);\n        result = _12646;\n    }\n    out.fa_frag_color = float4(result, _12690);\n    return out;\n}\n\n",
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
            "inst_name": "_740",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2606",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9768",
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
            "inst_name": "_740",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2606",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9768",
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
            "inst_name": "_740",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2606",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9768",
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
            "inst_name": "_740",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2606",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9768",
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
